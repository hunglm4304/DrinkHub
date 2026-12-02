# class đọc hình

from typing import Literal

from pydantic import AnyHttpUrl, SecretStr, model_validator
from pydantic_settings import BaseSettings

# BaseSettings đọc các biến môi trường, ktra dữ liệu sử dụng giá trị mặc định và chuyển đổi dữ liêu
class Settings(BaseSettings):
    app_env: Literal["dev", "test", "prod"] = "dev"
    app_origin: AnyHttpUrl = "http://127.0.0.1:5173/"
    database_url: SecretStr | None = None
    fingerprint_secret: SecretStr | None = None
    cors_origins: tuple[AnyHttpUrl, ...] = (
        "http://127.0.0.1:5173",
        "http://localhost:5173",
    )

    @model_validator(mode="after")
    def validate_production(self) -> "Settings":
        if self.app_env != "prod":
            return self
        if not self.database_url or not self.database_url.get_secret_value().strip():
            raise ValueError("Database_url khong ket noi duoc")

        if (
                not self.fingerprint_secret
                or len(self.fingerprint_secret.get_secret_value().strip()) < 32
        ):
            raise ValueError("Fingerprint_secret co it nhat 32 ki tu")
        if self.app_origin.scheme != "https" or any(
                origin.scheme != "https" for origin in self.cors_origins
        ):
            raise ValueError("phai su dung https")
            return self
        settings = Settings()
