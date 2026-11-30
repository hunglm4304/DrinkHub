# DrinkHub — Đặc tả Use Case (UCD)

| Mục | Nội dung |
|---|---|
| Phiên bản | 0.2 (dự thảo để duyệt) |
| Ngày | 30/11/2026 |
| Chủ dự án | Hung |
| Tài liệu nguồn | [DrinkHub_PRD.md](DrinkHub_PRD.md) v0.2 (mã FR, BR, AI, NFR, G) và [DrinkHub_BizFlows.md](DrinkHub_BizFlows.md) v0.2 (mã BF, MSG, GB) |
| Đối tượng đọc | BA, lập trình viên, người viết test case |
| Phạm vi | Use case của MVP: một cửa hàng, đặt online, lấy tại quầy, thanh toán tiền mặt, gợi ý AI |

---

## 1. Giới thiệu

### 1.1 Mục đích

Tài liệu mô tả từng use case của DrinkHub ở mức đủ chi tiết để thiết kế giao diện, viết API và viết test case: tác nhân, điều kiện, luồng chính, luồng thay thế, ngoại lệ, dữ liệu nhập và quy tắc nghiệp vụ áp dụng.

### 1.2 Quy ước

- Mã use case: `UC-xx`. Luồng thay thế: `A<n>`, ngoại lệ: `E<n>`, ghi theo từng use case (ví dụ A2, E3 của UC-05).
- **HT** là hệ thống DrinkHub. **KH**: Khách. **NV**: Nhân viên. **AD**: Chủ cửa hàng (Admin).
- Số bước trong luồng thay thế và ngoại lệ cho biết bước của luồng chính mà nhánh đó rẽ ra.
- Thông điệp `MSG-xx` nằm ở mục 7 của [DrinkHub_BizFlows.md](DrinkHub_BizFlows.md).
- UC-10 đến UC-19 cần phiên đăng nhập còn hiệu lực, đúng vai trò và đã đổi mật khẩu tạm nếu được yêu cầu (UC-08).
- Server kiểm tra lại giá, khả năng bán, giờ mở cửa, quyền và trạng thái. Quy tắc xuyên luồng nằm ở mục 5 của luồng nghiệp vụ.
- Tất cả use case dưới đây thuộc **P0** của MVP đã xác nhận, bao gồm AI và giao diện quản lý tài khoản nhân viên.

---

## 2. Tác nhân

| Tác nhân | Loại | Mô tả | Use case tham gia |
|---|---|---|---|
| Khách (KH) | Chính | Người mua đồ uống, không cần tài khoản, chủ yếu dùng điện thoại | UC-01 đến UC-07 |
| Nhân viên (NV) | Chính | Xử lý đơn tại quầy, bật/tắt còn hàng | UC-08 đến UC-14 |
| Chủ cửa hàng (AD) | Chính | Có mọi quyền của NV, thêm quyền quản trị menu, cửa hàng, tài khoản | UC-08 đến UC-19 |
| Dịch vụ AI | Phụ (hệ thống ngoài) | Dịch vụ AI bên ngoài, hỗ trợ gợi ý đồ uống | UC-02 |

Admin **kế thừa** quyền của Nhân viên. Nhân viên và Admin đều dùng được menu và gợi ý AI công khai theo vai trò khách. Các thao tác đặt, tra cứu và hủy đơn của khách thực hiện theo luồng công khai.

---

## 3. Danh sách use case và sơ đồ

### 3.1 Danh sách use case

| Mã | Tên use case | Tác nhân chính | Nhóm |
|---|---|---|---|
| UC-01 | Xem menu | KH | Khách |
| UC-02 | Nhận gợi ý đồ uống bằng AI | KH (phụ: AI) | Khách |
| UC-03 | Chọn tùy chọn và thêm món vào giỏ | KH | Khách |
| UC-04 | Quản lý giỏ hàng | KH | Khách |
| UC-05 | Đặt hàng | KH | Khách |
| UC-06 | Tra cứu đơn | KH | Khách |
| UC-07 | Khách hủy đơn | KH | Khách |
| UC-08 | Đăng nhập và tự đổi mật khẩu | NV, AD | Nội bộ |
| UC-09 | Đăng xuất | NV, AD | Nội bộ |
| UC-10 | Xem danh sách và chi tiết đơn | NV, AD | Nội bộ |
| UC-11 | Cập nhật trạng thái đơn | NV, AD | Nội bộ |
| UC-12 | Ghi nhận thu tiền và hoàn thành đơn | NV, AD | Nội bộ |
| UC-13 | Hủy đơn bởi cửa hàng | NV, AD | Nội bộ |
| UC-14 | Bật/tắt còn hàng món và topping | NV, AD | Nội bộ |
| UC-15 | Quản lý danh mục | AD | Quản trị |
| UC-16 | Quản lý món | AD | Quản trị |
| UC-17 | Quản lý topping | AD | Quản trị |
| UC-18 | Cấu hình thông tin cửa hàng và giờ mở cửa | AD | Quản trị |
| UC-19 | Quản lý tài khoản nhân viên | AD | Quản trị |

### 3.2 Sơ đồ use case

```mermaid
flowchart LR
    KH(["Khách"])
    NV(["Nhân viên"])
    AD(["Chủ cửa hàng (Admin)"])
    AI(["Dịch vụ AI"])

    subgraph DH["DrinkHub"]
        direction TB
        UC01(["UC-01 Xem menu"])
        UC02(["UC-02 Gợi ý bằng AI"])
        UC03(["UC-03 Chọn tùy chọn, thêm vào giỏ"])
        UC04(["UC-04 Quản lý giỏ hàng"])
        UC05(["UC-05 Đặt hàng"])
        UC06(["UC-06 Tra cứu đơn"])
        UC07(["UC-07 Khách hủy đơn"])
        UC08(["UC-08 Đăng nhập và tự đổi mật khẩu"])
        UC09(["UC-09 Đăng xuất"])
        UC10(["UC-10 Xem danh sách, chi tiết đơn"])
        UC11(["UC-11 Cập nhật trạng thái đơn"])
        UC12(["UC-12 Thu tiền, hoàn thành đơn"])
        UC13(["UC-13 Hủy đơn bởi cửa hàng"])
        UC14(["UC-14 Bật/tắt còn hàng"])
        UC15(["UC-15 Quản lý danh mục"])
        UC16(["UC-16 Quản lý món"])
        UC17(["UC-17 Quản lý topping"])
        UC18(["UC-18 Cấu hình cửa hàng, giờ mở cửa"])
        UC19(["UC-19 Quản lý tài khoản nhân viên"])
    end

    KH --- UC01
    KH --- UC02
    KH --- UC03
    KH --- UC04
    KH --- UC05
    KH --- UC06
    KH --- UC07
    UC02 --- AI

    NV --- UC08
    NV --- UC01
    NV --- UC02
    NV --- UC09
    NV --- UC10
    NV --- UC11
    NV --- UC12
    NV --- UC13
    NV --- UC14

    AD -.->|"kế thừa quyền"| NV
    AD --- UC15
    AD --- UC16
    AD --- UC17
    AD --- UC18
    AD --- UC19

    UC02 -.->|"extend"| UC01
    UC03 -.->|"extend"| UC01
    UC03 -.->|"extend"| UC02
    UC07 -.->|"extend"| UC06
    UC11 -.->|"include"| UC10
    UC12 -.->|"include"| UC10
    UC13 -.->|"include"| UC10
```

Quan hệ giữa các use case:

| Quan hệ | Ý nghĩa |
|---|---|
| UC-02 extend UC-01 | Khách đang xem menu có thể (tùy chọn) nhập nhu cầu để nhận gợi ý |
| UC-03 extend UC-01, UC-02 | Từ menu hoặc từ một món gợi ý, khách mở bảng tùy chọn và thêm vào giỏ |
| UC-07 extend UC-06 | Khi xem đơn ở trạng thái **Mới**, khách có thể hủy |
| UC-11, UC-12, UC-13 include UC-10 | Muốn đổi trạng thái, thu tiền hoặc hủy, nhân viên phải mở chi tiết đơn |
| UC-05 bắt đầu từ UC-04 | Khách đặt hàng từ màn hình giỏ hàng |

### 3.3 Ma trận quyền theo use case

| Use case | KH | NV | AD |
|---|:-:|:-:|:-:|
| UC-01 Xem menu | ✓ | ✓ | ✓ |
| UC-02 Gợi ý bằng AI | ✓ | ✓ | ✓ |
| UC-03 Thêm vào giỏ, UC-04 Giỏ hàng, UC-05 Đặt hàng | ✓ | – | – |
| UC-06 Tra cứu đơn, UC-07 Khách hủy đơn | ✓ | – | – |
| UC-08 Đăng nhập và tự đổi mật khẩu, UC-09 Đăng xuất | – | ✓ | ✓ |
| UC-10 Xem đơn, UC-11 Cập nhật trạng thái | – | ✓ | ✓ |
| UC-12 Thu tiền, hoàn thành, UC-13 Hủy bởi cửa hàng | – | ✓ | ✓ |
| UC-14 Bật/tắt còn hàng | – | ✓ | ✓ |
| UC-15 đến UC-19 | – | – | ✓ |

---

## 4. Đặc tả use case phía khách

### UC-01 — Xem menu

| Mục | Nội dung |
|---|---|
| Mô tả | Khách xem danh mục, món, giá, tình trạng còn/hết và trạng thái mở/đóng cửa |
| Tác nhân chính | KH |
| Kích hoạt | Khách mở trang DrinkHub |
| Tiền điều kiện | Không có |
| Hậu điều kiện (thành công) | Menu hiển thị đúng dữ liệu hiện tại. Không thay đổi dữ liệu |
| Hậu điều kiện (thất bại) | Hiển thị lỗi và nút thử lại |
| Tham chiếu | FR-01, BR-06, BR-09, BF-01 |

**Luồng chính**

