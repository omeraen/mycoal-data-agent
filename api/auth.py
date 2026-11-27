from hmac import compare_digest

from fastapi import Security
from fastapi.security import APIKeyHeader
from starlette.datastructures import Headers
from starlette.types import ASGIApp, Receive, Scope, Send

from api.errors import ServiceError, error_response

api_key_security = Security(APIKeyHeader(name="X-API-Key", scheme_name="ApiKey", auto_error=False))


class ApiKeyMiddleware:
    def __init__(self, app: ASGIApp, *, api_key: str):
        self.app = app
        self.api_key = api_key.encode("utf-8")

    async def __call__(self, scope: Scope, receive: Receive, send: Send) -> None:
        if scope["type"] == "http":
            api_keys = Headers(scope=scope).getlist("x-api-key")
            if len(api_keys) != 1 or not compare_digest(api_keys[0].encode("latin-1"), self.api_key):
                response = error_response(ServiceError(401, "invalid_api_key"))
                await response(scope, receive, send)
                return
        await self.app(scope, receive, send)
