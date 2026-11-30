# DrinkHub — Tài liệu yêu cầu sản phẩm (PRD)

| Mục | Nội dung |
|---|---|
| Phiên bản | 0.2 (dự thảo để duyệt) |
| Ngày | 30/11/2026 |
| Chủ dự án | Hung |
| Loại dự án | Dự án cá nhân, portfolio và demo |
| Công nghệ định hướng | ReactJS (Node.js), FastAPI, PostgreSQL |

**Quy ước trong tài liệu**

- **[Xác nhận]**: quyết định do chủ dự án đưa ra.
- **[Giả định Gxx]**: đề xuất cần chủ dự án duyệt. Danh sách nằm ở mục 9.2.
- **[Đề xuất v0.2]**: cách xử lý mới được dùng nhất quán trong bộ tài liệu dự thảo. Các quyết định cần duyệt tập trung ở mục 9.4.
- Mã yêu cầu: `FR-xx` (chức năng), `BR-xx` (quy tắc nghiệp vụ), `AI-xx` (tính năng AI), `NFR-xx` (phi chức năng).
- Ưu tiên: **P0** = bắt buộc có trong MVP.

---

## 1. Tổng quan sản phẩm, vấn đề và mục tiêu

### 1.1 Tổng quan

DrinkHub là hệ thống bán đồ uống trực tuyến cho **một cửa hàng**. Khách xem menu, chọn đồ uống cùng tùy chọn, đặt hàng và theo dõi trạng thái đơn, sau đó **đến lấy tại quầy** và thanh toán tiền mặt. Nhân viên và chủ cửa hàng quản lý menu, giá, tình trạng còn/hết và xử lý đơn. Hệ thống có một tính năng AI gợi ý món từ menu hiện có theo mô tả tự nhiên của khách.

### 1.2 Vấn đề cần giải quyết

- Khách phải hỏi trực tiếp hoặc nhắn tin để biết menu, giá và món còn hay hết, rồi chờ đến lượt gọi món.
- Cửa hàng nhận đơn qua nhiều kênh rời rạc, dễ nhầm tùy chọn (size, đường, đá, topping) và khó theo dõi đơn đang ở bước nào.
- Khách chưa biết chọn gì thường mất thời gian hỏi và so sánh theo ngân sách, khẩu vị.

### 1.3 Mục tiêu

| Nhóm | Mục tiêu |
|---|---|
| Sản phẩm | Khách đặt được đơn lấy tại quầy từ điện thoại, không cần tài khoản. |
| Sản phẩm | Cửa hàng nhận đơn, theo dõi tiến độ và quản lý menu trên một màn hình quản lý duy nhất. |
| Sản phẩm | AI gợi ý được tối đa 3 món phù hợp từ menu còn hàng, giá và tình trạng luôn lấy từ dữ liệu hệ thống. |
| Dự án | Hoàn thành bản demo chạy được trọn luồng trong 3–4 tuần, làm một mình, đủ trình bày trong portfolio. |

### 1.4 Chỉ số thành công của bản demo [Giả định G21]

- Khách mới hoàn tất đơn một món có tùy chọn trong **dưới 3 phút**, tính từ lúc mở menu đến lúc thấy mã đơn trên điện thoại.
- Có thể demo liên tục luồng: đặt đơn → nhân viên xác nhận → pha chế → sẵn sàng → thu tiền → hoàn thành, không lỗi chặn.
- Trên bộ 20 câu thử có món phù hợp trong dữ liệu mẫu, ít nhất **95% yêu cầu AI** trả kết quả hoặc thông báo trong **8 giây đầu cuối** và ít nhất **90% yêu cầu** trả 1–3 món hợp lệ. Đo độ trễ và tỷ lệ gợi ý hợp lệ riêng. Các ca không có món phù hợp và dịch vụ lỗi được nghiệm thu riêng tại mục 7.5.
- Toàn bộ tiêu chí nghiệm thu P0 tại mục 5, kể cả phần AI dẫn chiếu sang mục 7.5, đạt trước khi duyệt demo.

---

## 2. Đối tượng sử dụng, vai trò và quyền hạn

### 2.1 Đối tượng

| Vai trò | Mô tả | Cách truy cập |
|---|---|---|
| **Khách** | Người mua đồ uống, chủ yếu dùng điện thoại. Không cần tài khoản, chỉ cần tên và số điện thoại. | Trang công khai |
| **Nhân viên** | Người xử lý đơn tại quầy: xác nhận, pha chế, giao đồ, thu tiền, bật/tắt còn hàng. | Khu vực quản lý, đăng nhập |
| **Chủ cửa hàng (Admin)** | Có mọi quyền của nhân viên, thêm quyền quản lý menu, giá, tùy chọn, thông tin cửa hàng và tài khoản nhân viên. | Khu vực quản lý, đăng nhập |

### 2.2 Bảng phân quyền

| Chức năng | Khách | Nhân viên | Admin |
|---|:-:|:-:|:-:|
| Xem menu, dùng AI gợi ý | ✓ | ✓ | ✓ |
| Thêm giỏ hàng và đặt hàng | ✓ | – | – |
| Tra cứu đơn bằng mã đơn + SĐT | ✓ | – | – |
| Tự hủy đơn ở trạng thái **Mới** | ✓ | – | – |
| Đăng nhập khu vực quản lý | – | ✓ | ✓ |
| Xem danh sách và chi tiết đơn (kể cả đơn đã hoàn thành/hủy) | – | ✓ | ✓ |
| Cập nhật trạng thái đơn | – | ✓ | ✓ |
| Ghi nhận đã thu tiền | – | ✓ | ✓ |
| Hủy đơn đang xử lý, chưa thanh toán (bắt buộc chọn lý do) | – | ✓ | ✓ |
| Bật/tắt còn hàng cho món và topping | – | ✓ | ✓ |
| Quản lý danh mục, món, ảnh, giá, size, mức đường/đá | – | – | ✓ |
| Quản lý topping (tạo, sửa, giá, hiển thị) và gán topping cho món | – | – | ✓ |
| Cập nhật thông tin cửa hàng và giờ mở cửa | – | – | ✓ |
| Quản lý tài khoản nhân viên | – | – | ✓ |

---

## 3. Phạm vi MVP và giai đoạn sau

### 3.1 Phạm vi MVP

Thứ tự ưu tiên theo xác nhận của chủ dự án:

| # | Nhóm chức năng | Nội dung | Trạng thái |
|---|---|---|---|
| 1 | Đặt hàng | Xem menu theo danh mục, chọn tùy chọn, thêm giỏ, đặt lấy tại quầy | [Xác nhận] |
| 2 | Xử lý đơn | Màn hình quản lý đơn, cập nhật trạng thái, ghi nhận thu tiền tại quầy | [Xác nhận] |
| 3 | Theo dõi và hủy | Tra cứu bằng mã đơn + SĐT, hủy đơn theo quy tắc | [Xác nhận] |
| 4 | Quản trị | Quản lý menu, giá, còn/hết, giờ mở cửa, phân quyền Admin/Nhân viên | [Xác nhận] |
| 5 | AI | Gợi ý đồ uống từ menu bằng mô tả tự nhiên | [Xác nhận] |

**Thứ tự triển khai [Đề xuất v0.2].** Làm nhóm 1–3 và thao tác bật/tắt còn hàng trước, với menu và tài khoản mẫu. Tiếp theo hoàn thiện các màn hình quản trị. Tích hợp AI sau cùng và chạy toàn bộ ca P0 trước khi duyệt bản demo. Nếu trễ, chủ dự án duyệt lại phạm vi và tiêu chí nghiệm thu trước khi cắt hạng mục.

### 3.2 Để giai đoạn sau

Giao hàng tận nơi và phí ship; thanh toán chuyển khoản QR hoặc cổng thanh toán; tài khoản khách và lịch sử đơn; mã giảm giá; báo cáo doanh thu và món bán chạy; đánh giá món; thông báo âm thanh, email, SMS, thông báo đẩy; đặt hẹn giờ lấy; nhiều chi nhánh; tồn kho theo nguyên liệu; gợi ý AI theo tâm trạng hoặc dị ứng; tìm kiếm món theo tên; sửa nội dung đơn sau khi đặt; nút tạm ngưng nhận đơn; đặt lại đơn cũ.

