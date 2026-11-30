# DrinkHub — Đặc tả luồng nghiệp vụ chính (Business Flows)

| Mục | Nội dung |
|---|---|
| Phiên bản | 0.2 (dự thảo để duyệt) |
| Ngày | 30/11/2026 |
| Chủ dự án | Hung |
| Nguồn gốc | `DrinkHub_PRD.md` v0.2 (mã tham chiếu FR, BR, AI, NFR, G lấy từ PRD) |
| Đối tượng đọc | BA, lập trình viên, người viết test case |
| Phạm vi | Các luồng nghiệp vụ của MVP: một cửa hàng, đặt online, lấy tại quầy, thanh toán tiền mặt, có gợi ý AI |

---

## 1. Quy ước

### 1.1 Tác nhân

| Mã | Tác nhân | Ghi chú |
|---|---|---|
| KH | Khách | Không cần tài khoản |
| NV | Nhân viên | Đăng nhập khu vực quản lý |
| AD | Chủ cửa hàng (Admin) | Có mọi quyền của NV |
| HT | Hệ thống DrinkHub | Gồm giao diện web và API |
| AI | Dịch vụ AI bên ngoài | Chỉ dùng cho luồng BF-02 |

### 1.2 Thuật ngữ

| Thuật ngữ | Định nghĩa |
|---|---|
| Đơn chưa hoàn thành | Đơn đang ở **Mới**, **Đã xác nhận**, **Đang pha chế** hoặc **Sẵn sàng nhận** |
| Trạng thái cuối | **Hoàn thành** hoặc **Đã hủy**. Không chuyển tiếp, không lùi (G08) |
| Dòng đơn | Một món kèm size, đường, đá, topping, ghi chú, số lượng |
| Bản chụp (snapshot) | Bản sao tên món, tùy chọn, đơn giá lưu cùng đơn tại thời điểm đặt (BR-02) |
| Trong giờ mở cửa | Thời điểm kiểm tra cuối ở server theo Asia/Ho_Chi_Minh từ giờ mở, trước giờ đóng (BR-09) |
| Báo giá | Giá của từng dòng theo size và từng topping, số lượng, thành tiền và tổng tiền của giỏ |
| Phiên tra cứu | Phiên có thời hạn, chỉ có quyền xem và yêu cầu hủy một đơn đã xác thực đúng mã đơn và SĐT |

### 1.3 Cách đọc

- Mỗi luồng có mã `BF-xx`. Bước ghi theo bảng **Bước / Tác nhân / Hành động / Phản hồi của hệ thống**.
- Ngoại lệ ghi `BF-xx-Ey`, luồng thay thế ghi `BF-xx-Ay`.
- Thông điệp hiển thị cho người dùng nằm ở mục 7 (`MSG-xx`).
- Giả định bổ sung của tài liệu này ghi `GB-xx`, liệt kê ở mục 8.
- Các quy tắc mới hoặc sửa trong v0.2 là đề xuất để duyệt. Phạm vi P0 theo PRD giữ nguyên.

---

## 2. Tổng quan các luồng

### 2.1 Danh mục luồng

| Mã | Luồng | Tác nhân chính | Kích hoạt | Tham chiếu PRD |
|---|---|---|---|---|
| BF-01 | Xem menu | KH | Mở trang DrinkHub | FR-01, BR-06, BR-09 |
| BF-02 | Gợi ý đồ uống bằng AI | KH, AI | Khách gửi mô tả nhu cầu | FR-08, AI-01…AI-12 |
| BF-03 | Chọn món và quản lý giỏ hàng | KH | Khách chạm vào món | FR-02, FR-03, BR-01…BR-05, BR-10 |
| BF-04 | Đặt hàng | KH | Khách bấm **Đặt hàng** | FR-04, FR-05, BR-02, BR-03, BR-07, BR-09…BR-14 |
| BF-05 | Tra cứu đơn | KH | Khách nhập mã đơn + SĐT | FR-06 |
| BF-06 | Khách hủy đơn | KH | Khách bấm **Hủy đơn** | FR-07, 6.3 |
| BF-07 | Xử lý đơn tại cửa hàng | NV, AD | Có đơn **Mới** | FR-10, FR-11, 6.2 |
| BF-08 | Giao đơn, thu tiền và hoàn thành | NV, AD | Đơn **Sẵn sàng nhận**, khách đến quầy | FR-11, FR-12, BR-08 |
| BF-09 | Hủy đơn bởi cửa hàng | NV, AD | Nhân viên chọn **Hủy** | FR-13, 6.3 |
| BF-10 | Bật/tắt còn hàng | NV, AD | Món hoặc topping hết/có lại | FR-14, BR-06, BR-07 |
| BF-11 | Quản lý menu | AD | Admin chỉnh menu | FR-15, FR-16, BR-01, BR-04, BR-05 |
| BF-12 | Cài đặt cửa hàng và giờ mở cửa | AD | Admin đổi thông tin | FR-17, BR-09 |
| BF-13 | Đăng nhập và quản lý tài khoản nhân viên | NV, AD | Truy cập khu vực quản lý | FR-09, FR-18 |

### 2.2 Luồng tổng thể từ xem menu đến hoàn thành đơn

```mermaid
sequenceDiagram
    actor KH as Khách
    participant HT as DrinkHub
    actor NV as Nhân viên

    KH->>HT: Xem menu (BF-01)
    opt Cần gợi ý
        KH->>HT: Mô tả nhu cầu (BF-02)
        HT-->>KH: Tối đa 3 món gợi ý
    end
    KH->>HT: Chọn tùy chọn và xác nhận thêm vào giỏ (BF-03)
    KH->>HT: Gửi yêu cầu đặt kèm báo giá và khóa chống trùng (BF-04)
    HT->>HT: Kiểm tra giá từng dòng, điều kiện bán, giờ nhận đơn và hạn mức
    HT-->>KH: Mã đơn, số tiền và hướng dẫn nhận
    HT-->>NV: Đơn Mới xuất hiện, được làm nổi bật
    NV->>HT: Xác nhận, Đang pha chế, Sẵn sàng nhận (BF-07)
    KH->>HT: Xác thực mã đơn và SĐT (BF-05)
    HT-->>KH: Trạng thái đơn qua phiên tra cứu
    KH->>NV: Đến quầy, đọc mã đơn
    NV->>HT: Xác nhận mã đơn và số tiền đã thu (BF-08)
    HT-->>NV: Sẵn sàng nhận, Đã thanh toán
    NV->>HT: Hoàn thành sau khi giao đồ (BF-08)
```

### 2.3 Vòng đời trạng thái đơn

Sơ đồ thể hiện hai tổ hợp thanh toán của cùng trạng thái đơn **Sẵn sàng nhận**.

```mermaid
stateDiagram-v2
    direction LR
    state "Mới" as Moi
    state "Đã xác nhận" as XacNhan
    state "Đang pha chế" as PhaChe
    state "Sẵn sàng nhận / Chưa thanh toán" as SanSangChuaThu
    state "Sẵn sàng nhận / Đã thanh toán" as SanSangDaThu
    state "Hoàn thành" as HoanThanh
    state "Đã hủy" as DaHuy

    [*] --> Moi: Khách đặt hàng
    Moi --> XacNhan: NV/AD xác nhận
    XacNhan --> PhaChe: NV/AD bắt đầu pha
    PhaChe --> SanSangChuaThu: NV/AD pha xong
    SanSangChuaThu --> SanSangDaThu: NV/AD ghi nhận đã thu tiền
    SanSangDaThu --> HoanThanh: NV/AD hoàn thành
    Moi --> DaHuy: KH có phiên tra cứu hoặc NV/AD hủy
    XacNhan --> DaHuy: NV/AD hủy
    PhaChe --> DaHuy: NV/AD hủy
    SanSangChuaThu --> DaHuy: NV/AD hủy
    HoanThanh --> [*]
    DaHuy --> [*]
```

---

## 3. Luồng phía khách

### BF-01 — Xem menu

| Mục | Nội dung |
|---|---|
| Mục tiêu | Khách thấy menu, giá, tình trạng còn/hết và biết cửa hàng đang mở hay đóng |
| Tác nhân | KH, HT |
| Kích hoạt | Khách mở trang chủ DrinkHub |
| Tiền điều kiện | Không có |
| Hậu điều kiện | Không thay đổi dữ liệu |

**Luồng chính**

| Bước | Tác nhân | Hành động | Phản hồi của hệ thống |
|---|---|---|---|
| 1 | KH | Mở hoặc tải lại trang DrinkHub | HT tải thông tin cửa hàng (tên, địa chỉ, giờ mở/đóng, SĐT) và menu |
| 2 | HT | Xác định trạng thái mở/đóng | Hiển thị giờ nhận đơn và trạng thái theo BF-12 |
| 3 | HT | Hiển thị thanh danh mục, ô gợi ý AI, danh sách món theo danh mục | Mỗi thẻ món có ảnh, tên, mô tả ngắn, giá ("từ …" nếu nhiều size), nhãn Nóng/Lạnh |
| 4 | KH | Chọn một danh mục | Danh sách lọc theo danh mục, không tải lại cả trang |
| 5 | HT | Món đang tắt còn hàng | Thẻ có nhãn **Hết hàng**, nút thêm bị vô hiệu hóa |
| 6 | KH | Chạm vào món hoặc nút thêm | Tải lại tùy chọn và tình trạng còn hàng khi mở bảng chọn BF-03 |

**Luồng thay thế và ngoại lệ**

| Mã | Điều kiện | Xử lý |
|---|---|---|
| BF-01-A1 | Danh mục không có món hiển thị | Ẩn danh mục đó khỏi thanh danh mục |
| BF-01-E1 | Menu chưa có món nào | Hiển thị thông báo "Menu đang được cập nhật" |
| BF-01-E2 | Lỗi tải menu | Hiển thị lỗi và nút **Thử lại** |
| BF-01-E3 | Ngoài giờ nhận đơn | Vẫn xem menu và dùng giỏ, nút **Đặt hàng** bị khóa (BF-04) |

