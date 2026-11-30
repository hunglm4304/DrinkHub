# DrinkHub — Thiết kế cơ sở dữ liệu PostgreSQL v0.3

| Mục | Giá trị |
|---|---|
| Hệ quản trị | PostgreSQL 17 |
| Database của dự án | `drinkhub` theo Docker Compose |
| Schema | `drinkhub`, tên đầy đủ ví dụ `drinkhub.customer_order` |
| Đặc tả nguồn | [PRD v0.2](DrinkHub_PRD.md) · [ERD v0.2](DrinkHub_ERD.md) · [Business Flows v0.2](DrinkHub_BizFlows.md) |
| Tệp cài đặt | [DrinkHubDatabase.sql](DrinkHubDatabase.sql) · [DrinkHub_DemoData.sql](DrinkHub_DemoData.sql) |
| Nâng cấp | [DrinkHub_Migrate_v0.2_to_v0.3.sql](DrinkHub_Migrate_v0.2_to_v0.3.sql) |

## 1. Cài đặt với Docker Compose

### Database mới

Chạy từ thư mục gốc dự án. Compose tạo database `drinkhub` trong lần khởi tạo volume. DDL tạo schema và 21 bảng trong database đó. Script demo nạp hash bcrypt đã tính sẵn và không yêu cầu extension.

```powershell
docker compose up -d --wait db

$OutputEncoding = [Text.UTF8Encoding]::new($false)
Get-Content -Raw -Encoding UTF8 docs/DrinkHubDatabase.sql |
    docker compose exec -T db psql -X -v ON_ERROR_STOP=1 -U drinkhub -d drinkhub
if ($LASTEXITCODE -ne 0) { throw 'Tạo schema DrinkHub thất bại' }

Get-Content -Raw -Encoding UTF8 docs/DrinkHub_DemoData.sql |
    docker compose exec -T db psql -X -v ON_ERROR_STOP=1 -U drinkhub -d drinkhub
if ($LASTEXITCODE -ne 0) { throw 'Nạp dữ liệu demo DrinkHub thất bại' }
```

Hai script chạy trong giao dịch riêng. Chạy DDL một lần cho schema mới. Chỉ chạy seed trong môi trường phát triển với schema vừa tạo. Nếu dữ liệu mẫu hoặc dữ liệu dự án đã có trong các bảng nghiệp vụ chính, seed dừng trước khi thêm dữ liệu.

### Database đã có schema v0.2

Chạy migration đúng một lần với tài khoản sở hữu schema. Script chạy trong giao dịch, sửa ràng buộc và trigger qua `ALTER TABLE`, giữ các bảng và bản ghi hiện có. Dùng bản sao lưu đã kiểm tra trước khi nâng cấp dữ liệu thật. Nếu không lấy được khóa trong 5 giây, giao dịch dừng và có thể chạy lại khi hết tranh chấp.

```powershell
$OutputEncoding = [Text.UTF8Encoding]::new($false)
Get-Content -Raw -Encoding UTF8 docs/DrinkHub_Migrate_v0.2_to_v0.3.sql |
    docker compose exec -T db psql -X -v ON_ERROR_STOP=1 -U drinkhub -d drinkhub
if ($LASTEXITCODE -ne 0) { throw 'Nâng cấp cơ sở dữ liệu DrinkHub thất bại' }
```

DDL và seed dành cho database mới. Quy tắc Service dưới đây cần có khi nối các endpoint ghi vào v0.3. Dự án hiện dùng migration SQL. Khi có SQLAlchemy models và Alembic, ghi nhận migration v0.3 làm mốc trước khi tạo revision tiếp theo.

Backend có thể dùng tên bảng đầy đủ hoặc cấu hình `search_path` cho kết nối. Dữ liệu thời điểm dùng `timestamptz`. So sánh giờ nhận đơn theo `Asia/Ho_Chi_Minh`. Đơn giá là số nguyên VND kiểu `integer`. Tổng tiền và thành tiền là `bigint`.

## 2. Danh mục bảng

`PK` là khóa chính, `FK` là khóa ngoại và `UQ` là ràng buộc duy nhất. Tên cột trong bảng dưới đây là tên dùng trong SQL.