---

## 4. Luồng nghiệp vụ chính

### 4.1 Luồng của khách (từ xem menu đến nhận hàng)

1. Khách mở DrinkHub trên điện thoại. Hệ thống hiển thị menu theo danh mục và tình trạng mở/đóng cửa.
2. (Tùy chọn) Khách nhập nhu cầu vào ô gợi ý AI và nhận tối đa 3 món gợi ý (xem mục 7).
3. Khách chạm vào món, chọn size, mức đường, mức đá, topping, số lượng, ghi chú, rồi **Thêm vào giỏ**.
4. Khách mở giỏ hàng, kiểm tra tạm tính, sửa hoặc xóa dòng.
5. Khách nhập **tên** và **số điện thoại**, ghi chú đơn (tùy chọn), chọn **Đặt hàng**.
6. Hệ thống kiểm tra giờ mở cửa, tình trạng còn hàng và giá hiện tại:
   - Có món, size hoặc topping không còn bán: đánh dấu dòng bị ảnh hưởng, yêu cầu khách sửa hoặc xóa.
   - Giá theo size hoặc topping thay đổi: hiển thị các dòng đổi giá và tổng mới, kể cả khi tổng không đổi. Khách xác nhận lại trước khi tạo đơn.
   - Hợp lệ: tạo đơn **Mới**, hiển thị mã đơn, địa chỉ, số điện thoại và hướng dẫn lấy hàng.
7. Khách xác thực bằng mã đơn và SĐT để theo dõi, tự hủy khi đơn còn **Mới**.
8. Khi đơn **Sẵn sàng nhận**, khách đến quầy theo hướng dẫn, đọc mã đơn, trả tiền mặt và nhận đồ. Quầy giao đến 30 phút sau giờ đóng cho đơn còn hiệu lực [Đề xuất v0.2].

### 4.2 Luồng xử lý đơn của cửa hàng

1. Nhân viên đăng nhập. Màn hình quản lý tự làm mới và làm nổi bật đơn **Mới**.
2. Nhân viên xem chi tiết đơn và **Xác nhận** (hoặc **Hủy** kèm lý do).
3. Nhân viên chuyển **Đang pha chế** khi bắt đầu làm.
4. Khi pha xong, chuyển **Sẵn sàng nhận**.
5. Khách đến lấy. Nhân viên đối chiếu mã đơn và số tiền, thu tiền mặt, chọn **Đã thu tiền**, sau đó chọn **Hoàn thành**.
6. Khi chưa thu tiền, nhân viên có thể hủy kèm lý do. Chỉ dùng lý do **Khách không đến nhận** sau khi đơn ở **Sẵn sàng nhận** ít nhất 30 phút [Đề xuất v0.2].

```mermaid
flowchart LR
    A([Mới]) --> B([Đã xác nhận]) --> C([Đang pha chế]) --> D([Sẵn sàng nhận · Chưa thanh toán])
    D -- Ghi nhận thu tiền --> P([Sẵn sàng nhận · Đã thanh toán])
    P -- Hoàn thành --> E([Hoàn thành])
    A -.-> X([Đã hủy])
    B -.-> X
    C -.-> X
    D -.-> X
```

### 4.3 Luồng ngoại lệ chính

| Tình huống | Cách xử lý |
|---|---|
| Ngoài giờ mở cửa | Vẫn xem menu và dùng giỏ. Máy chủ từ chối tạo đơn mới trước giờ mở và từ đúng giờ đóng, kể cả khi gửi trực tiếp tới API. |
| Món hết sau khi đã thêm giỏ | Chặn đặt cho đến khi khách sửa hoặc xóa dòng đó. |
| Giá đổi sau khi đã thêm giỏ | Hiển thị dòng đổi giá và yêu cầu xác nhận, kể cả khi tổng giữ nguyên. |
| Khách hủy khi đơn đã được xác nhận | Khách không tự hủy được, cần liên hệ cửa hàng. Nhân viên hủy hộ kèm lý do. |
| Đã ghi nhận tiền nhưng chưa hoàn thành | Mở lại thấy trạng thái đã thanh toán và thực hiện tiếp **Hoàn thành**. |
| AI lỗi hoặc quá lâu | Hiển thị thông báo và nút **Xem menu**. Xem menu và đặt hàng vẫn hoạt động. |

---

## 5. Yêu cầu chức năng và tiêu chí nghiệm thu

> Mọi tiêu chí viết theo dạng **Cho trước / Khi / Thì**, đủ để viết test case.

### 5.1 Khu vực khách

#### FR-01 — Xem menu theo danh mục (P0)
Hiển thị danh mục (Cà phê, Trà, Trà sữa, Nước ép…) và danh sách món. Mỗi thẻ có ảnh (hoặc ảnh mặc định), tên, mô tả ngắn, giá (hiển thị “từ …” nếu có nhiều size), nhãn Nóng/Lạnh và nút thêm.

- **AC1.** Cho 3 danh mục có món, khi khách mở trang menu, thì thấy các danh mục và chọn từng danh mục lọc đúng món.
- **AC2.** Cho món đang tắt còn hàng, khi hiển thị menu, thì món có nhãn **Hết hàng** và nút thêm bị vô hiệu hóa.
- **AC3.** Món bị Admin ẩn hoặc thuộc danh mục bị ẩn không xuất hiện trên menu.
- **AC4.** Trên màn hình rộng 360px, ảnh, giá và nút thêm đều hiển thị đầy đủ, không phải cuộn ngang, vùng chạm của nút tối thiểu 44×44px.

#### FR-02 — Chi tiết món và chọn tùy chọn (P0)
Chạm vào món mở bảng chọn size, mức đường, mức đá, nhiệt độ, topping, số lượng và ghi chú. Chỉ hiển thị tùy chọn áp dụng cho món. Các lựa chọn bắt buộc được chọn sẵn.

- **AC1.** Cho món có 3 size, khi khách đổi size, thì giá hiển thị cập nhật ngay theo size.
- **AC2.** Khi khách chọn topping, thì giá cộng đúng theo giá niêm yết của từng topping.
- **AC3.** Topping đang hết hàng hiển thị trạng thái hết và không chọn được. Topping ngừng bán không hiển thị trong bảng tùy chọn.
- **AC4.** Mức đường, mức đá và ghi chú không làm đổi giá.
- **AC5.** Số lượng mỗi dòng chỉ từ 1 đến 10, vượt thì hiển thị thông báo (BR-10).
- **AC6.** Món không bật tùy chỉnh đường thì ẩn lựa chọn đường. Món hỗ trợ cả nóng và lạnh chỉ hiển thị lựa chọn đá khi khách chọn **Lạnh**.

#### FR-03 — Giỏ hàng (P0)
Giỏ hiển thị từng dòng (món, tùy chọn, số lượng, thành tiền), cho sửa số lượng, xóa dòng, xem tạm tính. Giỏ được giữ khi tải lại trang [Giả định G05].

- **AC1.** Khi thêm hoặc sửa dòng, hệ thống gộp các dòng cùng cấu hình theo BR-10. Nếu số lượng sau gộp vượt 10 ly/dòng hoặc vượt 20 ly/đơn, giữ giỏ trước thao tác và giải thích giới hạn.
- **AC2.** Khi tải lại trang, giỏ vẫn còn nội dung.
- **AC3.** Tạm tính bằng tổng thành tiền các dòng, đơn vị đồng, không số lẻ.
- **AC4.** Cho giỏ cũ hoặc dữ liệu đầu vào vượt giới hạn sau khi gộp, khi đặt, thì máy chủ từ chối và nêu rõ giới hạn.

#### FR-04 — Đặt hàng (P0)
Khách nhập tên, số điện thoại (bắt buộc) và ghi chú đơn (tùy chọn). Máy chủ kiểm tra giờ nhận đơn, khả năng bán, giá và hạn mức tại lần xác thực cuối trước khi tạo đơn mới.