1. KH mở trang DrinkHub.
2. HT tải thông tin cửa hàng (tên, địa chỉ, giờ mở/đóng, SĐT) và menu.
3. HT xác định cửa hàng đang mở hay đóng theo giờ hiện tại.
4. HT hiển thị thanh danh mục, ô gợi ý AI và danh sách món. Mỗi thẻ món gồm ảnh, tên, mô tả ngắn, giá (dạng "từ …" nếu nhiều size), nhãn Nóng/Lạnh và nút thêm.
5. KH chọn một danh mục.
6. HT lọc danh sách món theo danh mục đã chọn.

**Luồng thay thế**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| A1 | 3 | Ngoài giờ mở cửa | HT hiển thị biểu ngữ "Cửa hàng đã đóng, mở lúc {giờ mở}". KH vẫn xem menu và dùng giỏ |
| A2 | 4 | Món đang tắt còn hàng | Thẻ có nhãn **Hết hàng**, nút thêm bị vô hiệu hóa |
| A3 | 4 | Danh mục không có món hiển thị | Ẩn danh mục khỏi thanh danh mục |
| A4 | 6 | KH chạm vào món hoặc nút thêm | Chuyển sang UC-03 |
| A5 | 2 | KH nhập mô tả vào ô gợi ý | Chuyển sang UC-02 |

**Ngoại lệ**

| Mã | Điều kiện | Xử lý |
|---|---|---|
| E1 | Menu chưa có món nào | Hiển thị "Menu đang được cập nhật" |
| E2 | Lỗi tải dữ liệu | Hiển thị lỗi và nút **Thử lại**, không để màn hình trắng |

**Quy tắc nghiệp vụ**

- Món hoặc danh mục bị Admin ẩn không xuất hiện (UC-15, UC-16). Món chỉ mở bán khi cả món lẫn danh mục đang hiển thị.
- Món hết hàng vẫn hiển thị với nhãn **Hết hàng** (BR-06).
- Menu làm mới khi tải lại, mở giỏ hoặc mở bảng tùy chọn. Server xác nhận lại điều kiện bán khi đặt đơn (UC-05).
- Trên màn hình rộng 360px không phải cuộn ngang. Vùng chạm tối thiểu 44×44px (FR-01 AC4).

---

### UC-02 — Nhận gợi ý đồ uống bằng AI

| Mục | Nội dung |
|---|---|
| Mô tả | Khách mô tả nhu cầu bằng câu tự nhiên, hệ thống gợi ý tối đa 3 món phù hợp từ menu đang còn hàng |
| Tác nhân chính | KH |
| Tác nhân phụ | Dịch vụ AI |
| Kích hoạt | Khách gửi mô tả ở ô gợi ý |
| Tiền điều kiện | Trang menu dùng được |
| Hậu điều kiện (thành công) | Hiển thị 1 đến 3 món gợi ý hoặc thông báo không có món phù hợp |
| Hậu điều kiện (thất bại) | Hiển thị thông báo phù hợp và nút **Xem menu**. Menu, giỏ, đặt hàng không bị ảnh hưởng |
| Tham chiếu | FR-08, AI-01 đến AI-12, BF-02 |

**Dữ liệu nhập**

| Trường | Bắt buộc | Quy tắc |
|---|:-:|---|
| Mô tả nhu cầu | Có | Văn bản tiếng Việt, 1 đến 300 ký tự. Có hướng dẫn tránh nhập tên và thông tin liên hệ |

**Tiêu chí hệ thống xét:** ngân sách, size, mức đường, mức đá, nóng/lạnh, có/không cà phê và có/không sữa. Khách tự chọn topping trong bảng tùy chọn.

**Luồng chính**

1. KH nhập mô tả nhu cầu.
2. KH bấm **Gợi ý**.
3. HT kiểm tra đầu vào và giới hạn lượt gọi. HT loại tên, SĐT và dữ liệu cá nhân nhận diện được trước khi gửi ra ngoài. Nếu không thể lọc an toàn, HT yêu cầu KH diễn đạt lại.
4. HT lấy danh sách ứng viên còn hàng, có danh mục và món đang hiển thị, có đủ thuộc tính AI. Nếu danh sách rỗng thì chọn A3 mà không gọi dịch vụ.
5. HT cùng Dịch vụ AI xác định tiêu chí từ câu nhập đã lọc.
6. HT đối chiếu các tiêu chí bằng dữ liệu thật và xác định cấu hình hợp lệ của từng món.
7. HT cùng Dịch vụ AI xếp hạng và viết lý do ngắn. HT chỉ lấy tên, giá và tình trạng từ dữ liệu DrinkHub.
8. HT kiểm tra lại món, khả năng bán, cấu hình, giá và toàn bộ tiêu chí. HT loại mục sai, bỏ mục trùng và giữ tối đa 3 mục hợp lệ.
9. HT hiển thị ảnh, tên, giá, size, mức đường, nhiệt độ, mức đá nếu áp dụng, lý do ngắn và nút **Chọn món**.
10. KH bấm **Chọn món** để mở bảng tùy chọn (UC-03). HT chọn sẵn đúng cấu hình còn hợp lệ. KH chọn topping thủ công nếu muốn, rồi xác nhận **Thêm vào giỏ**.

**Luồng thay thế**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| A1 | 6 | Có ứng viên nhưng không món nào thỏa tiêu chí (AI-06) | HT hiển thị MSG-11, gợi ý nới tiêu chí và nút **Xem menu** |
| A2 | 9 | KH bỏ qua gợi ý | KH chọn **Xem menu** hoặc tự duyệt menu (UC-01) |
| A3 | 4 | Không có ứng viên đủ điều kiện | MSG-25 và nút **Xem menu** |

**Ngoại lệ**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| E1 | 3 | Mô tả rỗng hoặc quá 300 ký tự | Chặn gửi, báo lỗi cạnh ô nhập, không gọi AI |
| E2 | 3 | Vượt 5 lượt/phút hoặc 30 lượt/ngày mỗi IP (AI-09) | MSG-13, không gọi AI |
| E3 | 3, 5 | Không thể lọc an toàn, nội dung sau lọc không còn đủ nghĩa, yêu cầu ngoài phạm vi hoặc cố ra lệnh cho HT (AI-08, AI-10) | Dùng MSG-24 để yêu cầu diễn đạt lại nếu có dữ liệu cá nhân. Dùng MSG-14 cho câu không liên quan hoặc cố ra lệnh. Nếu KH nêu dị ứng/kiêng cữ, giải thích giới hạn và không gợi ý cho yêu cầu đó. Với topping, hướng dẫn KH tự chọn ở bảng tùy chọn |
| E4 | 3 đến 9 | Dịch vụ AI lỗi hoặc hết thời gian xử lý 8 giây từ lúc gửi đến khi có phản hồi (AI-07) | MSG-12 và nút **Xem menu** |
| E5 | 8 | Kết quả có món không tồn tại, không còn bán hoặc cấu hình sai (AI-05) | Nếu còn mục hợp lệ, chỉ hiển thị các mục đó. Nếu toàn bộ kết quả từ dịch vụ sai, dùng MSG-12 |
| E6 | 10 | Món hết hàng hoặc cấu hình gợi ý không còn bán | Hết hàng dùng MSG-02 và làm mờ nút thêm. Cấu hình không còn bán dùng MSG-23. KH chọn món hoặc cấu hình khác và xác nhận trước khi thêm giỏ |

**Quy tắc nghiệp vụ**

- AI-03 hiểu “dưới X đồng” là giá cấu hình không vượt quá X (G15). Ưu tiên size nhỏ nhất nếu khách không nêu size. Giá gợi ý là giá cấu hình trước khi khách thêm topping.
- AI-04 dùng mức đường thấp nhất được phép trong nhóm ≤ 50% cho yêu cầu “ít ngọt”. Món không có mức đường phù hợp bị loại khi khách yêu cầu tiêu chí này.
- Món thiếu thuộc tính có cà phê hoặc có sữa vẫn bán được nhưng không vào danh sách ứng viên (FR-15 AC5). Sở thích “không sữa” không được diễn giải thành cam kết về dị ứng hoặc chế độ ăn.
- Nhật ký AI lưu 30 ngày và chỉ gồm thời điểm, thời lượng, mã kết quả hoặc lỗi đã quy định và số món. Menu, giỏ và đặt hàng vẫn dùng được khi AI lỗi.

---

### UC-03 — Chọn tùy chọn và thêm món vào giỏ

| Mục | Nội dung |
|---|---|
| Mô tả | Khách cấu hình món theo ý (size, đường, đá, topping, số lượng, ghi chú) và thêm vào giỏ |
| Tác nhân chính | KH |
| Kích hoạt | Khách chạm vào món ở menu (UC-01) hoặc ở gợi ý AI (UC-02) |
| Tiền điều kiện | Món đang hiển thị và còn hàng |
| Hậu điều kiện (thành công) | Giỏ trong trình duyệt có thêm hoặc gộp một dòng. Chưa tạo đơn |
| Hậu điều kiện (thất bại) | Giỏ không đổi |
| Tham chiếu | FR-02, FR-03, BR-01 đến BR-05, BR-10, BF-03 |

**Dữ liệu nhập**

| Trường | Bắt buộc | Quy tắc |
|---|:-:|---|
| Size | Có | Một trong các size Admin bật cho món. Chọn sẵn size mặc định. Giá theo size (BR-01) |
| Mức đường | Có (nếu món bật) | 0%, 30%, 50%, 70%, 100% theo cấu hình món (G01). Không đổi giá |
| Mức đá | Có khi chọn Lạnh | Chọn giá trị được cấu hình cho món. Không đổi giá |
| Nhiệt độ | Có (nếu món "Cả hai") | Nóng hoặc Lạnh (G17). Đá chỉ áp dụng khi chọn Lạnh |
| Topping | Không | Chọn trong topping được phép và còn hàng. Mỗi topping cộng giá niêm yết |
| Số lượng | Có | Số nguyên từ 1 đến 10, mặc định 1 (BR-10) |
| Ghi chú món | Không | Tối đa 100 ký tự (GU-01). Không đổi giá |