| Bảng | Khóa và cột chính | Vai trò và ràng buộc |
|---|---|---|
| `staff_account` | `id` PK, `username` UQ, `password_hash`, `full_name`, `role`, `is_active`, `must_change_password` | Tài khoản ADMIN và STAFF. Tên đăng nhập dài 4–30 ký tự, hỗ trợ tên thường và định danh dạng email chữ thường. Lưu số lần đăng nhập sai, mốc khóa tạm, mốc đăng nhập và đổi mật khẩu. Vô hiệu hóa để giữ lịch sử. |
| `auth_session` | `id` PK, `staff_account_id` FK, `token_hash` UQ, `scope`, `created_at`, `expires_at`, `revoked_at` | Phiên nhân viên. `PASSWORD_CHANGE` dành cho đổi mật khẩu tạm và đăng xuất. `FULL` dùng theo quyền tài khoản. |
| `store_setting` | `id` PK cố định bằng 1, `name`, `address`, `phone`, `open_time`, `close_time`, `timezone` | Tối đa một cửa hàng, giờ mở trước giờ đóng. Seed tạo bản cấu hình mặc định 08:00–22:00. |
| `category` | `id` PK, `name` UQ, `display_order`, `is_visible` | Danh mục. FK từ món chặn xóa danh mục còn món. Cờ ẩn áp dụng cho toàn bộ món thuộc danh mục khi truy vấn bán hàng. |
| `product` | `id` PK, `category_id` FK, `name`, `description`, `image_path`, `temperature`, `has_coffee`, `has_milk`, `is_available`, `is_visible`, `display_order` | Thuộc tính không khai báo cho AI có giá trị NULL. Nhiệt độ là HOT, COLD hoặc BOTH. Tình trạng còn hàng và hiển thị được lưu riêng. |
| `product_size` | `id` PK, `product_id` FK, `name`, `price`, `display_order`, `is_default` | Vị trí dương và duy nhất trong món. Tối đa một mặc định/món ở DB. Service kiểm tra số size, hiện từ 1 đến 3, và yêu cầu đúng một mặc định. |
| `sugar_level` | `id` PK, `percent` UQ, `label`, `display_order` | Mức chuẩn 0%, 30%, 50%, 70%, 100%. |
| `ice_level` | `id` PK, `code` UQ, `label`, `display_order` | Mức chuẩn NONE, LESS, NORMAL. |
| `product_sugar_level` | PK `(product_id, sugar_level_id)`, hai FK, `is_default` | Mức đường được phép và mặc định của món. Món không tùy chỉnh đường có tập cấu hình rỗng. |
| `product_ice_level` | PK `(product_id, ice_level_id)`, hai FK, `is_default` | Mức đá được phép và mặc định của món. Chỉ dùng mức đá khi đồ uống được chọn lạnh. |
| `topping` | `id` PK, `name` UQ, `price`, `is_available`, `is_active` | Giá không âm. Hết hàng và ngừng bán là hai trạng thái riêng. |
| `product_topping` | PK `(product_id, topping_id)`, hai FK | Liên kết topping được phép cho từng món. FK chặn xóa topping còn liên kết. |
| `customer_order` | `id` PK, `order_code` UQ, `customer_name`, `customer_phone`, `note`, `total_quantity`, `total_amount`, `status`, `payment_status`, `version`, `ready_at`, `pickup_until` | Đơn lấy tại quầy, thanh toán tiền mặt. Ghi thêm mốc hoàn thành, người/lý do/mốc hủy và ghi chú hủy nếu có. SĐT lưu dạng `+84` và 9 chữ số. |
| `order_item` | `id` PK, `order_id` FK, `line_no`, `product_id` FK, `product_size_id` FK tùy chọn, `quantity`, `toppings_total`, `line_total` | Dòng đơn giữ bản chụp tên món, size, đơn giá, nhiệt độ, đường, đá và ghi chú. `line_total` là cột sinh từ giá size, giá topping mỗi ly và số lượng. |
| `order_item_topping` | `id` PK, `order_item_id` FK, `topping_id` FK, `topping_name`, `topping_price` | Bản chụp tên và giá topping. Một topping xuất hiện tối đa một lần trong một dòng đơn. |
| `order_status_history` | `id` PK, `order_id` FK, `from_status`, `to_status`, `actor_type`, `actor_staff_id` FK tùy chọn, `reason_code`, `reason_note`, `created_at` | Tối đa một mốc ban đầu cho mỗi đơn. DB kiểm tra sự nhất quán giữa loại người thực hiện và FK, giữa trạng thái hủy và lý do. Service quyết định chuyển trạng thái và ghi lịch sử. |
| `payment` | `id` PK, `order_id` FK và UQ, `amount`, `method`, `received_by_staff_id` FK, `received_at` | Mỗi đơn có tối đa một bản thu. Service chỉ cho phép CASH trong MVP. Trigger hoãn kiểm tra bản thu khớp với trạng thái, số tiền và thời điểm. Tổng tiền của đơn đã thanh toán bị khóa. |
| `audit_log` | `id` PK, `actor_staff_id` FK, `action`, `entity_type`, `entity_id`, `old_value`, `new_value`, `created_at` | Nhật ký quản trị. Đối tượng đích là tham chiếu mềm. Chỉ ghi các thuộc tính được phép cho từng hành động. |
| `ai_request_log` | `id` PK, `result_status`, `result_count`, `latency_ms`, `error_code`, `created_at` | Chỉ lưu metadata vận hành với mã lỗi cố định. Dọn bản ghi quá 30 ngày ở tác vụ ứng dụng. |
| `checkout_attempt` | `idempotency_key` PK, `payload_fingerprint`, `order_id` FK và UQ tùy chọn, `created_at` | Khóa gắn với dấu nhận diện nội dung. `order_id` có giá trị sau khi tạo đơn thành công. |
| `order_lookup_session` | `id` PK, `order_id` FK, `token_hash` UQ, `created_at`, `expires_at`, `revoked_at` | Phiên tra cứu và tự hủy có phạm vi đúng một đơn, được cấp sau khi khớp mã đơn và SĐT. |