Danh mục ẩn làm toàn bộ món thuộc danh mục biến khỏi menu. Món đang hiển thị và được đánh dấu hết hàng vẫn xuất hiện với nhãn **Hết hàng** (BR-06).

---

### BF-02 — Gợi ý đồ uống bằng AI

| Mục | Nội dung |
|---|---|
| Mục tiêu | Giúp khách chọn món theo khẩu vị và ngân sách từ menu có sẵn |
| Tác nhân | KH, HT, AI |
| Kích hoạt | Khách nhập mô tả vào ô gợi ý và gửi |
| Tiền điều kiện | Khách có thể xem menu |
| Hậu điều kiện | Không tạo đơn. Ghi nhật ký AI theo AI-10 |

**Luồng chính**

| Bước | Tác nhân | Hành động | Phản hồi của hệ thống |
|---|---|---|---|
| 1 | KH | Nhập mô tả, ví dụ "đồ uống lạnh, ít ngọt, không cà phê, dưới 50.000đ" | Ô nhập đếm ký tự, tối đa 300 |
| 2 | KH | Bấm **Gợi ý** | Hiển thị trạng thái đang xử lý. Ngân sách 8 giây tính từ lúc gửi đến khi giao diện hiển thị kết quả hoặc thông báo |
| 3 | HT | Kiểm tra đầu vào, giới hạn lượt gọi, nội dung và dữ liệu nhạy cảm | Làm sạch dữ liệu trước khi gửi ra ngoài. Nếu phần còn lại không thể dùng hoặc không thể làm sạch an toàn, yêu cầu diễn đạt lại (BF-02-E8) |
| 4 | HT | Lấy danh sách biến thể có thể bán: danh mục và món đang hiển thị, món còn hàng và đủ thuộc tính AI | Không có ứng viên thì xử lý theo BF-02-E9 |
| 5 | HT, AI | Trích xuất tiêu chí có cấu trúc: ngân sách, size, đường, đá, cà phê, nhiệt độ, sữa | Dịch vụ ngoài chỉ nhận mô tả đã làm sạch và metadata menu cần thiết. Hệ thống kiểm tra cấu trúc tiêu chí |
| 6 | HT | **Lọc cứng** theo tiêu chí bằng dữ liệu hiện hành (AI-02, AI-03, AI-04) | Chỉ giữ biến thể hỗ trợ size, mức đường, đá và nhiệt độ yêu cầu. Ngân sách so với giá size đề xuất. Với "ít ngọt", chọn mức đường thấp nhất được phép trong nhóm ≤ 50%. Loại món không có mức phù hợp |
| 7 | HT, AI | Xếp hạng, chọn tối đa 3 món và soạn lý do ngắn | Kết quả có cấu trúc |
| 8 | HT | Kiểm tra lại từng kết quả với dữ liệu hiện hành (AI-05) | Kiểm tra món và danh mục, còn hàng, giá size và tổ hợp size/đường/đá/nhiệt độ. Loại phần sai, dùng tên và giá từ DrinkHub |
| 9 | HT | Trả kết quả | Hiển thị ảnh, tên, biến thể được đề xuất, giá, lý do ngắn và nút **Chọn món** |
| 10 | KH | Bấm **Chọn món** | Mở BF-03 với biến thể hợp lệ được chọn sẵn. Khách có thể chọn topping thủ công rồi xác nhận **Thêm vào giỏ** |

Trình tự dùng AI trong bước 5–8 và số lần gọi là quyết định thiết kế kỹ thuật. Các lần gọi và bước kiểm tra dùng chung giới hạn 8 giây đầu cuối. Chỉ gửi metadata menu phục vụ gợi ý và mô tả đã làm sạch. Nhật ký lưu dữ liệu theo AI-10, không lưu thông tin nhận dạng trong mô tả gốc. Nếu yêu cầu có tiêu chí dị ứng hoặc kiêng cữ, giải thích giới hạn và hướng dẫn hỏi cửa hàng. Không trả gợi ý cho yêu cầu đó, kể cả khi có thêm tiêu chí được hỗ trợ. "Không sữa" dùng được như bộ lọc khẩu vị dựa trên thuộc tính menu. Nếu khách yêu cầu chọn topping, hướng dẫn chọn thủ công ở BF-03. Giá gợi ý áp dụng cho biến thể chưa có topping.

```mermaid
flowchart TD
    A["Khách gửi mô tả"] --> B{"Đầu vào hợp lệ và<br/>chưa vượt giới hạn?"}
    B -- "Không" --> B1["MSG-13 hoặc báo lỗi nhập"]
    B -- "Có" --> C["Kiểm tra nội dung, làm sạch dữ liệu"]
    C -- "Ngoài phạm vi, dị ứng hoặc cần diễn đạt lại" --> C1["MSG-14 hoặc MSG-24"]
    C -- "Hợp lệ" --> D{"Có biến thể đang bán?"}
    D -- "Không" --> D1["MSG-25 + Xem menu"]
    D -- "Có" --> E["Trích tiêu chí và lọc bằng dữ liệu thật"]
    E -- "Không biến thể thỏa yêu cầu" --> E1["MSG-11 + Xem menu"]
    E -- "Có biến thể phù hợp" --> F["Xếp hạng và kiểm tra từng biến thể"]
    F -- "Lỗi, quá 8 giây hoặc tất cả gợi ý sai" --> F1["MSG-12 + Xem menu"]
    F -- "Có gợi ý hợp lệ" --> G["Chỉ hiển thị tối đa 3 món hợp lệ"]
    G --> H["Chọn món, cấu hình, xác nhận thêm vào giỏ (BF-03)"]
```

**Ngoại lệ**

| Mã | Điều kiện | Xử lý |
|---|---|---|
| BF-02-E1 | Mô tả rỗng hoặc dài hơn 300 ký tự | Chặn gửi, báo lỗi cạnh ô nhập, không gọi AI |
| BF-02-E2 | Vượt 5 lượt/phút hoặc 30 lượt/ngày mỗi IP (AI-09) | MSG-13, không gọi AI |
| BF-02-E3 | Mô tả không liên quan đồ uống, cố ra lệnh cho hệ thống, chỉ có yêu cầu ngoài phạm vi hoặc có tiêu chí dị ứng/kiêng cữ (AI-08) | MSG-14 và hướng dẫn theo loại yêu cầu. Với topping, hướng dẫn chọn trong bảng tùy chọn. Với dị ứng hoặc kiêng cữ, giải thích và trả hướng dẫn liên hệ cửa hàng, không trả gợi ý kể cả khi yêu cầu còn có tiêu chí được hỗ trợ |
| BF-02-E4 | Có ứng viên đang bán nhưng không biến thể nào thỏa tiêu chí (AI-06) | MSG-11 giải thích tiêu chí khó đáp ứng bằng dữ liệu menu và có nút **Xem menu** |
| BF-02-E5 | Lỗi dịch vụ hoặc hết ngân sách 8 giây đầu cuối (AI-07) | MSG-12 và nút **Xem menu**. Giỏ, menu và đặt hàng hoạt động bình thường |
| BF-02-E6 | Gợi ý sai cấu trúc, giá hoặc biến thể không hợp lệ tại bước kiểm tra cuối (AI-05) | Bỏ riêng các gợi ý sai và hiển thị phần hợp lệ. Nếu tất cả gợi ý sai, dùng MSG-12 và nút **Xem menu** |
| BF-02-E7 | Món gợi ý vừa hết, bị ẩn hoặc biến thể vừa đổi khi khách bấm **Chọn món** | Tải lại tình trạng và tùy chọn. Báo MSG-02 nếu hết hàng hoặc MSG-23 nếu cấu hình không còn bán. Chỉ thêm sau khi khách xác nhận cấu hình hợp lệ |
| BF-02-E8 | Chứa dữ liệu nhạy cảm và không thể làm sạch an toàn hoặc không còn mô tả cần thiết sau khi làm sạch | MSG-24. Không gửi nội dung ra ngoài và không lưu mô tả gốc trong nhật ký AI |
| BF-02-E9 | Không có biến thể ứng viên đủ điều kiện bán và gợi ý | MSG-25, có nút **Xem menu**. Không gọi AI |

---

### BF-03 — Chọn món và quản lý giỏ hàng

| Mục | Nội dung |
|---|---|
| Mục tiêu | Khách cấu hình món, thêm vào giỏ và kiểm tra trước khi đặt |
| Tác nhân | KH, HT |
| Kích hoạt | Khách chạm vào món từ menu hoặc từ gợi ý AI |
| Tiền điều kiện | Món và danh mục đang hiển thị, món còn hàng |
| Hậu điều kiện | Giỏ trong trình duyệt được cập nhật (G05) |

**Luồng chính khi chọn món**

| Bước | Tác nhân | Hành động | Phản hồi của hệ thống |
|---|---|---|---|
| 1 | KH | Chạm vào món | Tải lại tình trạng và mở bảng chọn |
| 2 | HT | Hiển thị size, đường, đá, topping, số lượng, ghi chú | Chọn sẵn giá trị mặc định hợp lệ hoặc lựa chọn gợi ý hợp lệ. Tên và giá lấy từ menu hiện hành (BR-05) |
| 3 | KH | Đổi size | Giá cập nhật theo size (BR-01) |
| 4 | KH | Chọn mức đường, mức đá, nhiệt độ (món "Cả hai") | Mức đá chỉ áp dụng cho biến thể Lạnh. Giá không đổi (BR-01, G17) |
| 5 | KH | Chọn topping | Topping đã ngừng bán không hiển thị. Topping đang gắn với món, còn hiển thị nhưng hết hàng thì không chọn được |
| 6 | KH | Nhập số lượng (1–10) và ghi chú (tùy chọn) | Thành tiền dòng = (giá size + tổng giá topping) × số lượng (BR-02) |
| 7 | KH | Bấm **Thêm vào giỏ** | Gộp theo cấu hình chuẩn hóa, kiểm tra giới hạn của kết quả rồi cập nhật giỏ nếu hợp lệ |

