from typing import Annotated

from fastapi import APIRouter, Path, Query, Request
from pydantic import BeforeValidator

from api.auth import api_key_security
from api.errors import error_responses
from api.schemas import HistoryMessage, NonBlankText, StatusResponse

router = APIRouter(
    prefix="/api/v1",
    tags=["sessions"],
    dependencies=[api_key_security],
    responses=error_responses(400, 503),
)


def _parse_limit(value: str) -> int:
    digits = value.strip().removeprefix("+")
    if not digits.isdecimal():
        raise ValueError("Expected a positive integer")
    return int(digits)


@router.get("/history", response_model=list[HistoryMessage])
async def history(
    request: Request,
    session: Annotated[NonBlankText, Query()],
    limit: Annotated[int, BeforeValidator(_parse_limit), Query(gt=0)],
) -> list[HistoryMessage]:
    messages = await request.app.state.history.list_messages(session, limit)
    return [HistoryMessage.model_validate(message) for message in messages]


@router.delete("/sessions/{session:path}", response_model=StatusResponse)
async def delete_session(request: Request, session: Annotated[NonBlankText, Path()]) -> StatusResponse:
    await request.app.state.history.delete_session(session)
    return StatusResponse()
