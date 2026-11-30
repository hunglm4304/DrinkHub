# DrinkHub — Data Entities và ERD

| Mục | Nội dung |
|---|---|
| Phiên bản | 0.2 (dự thảo để duyệt) |
| Ngày | 30/11/2026 |
| Chủ dự án | Hung |
| Tài liệu nguồn | [PRD v0.2](DrinkHub_PRD.md), [Business Flows v0.2](DrinkHub_BizFlows.md), [Use Case v0.2](DrinkHub_UCD.md), [Sơ đồ ngữ cảnh](DrinkHub_ContextDiagram.drawio) |
| Cơ sở dữ liệu | PostgreSQL |
| Đối tượng đọc | BA, lập trình viên, người viết test case |
| Phạm vi | Dữ liệu của MVP: một cửa hàng, đặt online, lấy tại quầy, thanh toán tiền mặt, gợi ý AI |

---

## 1. Giới thiệu

### 1.1 Mục đích

Tài liệu xác định các **data entity** của DrinkHub, mô tả từng entity, quan hệ giữa các entity, thuộc tính chi tiết, ràng buộc toàn vẹn, và lập **traceability matrix** nối use case với chức năng (PRD), luồng nghiệp vụ (BizFlows) và data entity. Đây là đầu vào cho thiết kế cơ sở dữ liệu ở tài liệu thiết kế kỹ thuật (TDS).

### 1.2 Quy ước

- Mã entity: `ENT-xx`. Mã quan hệ: `REL-xx`. Mã ràng buộc dữ liệu: `DC-xx`. Giả định bổ sung của tài liệu này: `GE-xx`. Câu hỏi mở: `QE-xx`.
- Tiền tệ lưu số nguyên VND (BR-02, X-09). Dùng `INTEGER` cho đơn giá thành phần, `BIGINT` cho số tiền tổng hợp và phép nhân số lượng. Lưu thời điểm bằng `TIMESTAMPTZ` và dùng Asia/Ho_Chi_Minh khi xét giờ nhận đơn hoặc hiển thị (NFR-10).
- Kiểu dữ liệu theo PostgreSQL. Tiền tệ lưu `INTEGER` đơn vị đồng (BR-02, X-09). Thời điểm lưu `TIMESTAMPTZ` ở dạng UTC (NFR-10).
- Cột `Khóa`: **PK** khóa chính, **FK** khóa ngoại, **UK** duy nhất.
- Cột `Bắt buộc`: **Có** (NOT NULL), **Không** (cho phép NULL).
- Ký hiệu CRUD trong traceability matrix: **C** tạo, **R** đọc, **U** cập nhật, **D** xóa.

---

## 2. Danh sách data entity

### 2.1 Danh sách và mô tả

| Mã | Entity | Tên bảng | Nhóm | Mô tả |
|---|---|---|---|---|
| ENT-01 | StaffAccount | `staff_account` | Tài khoản | Tài khoản nội bộ của Nhân viên và Admin: thông tin đăng nhập, vai trò, trạng thái hoạt động, bộ đếm khóa đăng nhập |
| ENT-01 | StaffAccount | `staff_account` | Tài khoản | Thông tin đăng nhập, vai trò, trạng thái hoạt động, bộ đếm khóa đăng nhập và cờ bắt buộc đổi mật khẩu |
| ENT-02 | AuthSession | `auth_session` | Tài khoản | Phiên nội bộ có thời hạn, có phạm vi giới hạn khi dùng mật khẩu tạm, có thể thu hồi ngay |
| ENT-04 | Category | `category` | Menu | Danh mục món (Cà phê, Trà, Trà sữa, Nước ép…) |
| ENT-05 | Product | `product` | Menu | Món đồ uống: tên, mô tả, ảnh, nhiệt độ, thuộc tính cho AI (có cà phê, có sữa), tình trạng còn hàng, hiển thị |
| ENT-06 | ProductSize | `product_size` | Menu | Size của món kèm giá bán theo size. Mỗi món có 1 đến 3 size |
| ENT-07 | SugarLevel | `sugar_level` | Menu | Danh mục mức đường chuẩn (0%, 30%, 50%, 70%, 100%). Dữ liệu khởi tạo |
| ENT-08 | IceLevel | `ice_level` | Menu | Danh mục mức đá chuẩn (Không đá, Ít đá, Vừa). Dữ liệu khởi tạo |
| ENT-09 | ProductSugarLevel | `product_sugar_level` | Menu | Bảng nối: mức đường nào được phép cho món nào, mức nào chọn sẵn |
| ENT-10 | ProductIceLevel | `product_ice_level` | Menu | Bảng nối: mức đá nào được phép cho món nào, mức nào chọn sẵn |
| ENT-11 | Topping | `topping` | Menu | Topping bán kèm: tên, giá cộng thêm, tình trạng còn hàng, trạng thái sử dụng |
| ENT-12 | ProductTopping | `product_topping` | Menu | Bảng nối: topping nào được phép cho món nào |
| ENT-13 | CustomerOrder | `customer_order` | Đơn hàng | Đơn đặt của khách: mã đơn, thông tin liên hệ, tổng tiền, trạng thái đơn, trạng thái thanh toán, thông tin hủy |
| ENT-14 | OrderItem | `order_item` | Đơn hàng | Dòng đơn: món, size, đường, đá, số lượng, ghi chú, kèm **bản chụp** tên và giá tại thời điểm đặt |
| ENT-15 | OrderItemTopping | `order_item_topping` | Đơn hàng | Topping của một dòng đơn, kèm bản chụp tên và giá |
| ENT-16 | OrderStatusHistory | `order_status_history` | Đơn hàng | Lịch sử đổi trạng thái đơn: từ, sang, người thực hiện, lý do, thời điểm |
| ENT-17 | Payment | `payment` | Đơn hàng | Bản ghi thu tiền mặt tại quầy: số tiền, người thu, thời điểm |
| ENT-18 | AuditLog | `audit_log` | Nhật ký | Nhật ký thao tác quản trị quan trọng: đổi giá, bật/tắt còn hàng, tạo/vô hiệu hóa tài khoản |
| ENT-19 | AiRequestLog | `ai_request_log` | Nhật ký | Chỉ lưu thời điểm, mã kết quả/lỗi, số món và thời gian xử lý trên máy chủ |
| ENT-20 | CheckoutAttempt | `checkout_attempt` | Đơn hàng | Gắn khóa gửi lại với nội dung đã chuẩn hóa và kết quả tạo đơn nếu thành công |
| ENT-21 | OrderLookupSession | `order_lookup_session` | Tra cứu | Phiên có thời hạn gắn với đúng một đơn đã xác thực bằng mã đơn và SĐT |

### 2.2 Độ phủ so với nhóm dữ liệu chính của PRD (mục 8.3)

| Nhóm dữ liệu trong PRD | Entity tương ứng |
|---|---|
| Tài khoản nội bộ | StaffAccount, AuthSession (bổ sung để hủy phiên, GE-06) |
| Cửa hàng | StoreSetting |
| Danh mục | Category |
| Món | Product |
| Size của món | ProductSize |
| Tùy chọn đường/đá | SugarLevel, IceLevel, ProductSugarLevel, ProductIceLevel |
| Topping | Topping, ProductTopping |
| Đơn hàng | CustomerOrder |
| Dòng đơn | OrderItem |
| Topping của dòng đơn | OrderItemTopping |
| Lịch sử trạng thái đơn | OrderStatusHistory |
| Thanh toán | Payment |
| Nhật ký AI | AiRequestLog |
| Yêu cầu đặt chống trùng | CheckoutAttempt |
| Phiên tra cứu | OrderLookupSession |
| (Bổ sung theo NFR-11, UC-14, UC-16, UC-17, UC-19) | AuditLog |

### 2.3 Những gì không phải là entity trong cơ sở dữ liệu

| Đối tượng | Lý do |
|---|---|
| Giỏ hàng | Lưu trong trình duyệt, hết hạn sau 24 giờ (G05, GB-06). Chỉ trở thành OrderItem khi đặt hàng (GE-01) |
| Khách hàng (Customer) | Không có tài khoản khách (mục 2.1 của PRD). Tên và SĐT lưu trong CustomerOrder (GE-02) |
| Trạng thái đơn, trạng thái thanh toán, vai trò | Giá trị liệt kê ở mục 6, không tạo bảng riêng |
| Bộ đếm giới hạn tần suất | Giới hạn xác thực và tạo đơn theo IP, gọi AI theo AI-09 và làm mới theo từng phiên tra cứu được đếm riêng ở tầng ứng dụng hoặc bộ đệm (GE-07, NFR-06, GB-04) |
| Dịch vụ AI | Hệ thống bên ngoài (xem sơ đồ ngữ cảnh), chỉ để lại dấu vết trong AiRequestLog |

---

## 3. Sơ đồ ERD

Để dễ đọc, sơ đồ chia theo ba nhóm. Mỗi sơ đồ chỉ liệt kê khóa và các cột quan trọng. Danh sách thuộc tính đầy đủ ở mục 5.