**Luồng chính**

1. KH chạm vào món.
2. HT làm mới dữ liệu rồi mở bảng chọn. HT hiển thị tùy chọn đang áp dụng, giá và các lựa chọn mặc định. Mức đá chỉ xuất hiện khi chọn Lạnh.
3. KH đổi size. HT cập nhật giá ngay.
4. KH chọn mức đường, mức đá, nhiệt độ (nếu có).
5. KH chọn topping. HT cộng giá từng topping vào thành tiền.
6. KH nhập số lượng và ghi chú (tùy chọn).
7. KH bấm **Thêm vào giỏ**.
8. HT chuẩn hóa cấu hình, gộp các dòng giống nhau để kiểm tra giới hạn (BR-10) và chỉ lưu thay đổi khi hợp lệ. HT cập nhật số ly và tạm tính.

**Luồng thay thế**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| A1 | 8 | Đã có dòng cùng món, size, đường, đá, nhiệt độ, tập topping và ghi chú | Gộp số lượng vào dòng đó, không tạo dòng mới |
| A2 | 8 | Cùng món nhưng khác một thuộc tính | Tạo dòng riêng |
| A3 | 2 | Mở từ gợi ý AI | Chọn sẵn size, nhiệt độ, mức đường và mức đá áp dụng nếu cấu hình vẫn bán được. KH xác nhận trước khi thêm |
| A4 | 7 | KH đóng bảng chọn | Không thêm gì, giỏ không đổi |

**Ngoại lệ**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| E1 | 5 | Topping đã ẩn, gỡ liên kết hoặc hết | Topping ẩn hoặc gỡ liên kết không được hiển thị. Topping hết có nhãn và không chọn được |
| E2 | 6, 8 | Số lượng ngoài 1 đến 10 hoặc dòng sau khi gộp vượt 10 | MSG-06, giữ nguyên giỏ |
| E3 | 8 | Tổng số ly trong giỏ sẽ vượt 20 | MSG-07, không thêm |
| E4 | 2 | Món vừa hết hàng khi mở bảng | MSG-02, nút thêm bị khóa |

**Quy tắc nghiệp vụ**

- Thành tiền dòng = (giá size + tổng giá topping) × số lượng (BR-02).
- Mức đường, mức đá, ghi chú không đổi giá (BR-01).

---

### UC-04 — Quản lý giỏ hàng

| Mục | Nội dung |
|---|---|
| Mô tả | Khách xem, sửa, xóa các dòng trong giỏ trước khi đặt |
| Tác nhân chính | KH |
| Kích hoạt | Khách mở giỏ hàng từ thanh giỏ cố định |
| Tiền điều kiện | Không có (giỏ rỗng vẫn mở được) |
| Hậu điều kiện (thành công) | Giỏ phản ánh thay đổi của khách. Tạm tính cập nhật |
| Hậu điều kiện (thất bại) | Giỏ giữ nguyên |
| Tham chiếu | FR-03, BR-02, BR-10, G05, GB-05, GB-06, BF-03 |

**Luồng chính**

1. KH mở giỏ hàng.
2. HT làm mới giá và khả năng bán của các dòng (GB-05). HT hiển thị món, tùy chọn, số lượng, đơn giá size và từng topping, thành tiền và tạm tính.
3. KH đổi số lượng hoặc xóa dòng.
4. HT chuẩn hóa cấu hình và gộp dòng giống nhau. Nếu vượt 10 ly/dòng hoặc 20 ly/đơn, HT báo lỗi và giữ nguyên giỏ. Nếu hợp lệ, HT cập nhật thành tiền, tổng số ly và tạm tính.
5. KH bấm **Tiếp tục** để sang UC-05.

**Luồng thay thế**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| A1 | 2 | Giỏ rỗng | Hiển thị trạng thái rỗng và nút quay lại menu |
| A2 | 3 | KH muốn sửa tùy chọn của dòng | Mở bảng tùy chọn (UC-03) với giá trị hiện tại. Lưu thay đổi và gộp dòng giống nhau nếu kết quả nằm trong giới hạn |
| A3 | 2 | Ngoài giờ mở cửa | Giỏ vẫn dùng được, nút **Tiếp tục/Đặt hàng** bị khóa kèm MSG-01 |

**Ngoại lệ**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| E1 | 2 | Danh mục, món, size hoặc topping không còn bán, hoặc tùy chọn không hợp lệ | Đánh dấu từng dòng, yêu cầu sửa hoặc xóa trước khi đặt (MSG-02) |
| E2 | 2 | Giá đã đổi | Cập nhật giá hiển thị và báo thay đổi (MSG-03) |
| E3 | 2 | Giỏ lưu trình duyệt quá 24 giờ hoặc dữ liệu hỏng (GB-06) | Làm trống giỏ, thông báo giỏ đã hết hạn |
| E4 | 2 | Không làm mới được giá | Vẫn hiển thị giỏ. Việc kiểm tra bắt buộc thực hiện ở UC-05 |
| E5 | 4 | Số lượng sau chuẩn hóa vượt 10 một dòng hoặc 20 ly một đơn | MSG-06 hoặc MSG-07, giữ nguyên giỏ |

**Quy tắc nghiệp vụ:** giỏ lưu trong trình duyệt, giữ khi tải lại (G05). Giá trong giỏ chỉ là tạm tính, giá chính thức do server tính khi đặt (BR-03).

---

### UC-05 — Đặt hàng

| Mục | Nội dung |
|---|---|
| Mô tả | Khách xác nhận giỏ hàng, nhập thông tin liên hệ và tạo đơn lấy tại quầy |
| Tác nhân chính | KH |
| Kích hoạt | Khách bấm **Đặt hàng** ở màn hình giỏ |
| Tiền điều kiện | Giỏ không rỗng. Đơn mới chỉ được nhận trong giờ mở cửa |
| Hậu điều kiện (thành công) | Đơn **Mới**, thanh toán **Chưa thanh toán**, có mã đơn, có bản chụp tên món, tùy chọn, đơn giá, tổng tiền. Có bản ghi lịch sử trạng thái đầu tiên. Giỏ được làm trống |
| Hậu điều kiện (thất bại) | Không tạo đơn dở dang. Giỏ được giữ |
| Tham chiếu | FR-04, FR-05, BR-02, BR-03, BR-07, BR-09 đến BR-12, BR-14, BF-04 |

**Dữ liệu nhập**

| Trường | Bắt buộc | Quy tắc |
|---|:-:|---|
| Họ tên | Có | 2 đến 50 ký tự (BR-12) |
| Số điện thoại | Có | SĐT Việt Nam 10 chữ số bắt đầu bằng 0, chấp nhận nhập +84 và tự chuẩn hóa (BR-12, G11) |
| Ghi chú đơn | Không | Tối đa 200 ký tự (GU-01) |
| Cấu hình và báo giá đã hiển thị | Có | Mỗi dòng gồm món, size, nhiệt độ, đường, đá, tập topping, ghi chú, số lượng, đơn giá size, đơn giá từng topping và thành tiền |
| Khóa chống trùng | Có | Giữ nguyên cho lần gửi lại cùng nội dung. Tạo khóa mới khi KH xác nhận báo giá thay đổi hoặc thay đổi yêu cầu |

**Luồng chính**

1. KH nhập họ tên, SĐT, ghi chú đơn (tùy chọn). HT kiểm tra định dạng ngay khi nhập.
2. KH bấm **Đặt hàng**. HT đối chiếu khóa với nội dung yêu cầu. Khóa đã thành công với cùng nội dung trả lại kết quả đã tạo trước khi kiểm tra lại điều kiện có thể đổi. Cùng khóa khác nội dung bị từ chối.
3. Với yêu cầu mới, server kiểm tra giờ theo Asia/Ho_Chi_Minh. Nhận từ đúng giờ mở đến trước giờ đóng (BR-09).
4. HT kiểm tra họ tên, chuẩn hóa SĐT, chuẩn hóa và gộp cấu hình giống nhau. HT yêu cầu giỏ không rỗng và tối đa 10 ly mỗi dòng, 20 ly mỗi đơn.
5. HT kiểm tra size và tùy chọn thuộc món. Danh mục và món phải đang hiển thị. Topping phải còn liên kết với món và đang hiển thị.
6. HT kiểm tra món và từng topping còn hàng. HT trả đầy đủ các dòng bị ảnh hưởng nếu có lỗi bán hoặc cấu hình.
7. HT tính lại và so sánh đơn giá size, đơn giá từng topping và thành tiền từng dòng với báo giá KH đã xem, kể cả khi tổng đơn không đổi.
8. HT kiểm tra dưới 3 đơn đang hoạt động trên SĐT chuẩn hóa. Đơn hoạt động gồm **Mới**, **Đã xác nhận**, **Đang pha chế** và **Sẵn sàng nhận**.
9. HT xác nhận lại điều kiện khi lưu. Kiểm tra giới hạn theo SĐT và tạo đơn thực hiện nguyên tử. HT lưu đơn **Mới**, các dòng, topping, bản chụp tên, giá và tùy chọn, mã đơn, hạn nhận đã chốt, lịch sử đầu tiên và kết quả của khóa trong một giao dịch.
10. HT hiển thị mã đơn có nút sao chép, món và tổng tiền, địa chỉ, SĐT, hạn nhận đã chốt và hướng dẫn thanh toán tiền mặt tại quầy. HT cung cấp liên kết tra cứu (UC-06).
11. HT làm trống giỏ sau khi xác nhận thành công. Đơn mới xuất hiện ở màn hình quản lý theo mục tiêu UC-10.

**Luồng thay thế**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| A1 | 7, 9 | Ít nhất một đơn giá hoặc giá dòng đổi (FR-04 AC3) | Không tạo đơn. HT hiển thị các thành phần giá đổi và tổng. Sau khi KH xác nhận, gửi báo giá mới kèm khóa mới và kiểm tra lại từ bước 2. Lặp lại nếu giá tiếp tục đổi |
| A2 | 10 | KH muốn xem tiến độ | Chuyển UC-06 |

