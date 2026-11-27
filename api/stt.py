from typing import Annotated

from fastapi import APIRouter, Depends, File, Form, Request, UploadFile
from starlette.concurrency import run_in_threadpool

from api.auth import api_key_security
from api.errors import error_responses
from api.schemas import MultipartBodyRoute, NonBlankText
from api.sse import SSEResponse, chat_events
from audio import AudioFile, prepare_audio

router = APIRouter(
    prefix="/api/v1/stt",
    tags=["stt"],
    dependencies=[api_key_security],
    route_class=MultipartBodyRoute,
    responses=error_responses(400, 415, streamed=True),
)


async def _validated_upload(
    session: Annotated[NonBlankText, Form()],
    file: Annotated[UploadFile, File(description=".pcm (s16le, 16 кГц, моно) или .wav до 20 секунд")],
) -> tuple[str, AudioFile]:
    audio = await run_in_threadpool(prepare_audio, file.filename or "", file.file)
    return session, audio


ValidatedUpload = Annotated[tuple[str, AudioFile], Depends(_validated_upload)]


@router.post(
    "",
    response_class=SSEResponse,
    responses={200: {"description": "Событие transcript, затем done или error"}},
)
async def stt(request: Request, upload: ValidatedUpload) -> SSEResponse:
    session, audio = upload
    return SSEResponse(chat_events(request, session, incremental=False, audio=audio))


@router.post(
    "/stream",
    response_class=SSEResponse,
    responses={200: {"description": "События transcript и delta, затем done или error"}},
)
async def stt_stream(request: Request, upload: ValidatedUpload) -> SSEResponse:
    session, audio = upload
    return SSEResponse(chat_events(request, session, incremental=True, audio=audio))
