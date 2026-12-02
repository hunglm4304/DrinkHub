from pydantic import BaseModel

class ErrorBody(BaseModel):
    code: str
    message_key: str
    request_id: str

class ErrorEnvelope(BaseModel):
    error:ErrorBody

class ApiError(Exception):
    def __init__(self, status_code:int, code: str)-> None:
        super().__init__(code)
        self.status_code =status_code
        self.code= code