**Ngoại lệ**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| E1 | 3 | Ngoài giờ mở cửa | Từ chối, MSG-01. Từ chối cả khi gọi trực tiếp API (FR-04 AC4). Giỏ được giữ |
| E2 | 4 | Tên hoặc SĐT không hợp lệ | MSG-05, MSG-04, đánh dấu trường lỗi, không tạo đơn |
| E3 | 4 | Vượt giới hạn ly | MSG-06, MSG-07 |
| E4 | 5, 9 | Danh mục, món, size, topping hoặc cấu hình không hợp lệ, bị ẩn hoặc mất liên kết | MSG-23. Đánh dấu các dòng lỗi, yêu cầu sửa hoặc xóa |
| E5 | 6 | Món hoặc topping đã hết | Không tạo đơn. Trả toàn bộ dòng bị ảnh hưởng một lần, đánh dấu từng dòng, MSG-02 (FR-04 AC2) |
| E6 | 8, 9 | SĐT chuẩn hóa có đủ 3 đơn đang hoạt động | MSG-08 kèm SĐT cửa hàng. Nếu hai yêu cầu tranh suất cuối, chỉ một yêu cầu tạo được đơn |
| E7 | 2 | Gửi lại hoặc đổi nội dung khi dùng khóa cũ | Cùng khóa và cùng nội dung chỉ có một đơn, kể cả khi gửi đồng thời. Sau thành công, HT trả lại kết quả đã lưu. Cùng khóa khác nội dung bị từ chối với MSG-22 |
| E8 | 9 | Lỗi hệ thống khi lưu | Hoàn tác giao dịch, không tạo đơn. Hiển thị lỗi chung, giữ giỏ, cho thử lại |
| E9 | 9 | Trùng mã đơn khi sinh | Sinh lại mã và thử lại vài lần trước khi báo lỗi |
| E10 | 2 | Vượt giới hạn tạo đơn theo IP (GB-04) | MSG-20 |

**Quy tắc nghiệp vụ**

- BR-08: MVP chỉ thanh toán tiền mặt tại quầy khi nhận đồ.
- BR-09: khách lấy tại quầy sớm nhất có thể. Hạn nhận lưu lúc tạo đơn bằng giờ đóng áp dụng cho đơn cộng 30 phút, là giờ giao muộn nhất tại quầy nếu đơn còn hiệu lực. Khách liên hệ cửa hàng nếu đến trễ. Cửa hàng liên hệ khách nếu không thể giao đúng khung đã báo.
- Server tính lại giá và xác nhận giờ tiếp nhận, cấu hình và khả năng bán ở lần kiểm tra cuối. Báo giá trình duyệt dùng để nhận diện thay đổi (BR-03, BR-07).

---

### UC-06 — Tra cứu đơn

| Mục | Nội dung |
|---|---|
| Mô tả | Khách xem trạng thái và nội dung đơn bằng mã đơn và SĐT |
| Tác nhân chính | KH |
| Kích hoạt | Khách vào trang tra cứu, hoặc theo liên kết từ trang đặt thành công |
| Tiền điều kiện | Khách có mã đơn và SĐT đã dùng khi đặt |
| Hậu điều kiện (thành công) | Cấp phiên tra cứu có thời hạn, giới hạn đúng đơn và hiển thị đơn. Dữ liệu đơn giữ nguyên |
| Hậu điều kiện (thất bại) | Hiển thị thông báo chung, không lộ thông tin đơn |
| Tham chiếu | FR-06, NFR-06, NFR-07, BF-05 |

**Dữ liệu nhập**

| Trường | Bắt buộc | Quy tắc |
|---|:-:|---|
| Mã đơn | Có | Dạng `DH-XXXXXX`, không phân biệt hoa/thường, bỏ khoảng trắng thừa |
| Số điện thoại | Có | Chuẩn hóa như UC-05 (BR-12) |

**Luồng chính**

1. KH nhập mã đơn và SĐT.
2. HT chuẩn hóa và đối chiếu **cả hai** trường, giới hạn 10 lần xác minh/phút mỗi IP. Khi khớp, HT cấp phiên có thời hạn chỉ cho đơn đó.
3. HT hiển thị trạng thái, các mốc thời gian, món và tùy chọn, tổng tiền, thanh toán, tên, địa chỉ, SĐT cửa hàng và hướng dẫn nhận.
4. Khi trang đang mở ở tiền cảnh và đơn đang hoạt động, HT làm mới theo phiên khoảng 12 giây/lần, với giới hạn riêng cho lượt làm mới. Mục tiêu demo là cập nhật trong 15 giây đầu cuối. Dừng tự làm mới ở trạng thái cuối.

**Luồng thay thế**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| A1 | 3 | Đơn **Sẵn sàng nhận** | Hiển thị mã đơn, địa chỉ, SĐT, hạn nhận đã chốt và hướng dẫn đến quầy. Khách liên hệ nếu đến trễ |
| A2 | 3 | Đơn **Đã hủy** | Hiển thị nhãn lý do công khai nếu có. Với lý do nội bộ **Khác**, hiển thị “Cửa hàng đã hủy đơn” |
| A3 | 3 | Đơn **Mới** và phiên tra cứu còn hiệu lực | Hiển thị nút **Hủy đơn** (UC-07) |

**Ngoại lệ**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| E1 | 2 | Sai mã hoặc sai SĐT | Hiển thị cùng một thông báo MSG-09, không tiết lộ trường nào sai (FR-06 AC2) |
| E2 | 2 | Vượt 10 lần xác minh mã đơn và SĐT/phút theo IP (GB-04) | MSG-20. Các lượt làm mới đã xác minh không dùng chung giới hạn này |
| E3 | 4 | Mất kết nối khi tự làm mới | Giữ dữ liệu lần cuối, hiển thị "Đang thử kết nối lại" và thời điểm cập nhật gần nhất |
| E4 | 4 | Phiên hết hạn hoặc không thuộc đơn | MSG-26. Từ chối trả dữ liệu mới, yêu cầu xác minh lại mã đơn và SĐT |

**Quy tắc nghiệp vụ:** phiên tra cứu chỉ dùng để xem đơn đã xác minh và hủy theo UC-07. Không đưa SĐT vào URL tra cứu hoặc URL làm mới.

---

### UC-07 — Khách hủy đơn

| Mục | Nội dung |
|---|---|
| Mô tả | Khách tự hủy đơn khi cửa hàng chưa xác nhận |
| Tác nhân chính | KH |
| Kích hoạt | Khách bấm **Hủy đơn** trên trang tra cứu |
| Tiền điều kiện | Phiên tra cứu còn hiệu lực cho đúng đơn. Đơn đang ở trạng thái **Mới** |
| Hậu điều kiện (thành công) | Đơn **Đã hủy**, lưu lý do (nếu có), người hủy là Khách, thời điểm hủy. Đơn không còn tính vào giới hạn 3 đơn |
| Hậu điều kiện (thất bại) | Đơn giữ nguyên trạng thái |
| Tham chiếu | FR-07, BR-11, mục 6.3 của PRD, BF-06 |

**Dữ liệu nhập**

| Trường | Bắt buộc | Quy tắc |
|---|:-:|---|
| Lý do hủy | Không | Tối đa 200 ký tự (GU-01) |

**Luồng chính**

1. KH mở đơn ở trang tra cứu (UC-06), bấm **Hủy đơn**.
2. HT hiển thị hộp xác nhận kèm ô lý do tùy chọn.
3. KH xác nhận hủy.
4. HT xác minh phiên đúng đơn rồi kiểm tra lại đơn còn **Mới** và **Chưa thanh toán**.
5. HT đổi sang **Đã hủy** và ghi lịch sử (người hủy: Khách, lý do, thời điểm) trong cùng giao dịch, với điều kiện trạng thái tại bước 4 vẫn đúng.
6. HT hiển thị đơn **Đã hủy**. Màn hình quản lý hiển thị đơn **Đã hủy** ở lần làm mới kế tiếp.

**Luồng thay thế**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| A1 | 3 | KH bấm **Không hủy** | Đóng hộp, đơn giữ nguyên |

**Ngoại lệ**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| E1 | 1 | Đơn từ **Đã xác nhận** trở đi | Không hiển thị nút hủy, hiển thị MSG-10 kèm SĐT cửa hàng. KH liên hệ cửa hàng, cửa hàng hủy theo UC-13 |
| E2 | 4 | Nhân viên vừa xác nhận trước khi KH bấm (đua thao tác) | Từ chối hủy, MSG-10, làm mới trạng thái |
| E3 | 4 | Đơn đã hủy rồi | Không cho hủy lại (FR-07 AC4) |
| E4 | 4 | Phiên tra cứu hết hạn, không hợp lệ hoặc thuộc đơn khác | Từ chối hủy với MSG-26. Yêu cầu xác minh lại ở UC-06 |

---

## 5. Đặc tả use case khu vực quản lý

### UC-08 — Đăng nhập và tự đổi mật khẩu

| Mục | Nội dung |
|---|---|
| Mô tả | Nhân viên hoặc Admin đăng nhập và đổi mật khẩu của mình |
| Tác nhân chính | NV, AD |
| Kích hoạt | Truy cập khu vực quản lý khi chưa đăng nhập |
| Tiền điều kiện | Tài khoản tồn tại và đang hoạt động |
| Hậu điều kiện (thành công) | Phiên đăng nhập có thời hạn được tạo. Giao diện và API cấp quyền theo vai trò sau khi hoàn thành yêu cầu đổi mật khẩu nếu có |
| Hậu điều kiện (thất bại) | Không tạo phiên |
| Tham chiếu | FR-09, NFR-05, BF-13 |

**Dữ liệu nhập**

