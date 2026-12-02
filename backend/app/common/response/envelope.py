
from pydantic import BaseModel

# phân trang
class PageMeta(BaseModel):
    page: int
    page_size: int
    total_items: int
    total_pages: int

# Cấu trúc response bth
class ApiResponse[T](BaseModel):
    data: T

# Cấu trúc response phân trang
class PaginatedResponse[T](ApiResponse[list[T]]):
    meta: PageMeta

# Hàm tạo response bth
def ok[T](data: T) -> ApiResponse[T]:
    return ApiResponse[T](data=data)

# Hàm tạo response bth phân trang
def paginated[T](
        items: list[T], *, page: int, size: int, total: int
) -> PaginatedResponse[T]:
    return PaginatedResponse[T](
        data=items,
        meta=PageMeta(
            page=page,
            page_size=size,
            total_items=total,
            total_pages=(total + size - 1) // size,
        ),
    )