- **AC1.** Thiếu tên hoặc SĐT sai định dạng (BR-12), thì hiển thị lỗi cạnh trường và không tạo đơn.
- **AC2.** Có món, danh mục, size hoặc topping không còn bán theo BR-07, thì không tạo đơn và đánh dấu tất cả dòng bị ảnh hưởng. Giỏ được giữ để khách sửa hoặc xóa.
- **AC3.** Khi giá size hoặc topping ở một dòng đổi, kể cả khi tổng đơn giữ nguyên, thì hiển thị các dòng đổi giá và tổng mới để khách xác nhận. Khi xác nhận, kiểm tra lại toàn bộ điều kiện. Nếu giá lại đổi, yêu cầu xác nhận mới.
- **AC4.** Ngoài giờ nhận đơn, API từ chối tạo đơn mới. Với lịch 08:00–22:00, 08:00 được nhận và 22:00 bị từ chối.
- **AC5.** SĐT đã có 3 đơn đang xử lý thì bị từ chối. Nếu đang có 2 đơn và hai yêu cầu khác khóa cùng tới cho một SĐT (kể cả dạng `0` và `+84`), chỉ một yêu cầu tạo được đơn.
- **AC6.** Đặt thành công, thì đơn có trạng thái **Mới**, thanh toán **Chưa thanh toán**, lưu đúng tên món, tùy chọn, đơn giá, tổng tiền tại thời điểm đặt (BR-02).
- **AC7.** Gửi lặp cùng khóa và cùng nội dung chỉ tạo một đơn. Nếu lần đầu đã lưu, trả đúng mã đơn và bản chụp ban đầu dù sau đó giá, giờ hay hạn mức đổi.
- **AC8.** Gửi cùng khóa với nội dung khác thì báo xung đột, không tạo đơn và không trả dữ liệu của lần đặt trước. Đổi giỏ hoặc xác nhận báo giá mới sau phản hồi yêu cầu khóa mới.

#### FR-05 — Xác nhận đặt thành công (P0)
Sau khi đặt, hiển thị mã đơn, tóm tắt đơn, tổng tiền, tên, địa chỉ và SĐT cửa hàng, giờ quầy giao muộn nhất của đơn còn hiệu lực, hướng dẫn thanh toán tiền mặt và liên kết tra cứu.

- **AC1.** Mã đơn hiển thị rõ và có nút sao chép.
- **AC2.** Trang nêu rõ địa chỉ, SĐT cửa hàng, giờ giao muộn nhất đã ghi cho đơn, cách dùng mã đơn tại quầy và thanh toán tiền mặt. Khi đơn sẵn sàng, trang tra cứu nêu thêm thời gian chờ trước khi cửa hàng có thể hủy vì khách không đến.
- **AC3.** Sau khi đặt, giỏ hàng được làm trống.

#### FR-06 — Tra cứu đơn (P0)
Khách xác thực bằng **mã đơn + SĐT** để mở phiên tra cứu gắn với một đơn. Phiên đó được dùng để làm mới và thực hiện thao tác khách được phép trên đơn theo G09.

- **AC1.** Nhập đúng cả hai, thì thấy trạng thái, nội dung đơn, tổng tiền, các mốc thời gian và hướng dẫn tại quầy (FR-05).
- **AC2.** Sai mã hoặc sai SĐT, thì hiển thị cùng một thông báo chung "Không tìm thấy đơn", không tiết lộ trường nào sai.
- **AC3.** Khi nhân viên đổi trạng thái, trang tra cứu đang mở ở tiền cảnh cập nhật trong tối đa 15 giây ở kịch bản demo (NFR-03). Dừng tự làm mới khi đơn vào trạng thái cuối.
- **AC4.** Đơn bị cửa hàng hủy hiển thị lý do công khai từ danh sách. Với **Khác**, hiển thị “Cửa hàng đã hủy đơn”. Chi tiết nội bộ chỉ hiển thị cho người có quyền quản lý.
- **AC5.** Giới hạn tối đa 10 lần xác thực tra cứu/phút/IP theo GB-04. Các lượt làm mới của phiên còn hiệu lực có hạn mức riêng và chỉ đọc được đơn gắn với phiên.

#### FR-07 — Khách tự hủy đơn (P0)
Nút **Hủy đơn** chỉ hiển thị khi đơn ở trạng thái **Mới**. Khách có thể nhập lý do. API yêu cầu phiên tra cứu hợp lệ gắn với đơn cần hủy.

- **AC1.** Đơn **Mới**: khách hủy được, đơn chuyển **Đã hủy**.
- **AC2.** Đơn từ **Đã xác nhận** trở đi: không có nút hủy, có hướng dẫn liên hệ cửa hàng.
- **AC3.** Nếu nhân viên vừa xác nhận trước khi khách bấm hủy, thì hệ thống từ chối hủy và thông báo đơn đã được xác nhận.
- **AC4.** Sau khi hủy, không thể hủy lại.
- **AC5.** Khi gọi API bằng phiên hết hạn, thiếu phiên hoặc phiên của đơn khác, máy chủ từ chối và giữ nguyên đơn.

#### FR-08 — Gợi ý đồ uống bằng AI (P0)
Chi tiết ở mục 7. Tiêu chí nghiệm thu ở mục 7.5.

### 5.2 Khu vực quản lý

#### FR-09 — Đăng nhập và phân quyền (P0)
Nhân viên và Admin đăng nhập bằng tên đăng nhập và mật khẩu [Giả định G20]. Quyền theo bảng 2.2. Khi đăng nhập bằng mật khẩu tạm, người dùng phải đặt mật khẩu mới trước khi có quyền thao tác nội bộ.

- **AC1.** Chưa đăng nhập, truy cập trang quản lý thì chuyển đến trang đăng nhập.
- **AC2.** Sai thông tin đăng nhập, thì hiển thị thông báo chung và không tiết lộ trường nào sai.
- **AC3.** Nhân viên gọi chức năng chỉ dành cho Admin (giao diện hoặc API), thì bị từ chối (HTTP 403) và không thay đổi dữ liệu.
- **AC4.** Tài khoản bị vô hiệu hóa không đăng nhập được.
- **AC5.** Đăng nhập bằng mật khẩu tạm chỉ cho phép đổi mật khẩu và đăng xuất. Đổi thành công thì cấp phiên quản lý theo vai trò. Người dùng đã đăng nhập có thể tự đổi mật khẩu sau khi xác thực lại.

#### FR-10 — Danh sách đơn và chi tiết đơn (P0)
Hiển thị đơn theo trạng thái, đơn cũ nhất lên trước với đơn đang xử lý, lọc theo trạng thái, tự làm mới và làm nổi bật đơn **Mới** [Giả định G09].

- **AC1.** Khách đặt đơn mới, thì đơn xuất hiện và được làm nổi bật trên màn hình quản lý đang mở ở tiền cảnh trong tối đa 10 giây ở kịch bản demo (NFR-03).
- **AC2.** Chi tiết đơn hiển thị mã đơn, tên, SĐT, từng dòng món với đầy đủ tùy chọn và ghi chú, tổng tiền, trạng thái thanh toán, lịch sử đổi trạng thái (ai, lúc nào).
- **AC3.** Có thể lọc đơn **Hoàn thành** và **Đã hủy**.
- **AC4.** Nhân viên và Admin có thể tìm đơn theo mã đơn hoặc SĐT chuẩn hóa để đối chiếu tại quầy (GB-03).

#### FR-11 — Cập nhật trạng thái đơn (P0)
Chuyển trạng thái theo bảng 6.2.

- **AC1.** Chỉ hiển thị các hành động hợp lệ với trạng thái hiện tại.
- **AC2.** Gọi API với chuyển trạng thái không hợp lệ (ví dụ **Mới** thẳng **Hoàn thành**), thì bị từ chối.
- **AC3.** Mỗi lần chuyển ghi lại người thực hiện và thời điểm.
- **AC4.** Nếu hai yêu cầu cạnh tranh trên cùng đơn, chỉ thay đổi hợp lệ được ghi. Yêu cầu dựa trên trạng thái cũ nhận thông báo và dữ liệu mới. Thay đổi trạng thái và lịch sử được lưu trong cùng giao dịch.