### 3.1 Menu và cấu hình
```mermaid
erDiagram
    CATEGORY ||--o{ PRODUCT : "chứa"
    PRODUCT ||--|{ PRODUCT_SIZE : "có size"
    PRODUCT ||--o{ PRODUCT_SUGAR_LEVEL : "cho phép mức đường"
    SUGAR_LEVEL ||--o{ PRODUCT_SUGAR_LEVEL : "được gán"
    PRODUCT ||--o{ PRODUCT_ICE_LEVEL : "cho phép mức đá"
    ICE_LEVEL ||--o{ PRODUCT_ICE_LEVEL : "được gán"
    PRODUCT ||--o{ PRODUCT_TOPPING : "cho phép topping"
    TOPPING ||--o{ PRODUCT_TOPPING : "được gán"

    STORE_SETTING {
        smallint id PK
        varchar name
        time open_time
        time close_time
    }
    CATEGORY {
        bigint id PK
        varchar name UK
        boolean is_visible
    }
    PRODUCT {
        bigint id PK
        bigint category_id FK
        varchar name
        varchar temperature
        boolean has_coffee
        boolean has_milk
        boolean is_available
        boolean is_visible
    }
    PRODUCT_SIZE {
        bigint id PK
        bigint product_id FK
        varchar name
        integer price
        boolean is_default
    }
    SUGAR_LEVEL {
        smallint id PK
        smallint percent UK
    }
    ICE_LEVEL {
        smallint id PK
        varchar code UK
    }
    PRODUCT_SUGAR_LEVEL {
        bigint product_id PK
        smallint sugar_level_id PK
        boolean is_default
    }
    PRODUCT_ICE_LEVEL {
        bigint product_id PK
        smallint ice_level_id PK
        boolean is_default
    }
    TOPPING {
        bigint id PK
        varchar name UK
        integer price
        boolean is_available
        boolean is_active
    }
    PRODUCT_TOPPING {
        bigint product_id PK
        bigint topping_id PK
    }
```

### 3.2 Đơn hàng và thanh toán

```mermaid
erDiagram
    CUSTOMER_ORDER ||--|{ ORDER_ITEM : "gồm"
    ORDER_ITEM ||--o{ ORDER_ITEM_TOPPING : "kèm"
    CUSTOMER_ORDER ||--|{ ORDER_STATUS_HISTORY : "ghi lịch sử"
    CUSTOMER_ORDER ||--o| PAYMENT : "được thu tiền"
    PRODUCT ||--o{ ORDER_ITEM : "được đặt"
    PRODUCT_SIZE |o--o{ ORDER_ITEM : "tham chiếu size"
    TOPPING ||--o{ ORDER_ITEM_TOPPING : "tham chiếu topping"
    CUSTOMER_ORDER |o--|| CHECKOUT_ATTEMPT : "kết quả tạo đơn"
    CUSTOMER_ORDER ||--o{ ORDER_LOOKUP_SESSION : "được tra cứu qua"
    STAFF_ACCOUNT |o--o{ CUSTOMER_ORDER : "hủy bởi"
    STAFF_ACCOUNT |o--o{ ORDER_STATUS_HISTORY : "thực hiện"
    STAFF_ACCOUNT ||--o{ PAYMENT : "thu tiền"

    CUSTOMER_ORDER {
        bigint id PK
        varchar order_code UK
        timestamptz ready_at
        timestamptz pickup_until
        varchar customer_name
        varchar customer_phone
        bigint total_amount
        smallint total_quantity
        varchar status
        varchar payment_status
        bigint cancelled_by_staff_id FK
        integer version
    }
    ORDER_ITEM {
        bigint id PK
        bigint order_id FK
        bigint product_id FK
        bigint product_size_id FK
        varchar product_name
        varchar size_name
        integer size_price
        smallint quantity
        bigint line_total
    }
    ORDER_ITEM_TOPPING {
        bigint id PK
        bigint order_item_id FK
        bigint topping_id FK
        varchar topping_name
        integer topping_price
    }
    ORDER_STATUS_HISTORY {
        bigint id PK
        bigint order_id FK
        varchar from_status
        varchar to_status
        varchar actor_type
        bigint actor_staff_id FK
        timestamptz created_at
    }
    PAYMENT {
        bigint id PK
        bigint order_id FK, UK
        bigint amount
        bigint received_by_staff_id FK
        timestamptz received_at
    }
    STAFF_ACCOUNT {
        bigint id PK
        varchar username UK
        varchar role
        boolean is_active
    }
    CHECKOUT_ATTEMPT {
        varchar idempotency_key PK
        varchar payload_fingerprint
        bigint order_id FK, UK
        timestamptz created_at
    }
    ORDER_LOOKUP_SESSION {
        bigint id PK
        bigint order_id FK
        varchar token_hash UK
        timestamptz expires_at
        timestamptz revoked_at
    }
    PRODUCT {
        bigint id PK
    }
    PRODUCT_SIZE {
        bigint id PK
    }
    TOPPING {
        bigint id PK
    }
```

### 3.3 Tài khoản, phiên đăng nhập và nhật ký

```mermaid
erDiagram
    STAFF_ACCOUNT ||--o{ AUTH_SESSION : "có phiên"
    STAFF_ACCOUNT ||--o{ AUDIT_LOG : "thực hiện"

    STAFF_ACCOUNT {
        bigint id PK
        varchar username UK
        varchar password_hash
        varchar role
        boolean is_active
        boolean must_change_password
        smallint failed_login_count
        timestamptz locked_until
    }
    AUTH_SESSION {
        bigint id PK
        bigint staff_account_id FK
        varchar token_hash UK
        varchar scope
        timestamptz expires_at
        timestamptz revoked_at
    }
    AUDIT_LOG {
        bigint id PK
        bigint actor_staff_id FK
        varchar action
        varchar entity_type
        bigint entity_id
        jsonb old_value
        jsonb new_value
    }
    AI_REQUEST_LOG {
        bigint id PK
        varchar result_status
        varchar error_code
        timestamptz created_at
        smallint result_count
        integer latency_ms
    }
```

StoreSetting và AiRequestLog là hai entity độc lập, không có khóa ngoại. AuditLog tham chiếu mềm tới đối tượng bị thao tác qua `entity_type` và `entity_id`, không có khóa ngoại (DC-19).

---

## 4. Quan hệ giữa các entity

### 4.1 Danh sách quan hệ

| Mã | Entity cha | Entity con | Bội số (cha : con) | Khóa ngoại | Mô tả | ON DELETE | Nguồn |
|---|---|---|---|---|---|---|---|
| REL-01 | Category | Product | 1 : 0..N | `product.category_id` | Mỗi món thuộc đúng một danh mục. Danh mục có thể chưa có món | RESTRICT | FR-01, FR-15, UC-15 |
| REL-02 | Product | ProductSize | 1 : 1..3 | `product_size.product_id` | Mỗi món có từ 1 đến 3 size, mỗi size có giá riêng | CASCADE | BR-01, BR-05, G02 |
| REL-03 | Product | ProductSugarLevel | 1 : 0..N | `product_sugar_level.product_id` | Các mức đường được phép của món (quan hệ N–M giữa Product và SugarLevel) | CASCADE | BR-04, G01 |
| REL-04 | SugarLevel | ProductSugarLevel | 1 : 0..N | `product_sugar_level.sugar_level_id` | Một mức đường chuẩn được gán cho nhiều món | RESTRICT | BR-04 |
| REL-05 | Product | ProductIceLevel | 1 : 0..N | `product_ice_level.product_id` | Các mức đá được phép của món (quan hệ N–M giữa Product và IceLevel) | CASCADE | BR-04, FR-16 AC1 |
| REL-06 | IceLevel | ProductIceLevel | 1 : 0..N | `product_ice_level.ice_level_id` | Một mức đá chuẩn được gán cho nhiều món | RESTRICT | BR-04 |
| REL-07 | Product | ProductTopping | 1 : 0..N | `product_topping.product_id` | Các topping được phép của món (quan hệ N–M giữa Product và Topping) | CASCADE | FR-16, UC-16, UC-17 |
| REL-08 | Topping | ProductTopping | 1 : 0..N | `product_topping.topping_id` | Topping đang gắn với món chỉ được ngừng sử dụng, hoặc gỡ liên kết trước khi xét xóa | RESTRICT | FR-16 AC4, UC-17 |
| REL-09 | CustomerOrder | OrderItem | 1 : 1..N | `order_item.order_id` | Mỗi đơn có ít nhất một dòng | CASCADE | FR-04, BR-10 |
| REL-10 | OrderItem | OrderItemTopping | 1 : 0..N | `order_item_topping.order_item_id` | Một dòng đơn có thể có nhiều topping | CASCADE | BR-02 |
| REL-11 | Product | OrderItem | 1 : 0..N | `order_item.product_id` | Dòng đơn tham chiếu món gốc. Tên và giá đã có bản chụp trong OrderItem | RESTRICT | BR-02, G12 |
| REL-12 | ProductSize | OrderItem | 0..1 : 0..N | `order_item.product_size_id` | Tham chiếu size gốc (tùy chọn). Giá đã có bản chụp | SET NULL | BR-02 |
| REL-13 | Topping | OrderItemTopping | 1 : 0..N | `order_item_topping.topping_id` | Topping đã vào đơn được giữ lại. Tên và giá đơn đọc từ bản chụp | RESTRICT | BR-02, FR-16 AC4, GU-05 |
| REL-14 | CustomerOrder | OrderStatusHistory | 1 : 1..N | `order_status_history.order_id` | Mỗi đơn có ít nhất một bản ghi lịch sử (bản ghi tạo đơn) | CASCADE | FR-11 AC3, X-05 |
| REL-15 | CustomerOrder | Payment | 1 : 0..1 | `payment.order_id` (UK) | Mỗi đơn có tối đa một lần thu tiền | RESTRICT | BR-08, FR-12 AC2 |
| REL-16 | StaffAccount | CustomerOrder | 0..1 : 0..N | `customer_order.cancelled_by_staff_id` | Nhân viên hủy đơn. Rỗng nếu khách tự hủy hoặc đơn chưa hủy | RESTRICT | FR-13 |
| REL-17 | StaffAccount | OrderStatusHistory | 0..1 : 0..N | `order_status_history.actor_staff_id` | Nhân viên thực hiện đổi trạng thái. Rỗng khi người thực hiện là Khách | RESTRICT | FR-11 AC3 |
| REL-18 | StaffAccount | Payment | 1 : 0..N | `payment.received_by_staff_id` | Nhân viên thu tiền | RESTRICT | FR-12 AC2 |
| REL-19 | StaffAccount | AuthSession | 1 : 0..N | `auth_session.staff_account_id` | Một tài khoản có thể có nhiều phiên | CASCADE | FR-09, UC-08, UC-09 |
| REL-20 | StaffAccount | AuditLog | 1 : 0..N | `audit_log.actor_staff_id` | Người thực hiện thao tác quản trị | RESTRICT | NFR-11 |
| REL-21 | CustomerOrder | CheckoutAttempt | 0..1 : 1 | `checkout_attempt.order_id` (UK) | Yêu cầu chưa tạo được đơn để trống FK. Mỗi đơn thành công có một yêu cầu gốc | RESTRICT | FR-04 AC7–AC8, NFR-04 |
| REL-22 | CustomerOrder | OrderLookupSession | 1 : 0..N | `order_lookup_session.order_id` | Mỗi phiên chỉ xác thực đúng một đơn | CASCADE | FR-06, FR-07 |

