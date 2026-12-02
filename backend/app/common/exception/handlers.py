import logging
from collections.abc import Mapping
from uuid import uuid4

from fastapi import FastAPI, Request, Response
from fastapi.exception_handlers import http_exception_handler
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from starlette.exceptions import HTTPException

from app.common.exception.errors import ApiError, ErrorBody, ErrorEnvelope

logger = logging.getLogger(__name__)

HTTP_CODES={
    401: "COMMON_UNAUTHENTICATED",
    403: "COMMON_FORBIDDEN",
    404: "COMMON_NOT_FOUND",
    405: "COMMON_METHOD_NOT_ALLOWED",
    429: "COMMON_RATE_LIMITED",
    503: "COMMON_SERVICE_UNAVAILABLE",
}

def error_response(
        request: Request,
        status: int,
        code: str,
        headers: Mapping[str,str] | None=None
) -> JSONResponse:
    request_id = getattr(request.state, "request_id", None) or uuid4().hex

    payload= ErrorEnvelope(
        error=ErrorBody(
            code=code,
            message_key=f"errors.{code}",
            request_id=request_id,
        )
    )

    response = JSONResponse(
        status_code=status,
        content=payload.model_dump(),
        headers=headers,
    )
    response.headers["X-request-ID"] = request_id
    return response

def register_exception_handlers(app: FastAPI) -> None:
    @app.exception_handlers(ApiError)
    async def handle_api_error(request: Request, exc:ApiError)->JSONResponse:
        return error_response(request,exc.status_code,exc.code)

    @app.exception_handler(RequestValidationError)
    async def handle_validation(
            request: Request, exc: RequestValidationError
    ) -> JSONResponse:
        return error_response(request, 422, "COMMON_VALIDATION_FAILED")

    @app.exception_handler(HTTPException)
    async def handle_http(request: Request, exc: HTTPException) -> Response:
        path = request.url.path
        if path != "/api/v1" and not path.startswith("/api/v1/"):
            return await http_exception_handler(request, exc)

        code = HTTP_CODES.get(exc.status_code, "COMMON_HTTP_ERROR")
        return error_response(request, exc.status_code, code, exc.headers)

    @app.exception_handler(Exception)
    async def handle_unexpected(request: Request, exc: Exception) -> JSONResponse:
        response = error_response(request, 500, "COMMON_INTERNAL_ERROR")
        logger.error(
            "Unhandled request exception request_id=%s type=%s",
            response.headers["X-Request-ID"],
            type(exc).__name__,
        )
        return response