**Luồng chính khi quản lý giỏ hàng**

| Bước | Tác nhân | Hành động | Phản hồi của hệ thống |
|---|---|---|---|
| 1 | KH | Mở giỏ hàng | HT làm mới giá, tùy chọn và tình trạng còn hàng (GB-05), đánh dấu dòng bị ảnh hưởng |
| 2 | KH | Đổi số lượng, xóa dòng, sửa tùy chọn | Gộp nếu cấu hình sau khi sửa trùng với dòng khác. Kiểm tra giới hạn sau gộp rồi cập nhật thành tiền và tổng số ly |
| 3 | KH | Bấm **Tiếp tục** | Sang BF-04. Khách xem báo giá từng dòng và tổng trước khi gửi đơn |

**Quy tắc gộp dòng**

Dòng cùng món, size, đường, đá, nhiệt độ, tập topping và ghi chú có cùng cấu hình dù thứ tự topping khác nhau. Áp dụng khi thêm, sửa và khi server chuẩn hóa giỏ để đặt. Sau gộp, mỗi dòng tối đa 10 ly và cả đơn tối đa 20 ly. Nếu thay đổi vượt giới hạn, giữ giỏ trước thao tác và báo lỗi.

**Ngoại lệ**

| Mã | Điều kiện | Xử lý |
|---|---|---|
| BF-03-E1 | Số lượng dòng vượt 10 sau khi gộp | MSG-06, giữ giỏ trước thao tác |
| BF-03-E2 | Tổng số ly vượt 20 | MSG-07, giữ giỏ trước thao tác |
| BF-03-E3 | Dòng trong giỏ không còn bán hoặc đã hết | Đánh dấu toàn bộ dòng liên quan, yêu cầu sửa hoặc xóa. Dùng MSG-02 nếu hết hoặc MSG-23 nếu không còn bán |
| BF-03-E4 | Giá trong giỏ khác giá hiện tại | Cập nhật giá hiển thị và đánh dấu dòng đổi giá. Khi đặt, khách xác nhận báo giá đang hiển thị. Nếu giá đổi sau lần xác nhận đó, áp dụng BF-04-A1 |
| BF-03-E5 | Giỏ lưu trong trình duyệt quá 24 giờ (GB-06) hoặc dữ liệu giỏ hỏng | Làm trống giỏ, thông báo giỏ đã hết hạn hoặc không đọc được |
| BF-03-E6 | Không tải lại được menu để làm mới giá | Vẫn cho xem giỏ, việc kiểm tra bắt buộc diễn ra ở BF-04 |

---

### BF-04 — Đặt hàng

| Mục | Nội dung |
|---|---|
| Mục tiêu | Tạo đơn lấy tại quầy từ giỏ đã được khách xác nhận giá |
| Tác nhân | KH, HT |
| Kích hoạt | Khách bấm **Đặt hàng** |
| Tiền điều kiện | Giỏ không rỗng. Yêu cầu tạo mới chỉ được nhận trong giờ nhận đơn |
| Hậu điều kiện | Đơn **Mới**, thanh toán **Chưa thanh toán**, có lịch sử đầu tiên. Giỏ được làm trống sau khi nhận kết quả thành công |

**Luồng chính**

| Bước | Tác nhân | Hành động | Phản hồi của hệ thống |
|---|---|---|---|
| 1 | KH | Nhập tên, SĐT, ghi chú đơn và xem báo giá từng dòng | Hiển thị giá size, giá từng topping, số lượng, thành tiền dòng, tổng tiền và hướng dẫn nhận tại quầy |
| 2 | KH | Bấm **Đặt hàng** | Xác nhận báo giá đang xem, gửi dữ liệu đơn và khóa chống trùng. Giữ khóa khi gửi lại cùng dữ liệu do mất phản hồi |
| 3 | HT | Kiểm tra khóa và dữ liệu gắn với khóa | Nếu đã thành công với cùng dữ liệu, trả kết quả cũ trước các kiểm tra có thể thay đổi. Dữ liệu khác với cùng khóa bị từ chối (BF-04-E7) |
| 4 | HT | Chuẩn hóa tên, SĐT và giỏ | Kiểm tra trường nhập, giỏ không rỗng, gộp dòng trùng cấu hình và kiểm tra giới hạn 10/20 ly (BF-03, BR-12) |
| 5 | HT | Kiểm tra điều kiện bán | Danh mục và món đang hiển thị, size và tùy chọn hợp lệ, topping đang hiển thị, còn gắn với món (X-11). Trả toàn bộ dòng lỗi |
| 6 | HT | Kiểm tra còn hàng | Món và mọi topping đang còn hàng. Báo tất cả dòng bị ảnh hưởng nếu không hợp lệ |
| 7 | HT | Tính lại giá và đối chiếu báo giá đã xác nhận | So sánh giá size và giá từng topping ở từng dòng, số lượng, thành tiền và tổng tiền. Có chênh lệch thì xử lý theo BF-04-A1, kể cả khi tổng không đổi |
| 8 | HT | Kiểm tra cuối ở server và tạo nếu hợp lệ | Xác nhận lại điều kiện bán, giá và giờ nhận đơn trong khung từ giờ mở đến trước giờ đóng. Kiểm tra giới hạn ba đơn đang xử lý và tạo đơn nguyên tử theo SĐT đã chuẩn hóa |
| 9 | HT | Cam kết giao dịch | Lưu đơn, dòng, topping, bản chụp giá và tên, mã đơn duy nhất, hạn nhận, lịch sử sang **Mới** và kết quả gắn với khóa trong cùng giao dịch |
| 10 | HT | Trả kết quả thành công | Hiển thị mã đơn (có nút sao chép), tóm tắt, tổng tiền, tên và địa chỉ cửa hàng, số liên hệ, mốc muộn nhất và cách nhận tại quầy. Có liên kết tra cứu đơn |
| 11 | HT | Làm trống giỏ | Chỉ làm trống khi nhận kết quả thành công. Đơn mới xuất hiện theo mục tiêu cập nhật BF-07 |

Server xử lý đồng thời các yêu cầu cùng khóa để chỉ có một giao dịch tạo đơn thành công. Các cập nhật giá, tình trạng bán hoặc giờ mở cửa có hiệu lực trước lần kiểm tra cuối được áp dụng vào quyết định tạo đơn. Yêu cầu thất bại khi kiểm tra không tạo đơn và giữ giỏ để khách sửa.

```mermaid
flowchart TD
    S["Khách xác nhận báo giá và bấm Đặt hàng"] --> I{"Khóa chống trùng<br/>đã có kết quả?"}
    I -- "Cùng dữ liệu và đã lưu" --> OK["Trả mã đơn, tổng tiền và hướng dẫn nhận"]
    I -- "Khác dữ liệu" --> IX["MSG-22"]
    I -- "Yêu cầu mới" --> C2["Chuẩn hóa SĐT, gộp dòng và kiểm tra số ly"]
    C2 -- "Sai" --> E2["Báo lỗi cạnh trường"]
    C2 -- "Hợp lệ" --> C3{"Cấu hình được bán<br/>và còn hàng?"}
    C3 -- "Không" --> E4["Đánh dấu toàn bộ dòng lỗi"]
    C3 -- "Có" --> C4{"Giá từng dòng và thành phần<br/>khớp báo giá đã xác nhận?"}
    C4 -- "Không" --> A1["Hiển thị báo giá mới MSG-03"]
    A1 --> N["Khách xác nhận báo giá mới, dùng khóa mới"]
    N --> I
    C4 -- "Có" --> T["Kiểm tra cuối, áp dụng giờ nhận đơn<br/>và giới hạn 3 đơn theo SĐT"]
    T -- "Không hợp lệ" --> E6["Trả lỗi và giữ giỏ"]
    T -- "Hợp lệ" --> W["Lưu đơn, lịch sử và kết quả theo khóa trong cùng giao dịch"]
    W --> OK
```

**Luồng thay thế**

| Mã | Điều kiện | Xử lý |
|---|---|---|
| BF-04-A1 | Giá của một thành phần trong báo giá đã xác nhận thay đổi (FR-04 AC3) | Không tạo đơn. Trả báo giá mới, đánh dấu các dòng thay đổi, dùng MSG-03. Khi khách xác nhận báo giá mới, gửi yêu cầu mới với khóa mới và kiểm tra lại từ bước 3. Lặp nếu giá lại thay đổi |

**Ngoại lệ**