### 4.2 Quy tắc xóa

- Tài khoản nhân viên **không xóa cứng**, chỉ vô hiệu hóa (FR-18 AC2). Vì vậy các khóa ngoại tới StaffAccount dùng RESTRICT để lịch sử luôn truy được người thực hiện.
- Product từng có đơn, Category còn món và Topping còn liên kết với món hoặc từng có đơn chỉ được ẩn/ngừng dùng. Giữ các FK `RESTRICT` tương ứng. Dữ liệu hiển thị đơn cũ lấy từ bản chụp.
- Xóa size gốc có thể làm `product_size_id` của dòng đơn về NULL. Giá và tên size tại thời điểm đặt vẫn nằm trong bản chụp (REL-12). Chính sách xóa hoặc ẩn danh đơn thật theo QE-08.

---

## 5. Thuộc tính chi tiết của từng entity

### ENT-01 — StaffAccount (`staff_account`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| id | BIGINT | PK | Có | Khóa chính tự tăng | – |
| username | VARCHAR(30) | UK | Có | Tên đăng nhập duy nhất, 4 đến 30 ký tự, theo dạng tên thường hoặc định danh dạng email chữ thường | FR-18 AC1, GU-03 |
| password_hash | VARCHAR(255) | – | Có | Mật khẩu băm (bcrypt hoặc argon2), không bao giờ hiển thị lại | NFR-05, FR-18 AC4 |
| full_name | VARCHAR(50) | – | Có | Họ tên, 2 đến 50 ký tự | UC-19 |
| role | VARCHAR(10) | – | Có | `ADMIN` hoặc `STAFF` | Mục 2.2 PRD |
| is_active | BOOLEAN | – | Có | Mặc định `true`. `false` chặn đăng nhập và yêu cầu thu hồi mọi phiên | FR-09 AC4, FR-18 AC2 |
| must_change_password | BOOLEAN | – | Có | Bật khi tạo hoặc đặt lại mật khẩu tạm. Tắt khi đã lưu mật khẩu mới hợp lệ | FR-09 AC5, FR-18 AC5 |
| failed_login_count | SMALLINT | – | Có | Số lần đăng nhập sai liên tiếp, mặc định 0. Về 0 khi đăng nhập thành công | GB-09 |
| locked_until | TIMESTAMPTZ | – | Không | Thời điểm hết khóa tạm (5 phút sau 5 lần sai) | GB-09 |
| last_login_at | TIMESTAMPTZ | – | Không | Lần đăng nhập thành công gần nhất | UC-08 |
| password_updated_at | TIMESTAMPTZ | – | Có | Thời điểm lưu lần gần nhất, gồm tạo, đặt lại và tự đổi | FR-09 AC5, FR-18 AC5 |
| created_at | TIMESTAMPTZ | – | Có | Thời điểm tạo | – |
| updated_at | TIMESTAMPTZ | – | Có | Thời điểm cập nhật cuối | – |

### ENT-02 — AuthSession (`auth_session`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| id | BIGINT | PK | Có | Khóa chính tự tăng | – |
| staff_account_id | BIGINT | FK | Có | Tài khoản sở hữu phiên (REL-19) | FR-09 |
| token_hash | VARCHAR(128) | UK | Có | Chỉ lưu dấu băm của mã phiên | NFR-05 |
| scope | VARCHAR(15) | – | Có | `FULL` hoặc `PASSWORD_CHANGE`. Phiên giới hạn chỉ đổi mật khẩu và đăng xuất | FR-09 AC5 |
| created_at | TIMESTAMPTZ | – | Có | Thời điểm tạo phiên | UC-08 |
| expires_at | TIMESTAMPTZ | – | Có | Hết hạn sau 8 giờ kể từ lúc tạo | GU-04 |
| revoked_at | TIMESTAMPTZ | – | Không | Có giá trị khi thu hồi do đăng xuất, vô hiệu hóa, đặt lại hoặc đổi mật khẩu. Kích hoạt lại tài khoản không phục hồi phiên cũ | UC-08, UC-09, FR-18 AC2/AC5/AC6 |

### ENT-03 — StoreSetting (`store_setting`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| id | SMALLINT | PK | Có | Có tối đa một bản ghi nhờ `CHECK (id = 1)`. Migration khởi tạo bản ghi bắt buộc | DC-17 |
| name | VARCHAR(60) | – | Có | Tên cửa hàng, 2 đến 60 ký tự | UC-18 |
| address | VARCHAR(200) | – | Có | Địa chỉ cửa hàng | UC-18 |
| phone | VARCHAR(15) | – | Có | SĐT cửa hàng, hiển thị ở trang tra cứu và thông báo hủy đơn | FR-17 AC3 |
| open_time | TIME | – | Có | Giờ mở cửa, mặc định 08:00 | BR-09, G13 |
| close_time | TIME | – | Có | Giờ đóng cửa, mặc định 22:00, phải sau giờ mở | FR-17 AC1 |
| timezone | VARCHAR(40) | – | Có | Mặc định `Asia/Ho_Chi_Minh` | NFR-10 |
| updated_at | TIMESTAMPTZ | – | Có | Thời điểm cập nhật cuối | – |

### ENT-04 — Category (`category`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| id | BIGINT | PK | Có | Khóa chính tự tăng | – |
| name | VARCHAR(40) | UK | Có | Tên danh mục, 2 đến 40 ký tự, không trùng | GU-02, UC-15 |
| display_order | INTEGER | – | Có | Thứ tự hiển thị, không âm, mặc định 0 | UC-15 |
| is_visible | BOOLEAN | – | Có | Mặc định `true`. `false` thì danh mục và các món thuộc danh mục không hiển thị | GU-05 |
| created_at | TIMESTAMPTZ | – | Có | Thời điểm tạo | – |
| updated_at | TIMESTAMPTZ | – | Có | Thời điểm cập nhật cuối | – |

### ENT-05 — Product (`product`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| id | BIGINT | PK | Có | Khóa chính tự tăng | – |
| category_id | BIGINT | FK | Có | Danh mục của món (REL-01) | FR-15 |
| name | VARCHAR(80) | – | Có | Tên món, 2 đến 80 ký tự | GU-02 |
| description | VARCHAR(200) | – | Không | Mô tả ngắn | FR-01 |
| image_path | VARCHAR(255) | – | Không | Đường dẫn ảnh (JPG, PNG, WebP, tối đa 2 MB). Rỗng thì dùng ảnh mặc định | BR-13, G19, QE-02 |
| temperature | VARCHAR(4) | – | Có | `HOT`, `COLD` hoặc `BOTH`. Dùng để lọc nóng/lạnh của AI và quyết định có tùy chọn đá hay không | G17, BR-04 |
| has_coffee | BOOLEAN | – | Không | TRUE/FALSE khi đã khai báo. NULL là chưa khai báo, loại khỏi AI và không chặn bán | FR-15 AC5, AI-01 |
| has_milk | BOOLEAN | – | Không | TRUE/FALSE khi đã khai báo. NULL là chưa khai báo, không đồng nghĩa với không sữa | FR-15 AC5, AI-02 |
| is_available | BOOLEAN | – | Có | Còn hàng, mặc định `true`. Nhân viên bật/tắt thủ công | BR-06, FR-14 |
| is_visible | BOOLEAN | – | Có | Hiển thị trên menu, mặc định `true`. Món đã có trong đơn chỉ được ẩn | G12, FR-15 AC2 |
| display_order | INTEGER | – | Có | Thứ tự hiển thị trong danh mục, mặc định 0 | UC-16 |
| created_at | TIMESTAMPTZ | – | Có | Thời điểm tạo | – |
| updated_at | TIMESTAMPTZ | – | Có | Thời điểm cập nhật cuối | – |

### ENT-06 — ProductSize (`product_size`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| id | BIGINT | PK | Có | Khóa chính tự tăng | – |
| product_id | BIGINT | FK | Có | Món sở hữu size (REL-02) | BR-05 |
| name | VARCHAR(10) | – | Có | Tên size (S, M, L…), 1 đến 10 ký tự. Duy nhất trong cùng một món | G02, UC-16 |
| price | INTEGER | – | Có | Giá bán của món theo size, số nguyên dương (VND). Là giá đầy đủ, không phải phụ thu | BR-01, FR-15 AC3 |
| display_order | SMALLINT | – | Có | Thứ tự hiển thị | – |
| is_default | BOOLEAN | – | Có | Size chọn sẵn. Mỗi món có đúng một size mặc định | BR-05 |

### ENT-07 — SugarLevel (`sugar_level`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| id | SMALLINT | PK | Có | Khóa chính | – |
| percent | SMALLINT | UK | Có | 0, 30, 50, 70 hoặc 100 | G01 |
| label | VARCHAR(20) | – | Có | Nhãn hiển thị, ví dụ "30%" | G01 |
| display_order | SMALLINT | – | Có | Thứ tự hiển thị | – |

### ENT-08 — IceLevel (`ice_level`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| id | SMALLINT | PK | Có | Khóa chính | – |
| code | VARCHAR(10) | UK | Có | `NONE`, `LESS` hoặc `NORMAL` | G01 |
| label | VARCHAR(20) | – | Có | "Không đá", "Ít đá", "Vừa" | G01 |
| display_order | SMALLINT | – | Có | Thứ tự hiển thị | – |