| Trường | Bắt buộc | Quy tắc |
|---|:-:|---|
| Tên đăng nhập | Có | 4 đến 30 ký tự. Chấp nhận tên thường hoặc định danh dạng email chữ thường theo GU-03 |
| Mật khẩu | Có | Thông tin xác thực khi đăng nhập. Mật khẩu mới phải đạt GU-03 và khác mật khẩu hiện tại |

**Luồng chính**

1. NV/AD truy cập khu vực quản lý. HT chuyển đến trang đăng nhập (FR-09 AC1).
2. NV/AD nhập tên đăng nhập và mật khẩu, bấm **Đăng nhập**.
3. HT kiểm tra thông tin và tài khoản đang hoạt động.
4. HT tạo phiên có thời hạn (GU-04). Nếu đây là lần đầu dùng mật khẩu tạm sau khi tạo hoặc đặt lại, phiên chỉ cho phép đổi mật khẩu và đăng xuất.
5. Khi đủ điều kiện, HT chuyển đến màn hình đơn (UC-10). Menu và API quản lý dùng quyền của vai trò hiện tại.

**Luồng thay thế**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| A1 | 4 | Đăng nhập bằng mật khẩu tạm | HT mở màn đổi mật khẩu. NV/AD nhập mật khẩu mới hợp lệ. HT lưu dạng băm, bỏ yêu cầu đổi và cấp phiên mới theo vai trò |
| A2 | 5 | NV/AD chủ động đổi mật khẩu của mình | Xác minh mật khẩu hiện tại, kiểm tra mật khẩu mới rồi lưu dạng băm. HT thu hồi các phiên cũ và cấp phiên mới |

**Ngoại lệ**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| E1 | 3 | Sai thông tin | MSG-18, không tiết lộ trường nào sai (FR-09 AC2) |
| E2 | 3 | Tài khoản bị vô hiệu hóa | MSG-18, không đăng nhập được (FR-09 AC4) |
| E3 | 3 | Sai liên tiếp 5 lần | Khóa tạm 5 phút (GB-09), hiển thị MSG-20 |
| E4 | – | NV gọi chức năng của Admin (giao diện hoặc API) | Từ chối MSG-19, HTTP 403, không đổi dữ liệu (FR-09 AC3) |
| E5 | – | Phiên hết hạn khi đang thao tác | Chuyển về đăng nhập, thao tác dở không được lưu |
| E6 | 4 | Gọi API quản lý trước khi hoàn tất đổi mật khẩu tạm | Server từ chối với MSG-28. Phiên giới hạn chỉ dùng để đổi mật khẩu và đăng xuất |
| E7 | 4, 5 | Mật khẩu mới không hợp lệ hoặc mật khẩu hiện tại không khớp | Báo lỗi, giữ nguyên mật khẩu và quyền của phiên hiện tại |

---

### UC-09 — Đăng xuất

| Mục | Nội dung |
|---|---|
| Mô tả | Kết thúc phiên đăng nhập |
| Tác nhân chính | NV, AD |
| Kích hoạt | Bấm **Đăng xuất** |
| Tiền điều kiện | Đang đăng nhập |
| Hậu điều kiện (thành công) | Phiên bị hủy. Quay về trang đăng nhập. Gọi API quản lý với phiên cũ bị từ chối |
| Tham chiếu | FR-09, BF-13 |

**Luồng chính**

1. NV/AD bấm **Đăng xuất**.
2. HT hủy phiên ở server và xóa thông tin phiên ở trình duyệt.
3. HT chuyển đến trang đăng nhập.

**Ngoại lệ:** nếu không liên lạc được server khi đăng xuất, HT vẫn xóa thông tin phiên ở trình duyệt và hiển thị trang đăng nhập.

---

### UC-10 — Xem danh sách và chi tiết đơn

| Mục | Nội dung |
|---|---|
| Mô tả | Nhân viên theo dõi hàng đợi đơn và xem chi tiết từng đơn |
| Tác nhân chính | NV, AD |
| Kích hoạt | Vào màn hình đơn sau khi đăng nhập, hoặc khi có đơn **Mới** |
| Tiền điều kiện | Đã đăng nhập (UC-08) |
| Hậu điều kiện (thành công) | Hiển thị danh sách hoặc chi tiết đơn. Không thay đổi dữ liệu |
| Tham chiếu | FR-10, G09, GB-03, BF-07 |

**Luồng chính**

1. HT hiển thị danh sách **đơn đang xử lý** (Mới, Đã xác nhận, Đang pha chế, Sẵn sàng nhận), đơn cũ nhất lên trước.
2. HT tự làm mới khoảng 8 giây/lần khi trang ở tiền cảnh. Đơn **Mới** được làm nổi bật.
3. NV lọc theo trạng thái hoặc tìm theo mã đơn hoặc SĐT chuẩn hóa (FR-10 AC4, GB-03). Có thể xem đơn **Hoàn thành** và **Đã hủy**.
4. NV mở chi tiết một đơn.
5. HT hiển thị mã đơn, tên, SĐT, từng dòng món với đủ tùy chọn và ghi chú, ghi chú đơn, tổng tiền, trạng thái thanh toán, lịch sử đổi trạng thái (ai, lúc nào, lý do nếu có).

**Luồng thay thế**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| A1 | 5 | NV chọn hành động hợp lệ ở chi tiết đơn | Chuyển UC-11, UC-12 hoặc UC-13 |
| A2 | 3 | Không có đơn khớp bộ lọc | Hiển thị trạng thái rỗng |

**Ngoại lệ**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| E1 | 2 | Mất kết nối khi làm mới | Hiển thị "Mất kết nối, dữ liệu có thể cũ", tự thử lại, chặn đổi trạng thái đến khi nối lại |
| E2 | – | Hết phiên | Chuyển về đăng nhập (FR-09 AC1) |

**Quy tắc nghiệp vụ:** trong kịch bản demo có kết nối ổn định, đơn mới xuất hiện trong tối đa 10 giây đầu cuối mà không cần tải lại trang (FR-10 AC1). NV và AD xem cùng dữ liệu đơn.

---

### UC-11 — Cập nhật trạng thái đơn

| Mục | Nội dung |
|---|---|
| Mô tả | Nhân viên chuyển đơn qua các bước xử lý: xác nhận, bắt đầu pha chế, sẵn sàng nhận |
| Tác nhân chính | NV, AD |
| Kích hoạt | Nhân viên chọn hành động ở chi tiết đơn |
| Tiền điều kiện | Đã mở chi tiết đơn (UC-10). Đơn không ở trạng thái cuối |
| Hậu điều kiện (thành công) | Đơn sang trạng thái kế tiếp và có bản ghi lịch sử. Trang tra cứu làm mới theo UC-06 |
| Hậu điều kiện (thất bại) | Trạng thái đơn giữ nguyên |
| Tham chiếu | FR-11, mục 6.2 của PRD, BR-15, G07, G08, BF-07 |

**Bảng hành động hợp lệ**

| Trạng thái hiện tại | Hành động hiển thị | Trạng thái sau |
|---|---|---|
| Mới | Xác nhận | Đã xác nhận |
| Đã xác nhận | Bắt đầu pha chế | Đang pha chế |
| Đang pha chế | Sẵn sàng nhận | Sẵn sàng nhận |
| Sẵn sàng nhận, Chưa thanh toán | Đã thu tiền (UC-12), Hủy nếu đủ điều kiện (UC-13) | Sẵn sàng nhận, Đã thanh toán hoặc Đã hủy |
| Sẵn sàng nhận, Đã thanh toán | Hoàn thành (UC-12) | Hoàn thành |

Hành động **Hủy** do UC-13 xử lý. UC-12 mô tả hai thao tác tại quầy và cách tiếp tục khi tải lại.

**Luồng chính**

1. NV chọn hành động tương ứng với trạng thái hiện tại (chỉ hiển thị hành động hợp lệ, FR-11 AC1).
2. HT gửi yêu cầu kèm trạng thái đơn và trạng thái thanh toán hiện tại mà NV đang thấy.
3. HT kiểm tra hai trạng thái, quyền và chuyển trạng thái hợp lệ theo bảng 6.2 của PRD.
4. HT cập nhật trạng thái và ghi lịch sử (từ, đến, người thực hiện, thời điểm) trong cùng giao dịch, với điều kiện cả hai trạng thái còn khớp.
5. HT cập nhật danh sách và chi tiết đơn.

**Ngoại lệ**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| E1 | 3 | Hai nhân viên cùng thao tác đơn | Thao tác đến trước có hiệu lực. Người sau nhận MSG-15, màn hình làm mới (FR-11 AC4) |
| E2 | 3 | Gọi API với chuyển trạng thái không hợp lệ (ví dụ Mới thẳng Hoàn thành) | Từ chối, không đổi dữ liệu (FR-11 AC2) |
| E3 | 3 | Đơn đã ở trạng thái cuối | Từ chối, không có hành động nào hiển thị |

**Quy tắc nghiệp vụ:** không lùi trạng thái (G08). Không sửa nội dung đơn, muốn đổi thì hủy và khách đặt lại (BR-15, G07).

---

### UC-12 — Ghi nhận thu tiền và hoàn thành đơn

| Mục | Nội dung |
|---|---|
| Mô tả | Nhân viên thu tiền mặt tại quầy, ghi nhận đã thu, rồi hoàn thành đơn sau khi giao |
| Tác nhân chính | NV, AD |
| Kích hoạt | Khách đến quầy khi đơn **Sẵn sàng nhận** |
| Tiền điều kiện | Đơn ở **Sẵn sàng nhận**. **Chưa thanh toán** cho phép ghi nhận thu. **Đã thanh toán** cho phép hoàn thành |
| Hậu điều kiện (thành công) | Đơn **Hoàn thành**, thanh toán **Đã thanh toán**, có bản ghi thu tiền (số tiền, người thu, thời điểm) |
| Hậu điều kiện (thất bại) | Thao tác thất bại giữ nguyên dữ liệu. Lần ghi thu đã thành công trước đó vẫn có hiệu lực |
| Tham chiếu | FR-11, FR-12, BR-08, BF-08 |