#### FR-12 — Ghi nhận thanh toán tại quầy (P0)
Khi đơn **Sẵn sàng nhận**, nhân viên đối chiếu mã đơn và tổng tiền, xác nhận **Đã thu tiền**, sau đó thực hiện **Hoàn thành**.

- **AC1.** Đơn chưa **Đã thu tiền**, thì không chuyển được sang **Hoàn thành**.
- **AC2.** Ghi một bản thu gồm tổng tiền đã lưu, người thu và thời điểm thu, cùng giao dịch với cập nhật trạng thái thanh toán. Hai yêu cầu đồng thời hoặc lần gửi lại chỉ có một bản thu.
- **AC3.** Chỉ ghi nhận thu tiền khi đơn **Sẵn sàng nhận** và **Chưa thanh toán**.
- **AC4.** Ghi nhận tiền và hủy đồng thời chỉ cho một thao tác thành công. Đơn không rơi vào trạng thái **Đã hủy + Đã thanh toán**.
- **AC5.** Tải lại sau khi ghi nhận tiền thành công cho thấy đơn đã thanh toán và có thể hoàn thành, kể cả khi nhân viên vừa mất phản hồi của thao tác thu tiền.

#### FR-13 — Hủy đơn bởi nội bộ (P0)
Nhân viên hoặc Admin có quyền hủy đơn đang xử lý **Chưa thanh toán**, bắt buộc chọn lý do. Chỉ hủy do khách không đến khi đã chờ đủ thời gian theo §6.3.

- **AC1.** Không nhập lý do, thì không hủy được.
- **AC2.** Đơn **Hoàn thành**, **Đã hủy** hoặc **Đã thanh toán** không có hành động hủy và bị từ chối trên API.
- **AC3.** Đơn bị hủy lưu lý do, người hủy, thời điểm và chi tiết nội bộ nếu có. Trang khách chỉ trả nhãn lý do công khai (FR-06 AC4).
- **AC4.** Khi chọn lý do **Khách không đến nhận**, máy chủ từ chối trước mốc 30 phút kể từ lúc đơn **Sẵn sàng nhận**. Tại đúng mốc, nhân viên có thể hủy thủ công nếu chưa thu tiền.

#### FR-14 — Bật/tắt còn hàng (P0)
Nhân viên và Admin bật/tắt còn hàng theo **món** và theo **topping** bằng một thao tác.

- **AC1.** Tắt một món, thì menu hiển thị **Hết hàng** sau khi khách tải lại. Mở giỏ hoặc bảng tùy chọn sẽ kiểm tra lại dữ liệu liên quan. Khi đặt, máy chủ luôn kiểm tra lại (BR-07).
- **AC2.** Tắt còn hàng một topping đang hiển thị, thì khách không chọn được ở mọi món có topping đó. Việc ẩn topping do Admin quản lý riêng (FR-16).
- **AC3.** Đơn đã tạo trước khi tắt không bị ảnh hưởng.

#### FR-15 — Quản lý danh mục và món (P0)
Admin tạo, sửa, ẩn danh mục và món: tên, mô tả, ảnh, giá theo size, danh mục, nhiệt độ, thuộc tính AI (có cà phê, có sữa) và thứ tự hiển thị.

- **AC1.** Tạo món hợp lệ, thì món xuất hiện trên menu khi món và danh mục cùng đang hiển thị.
- **AC2.** Món đã có trong đơn thì chỉ **ẩn**, không xóa cứng, để đơn cũ vẫn xem được đầy đủ [Giả định G12].
- **AC3.** Tên trống, giá món không dương, ảnh được tải lên sai định dạng/quá dung lượng (BR-13), thì không lưu và báo lỗi cụ thể. Món không tải ảnh dùng ảnh mặc định.
- **AC4.** Đổi giá không làm thay đổi giá của đơn đã tạo (BR-02).
- **AC5.** Thiếu thuộc tính cà phê hoặc sữa thì cảnh báo Admin. Món vẫn có thể bán khi đủ dữ liệu bán hàng và bị loại khỏi AI cho đến khi đủ thuộc tính.

#### FR-16 — Quản lý tùy chọn món (P0)
Admin cấu hình size và giá, mức đường/đá áp dụng, nhiệt độ và topping được phép cho từng món. Admin quản lý tên, giá và hiển thị của topping. Tình trạng còn hàng của topping là trạng thái riêng (FR-14).

- **AC1.** Không hiện tùy chọn đá khi khách chọn **Nóng**, kể cả món hỗ trợ cả hai nhiệt độ.
- **AC2.** Đổi giá topping chỉ áp dụng cho đơn đặt sau đó.
- **AC3.** Mỗi món có ít nhất một size để bán được.
- **AC4.** Topping đang gắn với món hoặc từng có trong đơn chỉ được ẩn. Chỉ xóa cứng topping chưa từng có trong đơn và không còn liên kết với món.

#### FR-17 — Thông tin cửa hàng và giờ mở cửa (P0)
Admin sửa tên cửa hàng, địa chỉ, số điện thoại, giờ mở/đóng (mặc định 08:00–22:00) [Giả định G13].

- **AC1.** Giờ đóng phải sau giờ mở.
- **AC2.** Giờ mới có hiệu lực cho lần đặt kế tiếp. Hạn nhận đã ghi cho đơn cũ và việc xử lý đơn cũ được giữ theo §6.3.
- **AC3.** Địa chỉ, SĐT và hướng dẫn lấy hàng hiển thị khi xác nhận và tra cứu. Thông báo liên hệ hủy đơn có SĐT cửa hàng.

#### FR-18 — Quản lý tài khoản nhân viên (P0)
Admin tạo, vô hiệu hóa và đặt lại mật khẩu cho tài khoản nhân viên. Khi tạo hoặc đặt lại, tài khoản nhận mật khẩu tạm theo FR-09.

- **AC1.** Tên đăng nhập không được trùng.
- **AC2.** Vô hiệu hóa tài khoản thì thu hồi các phiên đang mở và chặn đăng nhập. Dữ liệu lịch sử vẫn được giữ.
- **AC3.** Admin không thể tự vô hiệu hóa tài khoản Admin cuối cùng.
- **AC4.** Mật khẩu lưu dạng băm và không hiển thị lại (NFR-05).
- **AC5.** Đặt lại mật khẩu thu hồi các phiên đã cấp. Nhân viên phải đổi mật khẩu tạm trước khi thao tác nội bộ.
- **AC6.** Admin kích hoạt lại được tài khoản nhân viên đã vô hiệu hóa. Phiên đã bị thu hồi vẫn hết hiệu lực.

### 5.3 Ca nghiệm thu xuyên luồng

| Ca | Cho trước và thao tác | Kết quả cần kiểm |
|---|---|---|
| TH-01 — Thu tiền đồng thời với hủy | Đơn sẵn sàng, chưa thanh toán. Hai nhân viên gửi yêu cầu thu và hủy cùng lúc | Nếu thu thành công, có một bản thu và hủy bị từ chối. Nếu hủy thành công, có một mốc hủy và không phát sinh bản thu (FR-12, FR-13). |
| TH-02 — Mất phản hồi sau khi lưu | Giả lập mất phản hồi sau khi đã lưu yêu cầu tạo đơn hoặc bản thu, rồi gửi lại yêu cầu phù hợp hoặc tải lại | Đặt hàng trả cùng mã và bản chụp. Thu tiền chỉ có một bản thu, đơn đã thanh toán có thể tiếp tục hoàn thành (FR-04, FR-12). |
| TH-03 — Hai yêu cầu tranh lượt thứ ba | Cùng một SĐT đang có hai đơn, gửi đồng thời hai yêu cầu mới khác khóa, một dạng 0 và một dạng +84 | Chỉ một yêu cầu tạo đơn. Sau khi hủy hoặc hoàn thành một đơn, có thể dùng lại lượt đã giải phóng (BR-11). |
| TH-04 — Mất khả năng bán sau khi báo giá | Đã báo giá mới, Admin vừa ẩn danh mục hoặc tắt topping trước lúc khách xác nhận | API từ chối tạo đơn, đánh dấu dòng cần sửa và giữ giỏ (FR-04, BR-07). |
| TH-05 — Tra cứu trên cùng mạng | Ba khách cùng IP xác thực ba đơn khác nhau rồi cùng theo dõi trong ít nhất một phút | Từng khách tiếp tục thấy cập nhật đúng đơn, các lượt làm mới không làm cạn hạn mức xác thực (FR-06). |
| TH-06 — Lỗi lưu giữa giao dịch | Giả lập lỗi lưu dòng món, lịch sử hoặc bản thu | Không có đơn tạo dở, không có thay đổi trạng thái thiếu lịch sử và không có bản thu lệch với trạng thái thanh toán (NFR-04). |