### ENT-09 — ProductSugarLevel (`product_sugar_level`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| product_id | BIGINT | PK, FK | Có | Món (REL-03) | BR-04 |
| sugar_level_id | SMALLINT | PK, FK | Có | Mức đường được phép (REL-04) | BR-04 |
| is_default | BOOLEAN | – | Có | Nếu có tùy chỉnh đường, đúng một lựa chọn mặc định. Không tùy chỉnh thể hiện bằng việc không có bản ghi gán | BR-04, BR-05 |

### ENT-10 — ProductIceLevel (`product_ice_level`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| product_id | BIGINT | PK, FK | Có | Món (REL-05) | BR-04 |
| ice_level_id | SMALLINT | PK, FK | Có | Mức đá được phép (REL-06). Chỉ gán cho món `COLD` hoặc `BOTH` | FR-16 AC1, DC-14 |
| is_default | BOOLEAN | – | Có | Đúng một mức mặc định cho món `COLD` hoặc `BOTH`. Dòng đơn `HOT` không lưu mức đá | BR-05, DC-14 |

### ENT-11 — Topping (`topping`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| id | BIGINT | PK | Có | Khóa chính tự tăng | – |
| name | VARCHAR(40) | UK | Có | Tên topping, 2 đến 40 ký tự, không trùng | GU-02, UC-17 |
| price | INTEGER | – | Có | Giá cộng thêm (VND), số nguyên không âm | BR-01 |
| is_available | BOOLEAN | – | Có | Còn hàng, mặc định `true`. Nhân viên bật/tắt thủ công | BR-06, FR-14 |
| is_active | BOOLEAN | – | Có | Trạng thái đang sử dụng, độc lập với còn hàng. Topping đang gắn món hoặc từng có đơn chỉ ngừng sử dụng | FR-16 AC4, GU-05 |
| created_at | TIMESTAMPTZ | – | Có | Thời điểm tạo | – |
| updated_at | TIMESTAMPTZ | – | Có | Thời điểm cập nhật cuối | – |

### ENT-12 — ProductTopping (`product_topping`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| product_id | BIGINT | PK, FK | Có | Món (REL-07) | FR-16 |
| topping_id | BIGINT | PK, FK | Có | Topping được phép của món (REL-08) | FR-16 |

### ENT-13 — CustomerOrder (`customer_order`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| id | BIGINT | PK | Có | Khóa chính tự tăng, chỉ dùng nội bộ | – |
| order_code | VARCHAR(9) | UK | Có | Mã đơn hiển thị cho khách, dạng `DH-XXXXXX`, 6 ký tự chữ-số ngẫu nhiên, loại ký tự dễ nhầm (0/O, 1/I) | BR-14, G10 |
| customer_name | VARCHAR(50) | – | Có | Họ tên khách, 2 đến 50 ký tự | BR-12 |
| customer_phone | VARCHAR(12) | – | Có | SĐT chuẩn hóa dạng `+84` và 9 chữ số. Giá trị nhập dạng `0` và `+84` quy về một số trước khi tra cứu, tìm kiếm và tính hạn mức | BR-12, G11 |
| note | VARCHAR(200) | – | Không | Ghi chú đơn | GU-01 |
| total_amount | BIGINT | – | Có | VND, bằng tổng `line_total` của các dòng trong giao dịch tạo đơn | BR-02 |
| total_quantity | SMALLINT | – | Có | Tổng số ly, tối đa 20 | BR-10, G03 |
| status | VARCHAR(10) | – | Có | Trạng thái đơn (mục 6). Mặc định `NEW` | Mục 6.2 PRD |
| payment_status | VARCHAR(6) | – | Có | `UNPAID` hoặc `PAID`. Mặc định `UNPAID` | BR-08 |
| cancel_reason_code | VARCHAR(25) | – | Không | Mã lý do hủy (mục 6). Có giá trị khi `status = CANCELLED` | GB-07 |
| cancel_reason_note | VARCHAR(200) | – | Không | Lý do tự hủy tùy chọn của khách. Với cửa hàng, đây là ghi chú nội bộ, bắt buộc 3–200 ký tự nếu mã `OTHER` | FR-06 AC4, FR-13 AC3, GB-07 |
| cancelled_by_type | VARCHAR(8) | – | Không | `CUSTOMER` hoặc `STAFF` | FR-07, FR-13 |
| cancelled_by_staff_id | BIGINT | FK | Không | Nhân viên hủy đơn (REL-16). Rỗng nếu khách hủy | FR-13 |
| cancelled_at | TIMESTAMPTZ | – | Không | Thời điểm hủy | FR-13 AC3 |
| completed_at | TIMESTAMPTZ | – | Không | Thời điểm hoàn thành | UC-12 |
| ready_at | TIMESTAMPTZ | – | Không | Ghi khi lần đầu chuyển `READY`, giữ sau khi đóng đơn. `NO_SHOW` yêu cầu đã sẵn sàng ít nhất 30 phút | FR-13 AC4, BF-09 |
| pickup_until | TIMESTAMPTZ | – | Có | Giờ giao tại quầy muộn nhất cho đơn còn hiệu lực. Tính lúc tạo bằng giờ đóng áp dụng cho đơn cộng 30 phút, độc lập với `ready_at` | FR-05 AC2, BR-09, G13 |
| version | INTEGER | – | Có | Tăng khi đổi trạng thái đơn hoặc thanh toán. Khi ghi, kiểm tra cả trạng thái đơn, thanh toán và phiên bản theo DC-09 | X-02, FR-11 AC4, FR-12 AC4 |
| created_at | TIMESTAMPTZ | – | Có | Thời điểm đặt đơn | FR-04 |
| updated_at | TIMESTAMPTZ | – | Có | Thời điểm cập nhật cuối | – |

### ENT-14 — OrderItem (`order_item`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| id | BIGINT | PK | Có | Khóa chính tự tăng | – |
| order_id | BIGINT | FK | Có | Đơn chứa dòng này (REL-09) | FR-04 |
| line_no | SMALLINT | – | Có | Số thứ tự dòng trong đơn | – |
| product_id | BIGINT | FK | Có | Món gốc (REL-11) | BR-02 |
| product_size_id | BIGINT | FK | Không | Size gốc (REL-12), có thể rỗng nếu size bị xóa sau này | BR-02 |
| product_name | VARCHAR(80) | – | Có | **Bản chụp** tên món lúc đặt | BR-02 |
| size_name | VARCHAR(10) | – | Có | **Bản chụp** tên size | BR-02 |
| size_price | INTEGER | – | Có | **Bản chụp** giá theo size | BR-02 |
| temperature | VARCHAR(4) | – | Có | `HOT` hoặc `COLD`, suy ra từ món một nhiệt độ hoặc lưu lựa chọn của khách với món `BOTH` | G17 |
| sugar_label | VARCHAR(20) | – | Không | **Bản chụp** nhãn mức đường, ví dụ "30%" | BR-04 |
| ice_label | VARCHAR(20) | – | Không | **Bản chụp** nhãn mức đá. Rỗng với món nóng | BR-04 |
| quantity | SMALLINT | – | Có | Số lượng, từ 1 đến 10 | BR-10 |
| item_note | VARCHAR(100) | – | Không | Ghi chú món. Không đổi giá | GU-01, BR-01 |
| toppings_total | BIGINT | – | Có | Tổng đơn giá topping của một ly, mặc định 0 | BR-02 |
| line_total | BIGINT | – | Có | (`size_price::bigint` + `toppings_total`) × `quantity` | BR-02 |

### ENT-15 — OrderItemTopping (`order_item_topping`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| id | BIGINT | PK | Có | Khóa chính tự tăng | – |
| order_item_id | BIGINT | FK | Có | Dòng đơn chứa topping (REL-10) | BR-02 |
| topping_id | BIGINT | FK | Có | Topping gốc được giữ sau khi bán (REL-13) | BR-02, FR-16 AC4 |
| topping_name | VARCHAR(40) | – | Có | **Bản chụp** tên topping | BR-02 |
| topping_price | INTEGER | – | Có | **Bản chụp** giá topping (≥ 0) | BR-02 |

### ENT-16 — OrderStatusHistory (`order_status_history`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| id | BIGINT | PK | Có | Khóa chính tự tăng | – |
| order_id | BIGINT | FK | Có | Đơn liên quan (REL-14) | FR-11 AC3 |
| from_status | VARCHAR(10) | – | Không | Trạng thái trước. Rỗng ở bản ghi tạo đơn | BF-04 bước 9 |
| to_status | VARCHAR(10) | – | Có | Trạng thái sau | Mục 6.2 PRD |
| actor_type | VARCHAR(8) | – | Có | `CUSTOMER` hoặc `STAFF` | BF-06, BF-07 |
| actor_staff_id | BIGINT | FK | Không | Nhân viên thực hiện (REL-17). Rỗng khi người thực hiện là Khách | FR-11 AC3 |
| reason_code | VARCHAR(25) | – | Không | Mã lý do khi chuyển sang `CANCELLED` | GB-07 |
| reason_note | VARCHAR(200) | – | Không | Chi tiết nội bộ khi cửa hàng hủy, hoặc lý do tự hủy do khách nhập. Kênh khách chỉ trả lý do khách được phép xem | FR-06 AC4, FR-13 AC3 |
| created_at | TIMESTAMPTZ | – | Có | Thời điểm đổi trạng thái | FR-10 AC2 |