| Mã | Điều kiện | Xử lý |
|---|---|---|
| BF-04-E1 | Ngoài giờ nhận đơn ở bước kiểm tra cuối | Từ chối yêu cầu tạo mới qua giao diện và API. MSG-01, giữ giỏ (FR-04 AC4) |
| BF-04-E2 | Tên trống hoặc không đủ 2–50 ký tự | MSG-05, đánh dấu trường |
| BF-04-E3 | SĐT sai định dạng, giỏ rỗng hoặc vượt giới hạn ly | Đánh dấu trường/dòng lỗi. Dùng MSG-04, MSG-06 hoặc MSG-07 nếu phù hợp |
| BF-04-E4 | Danh mục hoặc món bị ẩn, cấu hình không tồn tại, hoặc topping bị ẩn hay đã gỡ khỏi món | Đánh dấu mọi dòng bị ảnh hưởng, yêu cầu sửa hoặc xóa (MSG-23) |
| BF-04-E5 | Món hoặc topping hết hàng | Không tạo đơn. Trả toàn bộ dòng bị ảnh hưởng, đánh dấu từng dòng (MSG-02) |
| BF-04-E6 | SĐT đã có 3 đơn đang xử lý | MSG-08 kèm SĐT cửa hàng. Các trạng thái được tính là **Mới**, **Đã xác nhận**, **Đang pha chế**, **Sẵn sàng nhận** |
| BF-04-E7 | Yêu cầu cùng khóa gửi lại | Với cùng dữ liệu, nếu đã thành công thì trả lại đúng đơn cũ dù giờ, giá, tình trạng món hoặc hạn mức đã đổi. Cùng khóa với dữ liệu khác bị từ chối (MSG-22) |
| BF-04-E8 | Lỗi ghi dữ liệu trước khi cam kết | Hoàn tác giao dịch, giữ giỏ, cho gửi lại cùng khóa nếu dữ liệu giữ nguyên |
| BF-04-E9 | Trùng mã đơn khi sinh | Sinh lại mã, thử lại hữu hạn trước khi báo lỗi |
| BF-04-E10 | Yêu cầu tạo mới vượt giới hạn IP (GB-04) | MSG-20 |

---

### BF-05 — Tra cứu đơn

| Mục | Nội dung |
|---|---|
| Mục tiêu | Khách theo dõi trạng thái và nội dung đơn |
| Tác nhân | KH, HT |
| Kích hoạt | Khách vào trang tra cứu từ trang đặt thành công hoặc từ menu |
| Tiền điều kiện | Khách biết mã đơn và SĐT đã dùng khi đặt, hoặc đang có phiên tra cứu hợp lệ của đơn |
| Hậu điều kiện | Có phiên tra cứu của đúng đơn sau khi xác thực. Không đổi dữ liệu đơn |

**Luồng chính**

| Bước | Tác nhân | Hành động | Phản hồi của hệ thống |
|---|---|---|---|
| 1 | KH | Nhập mã đơn và SĐT | Chuẩn hóa mã đơn (bỏ khoảng trắng thừa, không phân biệt hoa/thường) và SĐT (BR-12) |
| 2 | HT | Đối chiếu cả hai trường trong hạn mức xác thực | Nếu khớp, cấp phiên tra cứu có thời hạn, gắn đúng một đơn |
| 3 | HT | Hiển thị đơn qua phiên tra cứu | Trạng thái, các mốc thời gian, từng dòng và tùy chọn, tổng tiền, trạng thái thanh toán, tên và địa chỉ cửa hàng, hạn nhận và SĐT liên hệ |
| 4 | HT | Làm mới đơn đang xử lý bằng phiên hợp lệ | Khi trang đang hiển thị, truy vấn mỗi 12 giây để hướng đến tối đa 15 giây từ lúc cập nhật đến khi hiển thị trong kịch bản demo (G09). Làm mới ngay khi quay lại trang, dừng khi đơn ở trạng thái cuối |
| 5 | HT | Đơn **Sẵn sàng nhận** | Hiển thị mốc muộn nhất giao tại quầy và mốc cửa hàng có thể hủy thủ công vì không đến, tính từ lúc sẵn sàng nếu đơn vẫn chưa thanh toán. Hướng dẫn đọc mã, trả tiền tại quầy và liên hệ cửa hàng nếu đến muộn |
| 6 | HT | Đơn **Đã hủy** | Hiển thị nhãn lý do hủy công khai nếu cửa hàng hủy. Lý do **Khác** hiển thị thông báo chung **Cửa hàng đã hủy đơn**. Chi tiết nội bộ và lý do khách nhập không xuất hiện trong dữ liệu trả về khách |

**Ngoại lệ**

| Mã | Điều kiện | Xử lý |
|---|---|---|
| BF-05-E1 | Sai mã hoặc sai SĐT | Cùng MSG-09, không tiết lộ trường nào sai |
| BF-05-E2 | Vượt 10 lượt xác thực mã đơn + SĐT/phút/IP | MSG-20. Làm mới trạng thái có hạn mức riêng và được xác thực theo phiên |
| BF-05-E3 | Mất kết nối khi tự làm mới | Giữ thông tin lần cuối, ghi thời điểm cập nhật, tự thử lại với khoảng chờ tăng dần |
| BF-05-E4 | Phiên tra cứu hết hạn, không hợp lệ hoặc không thuộc đơn | Không trả dữ liệu. Yêu cầu xác thực lại đúng mã đơn và SĐT (MSG-26) |

Khách không sửa nội dung đơn. Nếu đơn còn **Mới**, khách có thể gửi yêu cầu hủy qua chính phiên tra cứu đó (BF-06).

---

### BF-06 — Khách hủy đơn

| Mục | Nội dung |
|---|---|
| Mục tiêu | Khách tự hủy đơn khi cửa hàng chưa xác nhận |
| Tác nhân | KH, HT |
| Kích hoạt | Khách bấm **Hủy đơn** trên trang tra cứu |
| Tiền điều kiện | Có phiên tra cứu hợp lệ của chính đơn. Đơn đang ở **Mới** |
| Hậu điều kiện | Đơn **Đã hủy**, lưu lịch sử gồm người hủy, thời điểm và lý do nếu khách nhập |

**Luồng chính**

| Bước | Tác nhân | Hành động | Phản hồi của hệ thống |
|---|---|---|---|
| 1 | KH | Mở đơn qua phiên tra cứu và bấm **Hủy đơn** | Hiển thị hộp xác nhận, có lý do tùy chọn |
| 2 | KH | Xác nhận hủy | Server kiểm tra phiên và phạm vi đơn. Kiểm tra đơn còn **Mới** và **Chưa thanh toán** ngay trong thao tác cập nhật nguyên tử |
| 3 | HT | Đổi sang **Đã hủy** và ghi lịch sử trong cùng giao dịch | Trả trạng thái **Đã hủy** |
| 4 | HT | Cập nhật danh sách và hạn mức | Đơn đã hủy không còn tính vào giới hạn ba đơn. Trang khách dừng tự làm mới |

**Ngoại lệ**

| Mã | Điều kiện | Xử lý |
|---|---|---|
| BF-06-E1 | Đơn từ **Đã xác nhận** đến **Sẵn sàng nhận** | Không hiển thị nút hủy. MSG-10 kèm SĐT cửa hàng |
| BF-06-E2 | Nhân viên vừa xác nhận trước yêu cầu hủy | Từ chối hủy, MSG-10, làm mới trạng thái đơn (FR-07 AC3) |
| BF-06-E3 | Đơn đã kết thúc | Không hủy lại và không thêm lịch sử hủy |
| BF-06-E4 | Khách cần hủy khi đơn đã xác nhận | Khách liên hệ cửa hàng. Cửa hàng xử lý theo BF-09 nếu đơn đủ điều kiện |
| BF-06-E5 | Phiên hết hạn, sai đơn hoặc không hợp lệ | API từ chối, yêu cầu xác thực lại (MSG-26) |

---

## 4. Luồng phía cửa hàng

### BF-07 — Xử lý đơn tại cửa hàng

| Mục | Nội dung |
|---|---|
| Mục tiêu | Nhân viên nhận đơn mới, xác nhận, pha chế và báo sẵn sàng |
| Tác nhân | NV, AD, HT |
| Kích hoạt | Đơn **Mới** xuất hiện |
| Tiền điều kiện | Có phiên quản lý hợp lệ và quyền thao tác (BF-13) |
| Hậu điều kiện | Đơn ở trạng thái tiếp theo, lịch sử ghi người thực hiện và thời điểm (FR-11 AC3) |

**Luồng chính**

| Bước | Tác nhân | Hành động | Phản hồi của hệ thống |
|---|---|---|---|
| 1 | HT | Làm mới màn hình quản lý mỗi 8 giây khi trang đang hiển thị (G09) | Đơn **Mới** nổi bật. Danh sách đang xử lý xếp đơn cũ nhất trước. Mục tiêu demo là đơn mới hiển thị trong 10 giây từ lúc được lưu |
| 2 | NV | Mở chi tiết đơn | Hiển thị mã đơn, tên, SĐT, từng dòng với đủ tùy chọn và ghi chú khách, tổng tiền, trạng thái thanh toán, hạn nhận và lịch sử |
| 3 | NV | Chọn **Xác nhận** | **Mới** sang **Đã xác nhận** |
| 4 | NV | Bắt đầu làm, chọn **Bắt đầu pha chế** | **Đã xác nhận** sang **Đang pha chế** |
| 5 | NV | Pha xong, chọn **Sẵn sàng nhận** | **Đang pha chế** sang **Sẵn sàng nhận**, ghi mốc sẵn sàng. Trang tra cứu cập nhật theo BF-05 |
| 6 | NV | Khi khách đến quầy, chuyển tiếp BF-08 | Đối chiếu đơn theo mã đơn hoặc số điện thoại |

**Quy tắc cho mọi lần đổi trạng thái**

- Giao diện hiển thị hành động hợp lệ theo cả trạng thái đơn và thanh toán. API kiểm tra cùng điều kiện theo bảng chuyển trạng thái ở PRD.
- Yêu cầu mang trạng thái đang hiển thị. Server kiểm tra trạng thái đơn và thanh toán hiện tại cùng điều kiện thao tác trong một lần cập nhật nguyên tử. Ghi thay đổi và lịch sử trong cùng giao dịch. Nếu người khác đã cập nhật, từ chối và làm mới theo X-02.
- Đơn giữ nguyên nội dung đã đặt. Khi cần thay đổi, lưu lý do hủy của đơn còn đủ điều kiện và hướng dẫn khách đặt lại (BR-15).

**Ngoại lệ và luồng thay thế**