**Luồng chính**

1. KH đến quầy và đọc mã đơn (hoặc tên, SĐT).
2. NV lọc danh sách theo **Sẵn sàng nhận** hoặc tìm theo mã đơn, SĐT (UC-10), đối chiếu tên và các món.
3. NV nhận tiền mặt. Khi đã nhận tiền, NV chọn **Đã thu tiền**.
4. HT hiển thị hộp xác nhận có mã đơn và số tiền đúng bằng tổng đơn. NV đối chiếu rồi xác nhận.
5. Trong cùng giao dịch, HT kiểm tra đơn **Sẵn sàng nhận** và **Chưa thanh toán**, lưu duy nhất một bản ghi thu với số tiền, nhân viên thu, thời điểm và cập nhật **Đã thanh toán**. Đơn giữ **Sẵn sàng nhận**.
6. Sau khi giao đồ và kiểm tra việc bàn giao thực tế, NV chọn **Hoàn thành**.
7. HT kiểm tra **Sẵn sàng nhận** và **Đã thanh toán**, rồi cập nhật **Hoàn thành** và ghi lịch sử trong cùng giao dịch.
8. Đơn rời danh sách đang xử lý. Khách thấy đơn **Hoàn thành** ở trang tra cứu.

**Luồng thay thế**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| A1 | 2 | Khách không đến nhận sau ít nhất 30 phút kể từ lúc sẵn sàng, đơn vẫn chưa thanh toán | NV quyết định hủy theo UC-13 với lý do **Khách không đến nhận**. Mốc chờ này tính riêng với hạn nhận ghi lúc đặt |
| A2 | 2, 5 | Mở lại đơn hoặc tải lại sau khi đã ghi nhận thu tiền | HT tải dữ liệu đã lưu, hiển thị **Đã thanh toán** và chỉ cho **Hoàn thành** trong các thao tác đổi trạng thái |
| A3 | 4 | NV bỏ qua xác nhận | Đóng hộp thoại, giữ nguyên thanh toán |

**Ngoại lệ**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| E1 | 7 | Gửi **Hoàn thành** khi đơn chưa thanh toán | MSG-16, không đổi trạng thái (FR-12 AC1) |
| E2 | 5 | Đơn không ở **Sẵn sàng nhận** | Từ chối ghi nhận thu tiền (FR-12 AC3) |
| E3 | 5 | Đã ghi nhận hoặc hai người ghi nhận đồng thời | Chỉ một bản ghi thu. Lần sau tải trạng thái hiện tại, không ghi lại (FR-12 AC2) |
| E4 | 5, 6 | Ghi nhầm hoặc có tranh chấp số tiền | NV báo Admin đối soát ngoài hệ thống. Giữ bản ghi đã lưu và chỉ đánh dấu hoàn thành nếu thực tế đã thu đúng và giao đúng |
| E5 | 5, 7 | Trạng thái đơn hoặc thanh toán đã đổi | Từ chối thao tác lỗi thời, MSG-15 và làm mới |

**Quy tắc nghiệp vụ:** ghi nhận thu, hủy và hoàn thành cùng kiểm tra trạng thái đơn lẫn thanh toán để chỉ một thao tác hợp lệ thắng khi có tranh chấp. Đã ghi thu thì giữ nguyên bản ghi và quyền hủy bị khóa. MVP xử lý tiền mặt tại quầy (BR-08).

---

### UC-13 — Hủy đơn bởi cửa hàng

| Mục | Nội dung |
|---|---|
| Mô tả | Nhân viên hoặc Admin hủy đơn đang hoạt động và chưa thanh toán, kèm lý do |
| Tác nhân chính | NV, AD |
| Kích hoạt | Nhân viên chọn **Hủy** ở chi tiết đơn |
| Tiền điều kiện | Đơn ở **Mới**, **Đã xác nhận**, **Đang pha chế** hoặc **Sẵn sàng nhận**, và chưa **Đã thanh toán** (GB-02) |
| Hậu điều kiện (thành công) | Đơn **Đã hủy**, lưu lý do, người hủy, thời điểm. Khách thấy nhãn lý do công khai |
| Hậu điều kiện (thất bại) | Đơn giữ nguyên |
| Tham chiếu | FR-13, mục 6.3 của PRD, GB-07, BF-09 |

**Dữ liệu nhập**

| Trường | Bắt buộc | Quy tắc |
|---|:-:|---|
| Lý do hủy (chọn nhanh) | Có | Khách yêu cầu, Khách không đến nhận, Hết nguyên liệu, Đặt nhầm hoặc trùng đơn, Khác (GB-07) |
| Chi tiết lý do | Có nếu chọn **Khác** | 3 đến 200 ký tự nếu nhập. Chỉ hiển thị nội bộ trong chi tiết hủy |

**Luồng chính**

1. NV chọn **Hủy** ở chi tiết đơn.
2. HT hiển thị hộp xác nhận với lý do bắt buộc.
3. NV chọn lý do, nhập chi tiết nếu cần và xác nhận.
4. HT kiểm tra lý do, chi tiết bắt buộc nếu chọn **Khác**, trạng thái đơn và **Chưa thanh toán**. Lý do **Khách không đến nhận** yêu cầu đơn đã **Sẵn sàng nhận** ít nhất 30 phút.
5. HT đổi sang **Đã hủy** và ghi lịch sử (người hủy, lý do, chi tiết nếu có, thời điểm) trong cùng giao dịch, với điều kiện cả hai trạng thái vẫn hợp lệ.
6. Đơn rời danh sách đang xử lý. Trang tra cứu hiển thị **Đã hủy** và nhãn lý do. Lý do **Khác** hiển thị “Cửa hàng đã hủy đơn”.

**Ngoại lệ**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| E1 | 4 | Thiếu lý do hoặc thiếu chi tiết bắt buộc khi chọn **Khác** | MSG-17, không hủy (FR-13 AC1) |
| E2 | 1 | Đơn **Hoàn thành** hoặc **Đã hủy** | Không hiển thị hành động hủy (FR-13 AC2) |
| E3 | 4 | Đơn đã **Đã thanh toán** | MSG-21 (GB-02) |
| E4 | 4 | Trạng thái đơn đã bị người khác đổi | MSG-15, làm mới |
| E5 | 4 | Chọn **Khách không đến nhận** trước ngưỡng 30 phút hoặc khi đơn chưa sẵn sàng | MSG-27, đơn giữ nguyên (FR-13 AC4) |

**Quy tắc nghiệp vụ:** nhân viên hủy thủ công, kể cả trường hợp khách không đến. Đồng hồ chờ khách không đến bắt đầu lúc đơn sẵn sàng, độc lập với giờ giao tại quầy. Khi hủy đơn đã xác nhận, nhân viên liên hệ khách qua SĐT trên đơn.

---

### UC-14 — Bật/tắt còn hàng món và topping

| Mục | Nội dung |
|---|---|
| Mô tả | Nhân viên cập nhật tình trạng còn/hết của món và topping bằng một thao tác |
| Tác nhân chính | NV, AD |
| Kích hoạt | Món hoặc topping hết hoặc có lại |
| Tiền điều kiện | Đã đăng nhập |
| Hậu điều kiện (thành công) | Cờ còn hàng cập nhật. Ghi nhật ký (ai, lúc nào, đối tượng, giá trị mới) |
| Hậu điều kiện (thất bại) | Công tắc trở về giá trị cũ |
| Tham chiếu | FR-14, BR-06, BR-07, NFR-11, BF-10 |

**Luồng chính**

1. NV mở màn hình **Tình trạng món**.
2. HT hiển thị danh sách món và topping kèm công tắc còn/hết, lọc theo danh mục.
3. NV gạt công tắc của một món hoặc một topping.
4. HT cập nhật ngay và ghi nhật ký.
5. Khách thấy trạng thái mới khi tải lại menu, mở giỏ hoặc mở bảng tùy chọn (FR-14 AC1). Topping hết không chọn được ở món có topping đó (FR-14 AC2).

**Ngoại lệ**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| E1 | 3 | Hai nhân viên gạt cùng công tắc | Giá trị cuối cùng có hiệu lực, giao diện làm mới theo giá trị hiện tại |
| E2 | 4 | Lỗi lưu | Công tắc trở về giá trị cũ, hiển thị lỗi |

**Quy tắc nghiệp vụ**

- Còn/hết theo **món** và **topping**, không theo size, không theo nguyên liệu (BR-06).
- Bật còn hàng chỉ đổi tình trạng tồn tại quầy. Admin quản lý riêng trạng thái hiển thị.
- Đơn đã tạo **không bị ảnh hưởng** (FR-14 AC3). Nhân viên tự xử lý bằng UC-13 nếu không làm được.
- Món hết bị loại khỏi ứng viên gợi ý AI (UC-02).

---

## 6. Đặc tả use case quản trị (Admin)

### UC-15 — Quản lý danh mục

| Mục | Nội dung |
|---|---|
| Mô tả | Admin tạo, sửa, ẩn danh mục món (Cà phê, Trà, Trà sữa, Nước ép…) |
| Tác nhân chính | AD |
| Kích hoạt | Admin vào **Quản lý menu > Danh mục** |
| Tiền điều kiện | Đăng nhập với vai trò Admin |
| Hậu điều kiện (thành công) | Danh mục được lưu. Thay đổi hiển thị trên menu khách |
| Hậu điều kiện (thất bại) | Dữ liệu giữ nguyên |
| Tham chiếu | FR-15, BF-11a |

**Dữ liệu nhập**

| Trường | Bắt buộc | Quy tắc |
|---|:-:|---|
| Tên danh mục | Có | 2 đến 40 ký tự, không trùng (GU-02) |
| Thứ tự hiển thị | Không | Số nguyên không âm |
| Hiển thị | Có | Hiển thị hoặc ẩn |

