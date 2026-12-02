from typing import Annotated

from fastapi import APIRouter, Query

from app.common.exception.errors import ErrorEnvelope
from app.common.response.envelope import ApiResponse, ok
from app.config.settings import settings

api_router = APIRouter(prefix="/api/v1")

if settings.app_env == "dev":

    @api_router.get(
        "/ping",
        tags=["dev"],
        responses={
            422: {"model": ErrorEnvelope},
            500: {"model": ErrorEnvelope},
        },
    )
    async def ping(
            count: Annotated[int, Query(ge=1)] = 1,
    ) -> ApiResponse[dict[str, int]]:
        return ok({"count": count})