| Mã | Điều kiện | Xử lý |
|---|---|---|
| BF-07-A1 | Món trong đơn hết nguyên liệu khi chuẩn bị | Nhân viên tắt còn hàng (BF-10), hủy đơn chưa thu tiền theo BF-09 và hướng dẫn khách đặt lại |
| BF-07-A2 | Khách gọi điện đổi ý khi đơn đã xác nhận | Nhân viên xử lý hủy theo BF-09 nếu đủ điều kiện, khách đặt lại khi cần |
| BF-07-E1 | Hai nhân viên thao tác cùng đơn | Thao tác hợp lệ thực hiện trước có hiệu lực. Từ chối thao tác xung đột và làm mới (MSG-15 hoặc thông báo cụ thể) |
| BF-07-E2 | Mất kết nối màn hình quản lý | Cảnh báo "Mất kết nối, dữ liệu có thể cũ". Tự thử lại và làm mới trước khi cho tiếp tục đổi trạng thái |
| BF-07-E3 | Gọi API khi chưa đăng nhập hoặc hết phiên | Từ chối yêu cầu và chuyển về đăng nhập (FR-09 AC1) |

---

### BF-08 — Giao đơn, thu tiền và hoàn thành

| Mục | Nội dung |
|---|---|
| Mục tiêu | Xác minh đúng đơn tại quầy, ghi nhận tiền mặt đã thu và hoàn thành sau khi giao |
| Tác nhân | NV, AD, KH |
| Kích hoạt | Khách đến quầy khi đơn **Sẵn sàng nhận**, hoặc nhân viên mở lại một đơn đã thu tiền để hoàn thành |
| Tiền điều kiện | Đơn **Sẵn sàng nhận**. Hành động tương ứng được xác định theo trạng thái thanh toán |
| Hậu điều kiện | Đơn **Hoàn thành**, trạng thái **Đã thanh toán**, đúng một bản ghi thu tiền gồm số tiền, người thu và thời điểm |

**Luồng chính**

| Bước | Tác nhân | Hành động | Phản hồi của hệ thống |
|---|---|---|---|
| 1 | KH | Đến quầy, đọc mã đơn | Nếu quên mã, cung cấp SĐT và đối chiếu tên, món. Nhân viên chọn đúng đơn trước khi thu |
| 2 | NV | Tìm theo mã đơn hoặc SĐT, mở đơn **Sẵn sàng nhận** (GB-03) | Hiển thị mã đơn, tổng tiền, khách, món và thanh toán |
| 3 | NV | Chọn **Đã thu tiền** sau khi nhận đủ tiền mặt | Màn hình xác nhận hiển thị mã đơn và số tiền. Nhân viên xác nhận đúng đơn và đã nhận số tiền này |
| 4 | HT | Ghi nhận đã thu tiền | Kiểm tra **Sẵn sàng nhận / Chưa thanh toán** trong giao dịch. Ghi một bản ghi thu tiền theo tổng đơn đồng thời chuyển thanh toán sang **Đã thanh toán**. Trạng thái đơn vẫn **Sẵn sàng nhận** |
| 5 | NV | Giao đồ trước mốc giao tại quầy và chọn **Hoàn thành** | Server kiểm tra **Sẵn sàng nhận / Đã thanh toán**, chuyển **Hoàn thành** và ghi lịch sử trong cùng giao dịch |
| 6 | HT | Cập nhật danh sách và trang tra cứu | Đơn rời nhóm đang xử lý. Khách thấy đơn **Hoàn thành** khi trang nhận trạng thái cuối |

**Quy tắc**

- **Sẵn sàng nhận / Chưa thanh toán** có thể ghi nhận thu tiền hoặc được hủy theo BF-09. **Sẵn sàng nhận / Đã thanh toán** chỉ có thể đi tiếp đến **Hoàn thành**, sau khi xác nhận đã thu thực tế và giao đồ.
- Nếu tải lại sau khi ghi nhận thu tiền, màn hình hiển thị **Sẵn sàng nhận / Đã thanh toán**, người thu, thời điểm và số tiền. Tiếp tục giao hoặc hoàn thành tùy tiến độ thực tế.
- Xung đột với hủy, lần ghi nhận lặp hoặc hoàn thành được xử lý theo X-02. Một đơn chỉ có một bản ghi thu tiền. Không ghi tiền hoặc lịch sử lần hai khi thao tác đã thành công.
- Khách thanh toán tiền mặt tại quầy. Việc thối tiền và đối soát xảy ra tại quầy.

**Ngoại lệ**

| Mã | Điều kiện | Xử lý |
|---|---|---|
| BF-08-E1 | Nhân viên bấm **Hoàn thành** khi chưa thu | MSG-16, không đổi trạng thái |
| BF-08-E2 | Khách không đến nhận | Có thể hủy theo BF-09 khi đơn **Sẵn sàng nhận / Chưa thanh toán** ít nhất 30 phút tính từ mốc sẵn sàng |
| BF-08-E3 | Ghi nhận thu tiền khi đơn không ở **Sẵn sàng nhận / Chưa thanh toán** | Từ chối ghi thêm. Làm mới và hiển thị thanh toán hiện tại, xử lý theo BF-08-A1 nếu lần trước đã lưu |
| BF-08-E4 | Bấm **Đã thu tiền** nhầm | Admin đối soát ngoài ứng dụng. MVP chưa có hoàn tác, hoàn tiền hoặc chỉnh sổ. Chỉ bấm **Hoàn thành** sau khi xác minh đã thu đúng và đã giao đồ |
| BF-08-E5 | Tranh chấp đã trả tiền, nhận thiếu món hoặc bàn giao sai | Admin xác minh, đối soát và giải quyết ngoài ứng dụng. MVP chưa có ghi chú tranh chấp riêng trong đơn |
| BF-08-A1 | Mất phản hồi khi thu tiền hoặc khi hoàn thành | Tải lại chi tiết đơn trước khi thao tác tiếp. Nếu đã thu, tiếp tục với trạng thái đã lưu. Nếu giao dịch hoàn thành đã lưu, hiển thị **Hoàn thành** |

---

### BF-09 — Hủy đơn bởi cửa hàng

| Mục | Nội dung |
|---|---|
| Mục tiêu | Nhân viên hoặc Admin hủy đơn đang xử lý khi cần |
| Tác nhân | NV, AD, HT |
| Kích hoạt | Nhân viên chọn **Hủy** trên một đơn |
| Tiền điều kiện | Đơn đang ở **Mới**, **Đã xác nhận**, **Đang pha chế** hoặc **Sẵn sàng nhận**, và **Chưa thanh toán**. Lý do khách không đến chỉ dùng sau ngưỡng ở BF-09-E5 |
| Hậu điều kiện | Đơn **Đã hủy**. Lịch sử ghi nhãn lý do, người hủy, thời điểm và ghi chú nội bộ nếu có |

**Luồng chính**

| Bước | Tác nhân | Hành động | Phản hồi của hệ thống |
|---|---|---|---|
| 1 | NV | Chọn **Hủy** | Hộp xác nhận cho chọn một lý do công khai: Khách yêu cầu, Khách không đến nhận, Hết nguyên liệu, Đặt nhầm hoặc trùng đơn, Khác (GB-07) |
| 2 | NV | Chọn lý do, nhập chi tiết nội bộ nếu cần và xác nhận | Bắt buộc nhập chi tiết với **Khác**, tùy chọn với lý do khác. Server kiểm tra mã lý do, độ dài chi tiết, điều kiện thời gian, trạng thái đơn và thanh toán |
| 3 | HT | Chuyển **Đã hủy** và ghi lịch sử trong cùng giao dịch | Đơn rời nhóm đang xử lý, xuất hiện trong bộ lọc **Đã hủy** |
| 4 | HT | Trả trạng thái trên trang tra cứu | Khách chỉ thấy nhãn lý do định sẵn. Với **Khác**, hiển thị **Cửa hàng đã hủy đơn** và thông tin liên hệ cửa hàng |

Chi tiết nội bộ của lần hủy chỉ có trong dữ liệu quản lý đơn. Khách nhận nhãn lý do được cấu hình sẵn. Nhân viên gọi điện báo khách khi hủy đơn đã xác nhận. SMS, email và thông báo đẩy thuộc giai đoạn sau.

**Ngoại lệ**

| Mã | Điều kiện | Xử lý |
|---|---|---|
| BF-09-E1 | Thiếu mã lý do hợp lệ hoặc thiếu chi tiết bắt buộc khi chọn **Khác** | MSG-17, không hủy |
| BF-09-E2 | Đơn đã **Hoàn thành** hoặc **Đã hủy** | Không có hành động hủy. API từ chối yêu cầu |
| BF-09-E3 | Đơn đã ghi nhận thu tiền | MSG-21, không hủy. Nếu số liệu không khớp thực tế, chuyển Admin đối soát |
| BF-09-E4 | Đơn hoặc thanh toán thay đổi bởi người khác | Không thay đổi dữ liệu. Dùng MSG-15 hoặc MSG-21 và làm mới |
| BF-09-E5 | Chọn **Khách không đến nhận** khi đơn chưa **Sẵn sàng nhận / Chưa thanh toán** đủ 30 phút từ mốc sẵn sàng | MSG-27, không hủy. Khi đủ điều kiện, nhân viên thực hiện hủy thủ công |

---

### BF-10 — Bật/tắt còn hàng

| Mục | Nội dung |
|---|---|
| Mục tiêu | Giữ tình trạng còn/hết của món và topping đúng với thực tế quầy |
| Tác nhân | NV, AD, HT |
| Kích hoạt | Món hoặc topping hết hoặc có lại |
| Hậu điều kiện | Cờ còn hàng được cập nhật, ghi nhật ký thao tác (NFR-11) |