**Luồng chính**

1. AD mở danh sách danh mục.
2. AD chọn **Thêm danh mục** hoặc **Sửa** một danh mục.
3. AD nhập thông tin, bấm **Lưu**.
4. HT kiểm tra dữ liệu và lưu.
5. HT cập nhật danh sách. Menu khách hiển thị thay đổi sau khi lưu.

**Luồng thay thế**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| A1 | 2 | AD chọn **Ẩn** danh mục | Danh mục và các món biến khỏi menu và gợi ý AI, không đặt mới được. Dòng tương ứng trong giỏ cần sửa hoặc xóa. Đơn cũ giữ nguyên |
| A2 | 2 | AD chọn **Xóa** danh mục không có món | Xóa được |

**Ngoại lệ**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| E1 | 4 | Tên rỗng, sai độ dài hoặc trùng | Không lưu, báo lỗi tại trường |
| E2 | 2 | Xóa danh mục đang có món | Từ chối, đề nghị ẩn hoặc chuyển món sang danh mục khác (GU-05) |
| E3 | – | Nhân viên gọi chức năng này | MSG-19, HTTP 403 |

---

### UC-16 — Quản lý món

| Mục | Nội dung |
|---|---|
| Mô tả | Admin tạo, sửa, ẩn/hiện món cùng ảnh, giá theo size, tùy chọn và thuộc tính cho AI |
| Tác nhân chính | AD |
| Kích hoạt | Admin vào **Quản lý menu > Món** |
| Tiền điều kiện | Đăng nhập Admin. Có ít nhất một danh mục |
| Hậu điều kiện (thành công) | Món được lưu. Món xuất hiện hoặc cập nhật trên menu khách nếu đang hiển thị (FR-15 AC1) |
| Hậu điều kiện (thất bại) | Dữ liệu giữ nguyên |
| Tham chiếu | FR-15, FR-16, BR-01, BR-02, BR-04, BR-05, BR-13, G02, G12, G17, BF-11b, 11c, 11d, 11f |

**Dữ liệu nhập**

| Trường | Bắt buộc | Quy tắc |
|---|:-:|---|
| Tên món | Có | 2 đến 80 ký tự (GU-02) |
| Mô tả ngắn | Không | Tối đa 200 ký tự |
| Danh mục | Có | Chọn trong danh mục hiện có |
| Ảnh | Không (khuyến nghị có) | JPG, PNG hoặc WebP, tối đa 2 MB (BR-13). Món không có ảnh dùng ảnh mặc định |
| Size và giá | Có | 1 đến 3 size, mỗi size có tên (1 đến 10 ký tự) và giá nguyên dương (BR-01, G02) |
| Nhiệt độ | Có | Nóng, Lạnh hoặc Cả hai (G17) |
| Có cà phê | Không | Có, Không hoặc chưa khai báo. Thiếu thì món không vào kết quả gợi ý AI |
| Có sữa | Không | Có, Không hoặc chưa khai báo. Thiếu thì món không vào kết quả gợi ý AI |
| Mức đường được phép | Không | Khi bật, chọn ít nhất một giá trị trong 0%, 30%, 50%, 70%, 100% và có giá trị mặc định. Tắt thì khách không chọn mức đường |
| Mức đá được phép | Có (nếu Lạnh/Cả hai) | Tập con của Không đá, Ít đá, Vừa. Không áp dụng cho món chỉ Nóng |
| Topping được phép | Không | Chọn trong danh sách topping (UC-17) |
| Hiển thị | Có | Hiển thị hoặc ẩn |
| Thứ tự | Không | Số nguyên không âm |

**Luồng chính (tạo món mới)**

1. AD chọn **Thêm món**.
2. HT hiển thị biểu mẫu.
3. AD nhập thông tin, chọn nhiệt độ, thêm size và giá. AD có thể tải ảnh, bật mức đường, gán topping và khai báo thuộc tính AI. Với món có lựa chọn Lạnh, AD đặt các mức đá được phép.
4. AD bấm **Lưu**.
5. HT kiểm tra toàn bộ dữ liệu và lưu.
6. Món xuất hiện trên menu khách nếu ở trạng thái hiển thị.

**Luồng thay thế**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| A1 | 1 | AD sửa món có sẵn | Biểu mẫu nạp dữ liệu hiện tại. Đổi giá chỉ áp dụng cho đơn đặt sau đó, đơn đã tạo giữ giá cũ nhờ bản chụp (BR-02, FR-15 AC4) |
| A2 | 1 | AD ẩn hoặc hiện món | Khi ẩn, món biến khỏi menu và gợi ý AI, dòng trong giỏ bị đánh dấu không còn bán. Khi hiện, vẫn cần danh mục hiển thị và kiểm tra còn hàng trước khi bán |
| A3 | 1 | AD xóa món chưa từng có trong đơn | Xóa được |
| A4 | 1 | AD xóa món đã có trong đơn | Chuyển thành **Ẩn**, thông báo cho Admin (G12, FR-15 AC2) |
| A5 | 5 | Món thiếu thuộc tính cà phê hoặc sữa | Cảnh báo Admin. Món vẫn bán được nhưng bị loại khỏi gợi ý AI cho đến khi đủ (FR-15 AC5) |

**Ngoại lệ**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| E1 | 5 | Tên trống, giá ≤ 0, ảnh sai định dạng hoặc quá 2 MB | Không lưu, báo lỗi cụ thể từng trường (FR-15 AC3) |
| E2 | 5 | Món không có size nào | Không lưu (BR-05, FR-16 AC3) |
| E3 | 5 | Bật mức đá cho món chỉ Nóng | Không lưu, báo lỗi (FR-16 AC1) |
| E4 | 5 | Hai Admin sửa cùng món | Lần lưu sau nhận cảnh báo dữ liệu đã đổi, phải tải lại (GB-08) |
| E5 | 3 | Lỗi tải ảnh | Giữ ảnh cũ, báo lỗi |
| E6 | – | Nhân viên gọi chức năng này | MSG-19, HTTP 403 |

**Quy tắc nghiệp vụ:** món gỡ topping thì dòng giỏ chứa topping đó bị đánh dấu cần sửa. Còn/hết của món do nhân viên và Admin bật/tắt ở UC-14, không sửa ở biểu mẫu này.

---

### UC-17 — Quản lý topping

| Mục | Nội dung |
|---|---|
| Mô tả | Admin tạo, sửa giá, ẩn, hiện topping và gán topping cho món |
| Tác nhân chính | AD |
| Kích hoạt | Admin vào **Quản lý menu > Topping** |
| Tiền điều kiện | Đăng nhập Admin |
| Hậu điều kiện (thành công) | Topping được lưu. Chỉ áp dụng cho đơn đặt sau đó (FR-16 AC2) |
| Hậu điều kiện (thất bại) | Dữ liệu giữ nguyên |
| Tham chiếu | FR-16, BR-01, BR-02, BF-11e |

**Dữ liệu nhập**

| Trường | Bắt buộc | Quy tắc |
|---|:-:|---|
| Tên topping | Có | 2 đến 40 ký tự, không trùng (GU-02) |
| Giá | Có | Số nguyên không âm (đồng) |
| Còn hàng | Có | Bật/tắt (cũng chỉnh ở UC-14) |
| Hiển thị | Có | Hiện/ẩn độc lập với còn hàng |
| Món được áp dụng | Không | Chọn các món dùng topping này |

**Luồng chính**

1. AD mở danh sách topping.
2. AD chọn **Thêm topping** hoặc **Sửa**.
3. AD nhập tên, giá, trạng thái hiển thị và còn hàng, chọn món áp dụng, bấm **Lưu**.
4. HT kiểm tra và lưu.
5. Menu khách hiển thị topping đang hiện ở các món được gán. Topping hết có nhãn và không chọn được.

**Luồng thay thế**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| A1 | 2 | Admin ngừng bán topping | Ẩn topping. Dòng giỏ có topping cần sửa, đơn cũ dùng bản chụp (GU-05) |
| A2 | 2 | Xóa topping chưa có trong đơn và không còn liên kết món nào | Xóa được nếu cả hai điều kiện cùng đúng |

**Ngoại lệ**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| E1 | 4 | Tên rỗng, trùng, giá âm | Không lưu, báo lỗi tại trường |
| E2 | – | Nhân viên gọi chức năng này | MSG-19, HTTP 403 |
| E3 | 4 | Xóa topping đã có trong đơn hoặc vẫn liên kết với ít nhất một món | Từ chối xóa cứng và cho phép ẩn |

**Quy tắc nghiệp vụ:** topping phải được liên kết, đang hiển thị và còn hàng mới đặt được. Đổi giá không ảnh hưởng đơn đã tạo. Khi khách mở giỏ hoặc đặt, HT kiểm tra và thông báo giá mới (UC-04, UC-05).

---

### UC-18 — Cấu hình thông tin cửa hàng và giờ mở cửa

| Mục | Nội dung |
|---|---|
| Mô tả | Admin cập nhật tên, địa chỉ, SĐT cửa hàng và khung giờ nhận đơn |
| Tác nhân chính | AD |
| Kích hoạt | Admin vào **Cài đặt cửa hàng** |
| Tiền điều kiện | Đăng nhập Admin |
| Hậu điều kiện (thành công) | Thông tin lưu, có hiệu lực ngay cho lần đặt kế tiếp (FR-17 AC2) |
| Hậu điều kiện (thất bại) | Dữ liệu giữ nguyên |
| Tham chiếu | FR-17, BR-09, G13, BF-12 |

**Dữ liệu nhập**

| Trường | Bắt buộc | Quy tắc |
|---|:-:|---|
| Tên cửa hàng | Có | 2 đến 60 ký tự |
| Địa chỉ | Có | Tối đa 200 ký tự |
| Số điện thoại cửa hàng | Có | Định dạng SĐT Việt Nam |
| Giờ mở cửa | Có | Mặc định 08:00 |
| Giờ đóng cửa | Có | Mặc định 22:00, phải sau giờ mở (FR-17 AC1) |