---

## 6. Quy tắc nghiệp vụ

### 6.1 Danh sách quy tắc

**Giá bán**

- **BR-01.** Mỗi món có **giá riêng theo từng size**, topping có giá cộng thêm. Mức đường, mức đá, ghi chú không đổi giá.
- **BR-02.** Giá dòng = (giá size + tổng giá topping) × số lượng. Tổng đơn = tổng giá các dòng. Đơn vị VND, số nguyên. Giá niêm yết đã gồm thuế, không có phí khác [Giả định G04]. Khi tạo đơn, hệ thống **lưu bản chụp** tên món, tùy chọn, đơn giá và tổng tiền; thay đổi menu sau đó không ảnh hưởng đơn cũ.
- **BR-03.** Khi đặt, máy chủ tính lại giá chuẩn và đối chiếu bản giá khách đã thấy theo từng dòng, gồm giá size và từng topping. Mọi chênh lệch yêu cầu xác nhận lại (FR-04 AC3).

**Tùy chọn món**

- **BR-04.** Admin cấu hình tùy chọn cho từng món. Đường có thể không tùy chỉnh, nếu bật thì chọn trong 0%, 30%, 50%, 70%, 100% [G01]. Món bắt buộc có thuộc tính Nóng, Lạnh hoặc Cả hai. Đá chỉ áp dụng khi chọn Lạnh [G17].
- **BR-05.** Mỗi món có ít nhất 1 size. Tùy chọn bắt buộc luôn có giá trị hợp lệ được chọn sẵn. Bảng chọn từ AI ưu tiên giá trị đã xác thực trong gợi ý.

**Tình trạng còn/hết**

- **BR-06.** Còn/hết thay đổi thủ công theo món và topping. Món hết hàng vẫn hiển thị với nhãn hết. Món hoặc danh mục đã ẩn không hiển thị. Topping ngừng bán biến khỏi bảng chọn, topping hết hàng đang hiển thị bị khóa.
- **BR-07.** Máy chủ kiểm tra hiệu lực bán khi đặt. Món và danh mục phải đang hiển thị, món phải còn hàng, size và cấu hình phải hợp lệ, topping phải được phép gắn với món, đang hiển thị và còn hàng. Đơn đã tạo giữ bản chụp dù menu thay đổi.

**Thanh toán**

- **BR-08.** MVP thu tiền mặt tại quầy. Nhân viên ghi nhận một lần khi đơn **Sẵn sàng nhận + Chưa thanh toán**, lưu bản thu và đổi sang **Đã thanh toán** trong cùng giao dịch. **Hoàn thành** yêu cầu đã thu tiền. **Đã hủy** chỉ đi với **Chưa thanh toán**. Khi thu tiền và hủy cạnh tranh, kiểm tra đồng thời cả trạng thái đơn và trạng thái thanh toán. Xử lý ghi nhận nhầm theo §6.3.

**Đơn hàng**

- **BR-09.** Mỗi lần chốt tạo đơn mới, máy chủ kiểm tra giờ hiện hành theo Asia/Ho_Chi_Minh, gồm giờ mở và loại trừ giờ đóng. Đơn lấy tại quầy sớm nhất có thể. Hạn nhận ghi lúc đặt bằng giờ đóng áp dụng cho đơn cộng 30 phút [G13].
- **BR-10.** Mỗi dòng tối đa **10 ly** và mỗi đơn tối đa **20 ly** [G03]. Gộp những dòng cùng món, size, đường, đá, nhiệt độ, tập topping và ghi chú trước khi kiểm tra, kể cả khi sửa giỏ. Vượt giới hạn thì giữ giỏ trước thao tác hoặc từ chối tạo đơn trên máy chủ.
- **BR-11.** Mỗi SĐT chuẩn hóa có tối đa **3 đơn đang xử lý** [G06, GB-01]. Các trạng thái được tính gồm **Mới**, **Đã xác nhận**, **Đang pha chế**, **Sẵn sàng nhận**. Máy chủ thực hiện kiểm tra và tạo đơn nhất quán khi có yêu cầu đồng thời.
- **BR-12.** SĐT hợp lệ là số điện thoại Việt Nam 10 chữ số bắt đầu bằng 0 (chấp nhận nhập +84 và tự chuẩn hóa) [Giả định G11]. Tên 2–50 ký tự.
- **BR-13.** Ảnh món: JPG, PNG hoặc WebP, tối đa 2 MB [Giả định G19].
- **BR-14.** Mã đơn dạng `DH-XXXXXX`, 6 ký tự chữ-số ngẫu nhiên, loại bỏ ký tự dễ nhầm (0/O, 1/I), duy nhất [Giả định G10].
- **BR-15.** Nhân viên **không sửa nội dung** đơn đã tạo. Nếu cần đổi, hủy đơn kèm lý do và khách đặt lại [Giả định G07].

### 6.2 Bảng chuyển trạng thái đơn

| Từ | Sang | Ai thực hiện | Điều kiện |
|---|---|---|---|
| (tạo đơn) | **Mới** | Khách | Qua kiểm tra FR-04 |
| **Mới** | **Đã xác nhận** | Nhân viên, Admin | – |
| **Mới** | **Đã hủy** | Khách, Nhân viên, Admin | Khách: lý do tùy chọn. Nhân viên/Admin: bắt buộc lý do |
| **Đã xác nhận** | **Đang pha chế** | Nhân viên, Admin | – |
| **Đã xác nhận** | **Đã hủy** | Nhân viên, Admin | Bắt buộc lý do. Khách phải liên hệ cửa hàng |
| **Đang pha chế** | **Sẵn sàng nhận** | Nhân viên, Admin | – |
| **Đang pha chế** | **Đã hủy** | Nhân viên, Admin | Bắt buộc lý do |
| **Sẵn sàng nhận** | **Sẵn sàng nhận** | Nhân viên, Admin | Ghi nhận thu tiền một lần, đổi **Chưa thanh toán** thành **Đã thanh toán** |
| **Sẵn sàng nhận** | **Hoàn thành** | Nhân viên, Admin | **Đã thanh toán** |
| **Sẵn sàng nhận** | **Đã hủy** | Nhân viên, Admin | **Chưa thanh toán** và có lý do. Áp dụng thời gian chờ nếu khách không đến |
| **Hoàn thành**, **Đã hủy** | – | – | Trạng thái cuối, không chuyển tiếp, không lùi trạng thái [Giả định G08] |

### 6.3 Quy tắc hủy đơn (tóm tắt)