**Luồng chính**

| Bước | Tác nhân | Hành động | Phản hồi của hệ thống |
|---|---|---|---|
| 1 | NV | Mở màn hình **Tình trạng món** | Danh sách món và topping kèm công tắc còn/hết, lọc theo danh mục |
| 2 | NV | Gạt công tắc một món hoặc topping | Gửi giá trị còn/hết muốn lưu. Quyền ngừng bán hay hiện lại thuộc quản trị menu BF-11 |
| 3 | HT | Lưu và áp dụng | Khách thấy giá trị mới khi tải lại menu, mở giỏ hoặc mở bảng tùy chọn. Topping hết không chọn được ở mọi món có topping đó |
| 4 | HT | Ghi nhật ký | Lưu ai thao tác, lúc nào, đối tượng và giá trị mới |

**Tác động lên các luồng khác**

| Luồng | Tác động |
|---|---|
| BF-01, BF-03 | Menu đánh dấu món hết. Mở giỏ hoặc bảng tùy chọn sẽ làm mới các món và topping có liên quan |
| BF-02 | Món hết bị loại khỏi ứng viên và được kiểm tra lại trước khi hiển thị |
| BF-04 | Server kiểm tra tại lần đặt và từ chối nếu món hoặc topping hết (BF-04-E5) |
| Đơn đã tạo | Các dòng giữ bản chụp. Nhân viên xử lý theo BF-07-A1 nếu không thể làm món |

**Ngoại lệ**

| Mã | Điều kiện | Xử lý |
|---|---|---|
| BF-10-E1 | Hai nhân viên cập nhật cùng công tắc | Giá trị lưu thành công sau cùng có hiệu lực. Giao diện làm mới từ trạng thái hiện tại |
| BF-10-E2 | Lỗi lưu hoặc không nhận được phản hồi | Hiển thị lỗi và tải lại giá trị server trước khi thử lại |

---

### BF-11 — Quản lý menu (Admin)

| Mục | Nội dung |
|---|---|
| Mục tiêu | Admin cấu hình danh mục, món, ảnh, giá theo size, tùy chọn và topping |
| Tác nhân | AD, HT |
| Kích hoạt | Admin cần thêm hoặc chỉnh menu |
| Tiền điều kiện | Có phiên hợp lệ đã đủ quyền Admin (NV bị từ chối, HTTP 403) |

**Các luồng con**

| Mã | Luồng con | Dữ liệu chính | Kiểm tra |
|---|---|---|---|
| BF-11a | Tạo, sửa, ẩn danh mục | Tên, thứ tự, hiển thị/ẩn | Tên không rỗng, không trùng. Ẩn danh mục làm món con mất khả năng hiển thị và bán, giữ dữ liệu cấu hình món |
| BF-11b | Tạo, sửa món | Tên, mô tả, ảnh, danh mục, thuộc tính AI (cà phê, sữa, nhiệt độ), thứ tự, hiển thị/ẩn | Tên không rỗng. Ảnh JPG/PNG/WebP ≤ 2 MB (BR-13). Thiếu thuộc tính AI thì cảnh báo, bán được nếu các dữ liệu bắt buộc hợp lệ |
| BF-11c | Cấu hình size và giá | Danh sách size (1–3), size mặc định và giá mỗi size | Ít nhất một size. Giá là số nguyên dương (FR-15 AC3, FR-16 AC3) |
| BF-11d | Cấu hình tùy chọn | Mức đường, mức đá, nhiệt độ được phép và mặc định tương ứng | Chỉ biến thể Lạnh có mức đá. Mặc định thuộc tập giá trị được phép (BR-05, FR-16 AC1) |
| BF-11e | Quản lý topping | Tên, giá, hiển thị/ẩn, còn hàng và danh sách món áp dụng | Tên không rỗng, giá không âm. Ẩn chỉ do Admin thực hiện. Chỉ xóa cứng topping không gắn với món nào và chưa từng có trong đơn |
| BF-11f | Ẩn hoặc hiện món | Cờ hiển thị | Món đã có đơn chỉ ẩn, giữ đơn cũ theo bản chụp (G12, FR-15 AC2) |

**Luồng chính khi tạo món mới**

| Bước | Tác nhân | Hành động | Phản hồi của hệ thống |
|---|---|---|---|
| 1 | AD | Vào **Quản lý menu**, chọn **Thêm món** | Hiển thị biểu mẫu |
| 2 | AD | Nhập thông tin, tải ảnh, thêm size và giá, chọn tùy chọn và topping, nhập thuộc tính AI | Kiểm tra từng trường |
| 3 | AD | Bấm **Lưu** | Server kiểm tra toàn bộ dữ liệu và lưu |
| 4 | HT | Áp dụng | Món có trong dữ liệu menu mới nếu món và danh mục đều hiển thị (FR-15 AC1) |

**Tác động của việc sửa**

| Thay đổi | Tác động |
|---|---|
| Đổi giá món hoặc topping | Áp dụng cho đơn tạo sau thay đổi. Đơn cũ giữ bản chụp. Giỏ làm mới khi mở và BF-04 kiểm tra lại báo giá khách đã xác nhận |
| Ẩn món hoặc danh mục | Món tương ứng biến khỏi menu và gợi ý AI. Mọi dòng trong giỏ cũ bị đánh dấu khi làm mới hoặc kiểm tra tại BF-04 |
| Ẩn topping, gỡ topping khỏi món hoặc đổi tùy chọn hợp lệ | Cấu hình cũ mất khả năng đặt. Đánh dấu các dòng bị ảnh hưởng, cho khách sửa hoặc xóa |
| Hết hàng | Món hoặc topping đang hiển thị giữ trạng thái hiển thị nhưng không thể chọn hoặc đặt (BF-10) |
| Sửa thuộc tính AI | Ảnh hưởng ứng viên gợi ý lần sau |

**Ngoại lệ**

| Mã | Điều kiện | Xử lý |
|---|---|---|
| BF-11-E1 | Tên trống, giá món ≤ 0, giá topping âm, ảnh sai định dạng hoặc quá dung lượng | Không lưu, báo lỗi từng trường (FR-15 AC3) |
| BF-11-E2 | Xóa món đã có trong đơn | Chuyển thành **Ẩn**, thông báo cho Admin |
| BF-11-E3 | Hai Admin sửa cùng món | Lần lưu sau nhận cảnh báo dữ liệu đã đổi và phải tải lại (GB-08) |
| BF-11-E4 | Lỗi tải ảnh | Giữ ảnh cũ, báo lỗi |

---

### BF-12 — Cài đặt cửa hàng và giờ mở cửa

| Mục | Nội dung |
|---|---|
| Mục tiêu | Admin quản lý thông tin cửa hàng và khung giờ nhận đơn |
| Tác nhân | AD, HT |
| Kích hoạt | Admin vào **Cài đặt cửa hàng** |

**Luồng chính**

| Bước | Tác nhân | Hành động | Phản hồi của hệ thống |
|---|---|---|---|
| 1 | AD | Mở trang cài đặt | Hiển thị tên, địa chỉ, SĐT, giờ mở, giờ đóng (mặc định 08:00–22:00, G13) |
| 2 | AD | Sửa và bấm **Lưu** | HT kiểm tra giờ đóng sau giờ mở và SĐT hợp lệ (FR-17 AC1) |
| 3 | HT | Áp dụng | Giờ mới áp dụng tại lần kiểm tra cuối của đơn tạo mới. Địa chỉ, số liên hệ và hướng dẫn nhận có trên xác nhận đặt thành công và tra cứu |

Server nhận đơn mới từ đúng giờ mở tới trước giờ đóng theo Asia/Ho_Chi_Minh. Khi tạo đơn, ghi lại **mốc muộn nhất để giao tại quầy** bằng giờ đóng áp dụng cho đơn cộng 30 phút. Nhân viên vẫn xử lý đơn đã chấp nhận sau giờ đóng, tới mốc giao tại quầy nếu đơn còn đang xử lý. Lịch mới không sửa mốc đã ghi. Khi đến trễ hoặc cửa hàng chưa chuẩn bị kịp, khách liên hệ cửa hàng. Điều kiện hủy thủ công do khách không đến ở BF-09 được xét riêng theo mốc **Sẵn sàng nhận**.

**Ngoại lệ:** giờ đóng không sau giờ mở hoặc SĐT sai định dạng thì không lưu, báo lỗi ở trường tương ứng.

---

### BF-13 — Đăng nhập và quản lý tài khoản nhân viên

| Mục | Nội dung |
|---|---|
| Mục tiêu | Chỉ người được cấp quyền mới vào được khu vực quản lý theo vai trò đã cấp |
| Tác nhân | NV, AD, HT |

**Luồng con 1: đăng nhập và đăng xuất**

| Bước | Tác nhân | Hành động | Phản hồi của hệ thống |
|---|---|---|---|
| 1 | NV/AD | Truy cập khu vực quản lý | Chưa đăng nhập thì chuyển đến biểu mẫu (FR-09 AC1) |
| 2 | NV/AD | Nhập tên đăng nhập, mật khẩu | Server kiểm tra thông tin và tài khoản đang hoạt động (FR-09 AC4) |
| 3 | HT | Nhận diện có dùng mật khẩu tạm | Cấp phiên giới hạn cho đổi mật khẩu và đăng xuất. Giao diện yêu cầu đổi mật khẩu (MSG-28). Server từ chối mọi thao tác nghiệp vụ/quản trị trong thời gian này |
| 4 | NV/AD | Đổi mật khẩu tạm thành công hoặc đăng nhập bằng mật khẩu đã đổi | HT tạo phiên quản lý có thời hạn với quyền đúng vai trò, chuyển đến màn hình đơn |
| 5 | NV/AD | Đăng xuất hoặc phiên hết hạn | Thu hồi hoặc từ chối phiên cũ, chuyển về đăng nhập |

