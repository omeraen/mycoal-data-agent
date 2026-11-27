import io
import wave
from fractions import Fraction
from pathlib import PurePath
from typing import BinaryIO

import av
from openai import AsyncOpenAI, OpenAIError

from api.errors import ServiceError

MAX_AUDIO_SECONDS = 20
PCM_RATE = 16_000
PCM_SAMPLE_WIDTH = 2

AudioFile = BinaryIO | bytes


def _wrap_pcm(file: BinaryIO) -> bytes:
    file.seek(0, io.SEEK_END)
    size = file.tell()
    if not size or size % PCM_SAMPLE_WIDTH:
        raise ServiceError(415, "unsupported_audio_format")
    if size > MAX_AUDIO_SECONDS * PCM_RATE * PCM_SAMPLE_WIDTH:
        raise ServiceError(400, "invalid_request")

    file.seek(0)
    result = io.BytesIO()
    with wave.open(result, "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(PCM_SAMPLE_WIDTH)
        wav.setframerate(PCM_RATE)
        wav.writeframes(file.read())
    return result.getvalue()


def _validate_wav(file: BinaryIO) -> None:
    file.seek(0)
    duration = Fraction(0)
    try:
        with av.open(file, mode="r", format="wav") as container:
            if not container.streams.audio:
                raise ServiceError(415, "unsupported_audio_format")
            for frame in container.decode(audio=0):
                if frame.sample_rate <= 0:
                    raise ServiceError(415, "unsupported_audio_format")
                duration += Fraction(frame.samples, frame.sample_rate)
                if duration > MAX_AUDIO_SECONDS:
                    raise ServiceError(400, "invalid_request")
    except av.error.FFmpegError as error:
        raise ServiceError(415, "unsupported_audio_format") from error

    if not duration:
        raise ServiceError(415, "unsupported_audio_format")
    file.seek(0)


def prepare_audio(filename: str, file: BinaryIO) -> AudioFile:
    """Validate the recording and produce a WAV upload for transcription."""
    extension = PurePath(filename).suffix.lower()
    if extension == ".pcm":
        return _wrap_pcm(file)
    if extension == ".wav":
        _validate_wav(file)
        return file
    raise ServiceError(415, "unsupported_audio_format")


class Transcriber:
    def __init__(self, client: AsyncOpenAI, model: str):
        self.client = client
        self.model = model

    async def transcribe(self, audio: AudioFile) -> str:
        try:
            transcription = await self.client.audio.transcriptions.create(
                model=self.model,
                file=("audio.wav", audio, "audio/wav"),
                response_format="json",
            )
        except OpenAIError as error:
            raise ServiceError(503, "stt_unavailable") from error

        transcript = getattr(transcription, "text", None)
        if not isinstance(transcript, str):
            raise ServiceError(503, "stt_unavailable")
        if not transcript.strip() or "\x00" in transcript:
            raise ServiceError(400, "invalid_request")
        return transcript