Quan hệ chính là **danh mục → món → size và tùy chọn** và **đơn → dòng → topping bản chụp**. Đơn còn có lịch sử, phiên tra cứu, khóa đặt và tối đa một bản thu. Món và topping từng được bán được giữ để bảo toàn tham chiếu. Khi xóa size đã ngừng dùng, PostgreSQL đặt `order_item.product_size_id` thành NULL, còn tên và giá size trong bản chụp được giữ.

## 3. Quy tắc thực thi trong giao dịch

### Phân lớp kiểm tra dữ liệu

| Lớp | Trách nhiệm | Ví dụ DrinkHub |
|---|---|---|
| Giao diện | Báo lỗi sớm và hướng dẫn khách sửa | Báo thiếu thông tin, hiện giới hạn số ly và yêu cầu xác nhận khi báo giá thay đổi. |
| Schema Pydantic | Kiểm tra đầu vào và chuẩn hóa trước khi vào nghiệp vụ | Tên đăng nhập chữ thường, tên hoặc định danh dạng email, độ dài tối thiểu và chuẩn hóa số điện thoại. |
| Service | Kiểm tra quyền và áp dụng chính sách nghiệp vụ trong giao dịch | Số size, giới hạn số ly, hủy vì khách không đến, trạng thái đơn, giá và tổng tiền, phương thức thu tiền, số gợi ý AI. |
| Repository | Thực hiện truy vấn và ghi với giao dịch do Service quản lý | Tải các hàng cần khóa và lưu các bản ghi qua cùng một kết nối. |
| PostgreSQL | Cưỡng chế tính toàn vẹn của dữ liệu đã lưu, kể cả khi ghi bằng script hoặc có nhiều yêu cầu cùng lúc | `NOT NULL`, `UNIQUE`, `FK`, `CHECK` và `ENUM` bảo vệ dữ liệu. Cột `line_total` sinh từ đơn giá và số lượng. Trigger hoãn kiểm tra trạng thái thanh toán và bản thu khi giao dịch kết thúc. |

Giữ `VARCHAR(30)` và `UNIQUE` của `username` theo GU-03. Pydantic chịu trách nhiệm về mẫu tên thường hoặc định danh email, chuẩn hóa chữ thường và độ dài tối thiểu. PostgreSQL kiểm tra chống trùng khi hai yêu cầu ghi đồng thời. Múi giờ lấy từ cấu hình cửa hàng, chuẩn của demo là `Asia/Ho_Chi_Minh`. Seed khai báo các giá trị đường và đá. Service kiểm tra mức được phép từ cấu hình món.

Giới hạn ba đơn và thao tác thu tiền đồng thời với hủy phụ thuộc vào trạng thái của nhiều bản ghi hoặc thời điểm thực thi. API phải kiểm tra trong giao dịch và dùng các khóa nêu dưới đây. Việc này khác với `CHECK` trên một hàng. Khi gặp vi phạm `UNIQUE`, `FK` hoặc `CHECK`, API chuyển lỗi về thông báo phù hợp với trường hoặc thao tác.

Các quy tắc của API trong mục này mô tả cách triển khai. Các ràng buộc có trong `DrinkHubDatabase.sql` được PostgreSQL thực thi khi nạp schema.

### Đặt hàng và thử lại