### ENT-17 — Payment (`payment`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| id | BIGINT | PK | Có | Khóa chính tự tăng | – |
| order_id | BIGINT | FK, UK | Có | Đơn được thu tiền (REL-15). Duy nhất để không thu hai lần | FR-12 AC2 |
| amount | BIGINT | – | Có | Số tiền đã ghi nhận, bằng tổng của đơn tại thời điểm tạo | UC-12, DC-13 |
| method | VARCHAR(6) | – | Có | `CASH` (MVP chỉ có tiền mặt) | BR-08 |
| received_by_staff_id | BIGINT | FK | Có | Nhân viên thu tiền (REL-18) | FR-12 AC2 |
| received_at | TIMESTAMPTZ | – | Có | Thời điểm thu tiền | FR-12 AC2 |

### ENT-18 — AuditLog (`audit_log`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| id | BIGINT | PK | Có | Khóa chính tự tăng | – |
| actor_staff_id | BIGINT | FK | Có | Người thực hiện (REL-20) | NFR-11 |
| action | VARCHAR(30) | – | Có | Loại thao tác (mục 6) | NFR-11 |
| entity_type | VARCHAR(30) | – | Có | Loại đối tượng bị thao tác, ví dụ `product`, `topping`, `staff_account` | NFR-11 |
| entity_id | BIGINT | – | Có | Mã đối tượng bị thao tác. Tham chiếu mềm, không có khóa ngoại | DC-19 |
| old_value | JSONB | – | Không | Các trường được phép cho từng loại thao tác. Không sao chép hàng dữ liệu, mật khẩu, dấu băm, mã phiên hoặc thông tin liên hệ | NFR-05, NFR-11 |
| new_value | JSONB | – | Không | Giá trị mới của các trường được phép, cùng quy tắc như `old_value` | NFR-11 |
| created_at | TIMESTAMPTZ | – | Có | Thời điểm thao tác | NFR-11 |

### ENT-19 — AiRequestLog (`ai_request_log`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| id | BIGINT | PK | Có | Khóa chính tự tăng | – |
| result_status | VARCHAR(20) | – | Có | Mã kết quả theo danh sách mục 6 | AI-05 đến AI-08, AI-10 |
| result_count | SMALLINT | – | Có | Số món trả về (0 đến 3) | AI-10 |
| latency_ms | INTEGER | – | Có | Thời gian từ khi máy chủ nhận đến khi trả kết quả, không âm. Đo đầu cuối đến khi UI hiển thị trong ca nghiệm thu riêng | AI-07, AI-10 |
| error_code | VARCHAR(30) | – | Không | Mã lỗi nội bộ trong danh sách cố định, không chứa thông báo lỗi thô | AI-10 |
| created_at | TIMESTAMPTZ | – | Có | Thời điểm yêu cầu. Xóa bản ghi cũ hơn 30 ngày | G16 |

### ENT-20 — CheckoutAttempt (`checkout_attempt`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| idempotency_key | VARCHAR(64) | PK | Có | Khóa khó đoán cho một lần đặt. Mỗi yêu cầu lặp dùng lại khóa gốc | FR-04 AC7 |
| payload_fingerprint | VARCHAR(128) | – | Có | Dấu nhận diện nội dung chuẩn hóa do máy chủ tính, gồm cấu hình, số lượng, báo giá và thông tin nhập. Không lưu nội dung thô trong bảng này | FR-04 AC8, BR-03 |
| order_id | BIGINT | FK, UK | Không | Đơn đã tạo. Để trống khi chưa có giao dịch tạo đơn thành công | NFR-04, REL-21 |
| created_at | TIMESTAMPTZ | – | Có | Mốc tạo ánh xạ khóa | GE-14 |

### ENT-21 — OrderLookupSession (`order_lookup_session`)

| Thuộc tính | Kiểu dữ liệu | Khóa | Bắt buộc | Mô tả và quy tắc | Nguồn |
|---|---|:-:|:-:|---|---|
| id | BIGINT | PK | Có | Khóa nội bộ của phiên khách | – |
| order_id | BIGINT | FK | Có | Đơn đã xác thực bằng đúng mã đơn và SĐT. Phiên chỉ cho đọc và tự hủy đơn này theo FR-07 | FR-06, FR-07 |
| token_hash | VARCHAR(128) | UK | Có | Dấu băm của mã phiên khó đoán. Không lưu lại SĐT trong phiên | NFR-07 |
| created_at | TIMESTAMPTZ | – | Có | Thời điểm xác thực thành công | UC-06 |
| expires_at | TIMESTAMPTZ | – | Có | Thời điểm hết hạn, thời lượng đề xuất chốt theo GE-15 | FR-06 |
| revoked_at | TIMESTAMPTZ | – | Không | Phiên bị thu hồi khi cần, chẳng hạn khi áp dụng chính sách dọn dữ liệu sau này | NFR-07 |

---

## 6. Danh mục giá trị liệt kê

| Thuộc tính | Giá trị | Ý nghĩa |
|---|---|---|
| `staff_account.role` | `ADMIN` | Chủ cửa hàng |
| | `STAFF` | Nhân viên |
| `auth_session.scope` | `FULL`, `PASSWORD_CHANGE` | Phiên theo vai trò hoặc phiên chỉ đổi mật khẩu tạm/đăng xuất |
| `product.temperature` | `HOT`, `COLD`, `BOTH` | Nóng, Lạnh, Cả hai (khách chọn) |
| `order_item.temperature` | `HOT`, `COLD` | Nhiệt độ khách chọn |
| `customer_order.status` | `NEW` | Mới |
| | `CONFIRMED` | Đã xác nhận |
| | `PREPARING` | Đang pha chế |
| | `READY` | Sẵn sàng nhận |
| | `COMPLETED` | Hoàn thành (trạng thái cuối) |
| | `CANCELLED` | Đã hủy (trạng thái cuối) |
| `customer_order.payment_status` | `UNPAID`, `PAID` | Chưa thanh toán, Đã thanh toán |
| `payment.method` | `CASH` | Tiền mặt tại quầy |
| `customer_order.cancelled_by_type`, `order_status_history.actor_type` | `CUSTOMER`, `STAFF` | Khách, Nhân viên hoặc Admin |
| `cancel_reason_code`, `reason_code` | `CUSTOMER_REQUEST` | Khách yêu cầu (dùng cho khách tự hủy và lý do nhanh "Khách yêu cầu") |
| | `NO_SHOW` | Khách không đến nhận |
| | `OUT_OF_STOCK` | Hết nguyên liệu |
| | `DUPLICATE_OR_MISTAKE` | Đặt nhầm hoặc trùng đơn |
| | `OTHER` | Khác (bắt buộc ghi chú) |
| `audit_log.action` | `PRICE_CHANGED` | Đổi giá món, size hoặc topping |
| | `AVAILABILITY_TOGGLED` | Bật/tắt còn hàng món hoặc topping |
| | `ACCOUNT_CREATED` | Tạo tài khoản nhân viên |
| | `ACCOUNT_DEACTIVATED` | Vô hiệu hóa tài khoản |
| | `ACCOUNT_REACTIVATED` | Kích hoạt lại tài khoản |
| | `PASSWORD_RESET` | Đặt lại mật khẩu |
| `ai_request_log.result_status` | `SUCCESS` | Có 1 đến 3 món gợi ý |
| | `NO_MATCH` | Có ứng viên nhưng không món nào phù hợp (AI-06) |
| | `NO_CANDIDATES` | Không có ứng viên đủ điều kiện trước khi gọi AI (AI-06) |
| | `REPHRASE_REQUIRED` | Cần diễn đạt lại mô tả (AI-10) |
| | `OUT_OF_SCOPE` | Yêu cầu nằm ngoài phạm vi gợi ý (AI-08) |
| | `AI_ERROR` | AI lỗi hoặc kết quả sai cấu trúc (AI-05, AI-07) |
| | `TIMEOUT` | Quá 8 giây (AI-07) |
| | `OFF_TOPIC` | Nội dung không liên quan đồ uống (AI-08) |
| `sugar_level.percent` | 0, 30, 50, 70, 100 | Dữ liệu khởi tạo (G01) |
| `ice_level.code` | `NONE`, `LESS`, `NORMAL` | Không đá, Ít đá, Vừa (G01) |

Khi lưu nhật ký, chỉ ghi metadata ở ENT-19. Lỗi đầu vào và vượt giới hạn tần suất không cần ghi vào bảng này. Kết quả tại chỗ như không có ứng viên hoặc cần diễn đạt lại có thể dùng mã tương ứng, không ghi mô tả.

---

## 7. Ràng buộc dữ liệu và chỉ mục đề xuất

Phân công dưới đây theo [schema triển khai v0.3](DrinkHub_DB.md). Các giới hạn nghiệp vụ vẫn áp dụng ở Service.

### 7.1 Ràng buộc toàn vẹn

"CSDL" là ràng buộc khai báo trong cơ sở dữ liệu (UNIQUE, CHECK, khóa ngoại, chỉ mục duy nhất). "Ứng dụng" là kiểm tra ở tầng nghiệp vụ trong giao dịch.

