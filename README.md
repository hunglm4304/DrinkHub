# DrinkHub — Môi trường phát triển với Docker

Cài Docker Desktop với Linux containers và mở ứng dụng. Từ thư mục gốc của dự án, chạy:

```powershell
docker compose up
```

Lần đầu, Compose tải các image nền, build backend và frontend, rồi khởi động cả ba service. Python, Node.js, các package ứng dụng và PostgreSQL đều chạy trong container. Máy phát triển cần Docker Desktop và một trình soạn thảo.

| Địa chỉ | Công dụng |
| --- | --- |
| [http://127.0.0.1:5173](http://127.0.0.1:5173) | Trang React kiểm tra kết nối với FastAPI và PostgreSQL |
| [http://127.0.0.1:8000/docs](http://127.0.0.1:8000/docs) | Swagger UI để thử API |
| [http://127.0.0.1:8000/health](http://127.0.0.1:8000/health) | Kiểm tra FastAPI đang phản hồi |
| [http://127.0.0.1:5173/api/health/db](http://127.0.0.1:5173/api/health/db) | Kiểm tra toàn bộ luồng, gồm truy vấn `SELECT 1` vào PostgreSQL |

## Sáu khái niệm qua DrinkHub

| Khái niệm | Áp dụng trong dự án |
| --- | --- |
| **Image** | Gói chứa runtime, mã và dependency. Backend build từ `python:3.13-slim`, frontend từ `node:22-bookworm-slim`, database dùng image `postgres:17`. |
| **Container** | Một phiên bản của image được chạy với cấu hình cụ thể. `docker compose ps` hiển thị trạng thái của từng container. |
| **Dockerfile** | Các chỉ dẫn để build image và khai báo lệnh mặc định khi container khởi động. Mỗi ứng dụng có một Dockerfile riêng. |
| **Docker Compose** | Đọc `docker-compose.yml` để build, cấu hình và chạy các service cùng nhau. Backend chờ PostgreSQL vượt qua kiểm tra sẵn sàng. |
| **Volume** | `postgres-data` lưu dữ liệu PostgreSQL độc lập với vòng đời container. Mã nguồn dùng **bind mount** từ thư mục trên máy, để container thấy thay đổi khi bạn lưu file. |
| **Network** | Compose tạo mạng bridge mặc định. Các container tìm nhau theo tên service, ví dụ `backend:8000` và `db:5432`. |

Luồng kiểm tra kết nối:

```text
Trình duyệt → localhost:5173/api/health/db
            → Vite proxy → backend:8000/health/db
                         → PostgreSQL tại db:5432
```

`localhost` bên trong container trỏ về chính container đó. Trình duyệt gọi đường dẫn tương đối `/api/...` và Vite chuyển tiếp qua mạng Docker. Các cổng được publish trên loopback của máy phát triển. IntelliJ IDEA kết nối PostgreSQL qua `127.0.0.1:5433`, còn backend dùng `db:5432`.

## Cấu trúc

```text
DrinkHub/
├── docker-compose.yml
├── backend/
│   ├── Dockerfile
│   ├── .dockerignore
│   ├── requirements.txt
│   └── main.py
└── frontend/
    ├── Dockerfile
    ├── .dockerignore
    ├── package.json
    ├── package-lock.json
    ├── index.html
    ├── vite.config.ts
    └── src/
        ├── App.tsx
        └── main.tsx
```

## Làm việc hằng ngày

```powershell
docker compose up -d
docker compose ps
docker compose logs -f backend frontend db
docker compose exec db psql -U drinkhub -d drinkhub -c "SELECT current_database();"
docker compose down
```

- Sửa `backend/main.py` rồi gọi lại endpoint để thấy Uvicorn reload. Sửa tiêu đề trong `frontend/src/App.tsx` và quan sát React Fast Refresh cập nhật trang. Hai service dùng polling để phát hiện thay đổi từ Windows. Polling có thể tăng mức sử dụng CPU.
- Khi đổi Dockerfile hoặc dependency, chạy `docker compose up --build`. Nếu sửa package frontend, cập nhật cả lockfile bằng npm trong Docker trước khi build. Ví dụ sau chạy từ thư mục gốc và chỉ cập nhật lockfile sau khi bạn sửa `package.json`:

  ```powershell
  docker run --rm --mount "type=bind,source=$((Get-Location).Path)\frontend,target=/app" -w /app node:22-bookworm-slim npm install --package-lock-only
  docker compose up --build
  ```

- `docker compose down` giữ dữ liệu. `docker compose down -v` xóa cả volume PostgreSQL. Để kiểm tra persistence, có thể tạo một bảng thử trong môi trường dev, chạy `down` rồi `up -d`, và truy vấn lại bảng.
- Nếu cổng 8000 đang được FastAPI chạy trực tiếp từ bài trước sử dụng, dừng tiến trình đó hoặc đổi cổng phía máy trong Compose, ví dụ `127.0.0.1:8001:8000`. Proxy Vite vẫn dùng `backend:8000`.

## Khi đưa lên môi trường thực tế

- Build một image chạy ứng dụng với mã nguồn đã đóng gói. Tắt Uvicorn reload và phục vụ bản build tĩnh của Vite qua web server, cấu hình reverse proxy cho API.
- Dùng secrets do môi trường triển khai quản lý và một tài khoản PostgreSQL giới hạn quyền cho ứng dụng. Mật khẩu mặc định trong Compose dành cho dev local. `POSTGRES_PASSWORD` của image chỉ được áp dụng lúc khởi tạo volume mới. Với database đã có dữ liệu, đổi mật khẩu tại PostgreSQL và cập nhật cấu hình kết nối.
- Quản lý schema bằng Alembic khi thêm bảng nghiệp vụ. Lập lịch backup và thử khôi phục dữ liệu trước khi vận hành.

Đọc thêm về tên service, cổng và network mặc định. [Docker Compose networking](https://docs.docker.com/compose/how-tos/networking/)