Sai thông tin hoặc tài khoản đã vô hiệu hóa dùng cùng MSG-18. Đăng nhập sai liên tiếp 5 lần thì khóa tạm 5 phút (GB-09). Nhân viên gọi chức năng dành cho Admin bị từ chối bằng MSG-19 và HTTP 403 (FR-09 AC3).

**Luồng con 2: quản lý tài khoản nhân viên (Admin)**

| Bước | Tác nhân | Hành động | Phản hồi của hệ thống |
|---|---|---|---|
| 1 | AD | Vào **Tài khoản nhân viên**, chọn **Thêm** | Biểu mẫu tên đăng nhập, họ tên và mật khẩu tạm |
| 2 | AD | Lưu | Kiểm tra tên duy nhất, lưu mật khẩu dạng băm và đánh dấu phải đổi khi đăng nhập lần tiếp theo (FR-18 AC1, AC4) |
| 3 | AD | Vô hiệu hóa tài khoản | Thu hồi mọi phiên hiện hành, từ chối đăng nhập, giữ dữ liệu lịch sử (FR-18 AC2) |
| 4 | AD | Đặt lại mật khẩu | Thu hồi mọi phiên hiện hành, lưu mật khẩu tạm dạng băm, yêu cầu đổi trước mọi thao tác có quyền (GB-10) |

Từ chối vô hiệu hóa Admin cuối cùng. Hệ thống không hiển thị lại mật khẩu đã lưu.

---

## 5. Quy tắc xuyên luồng

| Mã | Quy tắc | Áp dụng cho |
|---|---|---|
| X-01 | **Kiểm tra ở server.** Điều kiện bán, báo giá, giờ nhận, giới hạn ly, xác thực, quyền và chuyển trạng thái được kiểm tra ở server. Giao diện cập nhật sớm để hướng dẫn người dùng | BF-02…BF-13 |
| X-02 | **Đồng thời.** Kiểm tra trạng thái đơn và thanh toán cùng điều kiện của hành động trong cập nhật nguyên tử. Khi đổi trạng thái đơn, ghi lịch sử cùng giao dịch. Khi thu tiền, ghi bản ghi tiền mặt và trạng thái thanh toán cùng giao dịch. Thông báo xung đột theo ngữ cảnh (MSG-10, MSG-15 hoặc MSG-21) | BF-06, BF-07, BF-08, BF-09 |
| X-03 | **Làm mới dữ liệu.** Quản lý truy vấn mỗi 8 giây, tra cứu mỗi 12 giây khi trang ở tiền cảnh. Làm mới ngay khi quay lại và dừng tự động ở trạng thái cuối trên trang tra cứu. Mục tiêu demo 10/15 giây đầu cuối theo G09. Menu, giỏ và bảng tùy chọn làm mới khi tải lại menu, mở giỏ hoặc mở bảng tùy chọn | BF-01, BF-03, BF-05, BF-07, BF-10 |
| X-04 | **Bản chụp.** Đơn lưu tên, tùy chọn, giá từng size/topping, số lượng, thành tiền và tổng tiền đã xác nhận. Thay đổi menu áp dụng cho lần tạo đơn tiếp theo | BF-04, BF-11 |
| X-05 | **Lịch sử và nhật ký.** Lịch sử trạng thái lưu người thực hiện, thời điểm và lý do nếu có. Hủy bởi cửa hàng lưu mã lý do công khai và chi tiết nội bộ nếu có. Các thay đổi quản trị quan trọng ghi nhật ký (NFR-11) | BF-04…BF-13 |
| X-06 | **Giới hạn theo ngữ cảnh.** Dùng hạn mức xác thực mã đơn + SĐT theo IP. Làm mới đơn có hạn mức riêng cho phiên hợp lệ, chỉ được thao tác trên đúng đơn. Áp dụng hạn mức tạo đơn mới theo IP, giới hạn AI theo AI-09 | BF-02, BF-04, BF-05, BF-06 |
| X-07 | **Chống trùng.** Một khóa và cùng dữ liệu trả kết quả thành công đã lưu trước mọi kiểm tra có thể thay đổi. Dữ liệu khác với cùng khóa bị từ chối, xác nhận báo giá thay đổi dùng khóa mới | BF-04 |
| X-08 | **Thời gian.** Giờ nhận đơn và hiển thị theo Asia/Ho_Chi_Minh. Thời điểm được lưu ở UTC. Hạn giao tại quầy chốt lúc đặt. Ngưỡng hủy do không đến tính từ mốc sẵn sàng | BF-01, BF-04, BF-05, BF-08, BF-09, BF-12 |
| X-09 | **Tiền tệ.** VND, số nguyên, hiển thị dạng `45.000đ`, giá đã gồm thuế (G04) | BF-03, BF-04, BF-08, BF-11 |
| X-10 | **Gợi ý AI độc lập.** Lỗi AI không làm ảnh hưởng xem menu, giỏ, đặt hàng hay xử lý đơn (AI-07, NFR-04) | BF-02 |
| X-11 | **Cấu hình được bán.** Danh mục và món hiển thị, món còn hàng, size và tùy chọn hợp lệ, topping đang gắn với món, hiển thị và còn hàng. Tình trạng hết hàng và hiển thị được quản lý riêng. Gợi ý AI xét cấu hình chưa có topping và yêu cầu đủ thuộc tính AI | BF-01, BF-02, BF-03, BF-04, BF-10, BF-11 |

---

## 6. Ma trận ảnh hưởng dữ liệu

C = tạo, R = đọc, U = cập nhật, D = xóa. Nhóm dữ liệu theo mục 8.3 của PRD. Giỏ nằm trong trình duyệt.

| Luồng | Cửa hàng | Menu và tùy chọn | Đơn và dòng đơn | Lịch sử đơn | Thanh toán | Tài khoản nội bộ | Phiên tra cứu/quản lý | Khóa đặt đơn | Nhật ký AI/quản trị |
|---|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| BF-01 Xem menu | R | R | – | – | – | – | – | – | – |
| BF-02 Gợi ý AI | – | R | – | – | – | – | – | – | C |
| BF-03 Giỏ hàng | – | R | – | – | – | – | – | – | – |
| BF-04 Đặt hàng | R | R | C, R | C | – | – | – | C, R | – |
| BF-05 Tra cứu | R | – | R | R | R | – | C, R | – | – |
| BF-06 Khách hủy | R | – | R, U | C | R | – | R | – | – |
| BF-07 Xử lý đơn | – | – | R, U | C, R | R | R | R | – | – |
| BF-08 Thu tiền và hoàn thành | – | – | R, U | C, R | C, R | R | R | – | – |
| BF-09 Hủy bởi cửa hàng | R | – | R, U | C, R | R | R | R | – | – |
| BF-10 Còn/hết | – | R, U | – | – | – | R | R | – | C |
| BF-11 Quản lý menu | – | C, R, U, D | R | – | – | R | R | – | C |
| BF-12 Cài đặt cửa hàng | R, U | – | – | – | – | R | R | – | – |
| BF-13 Đăng nhập, tài khoản | – | – | – | – | – | C, R, U | C, R, U | – | C |

---

## 7. Thông điệp nghiệp vụ

| Mã | Tình huống | Nội dung hiển thị (tiếng Việt) |
|---|---|---|
| MSG-01 | Ngoài giờ mở cửa | "Cửa hàng đã ngừng nhận đơn. Bạn có thể đặt từ {giờ mở} đến trước {giờ đóng}." |
| MSG-02 | Món hoặc topping hết | "{Tên} hiện đã hết. Vui lòng xóa hoặc chọn món khác." |
| MSG-03 | Giá thay đổi | "Giá trên một số dòng đã thay đổi. Tổng tiền hiện tại là {tổng}. Xem các dòng đã đổi và xác nhận lại để đặt hàng." |
| MSG-04 | SĐT sai | "Số điện thoại chưa đúng. Vui lòng nhập số 10 chữ số bắt đầu bằng 0." |
| MSG-05 | Tên sai | "Vui lòng nhập tên từ 2 đến 50 ký tự." |
| MSG-06 | Vượt 10 ly mỗi dòng | "Mỗi cấu hình món trong giỏ tối đa 10 ly." |
| MSG-07 | Vượt 20 ly mỗi đơn | "Mỗi đơn tối đa 20 ly. Vui lòng bớt {n} ly." |
| MSG-08 | Đủ 3 đơn đang xử lý | "Số điện thoại này đang có 3 đơn đang xử lý. Vui lòng chờ hoặc liên hệ cửa hàng {SĐT cửa hàng}." |
| MSG-09 | Không tìm thấy đơn | "Không tìm thấy đơn. Vui lòng kiểm tra mã đơn và số điện thoại." |
| MSG-10 | Không thể tự hủy | "Đơn đã được cửa hàng xác nhận nên không thể tự hủy. Vui lòng liên hệ cửa hàng qua {SĐT cửa hàng}." |
| MSG-11 | AI không có món phù hợp | "Chưa tìm thấy món phù hợp với yêu cầu của bạn. {Gợi ý nới tiêu chí, ví dụ: thử tăng ngân sách}." |
| MSG-12 | AI lỗi hoặc quá lâu | "Gợi ý tự động đang tạm gián đoạn. Bạn vẫn có thể xem menu và đặt hàng bình thường." |
| MSG-13 | Vượt giới hạn lượt AI | "Bạn gửi yêu cầu hơi nhanh. Vui lòng thử lại sau {n} giây." |
| MSG-14 | Nội dung không liên quan hoặc ngoài phạm vi AI | "DrinkHub gợi ý đồ uống trong menu theo khẩu vị và ngân sách. Hãy mô tả đồ uống bạn muốn." |
| MSG-15 | Xung đột trạng thái đơn | "Đơn vừa được người khác cập nhật. Danh sách đã được làm mới." |
| MSG-16 | Chưa thu tiền | "Vui lòng ghi nhận đã thu tiền trước khi hoàn thành đơn." |
| MSG-17 | Thiếu lý do hủy hoặc chi tiết lý do Khác | "Chọn lý do hủy đơn và bổ sung chi tiết nội bộ nếu chọn Khác." |
| MSG-18 | Đăng nhập sai | "Tên đăng nhập hoặc mật khẩu không đúng." |
| MSG-19 | Không đủ quyền | "Bạn không có quyền thực hiện thao tác này." |
| MSG-20 | Thao tác quá nhanh | "Bạn thao tác quá nhanh. Vui lòng thử lại sau ít phút." |
| MSG-21 | Hủy đơn đã thu tiền | "Đơn đã ghi nhận thu tiền. Nếu cần kiểm tra số tiền, liên hệ Admin để đối soát." |
| MSG-22 | Khóa đặt đơn đã dùng với dữ liệu khác | "Yêu cầu này không khớp lần đặt trước. Hãy kiểm tra giỏ và xác nhận lại." |
| MSG-23 | Món hoặc cấu hình không còn bán | "{Tên} hoặc lựa chọn đi kèm không còn bán. Vui lòng sửa hoặc xóa dòng này." |
| MSG-24 | Cần bỏ dữ liệu nhạy cảm khỏi mô tả AI | "Hãy mô tả khẩu vị hoặc ngân sách và bỏ thông tin cá nhân hoặc nhạy cảm." |
| MSG-25 | Chưa có ứng viên để gợi ý | "Hiện chưa có món để gợi ý. Bạn có thể xem menu." |
| MSG-26 | Cần xác thực phiên tra cứu | "Vui lòng nhập lại mã đơn và số điện thoại để tiếp tục." |
| MSG-27 | Chưa đủ điều kiện hủy do khách không đến | "Chỉ dùng lý do khách không đến nhận khi đơn chưa thanh toán và đã sẵn sàng ít nhất 30 phút." |
| MSG-28 | Cần đổi mật khẩu tạm | "Đổi mật khẩu tạm để tiếp tục vào khu vực quản lý." |