| Mã | Ràng buộc | Nơi kiểm tra | Nguồn |
|---|---|---|---|
| DC-01 | `product_size.price` > 0. `topping.price` ≥ 0. Mọi số tiền là số nguyên | CSDL | BR-01, FR-15 AC3 |
| DC-02 | Service yêu cầu từ 1 đến 3 size. CSDL giữ vị trí dương, tên size và vị trí duy nhất trong món | Service, CSDL | BR-05, G02 |
| DC-03 | Chỉ mục duy nhất một phần trên `product_id` khi `is_default` bảo đảm tối đa một size mặc định. Giao dịch cấu hình kiểm tra tối thiểu một trước khi lưu | CSDL, ứng dụng | BR-05 |
| DC-04 | Món có tùy chỉnh đường phải có đúng một mặc định. Món `COLD`/`BOTH` có ít nhất một mức đá và đúng một mức mặc định. Dùng chỉ mục duy nhất một phần cho tối đa một và kiểm tra số lượng tối thiểu trong giao dịch cấu hình | CSDL, ứng dụng | BR-05, G17 |
| DC-05 | CSDL kiểm tra số lượng dương. Service gộp dòng, kiểm tra tối đa 10 ly/dòng, 20 ly/đơn, có ít nhất một dòng và tổng số ly khớp các dòng | CSDL (CHECK), Service | BR-10, G03 |
| DC-06 | Chuẩn hóa điện thoại về tiền tố `+84` và 9 chữ số. Kiểm tra tên 2–50 ký tự | Pydantic | BR-12, G11 |
| DC-07 | Service tạo mã khớp `^DH-[A-HJ-NP-Z2-9]{6}$`. CSDL giữ duy nhất | Service, CSDL | BR-14 |
| DC-08 | Ràng buộc duy nhất cho khóa chống trùng. Gắn khóa bền vững với dấu nội dung khi nhận lần đặt hợp lệ về định dạng. Đồng bộ theo khóa để một yêu cầu tạo đơn tại một thời điểm. Cùng khóa khác nội dung bị từ chối. Cùng nội dung đã thành công trả bản chụp đã lưu trước các điều kiện có thể đổi. Lưu kết quả cùng giao dịch tạo đơn. Nếu giao dịch lỗi, khóa giữ liên kết nội dung và chưa có đơn kết quả | CSDL, ứng dụng | FR-04 AC7–AC8, NFR-04 |
| DC-09 | Đổi trạng thái theo bảng PRD §6.2. Dùng cùng cơ chế đồng bộ theo đơn cho chuyển trạng thái, thu tiền và hủy. Kiểm tra trạng thái đơn, thanh toán và `version` ở thời điểm ghi, tăng `version` khi ghi thành công. Thay đổi trạng thái đơn và lịch sử cùng giao dịch | Ứng dụng | FR-11, X-02, FR-12 AC4 |
| DC-10 | `status = COMPLETED` thì `payment_status = PAID` và `completed_at` có giá trị | CSDL (CHECK) | BR-08, FR-12 AC1 |
| DC-11 | `CANCELLED` yêu cầu `UNPAID`, `cancelled_at`, loại người hủy và mã lý do. `cancelled_by_staff_id` có giá trị đúng khi nhân viên hủy. Trước khi đổi trạng thái tự hủy, kiểm tra phiên đúng đơn và trạng thái `NEW` | CSDL (CHECK), ứng dụng | FR-07, FR-13 |
| DC-12 | Cửa hàng hủy phải chọn lý do. `OTHER` cần ghi chú 3–200 ký tự và công khai nhãn “Cửa hàng đã hủy đơn”. `NO_SHOW` yêu cầu `READY`, `UNPAID`, có `ready_at` và đủ ít nhất 30 phút | Ứng dụng (kiểm tra điều kiện cùng giao dịch) | FR-06 AC4, FR-13 AC1/AC3/AC4, GB-07 |
| DC-13 | `UNIQUE (payment.order_id)` bảo đảm tối đa một bản thu. Service ghi CASH và đổi `READY`/`UNPAID` sang `PAID` trong cùng giao dịch. Trigger hoãn kiểm tra trạng thái, số tiền, thời điểm và chặn sửa tổng tiền sau khi đã thanh toán | CSDL, Service | BR-08, FR-12 |
| DC-14 | Chỉ gán đá cho món `COLD` hoặc `BOTH`. Dòng đơn nóng có `ice_label` NULL, dòng lạnh có mức đá hợp lệ tại lúc đặt | CSDL (CHECK tại dòng đơn), ứng dụng | BR-04, FR-16 AC1 |
| DC-15 | CSDL sinh `line_total` từ (`size_price::bigint` + `toppings_total`) × `quantity`. Service tính `toppings_total` từ các bản chụp topping, đối chiếu tổng tiền và số lượng của đơn trước khi commit | CSDL (cột sinh), Service | BR-02 |
| DC-16 | Tối đa 3 đơn `NEW`, `CONFIRMED`, `PREPARING`, `READY` cho mỗi SĐT chuẩn hóa. Đồng bộ theo SĐT trước khi đếm và giữ đến hết giao dịch tạo đơn. Yêu cầu khác khóa vẫn dùng cùng quy tắc | Ứng dụng | BR-11, GB-01 |
| DC-17 | Tối đa một `store_setting` bằng PK và `CHECK (id = 1)`. Migration tạo đúng một bản ghi, kiểm tra sự hiện diện khi khởi động. `close_time` phải sau `open_time` | CSDL, ứng dụng | FR-17 AC1 |
| DC-18 | Bản chụp trong `order_item` và `order_item_topping` không bao giờ cập nhật sau khi tạo đơn. Nội dung đơn không sửa được | Ứng dụng | BR-02, BR-15 |
| DC-19 | `audit_log.entity_type` và `entity_id` là tham chiếu mềm tới đối tượng bị thao tác | Ứng dụng | NFR-11 |
| DC-20 | Không vô hiệu hóa Admin hoạt động cuối cùng. Kiểm tra và cập nhật trong cùng giao dịch, đồng bộ hai thao tác vô hiệu hóa nếu xảy ra đồng thời | Ứng dụng | FR-18 AC3 |
| DC-21 | CSDL giữ số kết quả không âm và kiểm tra mã kết quả/lỗi. AI Service giới hạn tối đa 3 món và dọn bản ghi quá 30 ngày. Chỉ lưu metadata ENT-19 | CSDL (CHECK), Service | AI-10, G16 |
| DC-22 | Chặn xóa món từng vào đơn, danh mục còn món và topping đang gắn món hoặc từng vào đơn | CSDL (FK RESTRICT), ứng dụng | G12, GU-05, FR-16 AC4 |
| DC-23 | Phiên tra cứu chỉ dùng cho đơn đã xác thực, còn hạn và chưa thu hồi. Xác thực và làm mới có bộ đếm riêng. Dừng làm mới tự động khi đơn vào trạng thái cuối | Ứng dụng | FR-06, FR-07, G09 |
| DC-24 | Khi có cờ đổi mật khẩu tạm chỉ cấp phiên giới hạn. Đổi mật khẩu cấp phiên mới. Đặt lại hoặc vô hiệu hóa thu hồi các phiên cũ trong cùng giao dịch. Kiểm tra hiệu lực và phạm vi tại mỗi yêu cầu | Ứng dụng | FR-09 AC5, FR-18 AC2/AC5 |
| DC-25 | Ràng buộc thứ tự dòng duy nhất trong đơn và topping duy nhất trong mỗi dòng. Nếu tham chiếu size gốc, kiểm tra size thuộc món. Khi đặt, kiểm tra lại danh mục, món, tùy chọn và liên kết/hiển thị/còn hàng của topping trước khi lưu trong một giao dịch | CSDL (UNIQUE), ứng dụng | FR-04, BR-07, BR-10 |
| DC-26 | `ready_at` được ghi cùng chuyển sang `READY` và lịch sử. `pickup_until` ghi khi tạo đơn theo BR-09. Thay đổi giờ cửa hàng không sửa hạn đã ghi | Ứng dụng | FR-17 AC2, G13 |
| DC-27 | Với `PAID`, đơn chỉ có thể ở `READY` hoặc `COMPLETED`. Lý do hủy chọn từ danh sách và ghi đúng liên hệ giữa người hủy, thời điểm và trạng thái | CSDL (CHECK), ứng dụng | BR-08, FR-13 |

### 7.2 Chỉ mục đề xuất

| Bảng | Chỉ mục | Mục đích |
|---|---|---|
| `customer_order` | `UNIQUE (order_code)` | Tra cứu đơn theo mã (UC-06) |
| `customer_order` | `(customer_phone, status)` | Đếm đơn chưa hoàn thành của SĐT (DC-16), tìm đơn theo SĐT (GB-03) |
| `customer_order` | `(status, created_at)` | Danh sách đơn đang xử lý, đơn cũ nhất trước (UC-10) |
| `order_item` | `UNIQUE (order_id, line_no)` | Nạp dòng theo thứ tự |
| `order_item_topping` | `UNIQUE (order_item_id, topping_id)` | Mỗi topping xuất hiện một lần trong dòng |
| `order_status_history` | `(order_id, created_at)` | Xem lịch sử của đơn |
| `product` | `(category_id, is_visible, display_order)` | Hiển thị menu theo danh mục (UC-01) |
| `product_size` | `(product_id)` | Lấy size của món |
| `auth_session` | `UNIQUE (token_hash)`, `(staff_account_id)` | Kiểm tra phiên, hủy phiên theo tài khoản |
| `audit_log` | `(created_at)` | Truy vấn nhật ký theo thời gian |
| `ai_request_log` | `(created_at)` | Xóa bản ghi cũ hơn 30 ngày |
| `checkout_attempt` | PK `(idempotency_key)`, UK `(order_id)` | Tra cứu khóa, bảo đảm một ánh xạ kết quả mỗi đơn |
| `order_lookup_session` | UK `(token_hash)`, `(order_id)`, `(expires_at)` | Kiểm tra phiên đúng đơn, dọn phiên hết hạn |

---

## 8. Traceability matrix

### 8.1 Use case, chức năng, luồng nghiệp vụ và data entity

Ký hiệu CRUD trong cột cuối: C tạo, R đọc, U cập nhật, D xóa. Các bảng nối được ghi cùng entity tương ứng khi cần.

