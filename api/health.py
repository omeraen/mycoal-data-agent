from fastapi import APIRouter, Request
from fastapi.responses import JSONResponse

from api.auth import api_key_security
from api.errors import error_responses
from api.schemas import NotReadyResponse, ReadinessResponse, ReadyChecks, StatusResponse

router = APIRouter(
    prefix="/health",
    tags=["health"],
    dependencies=[api_key_security],
    responses=error_responses(),
)


@router.get("/live", response_model=StatusResponse)
async def live() -> StatusResponse:
    return StatusResponse()


@router.get("/ready", response_model=ReadinessResponse, responses={503: {"model": NotReadyResponse}})
async def ready(request: Request) -> ReadinessResponse | JSONResponse:
    checks = ReadyChecks.model_validate(await request.app.state.readiness())
    if checks.database == "fail" or checks.model == "fail":
        body = NotReadyResponse(checks=checks)
        return JSONResponse(body.model_dump(), status_code=503)
    return ReadinessResponse(checks=checks)
