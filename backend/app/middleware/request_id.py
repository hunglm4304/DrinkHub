from uuid import uuid4

from fastapi import Request, Response
from starlette.middleware.base import RequestResponseEndpoint

# sinh ID random
async def add_request_id(
        request: Request,
        call_next: RequestResponseEndpoint,
) -> Response:
    request.state.request_id = uuid4().hex

    response = await call_next(request)
    response.headers["X-Request-ID"] = request.state.request_id

    return response