- Khách tự hủy **chỉ khi** phiên tra cứu hợp lệ cho chính đơn và đơn còn **Mới**.
- Nhân viên/Admin chỉ hủy đơn đang xử lý khi **Chưa thanh toán**. Chọn một lý do công khai. Chi tiết tùy chọn (bắt buộc khi chọn **Khác**) chỉ hiển thị nội bộ.
- Hủy vì **Khách không đến nhận** chỉ thực hiện thủ công khi đơn **Sẵn sàng nhận + Chưa thanh toán** được ít nhất 30 phút. Nhân viên liên hệ khách nếu hủy đơn đã xác nhận.
- Giờ giao muộn nhất tính theo BR-09 và áp dụng cho đơn còn hiệu lực. Mốc chờ khách không đến tính riêng từ lúc đơn sẵn sàng. Nếu không thể giao đúng khung đã báo, cửa hàng liên hệ khách để thống nhất cách xử lý. Nhân viên vẫn xử lý được đơn đã đặt ngoài giờ nhận đơn mới. MVP không tự hủy theo thời gian [G18].
- Khi bấm nhầm **Đã thu tiền** hoặc có tranh chấp, Admin đối soát ngoài ứng dụng. MVP chưa có hoàn tác bản thu hoặc ghi chú tranh chấp. Chỉ đánh dấu **Hoàn thành** khi việc thu và giao thực tế đã được xác nhận.

---

## 7. Yêu cầu cho tính năng AI

### 7.1 Mục tiêu

Giúp khách chọn món nhanh từ menu hiện có theo mô tả tự nhiên (khẩu vị, ngân sách). AI **không** thay thế luồng đặt hàng: khách vẫn chọn món, tùy chọn và đặt như bình thường.

### 7.2 Dữ liệu đầu vào

| Đầu vào | Nguồn | Ghi chú |
|---|---|---|
| Câu mô tả của khách | Ô nhập trên menu | Văn bản tiếng Việt, 1–300 ký tự, ví dụ “Mình muốn đồ uống lạnh, ít ngọt, không cà phê, dưới 50.000đ”. Hướng dẫn khách tránh nhập tên và thông tin liên hệ. |
| Tiêu chí xét | Trích từ câu mô tả | Ngân sách, mức đường, có/không cà phê, nhiệt độ, có/không sữa, size và mức đá khi khách nêu. |
| Dữ liệu món | Cơ sở dữ liệu DrinkHub | Món và danh mục đang hiển thị, món còn hàng, đủ thuộc tính AI. Có giá theo size và tùy chọn thực tế. Không gửi dữ liệu đơn, SĐT hay thông tin tài khoản sang AI. |

Ngoài phạm vi MVP của AI gồm gợi ý theo tâm trạng hoặc dịp, yêu cầu dị ứng/kiêng cữ và chọn topping. Khách vẫn có thể tự chọn topping trong bảng tùy chọn. Xử lý yêu cầu ngoài phạm vi theo AI-08.

### 7.3 Kết quả mong muốn

- Tối đa **3 món** mỗi lần.
- Mỗi gợi ý có tên, ảnh, lý do ngắn, giá của cấu hình đề xuất và các lựa chọn xác định được gồm size, nhiệt độ, đường nếu áp dụng và đá nếu chọn **Lạnh**. Nút **Chọn món** mở bảng tùy chọn đã điền sẵn. Khách kiểm tra và bấm **Thêm vào giỏ** để xác nhận.
- Sắp xếp theo mức phù hợp giảm dần.

### 7.4 Quy tắc và cách xử lý

| Mã | Yêu cầu |
|---|---|
| AI-01 | Hệ thống chỉ hiển thị gợi ý từ menu đang bán, còn hàng và đủ thuộc tính (AI-02, BR-07). Tên, ảnh, tình trạng và giá cấu hình lấy từ DrinkHub. |
| AI-02 | Máy chủ kiểm tra ngân sách, nhiệt độ, cà phê, sữa, size, đường, đá và tình trạng bán bằng dữ liệu DrinkHub. Chỉ trả cấu hình thỏa tiêu chí bắt buộc. Khi mở bảng chọn, đối chiếu lại giá và trạng thái bán. |
| AI-03 | Hiểu “dưới X đồng” là không vượt quá X [G15]. Mặc định dùng size nhỏ nhất có thể bán. Nếu khách chỉ định size, dùng size đó khi phù hợp. Giá gợi ý chưa cộng topping vì khách tự chọn topping trong bảng tùy chọn. |
| AI-04 | Với yêu cầu “ít ngọt”, chọn mức đường thấp nhất được phép trong nhóm ≤ 50%. Món không có mức đường tùy chỉnh phù hợp không được dùng để đáp ứng yêu cầu này. |
| AI-05 | Kiểm tra cấu trúc và cấu hình của từng kết quả. Loại mục sai và giữ các mục hợp lệ. Khi có ứng viên đạt tiêu chí nhưng kết quả dịch vụ hoàn toàn không dùng được, xử lý như lỗi AI (AI-07). |
| AI-06 | Khi không có ứng viên đang bán, hiển thị thông báo tương ứng và bỏ qua dịch vụ AI. Khi có ứng viên nhưng không món nào thỏa tiêu chí, nêu tiêu chí khó đáp ứng, gợi ý điều chỉnh và có nút **Xem menu**. |
| AI-07 | Dùng hạn 8 giây cho toàn bộ yêu cầu AI [G14], gồm lọc đầu vào, các lần gọi nhà cung cấp, xác thực kết quả và phản hồi. Khi lỗi hoặc hết hạn, báo khách và cho mở menu. Menu, giỏ và đặt hàng tiếp tục hoạt động. |
| AI-08 | Nội dung khách nhập được xử lý như dữ liệu. Khi nội dung không liên quan đồ uống hoặc cố ra lệnh, báo giới hạn tính năng. Khi khách nêu dị ứng/kiêng cữ, giải thích giới hạn và không gợi ý cho yêu cầu đó, kể cả khi câu còn tiêu chí khẩu vị. “Không sữa” là bộ lọc thuộc tính menu cho nhu cầu khẩu vị. Nếu khách yêu cầu AI chọn topping, hướng dẫn chọn thủ công tại bảng tùy chọn. |
| AI-09 | Giới hạn **5 lượt/phút và 30 lượt/ngày mỗi IP**. Vượt thì hiển thị thông báo chờ [Giả định G14]. |
| AI-10 | Trước khi gửi ra ngoài, lọc thông tin nhận dạng và thông tin liên hệ phát hiện được. Nếu còn dấu hiệu có thông tin cá nhân hoặc sau khi lọc không còn mô tả đủ nghĩa, dừng và yêu cầu nhập lại. Nhật ký của DrinkHub chỉ lưu thời điểm, số món, độ trễ và mã kết quả/lỗi đã định nghĩa trong 30 ngày [G16]. Không lưu câu nhập, tiêu chí trích, tên, SĐT, dữ liệu trả thô hoặc thông báo lỗi thô. |
| AI-11 | Gọi AI qua **một lớp tích hợp riêng** để đổi nhà cung cấp mà không sửa nghiệp vụ. Khóa API chỉ nằm ở server. |
| AI-12 | Dịch vụ đề xuất: **API của Anthropic (Claude)** với dòng model nhỏ, nhanh (Haiku) vì phù hợp truy vấn ngắn và đầu ra có cấu trúc. Thiết lập hạn mức chi tiêu tối đa hằng tháng tại bảng điều khiển nhà cung cấp. Ngân sách chưa chốt (mục 9.3). Đây là đề xuất, nhà cung cấp cụ thể sẽ chốt ở tài liệu thiết kế kỹ thuật. |

### 7.5 Tiêu chí nghiệm thu AI

