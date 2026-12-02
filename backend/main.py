import psycopg
from fastapi import FastAPI, HTTPException

from app.common.exception.handlers import register_exception_handlers
from app.middleware.request_id import add_request_id
from app.router import api_router

app = FastAPI(title="DrinkHub API")
app.middleware("http")(add_request_id)
register_exception_handlers(app)
app.include_router(api_router)


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/health/db")
def database_health():
    try:
        with psycopg.connect(connect_timeout=3) as connection:
            connection.execute("SELECT 1").fetchone()
    except psycopg.Error as error:
        raise HTTPException(status_code=503, detail="Database unavailable") from error

    return {"status": "ok"}