**Luồng chính**

1. AD mở trang cài đặt. HT hiển thị giá trị hiện tại.
2. AD sửa thông tin, bấm **Lưu**.
3. HT kiểm tra giờ đóng sau giờ mở và SĐT hợp lệ.
4. HT lưu. Từ lần đặt kế tiếp, giờ mở/đóng mới được áp dụng.
5. Địa chỉ, SĐT và hướng dẫn nhận hiển thị ở trang xác nhận và tra cứu. Thông báo cần liên hệ hủy đơn kèm SĐT cửa hàng.

**Ngoại lệ**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| E1 | 3 | Giờ đóng không sau giờ mở | Không lưu, báo lỗi |
| E2 | 3 | SĐT sai định dạng | Không lưu, báo lỗi |
| E3 | – | Nhân viên gọi chức năng này | MSG-19, HTTP 403 |

**Quy tắc nghiệp vụ:** giờ nhận đơn theo khoảng từ giờ mở đến trước giờ đóng của Asia/Ho_Chi_Minh. Đổi giờ áp dụng cho lần đặt mới. Hạn nhận đã lưu của đơn cũ được giữ và nhân viên vẫn xử lý được đơn đã nhận ngoài giờ.

---

### UC-19 — Quản lý tài khoản nhân viên

| Mục | Nội dung |
|---|---|
| Mô tả | Admin tạo, vô hiệu hóa, kích hoạt lại tài khoản nhân viên và đặt lại mật khẩu |
| Tác nhân chính | AD |
| Kích hoạt | Admin vào **Tài khoản nhân viên** |
| Tiền điều kiện | Đăng nhập Admin |
| Hậu điều kiện (thành công) | Tài khoản được tạo hoặc cập nhật. Dữ liệu lịch sử giữ nguyên |
| Hậu điều kiện (thất bại) | Dữ liệu giữ nguyên |
| Tham chiếu | FR-18, NFR-05, NFR-11, BF-13 |

**Dữ liệu nhập**

| Trường | Bắt buộc | Quy tắc |
|---|:-:|---|
| Tên đăng nhập | Có | 4 đến 30 ký tự, tên thường hoặc định danh dạng email chữ thường, không trùng (FR-18 AC1, GU-03) |
| Họ tên | Có | 2 đến 50 ký tự |
| Mật khẩu tạm | Có | Tối thiểu 8 ký tự, gồm chữ và số (GU-03). Lưu dạng băm, không hiển thị lại (FR-18 AC4) |

**Luồng chính (tạo tài khoản)**

1. AD chọn **Thêm nhân viên**.
2. AD nhập tên đăng nhập, họ tên, mật khẩu tạm, bấm **Lưu**.
3. HT kiểm tra không trùng tên đăng nhập, băm mật khẩu và lưu.
4. HT hiển thị tài khoản hoạt động và đánh dấu bắt buộc đổi mật khẩu ở lần đăng nhập đầu tiên trước khi sử dụng chức năng nội bộ (UC-08).

**Luồng thay thế**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| A1 | 1 | AD **vô hiệu hóa** tài khoản | Thu hồi tất cả phiên đang mở, chặn đăng nhập. Dữ liệu lịch sử giữ nguyên (FR-18 AC2) |
| A2 | 1 | AD **kích hoạt lại** tài khoản đã vô hiệu hóa (GU-04) | Tài khoản có thể đăng nhập lại. Các phiên đã thu hồi vẫn hết hiệu lực |
| A3 | 1 | AD **đặt lại mật khẩu** | Lưu dạng băm của mật khẩu tạm mới, thu hồi tất cả phiên cũ. Khi đăng nhập lại, nhân viên phải đổi mật khẩu trước khi thực hiện chức năng nội bộ (UC-08) |

**Ngoại lệ**

| Mã | Bước | Điều kiện | Xử lý |
|---|---|---|---|
| E1 | 3 | Tên đăng nhập đã tồn tại | Không lưu, báo lỗi |
| E2 | 3 | Mật khẩu không đạt quy tắc | Không lưu, báo lỗi |
| E3 | A1 | Vô hiệu hóa tài khoản Admin cuối cùng | Từ chối (FR-18 AC3) |
| E4 | – | Nhân viên gọi chức năng này | MSG-19, HTTP 403 |

---

## 7. Ma trận truy vết

| Use case | Yêu cầu chức năng | Luồng nghiệp vụ | Quy tắc, AI chính |
|---|---|---|---|
| UC-01 Xem menu | FR-01 | BF-01 | BR-06, BR-09 |
| UC-02 Gợi ý AI | FR-08, FR-15 | BF-02 | AI-01 đến AI-12, G14 đến G16, NFR-07 |
| UC-03 Thêm vào giỏ | FR-02, FR-03 | BF-03 | BR-01, BR-02, BR-04, BR-05, BR-10 |
| UC-04 Quản lý giỏ | FR-03 | BF-03 | BR-02, BR-06, BR-10, G05, GB-05, GB-06 |
| UC-05 Đặt hàng | FR-04, FR-05, FR-17 | BF-04 | BR-02, BR-03, BR-07 đến BR-12, BR-14, NFR-04, GB-01 |
| UC-06 Tra cứu đơn | FR-06, FR-17 | BF-05 | BR-09, BR-12, NFR-06, NFR-07, G09, GB-04 |
| UC-07 Khách hủy đơn | FR-07 | BF-06 | Mục 6.3 PRD, BR-11, NFR-07 |
| UC-08 Đăng nhập và tự đổi mật khẩu | FR-09, FR-18 | BF-13 | NFR-05, GB-09, GB-10, GU-03, GU-04 |
| UC-09 Đăng xuất | FR-09 | BF-13 | NFR-05 |
| UC-10 Xem đơn | FR-10 | BF-07 | G09, GB-03 |
| UC-11 Cập nhật trạng thái | FR-11 | BF-07 | Mục 6.2 PRD, BR-15, G07, G08 |
| UC-12 Thu tiền, hoàn thành | FR-11, FR-12 | BF-08 | BR-08, NFR-04, GB-02 |
| UC-13 Hủy bởi cửa hàng | FR-06, FR-13 | BF-09 | Mục 6.3 PRD, BR-08, BR-09, GB-02, GB-07 |
| UC-14 Bật/tắt còn hàng | FR-14 | BF-10 | BR-06, BR-07 |
| UC-15 Quản lý danh mục | FR-15 | BF-11a | GU-02, GU-05 |
| UC-16 Quản lý món | FR-15, FR-16 | BF-11b, 11c, 11d, 11f | BR-01, BR-04, BR-05, BR-13, G12 |
| UC-17 Quản lý topping | FR-14, FR-16 | BF-11e | BR-01, BR-02, BR-06, BR-07, GU-05 |
| UC-18 Cấu hình cửa hàng | FR-17 | BF-12 | BR-09, G13 |
| UC-19 Quản lý tài khoản | FR-09, FR-18 | BF-13 | NFR-05, NFR-11, GB-10, GU-03, GU-04 |

---

## 8. Giả định bổ sung và câu hỏi còn mở

### 8.1 Giả định bổ sung (GU)

Các giả định này bổ sung cho G01 đến G21 của [DrinkHub_PRD.md](DrinkHub_PRD.md) và GB-01 đến GB-10 của [DrinkHub_BizFlows.md](DrinkHub_BizFlows.md). Chủ dự án cần xác nhận bản dự thảo.

| Mã | Giả định | Lý do |
|---|---|---|
| GU-01 | Ghi chú đơn tối đa 200 ký tự, ghi chú món tối đa 100 ký tự, lý do hủy tối đa 200 ký tự | PRD chưa nêu giới hạn |
| GU-02 | Độ dài trường: tên món 2 đến 80, tên danh mục và tên topping 2 đến 40, mô tả món tối đa 200 | Cần cho kiểm tra dữ liệu và thiết kế cơ sở dữ liệu |
| GU-03 | Tên đăng nhập 4 đến 30 ký tự. Chấp nhận chữ thường, số, dấu chấm, gạch dưới hoặc định danh dạng email chữ thường. Định danh dạng email dùng để đăng nhập, không cần xác minh hộp thư. Mật khẩu tối thiểu 8 ký tự gồm chữ và số | Hỗ trợ cả tên thường và định danh demo dạng email |
| GU-04 | Phiên nội bộ hết hạn sau 8 giờ. Admin có thể kích hoạt lại tài khoản đã vô hiệu hóa. Reset và vô hiệu hóa thu hồi phiên cũ | Đảm bảo phiên cũ mất quyền sau thay đổi tài khoản |
| GU-05 | Danh mục đang có món không được xóa cứng. Ẩn danh mục làm các món liên quan ngừng xuất hiện và ngừng nhận đơn mới. Topping chỉ xóa cứng nếu chưa từng có trong đơn và không còn liên kết món | Bảo toàn dữ liệu lịch sử và quan hệ của menu |

### 8.2 Câu hỏi còn mở

Xem trạng thái của từng câu hỏi ở mục 9.3 của [DrinkHub_PRD.md](DrinkHub_PRD.md) và mục 8.2 của [DrinkHub_BizFlows.md](DrinkHub_BizFlows.md).

| Mã | Câu hỏi hoặc quyết định đề xuất | Trạng thái | Ảnh hưởng |
|---|---|---|---|
| Q-U01 | Món chưa có ảnh vẫn bán được và dùng ảnh mặc định | Đã có đề xuất trong v0.2 | UC-16 và giao diện menu |
| Q-U02 | Admin có cần xem nhật ký thao tác trên giao diện hay chỉ cần lưu và truy xuất khi đối soát? | Mở | UC-14, UC-16, UC-19, NFR-11 |
| Q-U03 | Nhân viên tự đổi mật khẩu và phải đổi khi dùng mật khẩu tạm lần đầu | Đã có đề xuất trong v0.2 | UC-08, UC-19 |