1. Với menu mẫu có món phù hợp, câu “đồ uống lạnh, ít ngọt, không cà phê, dưới 50.000đ” trả 1–3 món. Mỗi cấu hình là Lạnh, không cà phê, có mức đường ≤ 50%, giá ≤ 50.000đ và còn hàng.
2. Tên, ảnh, giá và các tùy chọn đề xuất khớp dữ liệu DrinkHub. Một yêu cầu chỉ định size hợp lệ tạo gợi ý đúng size và đúng giá của cấu hình đó.
3. Món ẩn, danh mục ẩn, món hết hàng hoặc thiếu thuộc tính AI không xuất hiện trong gợi ý.
4. Với menu có ứng viên nhưng không có món dưới 5.000đ, báo không có món phù hợp. Với menu không có ứng viên đang bán, dùng thông báo tương ứng và không gọi dịch vụ AI.
5. Khi giả lập dịch vụ AI lỗi hoặc quá hạn, hiển thị thông báo trong ngân sách 8 giây đầu cuối của ca demo và có nút **Xem menu**. Đặt hàng vẫn hoạt động.
6. Câu nhập 301 ký tự hoặc rỗng bị chặn với thông báo rõ.
7. Yêu cầu thứ 6 trong một phút hoặc thứ 31 trong một ngày cho IP tương ứng bị từ chối.
8. **Chọn món** mở bảng có đúng size, nhiệt độ, đường và đá đã gợi ý. Chọn **Thêm vào giỏ** mới thêm dòng theo BR-10. Món vừa hết hàng được hiển thị với nút thêm bị khóa.
9. Với phản hồi có một kết quả đúng và một kết quả sai, giữ kết quả đúng. Nếu kết quả hoàn toàn không dùng được dù có ứng viên hợp lệ, hiển thị thông báo lỗi AI.
10. Mô tả chứa tên/SĐT không làm các giá trị này xuất hiện trong dữ liệu gửi ra ngoài hoặc nhật ký. Khi không thể xử lý an toàn, hiển thị yêu cầu diễn đạt lại. Với yêu cầu dị ứng/kiêng cữ hoặc topping, trả hướng dẫn tương ứng theo AI-08.

---

## 8. Yêu cầu phi chức năng và nhóm dữ liệu chính

### 8.1 Yêu cầu phi chức năng

| Mã | Nhóm | Yêu cầu |
|---|---|---|
| NFR-01 | Giao diện | Tiếng Việt, ưu tiên điện thoại (thiết kế từ 360px), vẫn dùng tốt trên máy tính. Vùng chạm tối thiểu 44×44px. Tiền tệ hiển thị dạng `45.000đ`. |
| NFR-02 | Trình duyệt | Hai phiên bản mới nhất của Chrome, Safari (iOS), Edge, Firefox. |
| NFR-03 | Hiệu năng | Trên màn hình 360px và cấu hình mạng thử 4G **9 Mb/s xuống, 1,5 Mb/s lên, RTT 100 ms**, trong lần tải với cache lạnh và 50 món, menu có thể lọc và mở bảng chọn trong tối đa 3 giây. Ảnh được nén/đổi kích thước và tải lười. Với dữ liệu demo, p95 API menu, tạo đơn, tra cứu đã xác thực và danh sách quản lý ≤ 500 ms, đo ít nhất 30 yêu cầu mỗi luồng với tối đa 5 yêu cầu đồng thời. Mốc 10/15 giây đo từ lúc đơn/trạng thái được lưu đến lúc hiện trên trang tiền cảnh, với kết nối hoạt động và bộ dữ liệu demo. |
| NFR-04 | Độ tin cậy | Menu và đặt hàng độc lập với AI. Tạo đơn gồm đơn, dòng, topping, lịch sử ban đầu và kết quả chống trùng trong một giao dịch. Thay đổi trạng thái và lịch sử đi cùng giao dịch. Bản thu và trạng thái thanh toán đi cùng giao dịch. |
| NFR-05 | Bảo mật | HTTPS. Mật khẩu băm bằng thuật toán chuẩn (bcrypt hoặc argon2). Phân quyền kiểm tra ở **server**, không chỉ ở giao diện. Phiên đăng nhập có thời hạn. Kiểm tra và làm sạch dữ liệu đầu vào chống SQL injection và XSS. CORS chỉ cho phép miền của DrinkHub. Khóa API AI và thông tin bí mật nằm trong biến môi trường. |
| NFR-06 | Chống lạm dụng | Giới hạn xác thực tra cứu và tạo đơn theo IP (GB-04), gọi AI theo AI-09. Làm mới tra cứu đã xác thực có hạn mức riêng theo phiên đơn, không dùng chung hạn mức xác thực. |
| NFR-07 | Quyền riêng tư | Thu thập tên và SĐT phục vụ đơn. Quyền khách chỉ áp dụng cho đơn đã xác thực bằng mã và SĐT. Nhân viên/Admin xem khi có phiên hợp lệ. Áp dụng AI-10 cho dữ liệu AI. Dùng dữ liệu mẫu trước khi duyệt thời hạn lưu thông tin khách theo Q08. |
| NFR-08 | Khả dụng | Ưu tiên rõ ràng, tương phản chữ/nền đạt mức đọc được ngoài trời, có trạng thái đang tải, lỗi và rỗng cho mọi màn hình. |
| NFR-09 | Khả năng bảo trì | Có tài liệu API tự sinh (OpenAPI của FastAPI), có migration cơ sở dữ liệu, có **dữ liệu mẫu** (khoảng 15–20 món, 4 danh mục, topping, 1 Admin, 1 nhân viên) để chạy demo ngay. |
| NFR-10 | Thời gian | Dùng múi giờ Asia/Ho_Chi_Minh cho giờ mở cửa và hiển thị; lưu thời điểm ở dạng UTC. |
| NFR-11 | Nhật ký | Ghi lịch sử đổi trạng thái đơn và các thao tác quản trị quan trọng gồm đổi giá, bật/tắt còn hàng, tạo, đặt lại mật khẩu và vô hiệu hóa tài khoản. Nhật ký không ghi mật khẩu. |

### 8.2 Giao diện và nhận diện thương hiệu

Phần màu và phong cách do chủ dự án xác nhận; giá trị cụ thể dưới đây là **đề xuất** để chốt ở bước thiết kế.

- **Tên:** DrinkHub. **Logo:** chưa có (dùng chữ DrinkHub làm logo tạm; thiết kế logo là câu hỏi mở).
- **Phong cách:** trẻ trung, dễ dùng, ảnh đồ uống là trọng tâm.
- **Màu:** nền kem sáng; màu nhấn xanh lá cho nút chính, giá và trạng thái. Đề xuất ban đầu: nền `#FFF8EC`, nhấn `#2F9E5B`, chữ chính `#1F2A24`. Chốt chính thức khi thiết kế.
- **Chữ:** phông không chân hỗ trợ đầy đủ tiếng Việt (đề xuất Be Vietnam Pro hoặc Nunito).
- **Trang menu:** thẻ món có ảnh lớn, tên, giá, nhãn Nóng/Lạnh/Hết hàng và nút thêm nổi bật; thanh giỏ hàng cố định phía dưới hiển thị số ly và tạm tính; thanh danh mục dính phía trên; ô gợi ý AI ở đầu trang.

### 8.3 Các nhóm dữ liệu chính

| Nhóm dữ liệu | Nội dung chính |
|---|---|
| Tài khoản nội bộ | Tên đăng nhập, mật khẩu băm, họ tên, vai trò, trạng thái hoạt động, cờ phải đổi mật khẩu và trạng thái phiên |
| Cửa hàng | Tên, địa chỉ, SĐT, giờ mở, giờ đóng |
| Danh mục | Tên, thứ tự, hiển thị/ẩn |
| Món | Tên, mô tả, ảnh, danh mục, còn hàng, hiển thị/ẩn, thuộc tính AI (có cà phê, có sữa, nhiệt độ), thứ tự |
| Size của món | Món, tên size, giá |
| Tùy chọn đường/đá | Danh sách mức chuẩn, và món nào được áp dụng |
| Topping | Tên, giá, còn hàng, hiển thị/ẩn, liên kết món–topping được phép |
| Đơn hàng | Mã đơn, tên và SĐT, ghi chú, tổng tiền, trạng thái đơn và thanh toán, thời điểm tạo/sẵn sàng nhận, hạn nhận đã lưu, người hủy, lý do công khai và chi tiết nội bộ nếu có |
| Dòng đơn | Bản chụp tên món, size, đơn giá, đường, đá, nhiệt độ, ghi chú, số lượng, thành tiền |
| Topping của dòng đơn | Bản chụp tên và giá topping |
| Lịch sử trạng thái đơn | Đơn, trạng thái trước/sau, người thực hiện, thời điểm, lý do theo quyền xem |
| Thanh toán | Tối đa một bản ghi mỗi đơn, gồm số tiền, người thu và thời điểm thu |
| Nhật ký AI | Thời điểm, số món, độ trễ và mã kết quả/lỗi theo AI-10 |
| Yêu cầu đặt chống trùng | Khóa theo lần đặt, dấu nhận diện nội dung và tham chiếu kết quả thành công |
| Phiên tra cứu | Đơn đã xác thực, hiệu lực phiên và giới hạn lượt làm mới |