| Use case name | Actors | UC description | Related functions (from PRD) | Related business flow (from BizFlows) | Related Data entities |
|---|---|---|---|---|---|
| UC-01 Xem menu | KH | Khách xem danh mục, món, giá, tình trạng còn/hết và trạng thái mở/đóng cửa | FR-01 Xem menu theo danh mục | BF-01 Xem menu | StoreSetting (R), Category (R), Product (R), ProductSize (R) |
| UC-02 Nhận gợi ý đồ uống bằng AI | KH; phụ: Dịch vụ AI | Khách mô tả nhu cầu bằng câu tự nhiên, hệ thống gợi ý tối đa 3 món phù hợp từ menu còn hàng | FR-08 Gợi ý đồ uống bằng AI; AI-01 đến AI-12 | BF-02 Gợi ý đồ uống bằng AI | Category (R), Product (R), ProductSize (R), SugarLevel (R), ProductSugarLevel (R), IceLevel (R), ProductIceLevel (R), AiRequestLog (C) |
| UC-03 Chọn tùy chọn và thêm món vào giỏ | KH | Khách cấu hình món (size, đường, đá, topping, số lượng, ghi chú) và thêm vào giỏ | FR-02 Xem chi tiết món và chọn tùy chọn; FR-03 Giỏ hàng | BF-03 Chọn món và quản lý giỏ hàng | Category (R), Product (R), ProductSize (R), SugarLevel (R), ProductSugarLevel (R), IceLevel (R), ProductIceLevel (R), Topping (R), ProductTopping (R) |
| UC-04 Quản lý giỏ hàng | KH | Khách xem, sửa, xóa các dòng trong giỏ, giá và tình trạng còn hàng được làm mới khi mở giỏ | FR-03 Giỏ hàng | BF-03 Chọn món và quản lý giỏ hàng | Category (R), Product (R), ProductSize (R), Topping (R), ProductTopping (R). Giỏ lưu ở trình duyệt, không có entity |
| UC-05 Đặt hàng | KH | Khách nhập thông tin liên hệ và tạo đơn lấy tại quầy sau khi xác nhận giá từng dòng, khả năng bán, giờ nhận đơn và hạn mức | FR-04 Đặt hàng; FR-05 Xác nhận đặt thành công | BF-04 Đặt hàng | CheckoutAttempt (C, R, U), StoreSetting (R), Category (R), Product (R), ProductSize (R), Topping (R), ProductTopping (R), ProductSugarLevel (R), ProductIceLevel (R), SugarLevel (R), IceLevel (R), CustomerOrder (C, R), OrderItem (C), OrderItemTopping (C), OrderStatusHistory (C) |
| UC-06 Tra cứu đơn | KH | Khách xem trạng thái và nội dung đơn qua phiên gắn với một đơn đã xác thực | FR-06 Tra cứu đơn | BF-05 Tra cứu đơn | OrderLookupSession (C, R), CustomerOrder (R), OrderItem (R), OrderItemTopping (R), OrderStatusHistory (R), Payment (R), StoreSetting (R) |
| UC-07 Khách hủy đơn | KH | Khách tự hủy đơn khi phiên đúng đơn và đơn còn Mới | FR-07 Khách tự hủy đơn | BF-06 Khách hủy đơn | OrderLookupSession (R), CustomerOrder (R, U), OrderStatusHistory (C), StoreSetting (R) |
| UC-08 Đăng nhập và tự đổi mật khẩu | NV, AD | Đăng nhập hoặc đổi mật khẩu, cấp phiên phù hợp | FR-09 Đăng nhập và phân quyền | BF-13 Đăng nhập và quản lý tài khoản nhân viên | StaffAccount (R, U), AuthSession (C, U) |
| UC-09 Đăng xuất | NV, AD | Kết thúc phiên đăng nhập | FR-09 Đăng nhập và phân quyền | BF-13 Đăng nhập và quản lý tài khoản nhân viên | AuthSession (U) |
| UC-10 Xem danh sách và chi tiết đơn | NV, AD | Nhân viên theo dõi hàng đợi đơn và xem chi tiết từng đơn | FR-10 Danh sách đơn và chi tiết đơn | BF-07 Xử lý đơn tại cửa hàng | CustomerOrder (R), OrderItem (R), OrderItemTopping (R), OrderStatusHistory (R), Payment (R), StaffAccount (R) |
| UC-11 Cập nhật trạng thái đơn | NV, AD | Nhân viên chuyển đơn qua các bước xác nhận, bắt đầu pha chế, sẵn sàng nhận | FR-11 Cập nhật trạng thái đơn | BF-07 Xử lý đơn tại cửa hàng | CustomerOrder (U), OrderStatusHistory (C), StaffAccount (R) |
| UC-12 Ghi nhận thu tiền và hoàn thành đơn | NV, AD | Khi khách đến quầy, nhân viên giao đồ, thu tiền mặt, ghi nhận và hoàn thành đơn | FR-11 Cập nhật trạng thái đơn; FR-12 Ghi nhận thanh toán tại quầy | BF-08 Giao đơn, thu tiền và hoàn thành | CustomerOrder (U), Payment (C), OrderStatusHistory (C), StaffAccount (R) |
| UC-13 Hủy đơn bởi cửa hàng | NV, AD | Nhân viên hoặc Admin hủy đơn đang xử lý và chưa thu tiền kèm lý do bắt buộc | FR-13 Hủy đơn bởi nội bộ | BF-09 Hủy đơn bởi cửa hàng | CustomerOrder (R, U), OrderStatusHistory (C), Payment (R) |
| UC-14 Bật/tắt còn hàng món và topping | NV, AD | Nhân viên cập nhật tình trạng còn/hết của món và topping bằng một thao tác | FR-14 Bật/tắt còn hàng | BF-10 Bật/tắt còn hàng | Product (R, U), Topping (R, U), AuditLog (C) |
| UC-15 Quản lý danh mục | AD | Admin tạo, sửa, ẩn, xóa (khi chưa có món) danh mục món | FR-15 Quản lý danh mục và món | BF-11 Quản lý menu (BF-11a) | Category (C, R, U, D), Product (R) |
| UC-16 Quản lý món | AD | Admin tạo, sửa, ẩn/hiện món cùng ảnh, giá theo size, tùy chọn, thuộc tính cho AI | FR-15 Quản lý danh mục và món; FR-16 Quản lý tùy chọn món | BF-11 Quản lý menu (BF-11b, 11c, 11d, 11f) | Product (C, R, U, D), ProductSize (C, R, U, D), ProductSugarLevel (C, R, U, D), ProductIceLevel (C, R, U, D), ProductTopping (C, R, D), SugarLevel (R), IceLevel (R), Category (R), Topping (R), OrderItem (R), AuditLog (C) |
| UC-17 Quản lý topping | AD | Admin tạo, sửa giá, ngừng dùng topping và gán topping cho món | FR-16 Quản lý tùy chọn món | BF-11 Quản lý menu (BF-11e) | Topping (C, R, U, D), ProductTopping (C, D), Product (R), OrderItemTopping (R), AuditLog (C) |
| UC-18 Cấu hình thông tin cửa hàng và giờ mở cửa | AD | Admin cập nhật tên, địa chỉ, SĐT cửa hàng và khung giờ nhận đơn | FR-17 Thông tin cửa hàng và giờ mở cửa | BF-12 Cài đặt cửa hàng và giờ mở cửa | StoreSetting (R, U) |
| UC-19 Quản lý tài khoản nhân viên | AD | Admin tạo, vô hiệu hóa, kích hoạt lại tài khoản nhân viên và đặt lại mật khẩu | FR-18 Quản lý tài khoản nhân viên | BF-13 Đăng nhập và quản lý tài khoản nhân viên | StaffAccount (C, R, U), AuthSession (U), AuditLog (C) |

### 8.2 Data entity theo use case (chiều ngược lại)

Dùng để kiểm tra mỗi entity đều có use case tạo, đọc và cập nhật tương ứng.

| Entity | C (tạo) | R (đọc) | U (cập nhật) | D (xóa) |
|---|---|---|---|---|
| StaffAccount | UC-19 | UC-08, UC-10, UC-11, UC-12, UC-19 | UC-08 (bộ đếm đăng nhập, lần đăng nhập), UC-19 | – (chỉ vô hiệu hóa) |
| AuthSession | UC-08 | UC-08 đến UC-19 (kiểm tra phiên mỗi yêu cầu) | UC-08, UC-09, UC-19 (thu hồi phiên) | Tác vụ dọn dẹp phiên hết hạn |
| StoreSetting | Dữ liệu khởi tạo | UC-01, UC-05, UC-06, UC-07, UC-18 | UC-18 | – |
| Category | UC-15 | UC-01 đến UC-05, UC-15, UC-16 | UC-15 | UC-15 |
| Product | UC-16 | UC-01 đến UC-05, UC-14 đến UC-17 | UC-14, UC-16 | UC-16 |
| ProductSize | UC-16 | UC-01 đến UC-05 | UC-16 | UC-16 |
| SugarLevel | Dữ liệu khởi tạo | UC-02 đến UC-05, UC-16 | – | – |
| IceLevel | Dữ liệu khởi tạo | UC-02 đến UC-05, UC-16 | – | – |
| ProductSugarLevel | UC-16 | UC-02 đến UC-05, UC-16 | UC-16 | UC-16 |
| ProductIceLevel | UC-16 | UC-02 đến UC-05, UC-16 | UC-16 | UC-16 |
| Topping | UC-17 | UC-03 đến UC-05, UC-14, UC-16, UC-17 | UC-14, UC-17 | UC-17 |
| ProductTopping | UC-16, UC-17 | UC-03 đến UC-05, UC-16 | – | UC-16, UC-17 |
| CustomerOrder | UC-05 | UC-05 (đếm đơn chưa hoàn thành), UC-06, UC-07, UC-10, UC-13 | UC-07, UC-11, UC-12, UC-13 | – |
| OrderItem | UC-05 | UC-06, UC-10, UC-16 (kiểm tra món đã dùng) | – (không sửa, DC-18) | – |
| OrderItemTopping | UC-05 | UC-06, UC-10, UC-17 (kiểm tra topping đã dùng) | – (không sửa, DC-18) | – |
| OrderStatusHistory | UC-05, UC-07, UC-11, UC-12, UC-13 | UC-06, UC-10 | – | – |
| Payment | UC-12 | UC-06, UC-10, UC-13 | – | – |
| AuditLog | UC-14, UC-16, UC-17, UC-19 | Chưa có use case xem (QE-03) | – | – |
| AiRequestLog | UC-02 | Chưa có use case xem | – | Tác vụ xóa bản ghi quá 30 ngày (DC-21) |
| CheckoutAttempt | UC-05 | UC-05 (chống gửi trùng) | UC-05 (gắn đơn thành công) | Dọn khóa chưa tạo đơn theo GE-14 |
| OrderLookupSession | UC-06 | UC-06, UC-07 | Thu hồi theo chính sách phiên | Dọn phiên hết hạn |