1. Chuẩn hóa SĐT và giỏ, gộp dòng cùng cấu hình rồi kiểm tra 10 ly/dòng và 20 ly/đơn. Tính dấu nhận diện nội dung ở máy chủ. Ví dụ dùng HMAC-SHA-256 dạng hex với khóa riêng của máy chủ và dữ liệu đã chuẩn hóa, gồm báo giá. Lưu ánh xạ khóa đặt trước giao dịch tạo đơn để lần thử lại sau lỗi vẫn dùng được cùng nội dung.
2. Khóa hàng `checkout_attempt` bằng `FOR UPDATE`. Trả bản chụp khi cùng khóa, đúng dấu nội dung và đã có đơn. Báo xung đột nếu dấu khác. Kiểm tra lại trạng thái bán, từng đơn giá, giờ nhận đơn và hạn mức đối với lần tạo mới.
3. Đồng bộ theo SĐT chuẩn hóa trước khi đếm đơn NEW, CONFIRMED, PREPARING và READY. Một cách triển khai là dùng khóa tư vấn cấp giao dịch trên khóa suy từ SĐT với một miền khóa dành riêng, rồi đếm ở câu lệnh kế tiếp trong giao dịch READ COMMITTED. Dùng cùng cơ chế cho mọi đường tạo đơn.
4. Tính trên máy chủ từ giá size và topping đã xác thực, rồi lưu bản chụp. `toppings_total` bằng tổng đơn giá topping trên mỗi ly, `total_quantity` bằng tổng số ly của các dòng và `total_amount` bằng tổng `line_total`. Ghi đơn, dòng, topping, lịch sử ban đầu và liên kết khóa trong cùng giao dịch, rồi đối chiếu ba tổng trước khi commit. Chỉ dùng số tiền client gửi để phát hiện chênh lệch báo giá. `pickup_until` lưu giờ đóng của ngày đặt cộng 30 phút theo múi giờ cửa hàng.

### Thu tiền, hủy và phiên tra cứu

Service quản lý các chuyển trạng thái sau, kiểm tra vai trò, quyền trên đơn và tình trạng thanh toán trước khi ghi.

| Từ | Có thể sang |
|---|---|
| NEW | CONFIRMED hoặc CANCELLED |
| CONFIRMED | PREPARING hoặc CANCELLED |
| PREPARING | READY hoặc CANCELLED |
| READY | COMPLETED nếu đã thu tiền, hoặc CANCELLED nếu chưa thu |
| COMPLETED, CANCELLED | Trạng thái cuối |

- Các thao tác đổi trạng thái, thu tiền và hủy cùng khóa hàng đơn. Đối chiếu `status`, `payment_status` và `version` với dữ liệu client đang thấy. Tăng `version` sau ghi thành công. Cập nhật trạng thái và lịch sử trong cùng giao dịch.
- Thu tiền CASH ở READY/UNPAID. Ghi `payment` và đổi sang PAID trong cùng giao dịch. Sau đó có thể hoàn thành đơn. Hủy NO_SHOW yêu cầu READY/UNPAID và thời gian chờ do Service cấu hình, mặc định 30 phút kể từ `ready_at`. Service ghi `from_status` từ hàng đã khóa và `to_status` bằng trạng thái vừa lưu. Thu tiền giữ trạng thái đơn READY và có bản ghi riêng trong `payment`.
- Phiên tra cứu phải còn hạn, chưa thu hồi và gắn đúng đơn. Chỉ khách có phiên hợp lệ mới được tự hủy đơn NEW. Phản hồi công khai chỉ có nhãn lý do được phép. Chi tiết hủy của cửa hàng được dùng trong khu vực quản lý.
- Đổi mật khẩu tạm, đặt lại mật khẩu và vô hiệu hóa tài khoản cần cập nhật quy tắc cấp/thu hồi phiên trong giao dịch. Đồng bộ thao tác vô hiệu hóa để bảo vệ Admin hoạt động cuối cùng.

### Danh mục, nhật ký và dọn dẹp

