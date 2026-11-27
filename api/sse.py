import logging
from collections.abc import AsyncGenerator
from contextlib import aclosing

from anyio import CancelScope
from fastapi import Request
from fastapi.responses import StreamingResponse
from pydantic import BaseModel
from starlette.types import Send

from api.errors import ServiceError
from api.schemas import ChatResponse, DeltaEvent, TranscriptEvent
from audio import AudioFile

logger = logging.getLogger(__name__)


class SSEResponse(StreamingResponse):
    media_type = "text/event-stream"

    def __init__(self, events: AsyncGenerator[str, None], status_code: int = 200):
        super().__init__(
            events,
            status_code=status_code,
            headers={"Cache-Control": "no-cache", "X-Accel-Buffering": "no"},
        )
        self.events = events

    async def stream_response(self, send: Send) -> None:
        try:
            await super().stream_response(send)
        finally:
            with CancelScope(shield=True):
                await self.events.aclose()


def _event(name: str, payload: BaseModel) -> str:
    return f"event: {name}\ndata: {payload.model_dump_json()}\n\n"


async def chat_events(
    request: Request,
    session: str,
    *,
    incremental: bool,
    message: str | None = None,
    audio: AudioFile | None = None,
) -> AsyncGenerator[str, None]:
    try:
        if audio is not None:
            message = await request.app.state.transcriber.transcribe(audio)
            yield _event("transcript", TranscriptEvent(transcript=message))

        assert message is not None
        chat = request.app.state.chat
        if incremental:
            chunks = []
            async with aclosing(chat.stream(session, message)) as deltas:
                async for delta in deltas:
                    chunks.append(delta)
                    yield _event("delta", DeltaEvent(delta=delta))
            answer = "".join(chunks)
        else:
            answer = await chat.answer(session, message)
        yield _event("done", ChatResponse(response=answer))
    except ServiceError as error:
        yield _event("error", error.payload())
    except Exception:
        logger.exception("Unexpected failure in an SSE response")
        yield _event("error", ServiceError(500, "internal_error").payload())