---

## 9. Giả định, ràng buộc và câu hỏi còn mở

### 9.1 Ràng buộc

- Làm **một mình trong 3–4 tuần**, mục đích portfolio và demo; ưu tiên đúng luồng hơn mở rộng tính năng.
- Công nghệ: ReactJS (môi trường Node.js), FastAPI, PostgreSQL.
- Một cửa hàng, chỉ lấy tại quầy, chỉ tiền mặt; không có thanh toán trực tuyến và không có tài khoản khách.
- AI phụ thuộc dịch vụ bên ngoài; ngân sách chưa chốt nên phải có giới hạn lượt gọi.
- Chưa có logo và bộ nhận diện hoàn chỉnh.

### 9.2 Danh sách giả định (cần chủ dự án xác nhận)

| Mã | Giả định | Lý do |
|---|---|---|
| G01 | Mức đường 0/30/50/70/100% khi món có tùy chỉnh, mức đá Không/Ít/Vừa khi chọn Lạnh | Để menu hỗ trợ cả món có và không có lựa chọn đường |
| G02 | Mỗi món có 1–3 size, giá nhập trực tiếp theo size | Tránh nhầm giữa giá gốc và phụ thu |
| G03 | Tối đa 20 ly mỗi đơn (chủ dự án giao BA đề xuất) | Hạn chế đơn quá lớn khi chưa cần thanh toán trước |
| G04 | Giá đã gồm thuế, không phí khác | Chưa có phí ship hay phụ phí |
| G05 | Giỏ hàng lưu trong trình duyệt, giữ khi tải lại | Không có tài khoản khách |
| G06 | Tối đa 3 đơn đang xử lý mỗi SĐT đã chuẩn hóa, theo BR-11 | Chống đặt nhầm/spam khi không cần đăng ký |
| G07 | Nhân viên không sửa nội dung đơn, muốn đổi thì hủy và đặt lại | Giữ MVP gọn, tránh xung đột dữ liệu |
| G08 | Không lùi trạng thái đơn | Đơn giản hóa luồng và lịch sử |
| G09 | Quản lý truy vấn mỗi 8 giây, tra cứu mỗi 12 giây khi trang ở tiền cảnh. Làm mới khi quay lại trang, dừng tra cứu tự động ở trạng thái cuối | Dành thời gian cho API và trình duyệt trong mốc 10/15 giây đầu cuối |
| G10 | Mã đơn `DH-XXXXXX` ngẫu nhiên | Khó đoán, dễ đọc cho khách |
| G11 | SĐT Việt Nam 10 số, chuẩn hóa +84 | Đối tượng khách trong nước |
| G12 | Món đã có đơn thì chỉ ẩn, không xóa cứng | Bảo toàn lịch sử đơn |
| G13 | Giờ nhận mặc định 08:00–22:00, loại trừ đúng giờ đóng. Hạn nhận của đơn được giữ đến giờ đóng áp dụng khi đặt cộng 30 phút | Làm rõ quy tắc đặt sát giờ đóng |
| G14 | AI tối đa 8 giây đầu cuối, 5 lượt/phút và 30 lượt/ngày mỗi IP, câu nhập tối đa 300 ký tự | Kiểm soát chi phí và độ trễ |
| G15 | "Dưới X" hiểu là không vượt quá X | Cách khách thường hiểu |
| G16 | Nhật ký AI lưu 30 ngày, chỉ gồm thông tin vận hành theo AI-10 | Giảm rủi ro quyền riêng tư |
| G17 | Món có thuộc tính nhiệt độ Nóng/Lạnh/Cả hai; đá chỉ áp dụng cho Lạnh | Cần cho AI lọc nóng/lạnh |
| G18 | Đơn không tự hủy theo thời gian. Hủy do không đến nhận là thao tác thủ công đủ điều kiện tại §6.3 | Giữ quyền xử lý tại quầy |
| G19 | Ảnh món tùy chọn, JPG/PNG/WebP ≤ 2 MB. Dùng ảnh mặc định nếu trống. Đề xuất lưu trên máy chủ ứng dụng cho demo, chốt nơi lưu ở thiết kế kỹ thuật | Đủ cho demo |
| G20 | Tài khoản dùng tên đăng nhập và mật khẩu. Admin đầu tiên tạo bằng script. Mật khẩu tạm phải đổi trước thao tác quản lý | Định nghĩa rõ lần đăng nhập đầu và sau khi đặt lại |
| G21 | Các chỉ số demo và hiệu năng ở mục 1.4 và NFR-03 | Mốc nghiệm thu thực tế cho dự án cá nhân |

### 9.3 Câu hỏi còn mở

| Mã | Câu hỏi | Ảnh hưởng |
|---|---|---|
| Q01 | Ngân sách hằng tháng cho AI và nhà cung cấp AI cuối cùng? | Chọn model, giới hạn lượt gọi |
| Q02 | Logo và bảng màu chính thức: dùng đề xuất ở mục 8.2 hay thiết kế riêng? | Thiết kế giao diện |
| Q03 | Triển khai demo ở đâu (máy cá nhân, VPS, dịch vụ đám mây) và có tên miền không? | Lưu ảnh, HTTPS, chi phí |
| Q04 | Menu thật có bao nhiêu món và ảnh lấy từ đâu (tự chụp, ảnh mẫu, ảnh bản quyền tự do)? | Dữ liệu mẫu, bản quyền ảnh |
| Q05 | Có hiển thị thời gian chuẩn bị dự kiến cho khách không? | Trải nghiệm theo dõi đơn |
| Q06 | Xác nhận mốc chờ 30 phút ở trạng thái **Sẵn sàng nhận** trước khi hủy thủ công vì khách không đến | Quy trình quầy, mặc định dự thảo tại §6.3 |
| Q07 | Giai đoạn sau có cần nút tạm ngưng nhận đơn khi quá tải không? | Vận hành giờ cao điểm |
| Q08 | Thời hạn lưu tên và SĐT của đơn thật là bao lâu, và sau mốc đó sẽ xóa hay ẩn danh? | Chốt trước khi chạy với dữ liệu khách thật |
| Q09 | Có cần in phiếu đơn hoặc phiếu dán ly cho nhân viên không? | Phạm vi màn hình quản lý |

### 9.4 Quyết định đề xuất trong v0.2

| Quyết định | Mặc định của bản dự thảo | Nơi áp dụng |
|---|---|---|
| Thu tiền và hủy | Hai thao tác tại quầy. Đơn đã thu chỉ tiếp tục hoàn thành. Sai sót và tranh chấp được Admin đối soát ngoài ứng dụng trong demo | FR-11 đến FR-13, BR-08, §6.3 |
| Tạo đơn và tự hủy | Kiểm tra giá theo dòng, chốt hạn mức và chống trùng trên máy chủ, yêu cầu phiên đúng đơn khi tự hủy | FR-04, FR-06, FR-07, BR-03, BR-07, BR-10, BR-11 |
| Giờ nhận và khách không đến | Giờ đóng là mốc loại trừ cho đặt mới. Hạn nhận bằng giờ đóng cộng 30 phút. Chờ ở **Sẵn sàng nhận** ít nhất 30 phút mới được hủy thủ công vì khách không đến | BR-09, G13, G18, Q06 |
| Tài khoản và hiển thị lý do | Bắt buộc đổi mật khẩu tạm. Thu hồi phiên khi vô hiệu hóa hoặc đặt lại. Chỉ công khai nhãn lý do của cửa hàng | FR-06, FR-09, FR-13, FR-18 |
| AI và kế hoạch demo | AI gợi ý cấu hình gồm size, nhiệt độ, đường và đá, khách tự chọn topping. Chỉ lưu số liệu vận hành. Dựng luồng cốt lõi trước và giữ phạm vi P0 cho bản demo | §3.1, §7, G14, G16, G21 |