---

## 8. Giả định bổ sung và câu hỏi còn mở

### 8.1 Giả định bổ sung (GB)

Các giả định bổ sung cho G01–G21 và được dùng cùng mục 9.4 của PRD. Nội dung mới hoặc thay đổi là **[Đề xuất v0.2]** để chủ dự án duyệt.

| Mã | Giả định | Lý do |
|---|---|---|
| GB-01 | Giới hạn ba đơn theo SĐT chuẩn hóa tính **Mới**, **Đã xác nhận**, **Đang pha chế**, **Sẵn sàng nhận**. Kiểm tra và tạo nguyên tử | Chốt giới hạn BR-11 khi có thao tác đồng thời |
| GB-02 | Khi **Sẵn sàng nhận / Chưa thanh toán**, cho ghi nhận tiền hoặc hủy nếu đủ điều kiện. Sau khi ghi nhận tiền, hành động nghiệp vụ tiếp theo là **Hoàn thành** | Giữ sổ tiền và trạng thái đơn nhất quán, cho mở lại đơn sau gián đoạn |
| GB-03 | Màn quản lý tìm đơn theo mã đơn hoặc SĐT | Giúp xác minh đơn đúng tại quầy |
| GB-04 | Xác thực tra cứu 10 lần/phút/IP, yêu cầu tạo đơn mới 5 lần/phút/IP. Làm mới sau xác thực có hạn mức riêng theo phiên | Cho theo dõi cùng mạng mà vẫn kiểm soát truy vấn xác thực |
| GB-05 | Làm mới menu khi tải lại, giá và điều kiện bán khi mở giỏ hoặc bảng tùy chọn. Kiểm tra cuối luôn ở BF-04 | Báo thay đổi ngay khi khách tương tác với món |
| GB-06 | Giỏ trong trình duyệt hết hạn sau 24 giờ | Hạn chế dữ liệu cũ |
| GB-07 | Hủy bởi cửa hàng chọn lý do công khai. Chi tiết nội bộ 3–200 ký tự, bắt buộc nếu chọn **Khác**, tùy chọn với các lý do khác. Khách thấy thông báo chung khi lý do là **Khác** | Hiển thị đúng thông tin khách cần |
| GB-08 | Hai Admin sửa cùng một món thì lần lưu sau phải tải lại | Tránh ghi đè âm thầm |
| GB-09 | Khóa đăng nhập tạm 5 phút sau 5 lần sai liên tiếp | Giới hạn số lần thử |
| GB-10 | Tạo hoặc đặt lại mật khẩu phát sinh mật khẩu tạm, bắt buộc đổi trước thao tác có quyền. Đặt lại và vô hiệu hóa thu hồi phiên đang mở | Bảo vệ thông tin đăng nhập và quyền đang cấp |

### 8.2 Câu hỏi và phương án dự thảo

| Mã | Câu hỏi | Phương án dùng trong v0.2 |
|---|---|---|
| Q-B01 | Khách cần đưa thông tin nào tại quầy? | Dùng tên khách tự nhập, đọc mã đơn khi nhận. Nếu quên mã, dùng SĐT và đối chiếu tên, món |
| Q-B02 | Có hỗ trợ hoàn tác xác nhận thu tiền? | Admin đối soát ngoài ứng dụng. Hoàn tác và hoàn tiền chưa nằm trong MVP |
| Q-B03 | Có cần tính năng ghi chú tranh chấp trên đơn? | Xử lý tranh chấp ngoài ứng dụng trong MVP. Chỉ chi tiết lần hủy thuộc thông tin hủy nội bộ |
| Q-B04 | Có hiển thị thời gian chuẩn bị dự kiến (PRD Q05)? | Còn mở. Dùng trạng thái và mốc sẵn sàng trong demo |
| Q-B05 | Khi nào hủy vì khách không đến (PRD Q06)? | Cho hủy thủ công sau ít nhất 30 phút ở **Sẵn sàng nhận / Chưa thanh toán**. Đơn không tự hủy |
| Q-B06 | Có cần nút tạm ngưng nhận đơn (PRD Q07)? | Còn mở cho giai đoạn sau. Demo dùng khung giờ nhận theo BF-12 |

### 8.3 Kịch bản kiểm tra tích hợp

| Kịch bản | Kết quả cần quan sát | Luồng |
|---|---|---|
| Hai thành phần giá đổi bù nhau, tổng không đổi | Hiển thị thành phần đã đổi để khách xác nhận. Chỉ lưu sau lần xác nhận báo giá mới bằng khóa mới | BF-03, BF-04 |
| Sửa một dòng 6 ly thành cấu hình trùng dòng 6 ly khác | Giỏ giữ nguyên và báo giới hạn dòng. Server cũng từ chối giỏ trùng cấu hình có tổng vượt mức | BF-03, BF-04 |
| Khách còn hai đơn đang xử lý. Hai yêu cầu mới cùng SĐT ở dạng 0 và +84 tới đồng thời | Chỉ một yêu cầu tạo đơn. Hủy hợp lệ hoặc hoàn thành giải phóng một vị trí | BF-04, BF-06, BF-08, BF-09 |
| Lưu thành công nhưng mất phản hồi. Gửi lại sau giờ đóng hoặc khi giá/giới hạn đã đổi | Đúng mã cũ khi cùng khóa và dữ liệu. Cùng khóa với dữ liệu khác bị từ chối | BF-04 |
| Tắt còn hàng, ẩn danh mục hoặc gỡ topping sau khi khách mở giỏ | Lần mở lại cho biết cấu hình không còn bán. Lần đặt cũng bị chặn bởi server, đơn cũ giữ bản chụp | BF-01, BF-03, BF-04, BF-10, BF-11 |
| Cùng lúc ghi thu tiền và hủy. Mất phản hồi sau khi ghi thu hoặc khi hoàn thành | Chỉ tác động hợp lệ thực hiện trước có hiệu lực. Không có đơn đã thu nhưng bị hủy. Chỉ có một bản ghi tiền mặt, mở lại thấy dữ liệu đã lưu | BF-07, BF-08, BF-09 |
| Xác thực tra cứu ba đơn từ cùng mạng. Dùng phiên đơn A yêu cầu hủy đơn B | Làm mới không dùng hạn mức xác thực. Không lấy hoặc hủy được đơn khác. Dừng làm mới khi đơn kết thúc | BF-05, BF-06 |
| Đặt tại đúng giờ đóng hoặc gửi yêu cầu ngay trước khi Admin đổi giờ | Quyết định theo giờ ở lần xác thực cuối. Đơn đã nhận giữ mốc giao tại quầy. Hủy do không đến chỉ xét riêng khi sẵn sàng ít nhất 30 phút | BF-04, BF-09, BF-12 |
| Hủy bằng lý do Khác có chi tiết chứa thông tin nội bộ | Trang khách nhận thông báo chung. Chi tiết chỉ có ở màn hình quản lý có quyền | BF-05, BF-09 |
| AI không có ứng viên, không khớp tiêu chí, trả một phần sai, tất cả sai hoặc vượt thời gian | Hiển thị thông báo tương ứng hoặc các gợi ý hợp lệ. Trang phản hồi trong ngân sách 8 giây theo AI-07, menu và đặt hàng hoạt động bình thường | BF-02 |
| Tài khoản dùng mật khẩu tạm, đặt lại hoặc bị vô hiệu hóa khi đang có phiên | API nghiệp vụ không chấp nhận phiên giới hạn. Sau khi đổi mật khẩu, quyền theo đúng vai trò. Các phiên trước bị thu hồi khi đặt lại/vô hiệu hóa | BF-13 |
