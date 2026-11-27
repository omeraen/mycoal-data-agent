from datetime import UTC, datetime
from typing import Annotated, Literal

from fastapi import Request
from fastapi.routing import APIRoute
from pydantic import (
    AfterValidator,
    AwareDatetime,
    BaseModel,
    Strict,
    StringConstraints,
    field_serializer,
)

from api.errors import ErrorResponse, ServiceError


def _validate_text(value: str) -> str:
    if not value.strip() or "\x00" in value:
        raise ValueError("Expected nonempty text")
    value.encode("utf-8")
    return value


NonBlankText = Annotated[str, Strict(), StringConstraints(min_length=1), AfterValidator(_validate_text)]


class ChatRequest(BaseModel):
    session: NonBlankText
    message: NonBlankText


class ChatResponse(BaseModel):
    response: str


class TranscriptEvent(BaseModel):
    transcript: str


class DeltaEvent(BaseModel):
    delta: str


class HistoryMessage(BaseModel):
    timestamp: AwareDatetime
    role: Literal["user", "assistant"]
    content: str

    @field_serializer("timestamp")
    def _timestamp_in_utc(self, value: datetime) -> str:
        return value.astimezone(UTC).isoformat().replace("+00:00", "Z")


class StatusResponse(BaseModel):
    status: Literal["ok"] = "ok"


class ReadyChecks(BaseModel):
    database: Literal["ok", "fail"]
    model: Literal["ok", "fail"]


class ReadinessResponse(StatusResponse):
    checks: ReadyChecks


class NotReadyResponse(ErrorResponse):
    code: Literal["503"] = "503"
    description: Literal["service_not_ready"] = "service_not_ready"
    status: Literal["fail"] = "fail"
    checks: ReadyChecks


class _ContentTypeRoute(APIRoute):
    content_type: str

    def get_route_handler(self):
        handle_request = super().get_route_handler()

        async def validate_content_type(request: Request):
            content_types = request.headers.getlist("content-type")
            if len(content_types) != 1 or content_types[0].partition(";")[0].strip().lower() != self.content_type:
                raise ServiceError(415, "unsupported_media_type")
            return await handle_request(request)

        return validate_content_type


class JsonBodyRoute(_ContentTypeRoute):
    content_type = "application/json"


class MultipartBodyRoute(_ContentTypeRoute):
    content_type = "multipart/form-data"
