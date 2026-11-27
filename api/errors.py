import logging
from collections.abc import Mapping
from typing import Any

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from pydantic import BaseModel
from starlette.exceptions import HTTPException

logger = logging.getLogger(__name__)


class ErrorResponse(BaseModel):
    code: str
    description: str


class ServiceError(Exception):
    def __init__(self, status_code: int, description: str):
        super().__init__(description)
        self.status_code = status_code
        self.description = description

    def payload(self) -> ErrorResponse:
        return ErrorResponse(code=str(self.status_code), description=self.description)


def error_response(error: ServiceError, headers: Mapping[str, str] | None = None) -> JSONResponse:
    response = JSONResponse(error.payload().model_dump(), status_code=error.status_code, headers=headers)
    if error.status_code == 401:
        response.headers["WWW-Authenticate"] = "ApiKey"
    return response


def error_responses(*status_codes: int, streamed: bool = False) -> dict[int | str, dict[str, Any]]:
    if streamed:
        schema = {"content": {"application/json": {"schema": ErrorResponse.model_json_schema()}}}
    else:
        schema = {"model": ErrorResponse}
    return {
        "4XX": {**schema, "description": "Ошибка HTTP-запроса"},
        401: {
            **schema,
            "headers": {"WWW-Authenticate": {"schema": {"type": "string", "example": "ApiKey"}}},
        },
        500: schema,
        **{code: schema for code in status_codes},
    }


def install_error_handlers(app: FastAPI) -> None:
    @app.exception_handler(ServiceError)
    async def service_error(_request: Request, error: ServiceError) -> JSONResponse:
        return error_response(error)

    @app.exception_handler(RequestValidationError)
    async def validation_error(_request: Request, _error: RequestValidationError) -> JSONResponse:
        return error_response(ServiceError(400, "invalid_request"))

    @app.exception_handler(HTTPException)
    async def http_error(_request: Request, error: HTTPException) -> JSONResponse:
        descriptions = {
            400: "invalid_request",
            401: "invalid_api_key",
            404: "not_found",
            405: "method_not_allowed",
            415: "unsupported_media_type",
            500: "internal_error",
        }
        description = descriptions.get(error.status_code, "http_error")
        return error_response(ServiceError(error.status_code, description), headers=error.headers)

    @app.exception_handler(Exception)
    async def internal_error(_request: Request, error: Exception) -> JSONResponse:
        logger.error("Unexpected HTTP request failure", exc_info=error)
        return error_response(ServiceError(500, "internal_error"))