- Các bảng có `updated_at` dùng chung trigger `touch_updated_at()`. `INSERT` dùng mặc định hoặc giá trị mẫu được chỉ định. `UPDATE` ghi thời điểm bắt đầu câu lệnh, kể cả khi chạy SQL trực tiếp.
- Các chỉ mục duy nhất có điều kiện chặn hai mặc định. Ứng dụng lưu cấu hình trong một giao dịch và xác nhận có ít nhất một size, đúng một size mặc định, đúng một mức đường mặc định nếu bật đường, đúng một mức đá mặc định nếu món bán dạng lạnh. Sửa giá hoặc trạng thái menu áp dụng cho lần đặt tiếp theo.
- Chỉ mục chính phục vụ tra cứu mã đơn, tìm theo SĐT và trạng thái, sắp thứ tự hàng đợi, nạp dòng và lịch sử, tìm phiên và dọn nhật ký theo thời điểm. Các lượt xác thực và làm mới phiên dùng hạn mức riêng phía ứng dụng.
- Định kỳ dọn phiên hết hạn và nhật ký AI quá 30 ngày. TDS cần chốt thời lượng phiên tra cứu, thời hạn giữ khóa chưa có kết quả và chính sách xóa hoặc ẩn danh thông tin khách. Ánh xạ có đơn tồn tại theo vòng đời của đơn.

## 4. Dữ liệu demo

Seed tạo 1 cửa hàng, 4 danh mục, 18 món, 5 topping, 2 tài khoản, 8 đơn và 2 bản thu tiền. Mẫu có món hết hàng, món ẩn, món thiếu thuộc tính AI, topping hết hàng và topping ngừng bán. Nhật ký demo có đủ 8 giá trị của `ai_result`, gồm cả `OUT_OF_SCOPE` và `OFF_TOPIC`.

Năm đơn đang xử lý có ngày đặt trùng ngày nạp theo `Asia/Ho_Chi_Minh`. Ba đơn hoàn thành hoặc đã hủy thuộc ngày hôm trước. Nếu nạp trước giờ mở, các đơn đang xử lý được đặt mốc từ giờ mở cùng ngày, nên giờ của đơn có thể sau thời điểm nạp.

| Vai trò | Tên đăng nhập |
|---|---|
| Admin | `admin.drinkhup@gmail.com` |
| Nhân viên | `staff.drinkhup@gmail.com` |

Hai tài khoản dùng cùng mật khẩu tạm đã thống nhất và có `must_change_password = true`. Tệp SQL chỉ lưu hai hash bcrypt được tạo với salt riêng. Tài khoản mẫu dùng cho dev local. Các phiên mẫu đã hết hạn hoặc bị thu hồi. Dấu nhận diện của các đơn dựng sẵn là giá trị giả lập. Để nghiệm thu gửi lại yêu cầu, tạo đơn qua API bằng nội dung thật của ca thử.

| Mã đơn | SĐT tra cứu giả lập | Trạng thái |
|---|---|---|
| `DH-TEST23` | `+84000000001` | Mới |
| `DH-TEST24` | `+84000000002` | Đã xác nhận |
| `DH-TEST25` | `+84000000003` | Đang pha chế |
| `DH-TEST26` | `+84000000004` | Sẵn sàng nhận, chưa thanh toán |
| `DH-TEST27` | `+84000000005` | Sẵn sàng nhận, đã thanh toán |
| `DH-TEST28` | `+84000000006` | Hoàn thành |
| `DH-TEST29` | `+84000000007` | Khách tự hủy |
| `DH-TEST32` | `+84000000008` | Cửa hàng hủy vì khách không đến |

Đơn `DH-TEST25` có hai ly trà sữa, mỗi ly gồm trân châu đen và kem sữa. Giá mỗi ly là 39.000đ + 7.000đ + 10.000đ. Thành tiền dòng và tổng đơn đều là **112.000đ**.

Kiểm tra nhanh sau khi nạp bằng truy vấn sau.

```sql
SELECT status, payment_status, count(*) AS orders
FROM drinkhub.customer_order
GROUP BY status, payment_status
ORDER BY status, payment_status;
```

## 5. Kiểm thử v0.3

Đã chạy cài mới và nâng cấp từ v0.2 có dữ liệu demo trên PostgreSQL 17 tạm. Hai đường cài cho cùng định nghĩa schema. Các ca thanh toán đã kiểm gồm bản thu trùng, sai số tiền, bản thu thiếu thay đổi trạng thái, trạng thái đã thanh toán thiếu bản thu, cập nhật đồng thời tổng tiền và bản thu sau khi đã thanh toán, và hai giao dịch cạnh tranh cùng một đơn. Ca lỗi hoàn tác ghi, ca cạnh tranh tạo đúng một bản thu. Đã kiểm tra `updated_at` đổi qua SQL trực tiếp.

Các ca kiểm thử Service cần chạy cùng endpoint, gồm đối chiếu tổng từ bản chụp, từ chối chuyển trạng thái sai và kiểm tra chuỗi lịch sử sau cập nhật thất bại. Đánh giá chi phí chỉ mục cần dữ liệu và truy vấn thực của backend.