### 8.3 Chức năng PRD theo data entity

| Chức năng (PRD) | Data entities chính |
|---|---|
| FR-01 Xem menu theo danh mục | StoreSetting, Category, Product, ProductSize |
| FR-02 Xem chi tiết món và chọn tùy chọn | Product, ProductSize, SugarLevel, ProductSugarLevel, IceLevel, ProductIceLevel, Topping, ProductTopping |
| FR-03 Giỏ hàng | Không có entity riêng (trình duyệt). Đọc Product, ProductSize, Topping khi làm mới giá |
| FR-04 Đặt hàng | CheckoutAttempt, CustomerOrder, OrderItem, OrderItemTopping, OrderStatusHistory, StoreSetting và cấu hình menu kiểm tra lúc đặt |
| FR-05 Xác nhận đặt thành công | CustomerOrder (`order_code`, `total_amount`) |
| FR-06 Tra cứu đơn | OrderLookupSession, CustomerOrder, OrderItem, OrderItemTopping, OrderStatusHistory, Payment, StoreSetting |
| FR-07 Khách tự hủy đơn | OrderLookupSession, CustomerOrder, OrderStatusHistory |
| FR-08 Gợi ý đồ uống bằng AI | Category, Product, ProductSize, ProductSugarLevel, ProductIceLevel, AiRequestLog |
| FR-09 Đăng nhập và phân quyền | StaffAccount, AuthSession |
| FR-10 Danh sách đơn và chi tiết đơn | CustomerOrder, OrderItem, OrderItemTopping, OrderStatusHistory, Payment |
| FR-11 Cập nhật trạng thái đơn | CustomerOrder, OrderStatusHistory |
| FR-12 Ghi nhận thanh toán tại quầy | Payment, CustomerOrder |
| FR-13 Hủy đơn bởi nội bộ | CustomerOrder, OrderStatusHistory |
| FR-14 Bật/tắt còn hàng | Product, Topping, AuditLog |
| FR-15 Quản lý danh mục và món | Category, Product, ProductSize, AuditLog |
| FR-16 Quản lý tùy chọn món | ProductSize, ProductSugarLevel, ProductIceLevel, Topping, ProductTopping |
| FR-17 Thông tin cửa hàng và giờ mở cửa | StoreSetting |
| FR-18 Quản lý tài khoản nhân viên | StaffAccount, AuthSession, AuditLog |

---

## 9. Giả định và câu hỏi còn mở

### 9.1 Giả định bổ sung (GE)

Các giả định này bổ sung cho G01 đến G21 (PRD), GB-01 đến GB-10 (BizFlows) và GU-01 đến GU-05 (UCD). Chủ dự án cần xác nhận.

| Mã | Giả định | Lý do |
|---|---|---|
| GE-01 | Giỏ hàng không lưu trong cơ sở dữ liệu | Giỏ nằm ở trình duyệt (G05), tránh dữ liệu rác khi khách không đặt |
| GE-02 | Không có entity Khách hàng. Tên và SĐT lưu trực tiếp trong CustomerOrder | Khách không có tài khoản. Số đơn chưa hoàn thành của một SĐT đếm bằng truy vấn (DC-16) |
| GE-03 | Khóa chính nội bộ là `BIGINT` tự tăng. Khách chỉ thấy `order_code` | Mã đơn ngẫu nhiên khó đoán (BR-14), khóa nội bộ gọn cho khóa ngoại |
| GE-04 | Mức đường và mức đá là bảng tra cứu cố định có bảng nối với món, không dùng cột mảng | Truy vấn và ràng buộc rõ ràng hơn. Admin chỉ bật/tắt theo món, không tạo mức mới (G01, QE-06) |
| GE-05 | Tên, giá, nhãn tùy chọn được **sao chép** (bản chụp) vào OrderItem và OrderItemTopping | Bảo toàn đơn cũ khi đổi giá hoặc ẩn món (BR-02) |
| GE-06 | Phiên nội bộ lưu phía máy chủ, gồm phiên giới hạn khi phải đổi mật khẩu. Phiên tra cứu của khách có vòng đời riêng | UC-06, UC-08, UC-09, UC-19 |
| GE-07 | Bộ đếm IP và làm mới theo phiên là dữ liệu tạm, chốt cách lưu ở TDS | Tách hạn mức xác thực khỏi làm mới (NFR-06, GB-04) |
| GE-08 | Tên bảng đơn hàng là `customer_order` | Tránh trùng từ khóa `ORDER` của SQL |
| GE-09 | Lưu trạng thái thanh toán trên đơn cùng bản thu riêng | Dùng cùng giao dịch và kiểm thử xuyên bảng để duy trì DC-13 |
| GE-10 | Khách tự hủy dùng `reason_code = CUSTOMER_REQUEST`, ghi chú lý do là tùy chọn | Thống nhất với danh sách lý do của cửa hàng (GB-07) |
| GE-11 | `total_quantity` được lưu sẵn trong CustomerOrder | Kiểm tra giới hạn 20 ly và hiển thị nhanh, không phải cộng lại |
| GE-12 | AuditLog ghi các thao tác nêu ở NFR-11 (đổi giá, bật/tắt còn hàng, tài khoản). Việc đổi giờ mở cửa và thao tác khác không ghi | Đúng phạm vi PRD, mở rộng được sau |
| GE-13 | Bản chụp của mọi dòng đơn có nhiệt độ cuối cùng `HOT` hoặc `COLD` | Đáp ứng G17 và hiển thị đúng cho nhân viên pha chế |
| GE-14 | Giữ ánh xạ chống trùng cho đơn thành công theo vòng đời đơn. Thời hạn dọn khóa chưa có đơn cần chốt ở TDS | Hỗ trợ gửi lại dù đã đổi giá, hết hàng hoặc đóng cửa |
| GE-15 | Đề xuất tách thời lượng phiên tra cứu khỏi 8 giờ của phiên nội bộ, chưa chốt con số | Cần thống nhất trải nghiệm hết phiên trước khi thiết kế API |

### 9.2 Câu hỏi còn mở (QE)

Các câu hỏi nguồn tiếp tục áp dụng theo trạng thái của từng tài liệu v0.2.

| Mã | Câu hỏi | Ảnh hưởng đến dữ liệu |
|---|---|---|
| QE-01 | Có dùng tên bảng và cột tiếng Anh `snake_case` như trong tài liệu này không? | Quy ước đặt tên trong TDS |
| QE-02 | Ảnh món lưu ở đâu (hệ thống tệp của server, dịch vụ lưu trữ đám mây) (PRD Q03)? | Cột `product.image_path` lưu đường dẫn hay địa chỉ URL |
| QE-03 | Admin có cần xem nhật ký thao tác trên giao diện không (UCD Q-U02)? | Cần thêm use case xem AuditLog nếu có |
| QE-04 | Ghi chú riêng cho tranh chấp nằm ngoài demo. Chi tiết hủy đã có trong ENT-13 và ENT-16 | Nếu mở rộng sau demo, thiết kế dữ liệu và quyền xem riêng |
| QE-05 | Hoàn tác thu tiền nằm ngoài demo theo PRD §6.3 | Nếu mở rộng, thiết kế đối soát trước khi đổi vòng đời Payment |
| QE-06 | Admin có cần tự thêm mức đường hoặc mức đá mới ngoài danh mục chuẩn không? | Cần use case quản lý SugarLevel, IceLevel |
| QE-07 | Có hiển thị thời gian chuẩn bị dự kiến cho khách (BizFlows Q-B04)? | Thêm cột thời điểm dự kiến sẵn sàng vào CustomerOrder |
| QE-08 | Thời hạn lưu tên và SĐT khách (PRD Q08) là bao lâu, khi hết hạn xóa hay ẩn danh? | Chốt cùng vòng đời đơn, phiên tra cứu và khóa chống trùng trước khi dùng dữ liệu khách thật |
| QE-09 | Thời lượng phiên tra cứu và thời hạn dọn khóa chưa tạo đơn là bao lâu? | TDS cần quy tắc hết hạn cho ENT-20 và ENT-21 |

### 9.3 Kiểm thử toàn vẹn trước khi chốt TDS

| Ca | Kỳ vọng |
|---|---|
| Thu tiền và hủy đồng thời trên cùng đơn | Chỉ một thay đổi hợp lệ được commit. Không có đơn hủy kèm bản thu. Một lỗi lưu bản thu hoặc lịch sử hoàn tác thay đổi liên quan (DC-09, DC-13) |
| Tạo hai đơn khác khóa khi đã có 2 đơn mở | Nếu `0` và `+84` cùng biểu diễn một số thì chỉ thêm một đơn (DC-16) |
| Gửi lại sau lỗi mạng | Dữ liệu giống với khóa thành công trả đúng bản chụp đã lưu. Dữ liệu khác với cùng khóa bị từ chối, không trả nội dung đơn cũ (DC-08) |
| Đổi mặc định và xóa topping | Không lưu món đang cấu hình thiếu mặc định bắt buộc. Topping đang gắn món hoặc từng có đơn không xóa cứng được (DC-03, DC-04, DC-22) |
| Phiên và dữ liệu nhạy cảm | Phiên đơn A không đọc/hủy đơn B. Phiên nhân viên cũ mất quyền sau đặt lại. Bản ghi AI và nhật ký không chứa dữ liệu ngoài danh sách cho phép (DC-19, DC-21, DC-23, DC-24) |
