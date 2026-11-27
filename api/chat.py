from fastapi import APIRouter, Request

from api.auth import api_key_security
from api.errors import error_responses
from api.schemas import ChatRequest, ChatResponse, JsonBodyRoute
from api.sse import SSEResponse, chat_events

router = APIRouter(
    prefix="/api/v1/chat",
    tags=["chat"],
    dependencies=[api_key_security],
    route_class=JsonBodyRoute,
)


@router.post("", response_model=ChatResponse, responses=error_responses(400, 409, 415, 503))
async def chat(request: Request, body: ChatRequest) -> ChatResponse:
    answer = await request.app.state.chat.answer(body.session, body.message)
    return ChatResponse(response=answer)


@router.post(
    "/stream",
    response_class=SSEResponse,
    responses={**error_responses(400, 415, streamed=True), 200: {"description": "События delta, затем done или error"}},
)
async def chat_stream(request: Request, body: ChatRequest) -> SSEResponse:
    return SSEResponse(chat_events(request, body.session, incremental=True, message=body.message))
