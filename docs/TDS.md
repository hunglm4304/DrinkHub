# TDS — Technical Design Specification của DrinkHub

| Thuộc tính | Giá trị |
|---|---|
| Phiên bản | 0.1 — Dự thảo để duyệt |
| Ngày | 30/11/2026 |
| Baseline | MVP đề xuất ban đầu theo phạm vi chủ dự án xác nhận, tham chiếu PRD/luồng/ERD v0.2, UI SRS và PostgreSQL v0.3 |
| Kiến trúc | Modular monolith, monorepo, một cửa hàng |

## 1. Tổng quan

TDS chuyển yêu cầu PRD/SRS sang ranh giới module, hợp đồng kỹ thuật, giao dịch và danh mục file để lập Implementation Plan. Phạm vi gồm SPA khách và cổng nội bộ, API, bảo mật, PostgreSQL, lưu ảnh, i18n, audit, AI gợi ý, vận hành và kiểm thử.

MVP ban đầu gồm một cửa hàng, catalog có size, đường, đá và topping, khách vãng lai và tài khoản khách, giỏ hàng, khuyến mãi, đặt lấy tại quầy hoặc giao hàng, thanh toán tiền mặt và VNPay Sandbox, quản lý đơn, tồn kho theo công thức, dashboard, AI gợi ý đồ uống, AI phân tích kinh doanh và AI soạn nháp nội dung. STAFF, MANAGER và ADMIN dùng cổng nội bộ có RBAC. Nhiều chi nhánh, SaaS, điểm thưởng và tích hợp giao vận tự động thuộc roadmap sau. Email được thiết kế ở mức trigger vì đề xuất chưa yêu cầu gửi email trong MVP.

| Tài liệu | Dùng để đối chiếu |
|---|---|
| [DrinkHub_PRD.md](DrinkHub_PRD.md) | Phạm vi, FR-01 đến FR-18, BR, NFR và điểm cần duyệt |
| [DrinkHub_SRS.md](DrinkHub_SRS.md) | SCR-01 đến SCR-20, UI, polling, a11y, i18n |
| [DrinkHub_UCD.md](DrinkHub_UCD.md) | UC-01 đến UC-19 và phân quyền |
| [DrinkHub_BizFlows.md](DrinkHub_BizFlows.md) | BF-01 đến BF-13, ngoại lệ và thao tác quầy |
| [DrinkHub_ContextDiagram.drawio](DrinkHub_ContextDiagram.drawio) | Tác nhân và ranh giới tích hợp |
| [DrinkHub_ERD.md](DrinkHub_ERD.md) | Thực thể, cardinality và truy vết |
| [DrinkHub_DB.md](DrinkHub_DB.md) | Schema v0.3, giao dịch, seed và vận hành |
| [DrinkHubDatabase.sql](DrinkHubDatabase.sql) | DDL v0.3, constraint, enum, index và trigger |
| [DrinkHub_Migrate_v0.2_to_v0.3.sql](DrinkHub_Migrate_v0.2_to_v0.3.sql) | Nâng cấp SQL cho môi trường legacy |
| [DrinkHub_DemoData.sql](DrinkHub_DemoData.sql) | Dữ liệu kiểm chứng demo |
| [README.md](../README.md) | Docker dev đã có, port và hot reload |
| Đề xuất DrinkHub ban đầu đính kèm cuộc trao đổi | Nguồn phạm vi MVP. Khi xung đột phạm vi, dùng đề xuất ban đầu theo chỉ đạo của chủ dự án |

### 1.1 Quy tắc đối chiếu yêu cầu

Dùng trạng thái đơn, bộ lựa chọn menu, quy tắc tiền mặt, tra cứu vãng lai, i18n và UI từ tài liệu repo trên các luồng tương thích. Những phần bổ sung của MVP có hợp đồng mới trong TDS. Mở rộng schema v0.3 bằng Alembic, giữ nguồn SQL và seed hiện có làm baseline có thể tái tạo.

| Khác biệt | Áp dụng trong MVP |
|---|---|
| Actor | Bổ sung CUSTOMER có tài khoản và MANAGER. GUEST tra cứu có scope. |
| Checkout | Giữ nhận tại quầy và bổ sung giao hàng, voucher, địa chỉ và tài khoản khách. |
| Thanh toán | Giữ cash lifecycle của v0.3 và bổ sung VNPay sandbox, IPN và đối soát. |
| Vận hành | Giữ đơn v0.3, bổ sung kho, thống kê, WebSocket và business AI. |
| MVP trong repo | Dùng làm baseline hành vi cho luồng đơn tại quầy. Các cải tiến được mô tả ở §8.7–8.10. |

## 2. Technology Stack

Ký hiệu `x` là dải mục tiêu. Implementation Plan khóa bản vá sau khi build/test tương thích trong container. Hàng ghi “hiện có” lấy từ manifest và Dockerfile repo.

| Layer | Công nghệ | Phiên bản | Ghi chú |
|---|---|---|---|
| Frontend runtime | React / React DOM | 19.3.1 | Hiện có |
| Ngôn ngữ FE | TypeScript | 5.9.x | Strict, M1 |
| UI và styling | CSS custom properties, Tailwind CSS, Radix UI, Lucide React | CSS chuẩn trình duyệt, 4.x, primitives 1.x/2.x theo package, 0.x | Wrapper nội bộ, ưu tiên thành phần theo SRS |
| Router | React Router | 7.x | Browser history |
| Server state | TanStack Query | 5.x | Cache và polling theo feature |
| API transport | Axios | 1.x | JSON, abort, cookie cùng origin |
| i18n | i18next, react-i18next, Intl | 25.x, 16.x, Intl của trình duyệt | vi-VN trong MVP |
| Build FE | Node.js, npm, Vite, React plugin | 22, 10.x, 7.3.8, 5.2.0 | Image Node và Vite hiện có |
| Lint FE | ESLint, typescript-eslint, React Hooks, jsx-a11y | 9.x, 8.x, 6.x, 6.x | Lint và kiểm tra accessibility tĩnh |
| Backend | Python, FastAPI, Uvicorn | 3.13, 0.135.3, 0.42.0 | Hiện có |
| Schema/API docs | Pydantic, pydantic-settings, OpenAPI | 2.x, 2.x, 3.1 | DTO public/internal riêng |
| DB | PostgreSQL, psycopg | 17, 3.3.3 | Hiện có, schema `drinkhub` |
| ORM và migration | SQLAlchemy Async, Alembic | 2.0.x, 1.x | Async engine với dialect psycopg. [SQLAlchemy PostgreSQL](https://docs.sqlalchemy.org/en/20/dialects/postgresql.html) |
| Auth | Session opaque, SHA-256, bcrypt | Token 256 bit, bcrypt 5.x | Tương thích schema và demo seed |
| Email | SMTP qua adapter dự kiến | SMTP RFC 5321 | Trigger được đặc tả, triển khai gửi sau MVP nếu duyệt |
| Storage | Filesystem local, Pillow | Volume Docker, 12.x | Ảnh menu M1, có hợp đồng adapter |
| Thanh toán | VNPay Sandbox | API 2.1.0 | IPN và đối soát từ M2 |
| Realtime | WebSocket, PostgreSQL LISTEN/NOTIFY | RFC 6455, PostgreSQL 17 | WebSocket tại M2, backplane ở M4 nếu bật nhiều worker |
| AI | Provider API qua HTTPX | HTTPX 0.28.x, model do chủ dự án duyệt Q01 | Fake adapter cho test, secrets ở backend |
| Test và lint BE | pytest, pytest-asyncio, HTTPX, Ruff | 8.x, 1.x, 0.28.x, 0.x | Integration test trên PostgreSQL 17 |
| Test trình duyệt | Playwright, Vitest | 1.x, 3.x | Playwright nghiệm thu M4, Vitest với checks FE trong CI |
| Hạ tầng | Docker Compose, Caddy, GitHub Actions | Compose 2.17 trở lên, Caddy 2.x, workflow YAML | Compose đang chạy dev. Proxy TLS và CI ở M4 |

## 3. Frontend Architecture

### 3.1 Project Structure

Cây dưới đây bao gồm toàn bộ file frontend đích của MVP. File build, dependency, metadata IDE, Git và secret local là đầu ra hoặc dữ liệu theo máy. Nhãn **SHARED M1** chỉ các file dùng chung xây từ M1. Thư mục chứa feature được tổ chức theo luồng, với màn hình, state và API theo cùng ranh giới.

```text
frontend/
├── index.html  # SHARED M1 · HTML, lang vi, entry Vite
├── package.json  # SHARED M1 · Dependencies và scripts dev/build/typecheck/test
├── package-lock.json  # SHARED M1 · Lock dependency cho npm ci
├── Dockerfile  # SHARED M1 · Build dev và tầng build static
├── .dockerignore  # SHARED M1 · Loại node_modules, dist, secrets
├── vite.config.ts  # SHARED M1 · React plugin, proxy giữ nguyên /api/v1, polling dev
├── tsconfig.json  # SHARED M1 · TypeScript strict, JSX, module Resolution Bundler
├── eslint.config.js  # SHARED M1 · Lint TypeScript, Hooks và accessibility
├── src/
│   ├── main.tsx  # SHARED M1 · Bootstrap React và i18n
│   ├── App.tsx  # SHARED M1 · Root providers, RouterProvider, query cache và error boundary
│   ├── styles/
│   │   ├── tokens.css  # SHARED M1 · Biến màu, chữ, khoảng cách, breakpoint thiết kế và motion
│   │   ├── globals.css  # SHARED M1 · Reset, typography, focus, container và utility nền
│   │   └── animations.css  # SHARED M1 · Fade, slide, sheet và reduced motion
│   ├── constants/
│   │   ├── routes.ts  # SHARED M1 · Đường dẫn và builder có encode tham số
│   │   ├── pipelineStages.ts  # SHARED M1 · Thứ tự trạng thái, nhãn và màu đơn dùng từ M2
│   │   └── roles.ts  # SHARED M1 · Vai trò, scope và tập quyền UI
│   ├── utils/
│   │   ├── formatDate.ts  # SHARED M1 · Định dạng ngày giờ theo locale và timezone
│   │   ├── formatNumber.ts  # SHARED M1 · Định dạng VND và số lượng
│   │   └── cn.ts  # SHARED M1 · Nối class và xử lý xung đột Tailwind
│   ├── api/
│   │   ├── axiosClient.ts  # SHARED M1 · API transport, lỗi, timeout, single-flight renew
│   │   └── types.ts  # SHARED M1 · Kiểu envelope, pagination, lỗi và ID dạng string
│   ├── router/
│   │   ├── index.tsx  # SHARED M1 · Route tree, lazy load, layout và error routes
│   │   └── PrivateRoute.tsx  # SHARED M1 · Kiểm tra phiên, scope và role
│   ├── layouts/
│   │   ├── PublicLayout.tsx  # SHARED M1 · Header, footer, skip link và outlet khách
│   │   └── PortalLayout.tsx  # SHARED M1 · Điều hướng nội bộ theo role
│   ├── components/
│   │   ├── ui.tsx  # SHARED M1 · Button, Field, Badge, Alert, Dialog, Sheet, Pagination, Skeleton và Toast
│   │   └── AsyncState.tsx  # SHARED M1 · Loading, empty, retry và lỗi truy cập
│   ├── i18n/
│   │   ├── index.ts  # SHARED M1 · Khởi tạo i18next, locale vi-VN và fallback
│   │   └── locales/
│   │       ├── vi-VN.json  # SHARED M1 · Từ điển MVP theo namespace nghiệp vụ
│   │       └── en.json  # SHARED M1 · Skeleton cho giai đoạn sau
│   ├── features/
│   │   ├── auth/
│   │   │   ├── session.ts  # M1 · Session store trong memory và bootstrap
│   │   │   ├── authApi.ts  # M1 · Login, me, renewal, logout, đổi mật khẩu
│   │   │   ├── LoginPage.tsx  # M1 · SCR-10
│   │   │   ├── ChangePasswordPage.tsx  # M1 · SCR-20
│   │   │   ├── CustomerLoginPage.tsx  # M1 · DH-21 đăng nhập khách
│   │   │   └── RegisterPage.tsx  # M1 · DH-22 đăng ký khách
│   │   ├── errors/
│   │   │   └── ErrorPage.tsx  # M1 · SCR-09
│   │   ├── menu/
│   │   │   ├── menuApi.ts  # M1 · Đọc menu và cấu hình món
│   │   │   ├── MenuPage.tsx  # M1 · SCR-01
│   │   │   └── ProductOptionsSheet.tsx  # M1 · SCR-02
│   │   ├── cart/
│   │   │   ├── cartStore.ts  # M2 · Giỏ versioned, TTL và gộp cấu hình
│   │   │   └── CartPage.tsx  # M2 · SCR-04
│   │   ├── checkout/
│   │   │   ├── checkoutApi.ts  # M2 · Submit, recovery, xử lý báo giá
│   │   │   ├── CheckoutPage.tsx  # M2 · SCR-05
│   │   │   ├── OrderSuccessPage.tsx  # M2 · SCR-06
│   │   │   └── PaymentReturnPage.tsx  # M2 · DH-26 tải lại kết quả thanh toán
│   │   ├── tracking/
│   │   │   ├── trackingApi.ts  # M2 · Verify, refresh trạng thái, tự hủy
│   │   │   ├── TrackOrderPage.tsx  # M2 · SCR-07
│   │   │   └── OrderStatusPage.tsx  # M2 · SCR-08
│   │   ├── staffOrders/
│   │   │   ├── staffOrdersApi.ts  # M2 · Queue, chi tiết, chuyển trạng thái, thu tiền, hủy
│   │   │   ├── OrdersPage.tsx  # M2 · SCR-11
│   │   │   └── OrderDetailPage.tsx  # M2 · SCR-12
│   │   ├── admin/
│   │   │   ├── adminApi.ts  # M1 · Menu, tùy chọn, availability, upload và staff ở M1, settings M3
│   │   │   ├── AvailabilityPage.tsx  # M1 · SCR-13
│   │   │   ├── CategoriesPage.tsx  # M1 · SCR-14
│   │   │   ├── ProductsPage.tsx  # M1 · SCR-15
│   │   │   ├── ProductFormPage.tsx  # M1 · SCR-16
│   │   │   ├── ToppingsPage.tsx  # M1 · SCR-17
│   │   │   ├── StoreSettingsPage.tsx  # M3 · SCR-18
│   │   │   ├── StaffAccountsPage.tsx  # M1 · SCR-19
│   │   │   └── PromotionsPage.tsx  # M2 · DH-27 quản lý khuyến mãi và voucher
│   │   ├── ai/
│   │   │   ├── aiApi.ts  # M4 · Cầu nối API gợi ý với timeout riêng
│   │   │   ├── AiSuggestionPanel.tsx  # M4 · SCR-03
│   │   │   ├── BusinessAssistantPage.tsx  # M4 · DH-32 trợ lý phân tích dữ liệu tổng hợp
│   │   │   └── ContentGeneratorPage.tsx  # M4 · DH-33 tạo bản nháp mô tả và nội dung bán hàng
│   │   ├── account/
│   │   │   ├── accountApi.ts  # M2 · Hồ sơ, địa chỉ, đơn của chủ tài khoản
│   │   │   ├── AddressesPage.tsx  # M2 · DH-23 địa chỉ giao
│   │   │   ├── OrderHistoryPage.tsx  # M2 · DH-24 lịch sử đơn khách
│   │   │   └── ReviewsPage.tsx  # M2 · DH-25 đánh giá món đã mua
│   │   ├── inventory/
│   │   │   ├── inventoryApi.ts  # M3 · API nguyên liệu, công thức và sổ kho
│   │   │   ├── IngredientsPage.tsx  # M3 · DH-28 nguyên liệu và cảnh báo tồn
│   │   │   ├── RecipesPage.tsx  # M3 · DH-29 công thức phiên bản theo cấu hình
│   │   │   └── InventoryLedgerPage.tsx  # M3 · DH-30 nhập, xuất và lịch sử kho
│   │   └── reports/
│   │       ├── reportsApi.ts  # M3 · API số liệu có phân quyền
│   │       └── ReportsPage.tsx  # M3 · DH-31 doanh thu, bán chạy, chi phí và lợi nhuận
│   └── hooks/
│       ├── useForegroundPolling.ts  # M2 · Dừng polling khi ẩn, refresh khi focus
│       └── useOrderEvents.ts  # M2 · WS nội bộ, reconnect và fallback polling
├── e2e/
│   ├── order.spec.ts  # M4 · Luồng đặt, xử lý, thu tiền và theo dõi
│   ├── commerce.spec.ts  # M4 · Test delivery, voucher và callback sandbox
│   └── inventory.spec.ts  # M4 · Test pha chế, xuất kho và dashboard
└── playwright.config.ts  # M4 · Cấu hình kiểm thử browser và môi trường test
```

### 3.2 Shared Files Chi Tiết

| File | Milestone | Nội dung và hợp đồng |
|---|---|---|
| `tokens.css` | M1 | Palette kem/xanh, token semantic cho nền, chữ, focus, order status, motion, spacing và shadow. Lấy giá trị từ SRS §1.2–1.5. |
| `globals.css` | M1 | Import Tailwind và tokens, CSS reset, body font, skip link, focus-visible, touch target và responsive container. |
| `animations.css` | M1 | Fade, slide 8 px cho trạng thái READY trong 200 ms, sheet và modal, tắt chuyển động không thiết yếu với reduced motion. |
| `routes.ts` | M1 | `ROUTES`, `orderStatusPath(code: string): string`, `staffOrderPath(id: string): string`. Ví dụ `orderStatusPath('DH-7K3M9A')` → `/track/DH-7K3M9A`. |
| `pipelineStages.ts` | M1 | `ORDER_STAGES` = NEW, CONFIRMED, PREPARING, READY, COMPLETED. `ORDER_STATUS_META` chứa cả CANCELLED. `PAYMENT_STATUS_META` tách độc lập. READY dùng nhãn i18n và semantic token. |
| `roles.ts` | M1 | `ROLES` gồm CUSTOMER, STAFF, MANAGER, ADMIN. GUEST là actor không có account role. Export `SessionScope`, `OPERATOR_ROLES`, `MANAGEMENT_ROLES` và `ADMIN_ROLES`. |
| `formatDate.ts` | M1 | `formatDate(value: DateInput, locale?: string, timeZone?: string): string`. `DateInput` nhận ISO string hoặc Date. Mặc định vi-VN và Asia/Ho_Chi_Minh, hiển thị dd/MM/yyyy HH:mm, chuỗi ISO phải có offset. |
| `formatNumber.ts` | M1 | `formatNumber(value: number, locale?: string): string`, `formatVnd(value: number, locale?: string): string`. VND là số nguyên trong miền an toàn JS. |
| `cn.ts` | M1 | `cn(...inputs: ClassValue[]): string`, dùng clsx 2.x và tailwind-merge 3.x. |
| `axiosClient.ts` | M1 | `baseURL: '/api/v1'`, timeout 10 s, `withCredentials: true`, JSON mặc định, FormData để browser đặt boundary. Request interceptor gắn locale và token lookup chỉ ở request scope tra cứu. Response interceptor đọc error envelope, giữ Cancelled request, phân loại 401 theo endpoint và code. |
| `types.ts` | M1 | `ApiResponse<T>`, `PageMeta`, `ApiError`, `ApiFieldError`. ID kiểu bigint trong DB đi qua JSON dưới dạng string. |
| `router/index.tsx` | M1 | `createBrowserRouter`, route module tải lười, error boundary và SPA fallback do proxy cấp. Root public dùng PublicLayout, cổng nội bộ dùng PortalLayout, login nằm ngoài guard. |
| `PrivateRoute.tsx` | M1 | Chờ bootstrap, kiểm tra scope và role, chuyển sang login hoặc đổi mật khẩu. URL quay lại chỉ nhận path nội bộ đã kiểm tra. |
| `i18n/index.ts` | M1 | `lng: 'vi-VN'`, `fallbackLng: 'vi-VN'`, React tự escape text, resource tách locale, `html[lang]=vi`. |
| `i18n/locales/vi-VN.json` | M1 | Từ điển đầy đủ theo feature khi mỗi màn hình được thêm, gồm MSG và status. |
| `i18n/locales/en.json` | M1 | Khởi tạo skeleton, dùng ở phase sau. |
| `useForegroundPolling.ts` | M2 | `useForegroundPolling(options: { intervalMs: number; enabled: boolean }): PollingPolicy`. Tắt background, refresh khi focus, ngừng ở trạng thái cuối nếu feature yêu cầu. |

### Quy ước router và phiên frontend

```tsx
function PrivateRoute({ roles, allowPasswordChange = false }: GuardProps) {
  const { loading, principal } = useSession()
  if (loading) return <AsyncState state="loading" />
  if (!principal) return <Navigate to={ROUTES.staffLogin} replace />
  if (principal.scope === 'PASSWORD_CHANGE' && !allowPasswordChange) {
    return <Navigate to={ROUTES.changePassword} replace />
  }
  if (!roles.includes(principal.role)) return <ErrorPage status={403} />
  return <Outlet />
}
```

`/admin/change-password` dùng guard cho STAFF/MANAGER/ADMIN với `allowPasswordChange`. Chi tiết đơn dưới cổng staff có route để deep-link và hiển thị drawer trên desktop theo SRS. Route tra cứu dùng chung public layout, nhưng SCR-08 chỉ tải dữ liệu sau khi có phiên tra cứu hợp lệ. Menu có hai overlay SCR-02 và SCR-03. Bảng file §9 liên kết các SCR với milestone.

Interceptor chỉ gọi renew một lần đồng thời theo từng namespace trong tab khi gặp `AUTH_RENEW_REQUIRED`. Portal dùng `/auth/renew`, tài khoản khách dùng `/customer/renew`, lookup không renew. Dùng Axios instance riêng cho renew. Retry đúng một lần vì backend trả mã này ở guard trước khi handler ghi. Dừng retry nếu AbortSignal bị hủy. Khi renew thất bại vì phiên hết hạn hoặc thu hồi, xóa principal và cache của namespace đó. 403, lỗi nghiệp vụ và lỗi phiên tra cứu do feature xử lý. Checkout khi mất kết nối dùng §8.5.

Skeleton resource, cùng cấu trúc cho hai locale:

```json
{
  "common": { "retry": "Thử lại" },
  "order": { "status": { "ready": "Sẵn sàng nhận" } },
  "errors": { "ORDER_STALE_VERSION": "Đơn đã thay đổi. Vui lòng tải lại." }
}
```

### 3.2.1 Định tuyến bổ sung theo đề xuất ban đầu

| Route | Screen | Scope |
|---|---|---|
| `/login`, `/register` | DH-21, DH-22 | PublicLayout |
| `/account/addresses`, `/account/orders`, `/account/reviews` | DH-23–DH-25 | CUSTOMER, chỉ thấy dữ liệu của mình |
| `/payment/return` | DH-26 | PublicLayout, kết quả chỉ đọc theo owner/lookup |
| `/admin/promotions` | DH-27 | MANAGER/ADMIN |
| `/admin/inventory/ingredients`, `/admin/inventory/recipes`, `/admin/inventory/ledger`, `/admin/reports` | DH-28–DH-31 | MANAGER/ADMIN |
| `/admin/ai/business`, `/admin/ai/content` | DH-32, DH-33 | MANAGER/ADMIN |

### 3.3 Root Config Files

| File frontend | Milestone | Trách nhiệm |
|---|---|---|
| `index.html` | M1 | HTML root, viewport, ngôn ngữ, điểm vào Vite |
| `package.json` | M1 | Dependency đã khóa và scripts dev, build, typecheck, lint, test |
| `package-lock.json` | M1 | Lockfile cho npm ci trong Docker |
| `vite.config.ts` | M1 | React Fast Refresh, Tailwind, Vite bind, polling Windows. Giữ nguyên `/api/v1` và chỉ rewrite đường probe cũ nếu hỗ trợ tiếp |
| `tsconfig.json` | M1 | strict, react-jsx, bundler resolution, noEmit |
| `eslint.config.js` | M1 | TypeScript, Hooks, jsx-a11y |
| `Dockerfile` | M1 | npm ci, image dev và build static |
| `.dockerignore` | M1 | Loại cache, dependency local và secrets |
| `playwright.config.ts` | M4 | Test baseURL, browser profile và artifacts |
 
Các file cấp monorepo và mốc build được liệt kê đầy đủ tại §9. Cây các file ngoài hai ứng dụng:

```text
DrinkHub/
├── .gitignore  # M1 · Bỏ secrets, cache và output
├── .env.example  # M1 · Biến dev mẫu, khóa theo môi trường
├── docker-compose.yml  # M1 · Services dev, network, volume PostgreSQL và volume media từ M1
├── README.md  # M1 · Chạy, migration, seed và kiểm thử
├── docker-compose.prod.yml  # M4 · Image runtime, migrate job và volume prod
├── deploy/
│   └── Caddyfile  # M4 · TLS, SPA fallback, API và media reverse proxy
├── .github/
│   └── workflows/
│       └── ci.yml  # M4 · Lint, typecheck, migration, tests và build
└── docs/
    ├── TDS.md  # M1 · Đặc tả kỹ thuật và truy vết
    ├── DrinkHub_PRD.md  # M1 · Yêu cầu sản phẩm
    ├── DrinkHub_SRS.md  # M1 · Đặc tả UI
    ├── DrinkHub_UCD.md  # M1 · Use case
    ├── DrinkHub_BizFlows.md  # M1 · Luồng nghiệp vụ
    ├── DrinkHub_ContextDiagram.drawio  # M1 · Sơ đồ context
    ├── DrinkHub_ERD.md  # M1 · Thực thể và quan hệ
    ├── DrinkHub_DB.md  # M1 · Hướng dẫn DDL v0.3
    ├── DrinkHubDatabase.sql  # M1 · DDL chuẩn v0.3
    ├── DrinkHub_Migrate_v0.2_to_v0.3.sql  # M1 · Nâng cấp legacy lên v0.3
    └── DrinkHub_DemoData.sql  # M1 · Seed demo không dùng cho production
```

## 4. Backend Architecture

### 4.1 Project Structure

Luồng xử lý là router → dependency/scope → service → repository → PostgreSQL. Service mở và chốt transaction. Repository dùng session đã được truyền xuống. Module gọi service công khai của module khác thay vì viết trực tiếp bảng do module kia sở hữu. Các package con dùng namespace package; `app/__init__.py` là package marker. Alembic import từng file models trong manifest theo milestone.

```text
backend/
├── main.py  # M1 · Entry import app và giữ health probe hiện có
├── requirements.txt  # M1 · Runtime dependencies khóa phiên bản
├── requirements-dev.txt  # M1 · Pytest, HTTPX, Ruff và tooling dev
├── Dockerfile  # M1 · Image Python và cách chạy app
├── .dockerignore  # M1 · Loại .venv, cache và secrets
├── pyproject.toml  # M1 · Ruff, pytest paths và chế độ asyncio
├── alembic.ini  # M1 · Cấu hình revision, URL từ settings
├── migrations/
│   ├── env.py  # M1 · Async migration runner, version table schema dùng cho baseline
│   ├── script.py.mako  # M1 · Mẫu revision
│   └── versions/
│       ├── 0001_baseline_v03.py  # M1 · Nạp DDL v0.3 hoặc stamp sau đối chiếu
│       ├── 0003_checkout_recovery.py  # M2 · Bổ sung recovery proof digest và trạng thái terminal đã chọn
│       ├── 0006_rate_limit_bucket.py  # M4 · Bổ sung bảng limiter dùng chung và chuyển limiter từ M1
│       ├── 0002_accounts_and_roles.py  # M1 · Mở rộng MANAGER, tài khoản và phiên khách
│       ├── 0004_commerce.py  # M2 · Giao hàng, địa chỉ, voucher, review và thanh toán online
│       └── 0005_inventory.py  # M3 · Nguyên liệu, công thức phiên bản, ledger và chốt chi phí
├── app/
│   ├── __init__.py  # M1 · Package ứng dụng
│   ├── router.py  # M1 · Gắn router theo namespace và version
│   ├── config/
│   │   ├── settings.py  # M1 · Pydantic settings, validate môi trường
│   │   ├── database.py  # M1 · Engine async, session factory, metadata và timezone
│   │   ├── logging.py  # M1 · Log có cấu trúc, request ID, redaction
│   │   ├── cors.py  # M1 · Allowlist CORS và origin theo môi trường
│   │   ├── storage.py  # M1 · Storage settings, giới hạn ảnh, public media base
│   │   ├── ai.py  # M4 · Provider, model, timeout và ngân sách
│   │   └── payments.py  # M2 · Cấu hình VNPay sandbox và xác thực callback
│   ├── common/
│   │   ├── response/
│   │   │   └── envelope.py  # M1 · Response generic, factories và pagination metadata
│   │   ├── exception/
│   │   │   ├── errors.py  # M1 · Domain exceptions và error code
│   │   │   └── handlers.py  # M1 · Ánh xạ lỗi FastAPI, validation, DB và fallback
│   │   ├── util/
│   │   │   ├── timezone.py  # M1 · UTC và giờ địa phương
│   │   │   ├── crypto.py  # M1 · Opaque token, hash, HMAC theo miền
│   │   │   └── pagination.py  # M1 · Giới hạn trang và offset
│   │   └── validator/
│   │       ├── inputs.py  # M1 · Chuẩn hóa phone, username, note, order code
│   │       └── uploads.py  # M1 · Decode JPEG, PNG, WebP, giới hạn byte/pixel
│   ├── constants/
│   │   ├── roles.py  # M1 · Role và session scope
│   │   ├── pipeline_stages.py  # M1 · Order/payment enum và transition keys
│   │   └── error_codes.py  # M1 · Danh mục mã lỗi ổn định
│   ├── security/
│   │   ├── passwords.py  # M1 · Bcrypt và giới hạn byte mật khẩu
│   │   ├── sessions.py  # M1 · Session digest, cookie và expiry
│   │   ├── dependencies.py  # M1 · Principal, require_roles và require_scope
│   │   ├── origin.py  # M1 · Origin check cho request đổi trạng thái dùng cookie
│   │   └── rate_limit.py  # M1 · Limiter hợp đồng thống nhất, backend lưu trữ theo milestone
│   ├── modules/
│   │   ├── auth/
│   │   │   ├── router.py  # M1 · Endpoints đăng nhập và lifecycle phiên
│   │   │   ├── service.py  # M1 · Xác thực, renew, đổi mật khẩu, thu hồi
│   │   │   ├── repository.py  # M1 · Khóa và truy vấn auth_session, staff_account
│   │   │   ├── schemas.py  # M1 · DTO đăng nhập, principal và đổi mật khẩu
│   │   │   └── models.py  # M1 · Mapping staff_account và auth_session
│   │   ├── audit/
│   │   │   ├── service.py  # M1 · Audit allowlist và ghi theo transaction
│   │   │   └── models.py  # M1 · Mapping audit_log
│   │   ├── catalog/
│   │   │   ├── router.py  # M1 · Menu công khai và quản trị
│   │   │   ├── service.py  # M1 · Đọc menu và quản lý cấu hình
│   │   │   ├── repository.py  # M1 · Truy vấn catalog và kiểm tra references
│   │   │   ├── schemas.py  # M1 · DTO menu và DTO quản trị
│   │   │   └── models.py  # M1 · Mapping danh mục, món, sizes và tùy chọn
│   │   ├── orders/
│   │   │   ├── router.py  # M2 · Checkout, tra cứu và API quầy
│   │   │   ├── service.py  # M2 · Giá, idempotency, checkout recovery và state machine
│   │   │   ├── repository.py  # M2 · Row/advisory locks và scope truy vấn
│   │   │   ├── schemas.py  # M2 · DTO public/internal tách riêng
│   │   │   └── models.py  # M2 · Mapping đơn, dòng, lịch sử, thanh toán, khóa và phiên tra cứu
│   │   ├── store/
│   │   │   ├── router.py  # M2 · Đọc thông tin quầy, endpoint chỉnh sửa bổ sung M3
│   │   │   ├── service.py  # M2 · Giờ mở, hạn nhận và cập nhật cấu hình M3
│   │   │   └── models.py  # M2 · Mapping store_setting
│   │   ├── staff/
│   │   │   ├── router.py  # M1 · Admin quản trị nhân viên
│   │   │   ├── service.py  # M1 · Vòng đời tài khoản và bảo vệ Admin cuối
│   │   │   └── schemas.py  # M1 · DTO tài khoản và reset
│   │   ├── ai/
│   │   │   ├── router.py  # M4 · Endpoint gợi ý
│   │   │   ├── service.py  # M4 · Lọc đầu vào, chọn candidates, hậu kiểm
│   │   │   ├── provider.py  # M4 · Adapter HTTP và fake test
│   │   │   ├── schemas.py  # M4 · DTO yêu cầu, provider output và API output
│   │   │   └── models.py  # M4 · Mapping ai_request_log
│   │   ├── customers/
│   │   │   ├── router.py  # M1 · Đăng ký, login và me, địa chỉ và review bổ sung M2
│   │   │   ├── service.py  # M1 · Danh tính khách và ownership
│   │   │   ├── repository.py  # M1 · Truy vấn profile, phiên và dữ liệu thuộc khách
│   │   │   ├── schemas.py  # M1 · DTO đăng ký, đăng nhập và hồ sơ
│   │   │   └── models.py  # M1 · Mapping customer_account và customer_auth_session, địa chỉ và review từ M2
│   │   ├── payments/
│   │   │   ├── router.py  # M2 · Tạo phiên VNPay, IPN và đối soát
│   │   │   ├── service.py  # M2 · Settlement, idempotency và tranh chấp callback
│   │   │   ├── vnpay.py  # M2 · Adapter ký, kiểm chữ ký và mapping protocol
│   │   │   ├── models.py  # M2 · Mapping payment_attempt và payment_event
│   │   │   └── schemas.py  # M2 · DTO session và trạng thái thanh toán
│   │   ├── promotions/
│   │   │   ├── router.py  # M2 · Đọc báo giá voucher và quản lý campaign
│   │   │   ├── service.py  # M2 · Eligibility, hold, release và consume
│   │   │   ├── repository.py  # M2 · Khóa và kiểm usage quota
│   │   │   ├── models.py  # M2 · Mapping promotion, voucher, voucher_redemption
│   │   │   └── schemas.py  # M2 · DTO campaign và voucher
│   │   ├── fulfillment/
│   │   │   ├── service.py  # M2 · Giao hàng, phí và chuyển trạng thái giao
│   │   │   └── schemas.py  # M2 · DTO địa chỉ snapshot và sự kiện giao
│   │   ├── realtime/
│   │   │   ├── router.py  # M2 · WebSocket nội bộ trên cùng origin
│   │   │   └── service.py  # M2 · Thông báo sau commit và subscription theo scope
│   │   ├── inventory/
│   │   │   ├── router.py  # M3 · Nguyên liệu, công thức và ledger quản lý
│   │   │   ├── service.py  # M3 · Nhập xuất, định lượng, tiêu hao và cảnh báo
│   │   │   ├── repository.py  # M3 · Khóa nguyên liệu và ghi ledger
│   │   │   ├── models.py  # M3 · Mapping ingredient, recipe_version, recipe_component, inventory_transaction
│   │   │   └── schemas.py  # M3 · DTO số lượng, đơn vị, recipe và ledger
│   │   └── reports/
│   │       ├── router.py  # M3 · API dashboard và báo cáo quản trị
│   │       ├── service.py  # M3 · Tổng doanh thu, chi phí, bán chạy và biên gộp
│   │       ├── repository.py  # M3 · Tổng hợp read-only và filter ngày địa phương
│   │       └── schemas.py  # M3 · DTO kỳ báo cáo và số liệu
│   ├── storage/
│   │   ├── base.py  # M1 · Hợp đồng put/open/delete
│   │   └── local.py  # M1 · Lưu ảnh theo object key với atomic rename
│   └── jobs/
│       └── cleanup.py  # M4 · Dọn phiên, attempts và log theo TTL
└── tests/
    ├── conftest.py  # M1 · Fixtures DB và application client
    ├── test_auth.py  # M1 · Phiên, scope, CSRF, khóa đăng nhập
    ├── test_orders.py  # M2 · Race, pricing, idempotency, recovery và state
    ├── test_admin.py  # M3 · Role, stale writes, file upload, Admin cuối
    ├── test_ai.py  # M4 · Structured output, deadline, lọc và quota
    ├── test_commerce.py  # M2 · VNPay, delivery, voucher và ownership
    ├── test_inventory.py  # M3 · Định lượng, lock và chống trừ trùng
    └── test_reports.py  # M3 · Kỳ UTC, cash/online, chi phí và snapshot
```

### 4.2 Shared Common Layer Chi Tiết

`envelope.py` (M1) cung cấp factory generic. Lỗi do `errors.py` và `handlers.py` (M1) dựng theo một hợp đồng. Model ví dụ rút gọn về kiểu, dùng được cho cả kết quả đơn và phân trang:

```python
from pydantic import BaseModel

class PageMeta(BaseModel):
    page: int
    page_size: int
    total_items: int
    total_pages: int

class ApiResponse[T](BaseModel):
    data: T
    meta: PageMeta | None = None

def ok[T](data: T) -> ApiResponse[T]:
    return ApiResponse(data=data)

def paginated[T](items: list[T], page: int, size: int, total: int) -> ApiResponse[list[T]]:
    meta = PageMeta(
        page=page, page_size=size,
        total_items=total, total_pages=(total + size - 1) // size,
    )
    return ApiResponse(data=items, meta=meta)

single = ok({"order_code": "DH-7K3M9A"})
page = paginated([{"id": "42", "status": "NEW"}], 1, 20, 1)
```

| Exception type | HTTP | Ví dụ |
|---|---:|---|
| `RequestValidationError` | 422 | SĐT sai hoặc thiếu size |
| `AuthenticationError` | 401 | Phiên hết hạn, lookup token sai scope hoặc yêu cầu renew |
| `AuthorizationError` | 403 | STAFF gọi CRUD danh mục |
| `NotFoundError` | 404 | Món ẩn, resource không tồn tại, xác minh lookup không khớp |
| `ConflictError` | 409 | Giá đổi, version cũ, trạng thái cạnh tranh, khóa checkout khác payload |
| `BusinessRuleError` | 422 | Vượt số ly, NO_SHOW chưa đủ thời gian |
| `UploadError` | 413/415/422 | Ảnh quá dung lượng, loại không hỗ trợ hoặc decode hỏng |
| `RateLimitError` | 429 | Quá quota, có Retry-After |
| `IntegrityError` | 409/422/500 | Chỉ constraint đã biết mới ánh xạ 409/422. Rollback và mã chung cho lỗi chưa biết |
| `ServiceUnavailableError` | 503 | DB readiness không đạt |
| `HTTPException`, `Exception` | Theo HTTP / 500 | Chuẩn hóa lỗi framework, ẩn stack trace và log theo request ID |

Mã lỗi dùng `<MODULE>_<CONDITION>`, uppercase snake case, giữ ổn định qua bản dịch. Nhóm mã trong `error_codes.py` (M1, thêm mã theo milestone sử dụng).

| Prefix | Module | Ví dụ |
|---|---|---|
| `COMMON_` | HTTP/validation | `COMMON_VALIDATION_FAILED` |
| `AUTH_` | Phiên nội bộ | `AUTH_RENEW_REQUIRED` |
| `STAFF_` | Quản trị tài khoản | `STAFF_LAST_ADMIN` |
| `CATALOG_` | Menu và tùy chọn | `CATALOG_PRODUCT_UNAVAILABLE` |
| `ORDER_` | Đơn và chuyển trạng thái | `ORDER_STALE_VERSION` |
| `CHECKOUT_` | Tạo đơn và phục hồi | `CHECKOUT_PRICE_CHANGED` |
| `LOOKUP_` | Tra cứu đúng đơn | `LOOKUP_SESSION_INVALID` |
| `PAYMENT_` | Thu tiền tại quầy | `PAYMENT_ALREADY_RECORDED` |
| `STORE_` | Cấu hình và giờ bán | `STORE_CLOSED` |
| `UPLOAD_` | Hình ảnh | `UPLOAD_UNSUPPORTED_TYPE` |
| `AI_` | Gợi ý | `AI_TIMEOUT` |

| File | Milestone | Hợp đồng và nơi dùng |
|---|---|---|
| `common/util/timezone.py` | M1 | `utc_now() -> datetime`, `to_store_time(value: datetime, zone: str) -> datetime`. Từ chối naive datetime, dùng zoneinfo cho dịch vụ cửa hàng và đơn. |
| `common/util/crypto.py` | M1 | `generate_token() -> str`, `token_digest(token: str) -> str`, `fingerprint(payload: bytes, key: bytes) -> str`. Token ngẫu nhiên 32 byte, SHA-256 cho token, HMAC-SHA-256 sử dụng khóa riêng cho fingerprint. Không yêu cầu mã hóa trường dữ liệu ở tầng app MVP. |
| `common/util/pagination.py` | M1 | Chuẩn hóa page/page_size, tính offset, giới hạn độ sâu. |
| `common/validator/inputs.py` | M1 | SĐT chuẩn thành `+84` và 9 số, tên khách 2–50 ký tự, username chữ thường 4–30 ký tự theo GU-03, mã đơn `DH-XXXXXX`, chuẩn hóa khoảng trắng, giới hạn note theo schema. |
| `common/validator/uploads.py` | M1 | JPG/PNG/WebP, tối đa 2.000.000 byte, tối đa 16 megapixel, đọc stream giới hạn, decode ảnh thật và xử lý theo §8.3. |
| `constants/roles.py` | M1 | STAFF, MANAGER, ADMIN khớp enum DB sau 0002. CUSTOMER dùng principal riêng và không xuất hiện trong staff_role. FULL/PASSWORD_CHANGE dành cho staff. |
| `constants/pipeline_stages.py` | M1 | Enum trạng thái, nhóm đơn đang xử lý và danh sách chuyển hợp lệ. Service thêm điều kiện thanh toán/phạm vi. |

### 4.3 Config Files Chi Tiết

| File trong `backend/app/config/` | Mốc | Trách nhiệm chính | Dependency quan trọng |
|---|---|---|---|
| `settings.py` | M1 | `APP_ENV`, `DATABASE_URL`, `APP_ORIGIN`, `CORS_ORIGINS`, session TTL và bí mật riêng cho fingerprint. Prod fail fast nếu thiếu hoặc dùng dev defaults. | pydantic-settings, biến môi trường |
| `database.py` | M1 | Async engine, pool, async_sessionmaker, metadata schema rõ, timezone UTC và readiness | SQLAlchemy, psycopg, settings |
| `logging.py` | M1 | Log JSON, request correlation và lọc token, mật khẩu, PII | logging, contextvars |
| `cors.py` | M1 | CORS và tập origin chính xác cho từng môi trường | Starlette middleware, settings |
| `storage.py` | M1 | Media root, byte/pixel ceiling, public route, adapter local | settings, storage adapter |
| `payments.py` | M2 | Merchant code, HMAC secret, return URL, IPN và allowlist sandbox | settings, VNPay adapter |
| `ai.py` | M4 | Provider URL đã được cấu hình, model, API key, timeout và quota | settings, provider HTTPX |

## 5. API Design Conventions

Dùng `/api/v1`, danh từ số nhiều, kebab-case cho path, snake_case cho JSON và RFC 3339 UTC cho thời điểm. Dùng POST cho hành động có nghiệp vụ và PATCH cho thay đổi một phần tài nguyên. Endpoint health hiện tại `GET /health` và `GET /health/db` giữ hợp đồng vận hành riêng.

| Prefix | Actor | Ví dụ endpoint |
|---|---|---|
| `/api/v1/public` | Khách vãng lai | `GET /public/products`, `GET /public/products/{id}`, `GET /public/store`, `POST /public/orders`, `POST /public/checkout-recovery`, `POST /public/checkout-tickets`, `POST /public/ai/suggestions` |
| `/api/v1/public/order-lookups` | Khách đã đối chiếu mã đơn và SĐT đối với đọc/hủy | `POST /public/order-lookups`, `GET /public/order-lookups/{code}`, `POST /public/order-lookups/{code}/cancel` |
| `/api/v1/auth` | Người đăng nhập nội bộ và session hợp lệ theo endpoint | `POST /auth/login`, `GET /auth/me`, `POST /auth/renew`, `POST /auth/logout`, `POST /auth/change-password` |
| `/api/v1/staff` | STAFF, MANAGER, ADMIN với FULL | `GET /staff/orders`, `GET /staff/orders/{id}`, `POST /staff/orders/{id}/transitions`, `POST /staff/orders/{id}/payment`, `POST /staff/orders/{id}/cancel`, `PATCH /staff/products/{id}/availability`, `PATCH /staff/toppings/{id}/availability` |
| `/api/v1/admin` | ADMIN với FULL (tài khoản/RBAC) hoặc MANAGER/ADMIN (menu, cửa hàng, khuyến mãi) | `GET /admin/categories`, `POST /admin/products`, `PATCH /admin/products/{id}`, `POST /admin/toppings`, `PATCH /admin/store`, `POST /admin/staff-accounts/{id}/password-reset`, `POST /admin/media/product-images` |

| `/api/v1/customer` | CUSTOMER, đăng ký/login công khai | `POST /customer/register`, `POST /customer/login`, `GET /customer/orders`, `POST /customer/addresses`, `POST /customer/reviews` |
| `/api/v1/payments` | Chủ đơn hoặc lookup đúng đơn. VNPay tại IPN | `POST /payments/vnpay/sessions`, `GET /payments/vnpay/ipn`, `GET /payments/orders/{id}` |
| `/api/v1/management` | MANAGER/ADMIN | `GET /management/reports/sales`, `POST /management/inventory/adjustments`, `POST /management/ai/business`, `POST /management/ai/content` |
| `/api/v1/realtime` | STAFF/MANAGER/ADMIN FULL | WebSocket `/realtime/orders` |

Các ví dụ trong cột endpoint hiển thị phần sau `/api/v1`. Tạo mới dùng 201, đọc và hành động trả JSON dùng 200, DELETE/logout có thể dùng 204 không body. Dữ liệu phiên, đặt đơn và khách dùng `Cache-Control: no-store`. Public catalog có thể revalidate bằng ETag.

**Success đơn lẻ**

```json
{"data":{"id":"42","order_code":"DH-7K3M9A","status":"NEW","payment_status":"UNPAID","total_amount":45000}}
```

**Success phân trang**

```json
{"data":[{"id":"42","status":"NEW"}],"meta":{"page":1,"page_size":20,"total_items":1,"total_pages":1}}
```

**Lỗi chuẩn – HTTP 409**

```json
{"error":{"code":"ORDER_STALE_VERSION","message_key":"errors.ORDER_STALE_VERSION","request_id":"req-123"}}
```

**Lỗi validation – HTTP 422**

```json
{"error":{"code":"COMMON_VALIDATION_FAILED","message_key":"errors.COMMON_VALIDATION_FAILED","request_id":"req-124","details":[{"field":"customer_phone","code":"INVALID_PHONE","message_key":"validation.phone"}]}}
```

Validation không echo giá trị đầu vào. Payload bổ sung theo allowlist có thể mang báo giá mới với `CHECKOUT_PRICE_CHANGED`. Ghi log dùng request ID. JSON khi không có phân trang bỏ `meta`. Trường `version` bắt buộc trong lệnh ghi đơn của quầy và tự hủy. Các thay đổi catalog dùng `expected_updated_at` đối chiếu ở hàng đã khóa, trả 409 khi stale. FE giữ giá trị ISO gốc khi gửi, kể cả phần microsecond.

| Param | Type | Default | Mô tả |
|---|---|---|---|
| `page` | integer | 1 | Tối thiểu 1, giới hạn độ sâu offset 10.000 dòng |
| `page_size` | integer | 20 | Từ 1 đến 100 |
| `status` | enum | Theo tab | Bộ lọc queue nội bộ |
| `q` | string | Rỗng | Tìm theo mã đơn hoặc SĐT chuẩn hóa với đúng quyền. Loại phần query khỏi access logs |
| `sort` | enum | Theo màn hình | Active theo cũ trước, lịch sử theo mới trước, kèm ID để thứ tự ổn định |

`POST /admin/media/product-images` nhận multipart field `file`, một ảnh mỗi request, cho phép `image/jpeg`, `image/png`, `image/webp`, tối đa 2 MB. Backend xác minh định dạng từ bytes và sinh key `products/{uuid}.webp`. MANAGER và ADMIN FULL được upload/gắn ảnh. Public đọc ảnh đã được công bố theo §8.3.

## 6. Security Design

### Xác thực và gia hạn

Thiết kế dùng opaque token có entropy 256 bit và lưu digest SHA-256 trong `auth_session`, phù hợp schema v0.3. MVP có một origin công khai. HTTPS production, cookie `__Host-drinkhub_staff`, HttpOnly, Secure, SameSite=Lax, Path=/, không Domain. Dev HTTP dùng tên `drinkhub_staff_dev` và cổng loopback. Frontend chỉ giữ principal trong memory, không giữ access/refresh token nội bộ. Response login và me cung cấp role/scope cho UI.

| Phiên | Idle TTL | TTL tối đa | Cách giữ ở client |
|---|---:|---:|---|
| STAFF/MANAGER/ADMIN FULL | 30 phút | 8 giờ kể từ created_at | Cookie HttpOnly |
| CUSTOMER | 30 phút | 8 giờ kể từ created_at | Cookie HttpOnly riêng, không dùng cho API portal |
| PASSWORD_CHANGE | 10 phút | 10 phút | Cookie HttpOnly |
| Order lookup | 60 phút cố định | 60 phút | Bearer token trong memory, tra cứu lại sau reload |

1. Login xác minh mật khẩu bcrypt. Cùng thông báo cho sai thông tin và tài khoản vô hiệu hóa. 5 lần sai liên tiếp khóa 5 phút, cộng giới hạn IP. Từ chối đầu vào dài hơn 72 byte UTF-8 trước khi bcrypt.
2. Guard tải phiên và tài khoản hiện tại, đối chiếu `is_active`, `revoked_at`, `expires_at` và scope. Với FULL còn hạn nhưng còn ≤5 phút tới idle expiry, trả 401 `AUTH_RENEW_REQUIRED` trước khi thực thi handler, trừ endpoint renew/logout và cửa sổ khi đã chạm giới hạn tuyệt đối. Cookie chứa opaque token duy nhất, Max-Age tới giới hạn tuyệt đối.
3. Client gọi `POST /auth/renew` với cookie. Backend khóa tài khoản rồi phiên theo thứ tự cố định, chỉ gia hạn phiên hợp lệ lên `min(now + 30m, created_at + 8h)`. Cửa sổ gần giới hạn tuyệt đối vẫn xử lý request hợp lệ đến khi hết hạn. Cập nhật cùng một phiên để nhiều tab renew không ghi đè cookie của nhau. Sau hết hạn, yêu cầu login lại.
4. Sau renew thành công, client phát lại request bị guard chặn một lần. Renew thất bại do mất phiên thì xóa UI session. Sau logout hoặc mất phiên, xóa cache nội bộ. Đổi mật khẩu thành công thu hồi phiên cũ và tạo phiên FULL mới.
5. Vô hiệu hóa hoặc reset mật khẩu thu hồi mọi phiên trong cùng transaction. Đổi quyền ảnh hưởng ngay từ lần tải principal tiếp theo. Đồng bộ thao tác có khả năng làm mất Admin cuối bằng transaction lock toàn cục cho thao tác đó, rồi đếm lại. Áp dụng cùng thứ tự khóa ở mọi đường ghi tài khoản.

Phiên CUSTOMER dùng bảng và cookie riêng `__Host-drinkhub_customer`, cùng cơ chế TTL/renew, nhưng interceptor dùng endpoint `/customer/renew` và namespace độc lập. Chặn session khách trên mọi API nội bộ. Phiên lookup cấp sau khi khớp mã đơn và SĐT. Chỉ chứa scope của một order_id, không gia hạn ngầm. Khách tự hủy bằng phiên đúng đơn khi còn NEW. Mã đơn và SĐT gửi bằng body xác minh, lookup token đi qua header Authorization, token không xuất hiện trong URL. Khóa/mật khẩu tạm, cookie, token và note khách được redaction trong logs.

| Tầng | Cơ chế | Ví dụ |
|---|---|---|
| URL-level | Router theo namespace và dependencies chung | `/admin/staff-accounts` yêu cầu ADMIN + FULL, `/staff` yêu cầu STAFF/MANAGER/ADMIN + FULL, `/management` yêu cầu MANAGER/ADMIN + FULL |
| Method-level | Guard và service policy cho từng hành động | STAFF bật/tắt còn hàng. MANAGER/ADMIN quản lý menu, inventory, promo, báo cáo và AI quản lý. ADMIN riêng cấp vai trò và reset tài khoản nội bộ |
| Data-level | Truy vấn gắn scope trước khi đọc/ghi và khóa lại khi mutate | Bearer cho đơn A không thể đọc/hủy đơn B. CUSTOMER dùng FK owner. Review cần bằng chứng mua từ đơn COMPLETED thuộc principal |
| State-level | Kiểm tra điều kiện trên bản ghi đang khóa | Quầy không thể hủy khi PAID dù có quyền trên đơn |
| UI | Route guard và ẩn/disable action | SCR-12 disable thu tiền nếu dữ liệu cũ hoặc chưa READY |

| CORS property | Value |
|---|---|
| Routing mặc định | Cùng origin ở cả dev Vite proxy và production Caddy |
| `allow_origins` | Dev cho phép `http://127.0.0.1:5173` và `http://localhost:5173` khi gọi API trực tiếp. Prod chỉ hostname HTTPS đã cấu hình |
| `allow_credentials` | true với origin tường minh |
| `allow_methods` | GET, POST, PATCH, DELETE, OPTIONS |
| `allow_headers` | Accept, Accept-Language, Authorization, Content-Type, Idempotency-Key |
| `expose_headers` | X-Request-ID, Retry-After |
| Preflight max age | 600 giây |
| CSRF | Kiểm tra Origin khớp allowlist với POST/PATCH/DELETE dùng cookie và login. Chặn Origin thiếu/sai trên các endpoint đó. FastAPI vẫn kiểm tra quyền độc lập |

Chỉ tin header forwarded từ proxy đã định danh. Tách quota tạo đơn mới 5/phút/IP, xác minh tra cứu 10/phút/IP, poll lookup 30/phút/phiên, AI 5/phút và 30/ngày/IP. Retry checkout đã xác thực bằng proof có quota 10/phút/IP áp dụng riêng cho phục hồi/retry. M1 giới hạn login theo IP 20/phút, renew 20/phút/phiên. Limiter trong bộ nhớ một worker đến M3, M4 dùng bảng atomic theo bucket UTC và namespace. Khóa định danh IP được HMAC trước ghi store. Trả 429 kèm Retry-After và test ba khách dùng chung IP.

## 7. Database Conventions

Dùng PostgreSQL 17, schema `drinkhub`, snake_case và mapping schema tường minh. ID bigint trong DB, string trên API. Giá từng thành phần integer VND, tổng bigint VND, ràng buộc miền an toàn JSON. Existing constraints gồm unique, FK, enum, CHECK, index partial và deferred payment triggers. Chạy PostgreSQL thật để kiểm thử locks và quy tắc thanh toán.

### Migration strategy

Alembic dùng linear revisions dạng `NNNN_<action>_<subject>.py`, mỗi revision có `upgrade()` và hướng downgrade hoặc mô tả phục hồi bằng backup khi không đảo dữ liệu an toàn. Chạy migration một lần trước deploy ứng dụng, không migrate ở mỗi worker startup. Alembic version table ở `public`, triển khai dùng role migration riêng. Baseline cần đóng gói DDL vào image migration, khai báo rõ đường dẫn từ container. Alembic thực thi nội dung DDL v0.3 trong transaction của migration, xử lý tường minh các marker BEGIN/COMMIT của script khi nạp. Trên DB v0.3 có sẵn, đối chiếu schema, index và trigger rồi `stamp 0001`. Trên DB v0.2, nâng theo script legacy trước khi đối chiếu và stamp.

| File | Nội dung | Milestone |
|---|---|---|
| `docs/DrinkHubDatabase.sql` | Baseline v0.3 gồm 21 bảng, enum, constraint, index, trigger | M1 |
| `docs/DrinkHub_Migrate_v0.2_to_v0.3.sql` | Nâng môi trường legacy | M1 |
| `docs/DrinkHub_DemoData.sql` | Seed demo v0.3 có bcrypt, áp dụng trước revision mới trong luồng demo hoặc xác nhận tương thích | M1 |
| `backend/alembic.ini` | Thiết lập runner và cấu hình log | M1 |
| `backend/migrations/env.py` | Tập hợp model, URL từ settings, UTC và filter schema | M1 |
| `backend/migrations/script.py.mako` | Mẫu revision | M1 |
| `backend/migrations/versions/0001_baseline_v03.py` | Cài baseline sạch, giữ nguyên DDL chuẩn | M1 |
| `backend/migrations/versions/0002_accounts_and_roles.py` | Thêm MANAGER vào staff_role và tạo customer_account, customer_auth_session | M1 |
| `backend/migrations/versions/0003_checkout_recovery.py` | Thêm `recovery_token_hash` nullable cho dòng legacy và `abandoned_at` nullable, bảo đảm không thể gắn order đã abandoned | M2 |
| `backend/migrations/versions/0004_commerce.py` | Địa chỉ, promo, voucher, redemption, review, payment attempt/event. Mở rộng customer_order và payment, cập nhật deferred trigger | M2 |
| `backend/migrations/versions/0005_inventory.py` | Tạo bảng kho/công thức, liên kết revision/cost snapshot với dòng đơn | M3 |
| `backend/migrations/versions/0006_rate_limit_bucket.py` | Bảng `rate_limit_bucket` có khóa namespace/subject/window, count, expires_at và index cleanup | M4 |

Anti-pattern cần tránh gồm sửa revision đã chạy, tự tạo schema bằng ORM runtime, stamp khi chưa đối chiếu, autogenerate xóa bảng chưa có ORM mapping, cài demo trong prod và dùng `down -v` làm quy trình migration. Với DDL lớn, lập kế hoạch lock và backfill trước. Commit order history, order version và bản thu cùng thay đổi tương ứng.

### Timezone DB → API → FE

1. PostgreSQL session UTC, các thời điểm dùng `timestamptz`. `open_time` và `close_time` là giờ địa phương lưu kiểu `time`.
2. Service lấy now aware từ clock server, đổi sang IANA timezone của store, mặc định `Asia/Ho_Chi_Minh`. Giờ nhận đơn mới dùng khoảng [mở, đóng). Tính `pickup_until` từ giờ đóng địa phương ngày đặt cộng 30 phút, lưu theo UTC. `ready_at + 30 phút` là điều kiện NO_SHOW riêng.
3. API serialize thời điểm UTC có `Z`. Store config xuất giờ địa phương dạng HH:mm và timezone. Giữ timestamp đầy đủ cho version check dùng thời điểm.
4. FE hiển thị thời điểm bằng Intl và timezone cửa hàng, giữ nguyên giá trị API ở state. Kiểm thử qua nửa đêm và sát giờ đóng.

### Dependency order

Tạo schema và enum `staff_role`, `session_scope`, `drink_temperature`, `order_status`, `payment_status`, `order_actor`, `cancellation_reason`, `ai_result` trước. Một thứ tự topo đầy đủ cho baseline:

| Thứ tự | Bảng theo thứ tự tạo |
|---|---|
| 1 | `staff_account`, `auth_session`, `store_setting` |
| 2 | `category`, `product`, `product_size`, `sugar_level`, `ice_level`, `product_sugar_level`, `product_ice_level`, `topping`, `product_topping` |
| 3 | `customer_order`, `order_item`, `order_item_topping`, `order_status_history`, `payment` |
| 4 | `audit_log`, `ai_request_log`, `checkout_attempt`, `order_lookup_session` |
| 5 – M1 | `customer_account` → `customer_auth_session` |
| 6 – M2 | `customer_address`, `promotion` → `voucher` → `voucher_redemption`, `review`, `payment_attempt` → `payment_event`. Thêm FK customer_order tới customer_account, liên kết review/order item và update payment constraints. |
| 7 – M3 | `ingredient`, `recipe_version` → `recipe_component`, `inventory_transaction`. Sau đó thêm FK order_item tới recipe_version. |
| 8 – M4 | `rate_limit_bucket` |

### Dữ liệu bổ sung cho MVP ban đầu

| Bảng | Khóa và dữ liệu chính | Ràng buộc |
|---|---|---|
| `customer_account` | PK id, email_normalized, password_hash, full_name, is_active | Email duy nhất, không ghép tự động đơn guest |
| `customer_auth_session` | PK id, FK customer_id, token_hash, created_at, expires_at, revoked_at | Digest duy nhất, owner tồn tại, expiry sau lúc tạo |
| `customer_address` | PK id, FK customer_id, recipient_name, phone, line1, delivery_zone | Chỉ chủ tài khoản; xóa địa chỉ không đổi snapshot đơn |
| `promotion` | PK id, type, value, cap, starts_at, ends_at, is_active | Kỳ hợp lệ, mức giảm dương, percent có trần 100 |
| `voucher` | PK id, FK promotion_id, code_normalized, max_uses, max_per_customer | Mã duy nhất, hạn mức không âm |
| `voucher_redemption` | PK id, FK voucher_id, FK order_id, customer_id hoặc owner key hợp lệ, status, expires_at | Một voucher trên mỗi đơn, khóa voucher để giữ hạn mức |
| `review` | PK id, FK customer_id, FK order_id, FK product_id, rating, body | Rating 1–5, unique order/product, service kiểm ownership và trạng thái COMPLETED |
| `payment_attempt` | PK id, FK order_id, merchant_ref, amount, status, expires_at, provider_txn_no | Merchant ref duy nhất, số tiền dương, index theo order và expiry |
| `payment_event` | PK id, FK attempt_id, provider_event_key, verified_at, disposition | Dedup theo provider event key, chỉ lưu dữ liệu đối soát cho phép |
| `ingredient` | PK id, name, unit, on_hand, reorder_point, avg_unit_cost | Số lượng và giá vốn không âm |
| `recipe_version` | PK id, FK product_size_id, temperature, revision, effective_at | Revision duy nhất theo size+nhiệt độ, bất biến sau publish |
| `recipe_component` | PK id, FK recipe_version_id, FK ingredient_id, modifier_kind, modifier_key, quantity | Liên kết base, mức đường, mức đá hoặc topping. Service xác minh modifier thuộc cấu hình và tổng định lượng hợp lệ |
| `inventory_transaction` | PK id, FK ingredient_id, FK order_id tùy loại, actor_id, signed_quantity, unit_cost_snapshot, reason, source_event_id | Unique source/ingredient, ledger append-only |
| `rate_limit_bucket` | PK namespace+subject_digest+window_start, count, expires_at | UPSERT atomic và index expiry |

`customer_order` thêm owner ID tùy chọn, fulfillment method, delivery status, địa chỉ snapshot, subtotal, discount, fee và payment method. Khi migrate, backfill đơn cũ thành PICKUP/CASH, subtotal bằng tổng trước đó, discount và fee bằng 0. `payment` thêm gateway reference, đổi actor staff thành nullable cho online, giữ unique theo order. `order_item` có recipe version ID sau M3 và giữ snapshot giá bán như baseline. Khi cần báo cáo chi phí, lấy unit cost snapshot trên ledger thay vì giá vốn hiện tại.

Audit FK đến staff_account. Checkout/lookup FK đến customer_order. Tạo functions, triggers và index tùy thuộc sau các bảng tương ứng. M1 tạo baseline vật lý đầy đủ, model và API tiêu thụ theo milestone.

## 8. Cross-Cutting Concerns

### 8.1 Notification và audit

| Event | Trigger tại method | Actor kích hoạt | Hành vi MVP / email |
|---|---|---|---|
| Tạo đơn thành công | `orders.service.create_order` sau commit | Khách | Trang xác nhận và polling nội bộ, không gửi email |
| READY | `orders.service.transition` sau commit | STAFF/MANAGER/ADMIN | Polling khách cập nhật banner, không gửi email |
| Hủy sau CONFIRMED | `orders.service.cancel` sau commit | STAFF/MANAGER/ADMIN | Nhân viên gọi khách theo BF-09, UI hiển thị nhãn công khai |
| Đặt lại mật khẩu | `staff.service.reset_password` sau commit | ADMIN | Chuyển mật khẩu tạm qua quy trình nội bộ đã duyệt, không gửi email tự động |
| Email triển khai sau MVP | Outbox trong giao dịch, worker gửi sau commit | Theo event | Cần duyệt mục đích, địa chỉ người nhận, retry, opt-in nếu áp dụng |

Audit append-only ngay trong transaction đối với `PRICE_CHANGED`, `AVAILABILITY_TOGGLED`, `ACCOUNT_CREATED`, `ACCOUNT_DEACTIVATED`, `ACCOUNT_REACTIVATED`, `PASSWORD_RESET`. Mỗi event giữ actor, entity, UTC, old/new allowlist. Bỏ mật khẩu, hash, token, PII khách và note khỏi audit. `order_status_history` và `payment` có dấu vết nghiệp vụ riêng, không trộn với audit quản trị. Quyền app prod không UPDATE/DELETE audit. AI log chỉ ghi result status, count, latency và error code, dọn sau 30 ngày. Thời hạn lưu PII thật và chính sách ẩn danh cần chủ dự án duyệt theo Q08 trước khi nạp PII production.

### 8.2 Hiển thị song ngữ

| Trường hợp | Kết quả |
|---|---|
| MVP | Chỉ vi-VN, không có lựa chọn ngôn ngữ |
| Phase sau, UI chọn en và có key en | Hiện bản en |
| Phase sau, key en thiếu | Fallback từng key về vi-VN |
| Cả hai thiếu key | CI fail với key bắt buộc. Runtime dùng thông báo vi chung và ghi log key |
| Nội dung món/cửa hàng MVP | Hiện nguyên văn trường gốc trong DB |
| Phase sau, có bản dịch nội dung hợp lệ | Hiện bản dịch theo locale yêu cầu |
| Phase sau, bản dịch trống hoặc không hỗ trợ locale | Fallback nội dung gốc vi theo từng trường. Giữ snapshot đơn lịch sử |
| API lỗi/enum | FE dịch bằng message_key. Mã lỗi và enum giữ ổn định |

### 8.3 File storage

| Property | Value |
|---|---|
| Type | Local filesystem trong named volume `product-media` từ M1 |
| Path | DB `product.image_path` giữ object key tương đối `products/{uuid}.webp`, không giữ URL tuyệt đối hoặc tên người dùng |
| Sanitization | Stream ≤2.000.000 byte, decode JPEG/PNG/WebP không animation, cap 16 MP, auto-orient, bỏ EXIF, tạo WebP và giới hạn cạnh dài 1600 px |
| Upload | MANAGER/ADMIN FULL, ghi tệp tạm cùng filesystem rồi atomic rename. Gắn key đã cấp khi transaction lưu món thành công |
| Public access | Media route chỉ cấp key đã gắn món/danh mục hiện công khai, xác minh format key và path containment. Dùng immutable key, cache ngắn và purge khi ẩn nếu có CDN |
| Cleanup | Job cleanup M4 xóa file mồ côi sau 24 giờ, đối chiếu tham chiếu trước khi xóa và đồng bộ với ghi attach. Khi lỗi DB giữ file để cleanup có thể retry |
| Migration plan | Copy nguyên object key sang bucket S3-compatible, kiểm số lượng/checksum, đổi adapter, giữ DB key và fallback đọc trong thời gian chuyển, rollback bằng cấu hình |

### 8.4 Order state machine

Bảng mô tả state machine cơ sở của đơn. Với VNPAY, ghi nhận PAID qua IPN có thể xảy ra trước READY, chỉ xác nhận đơn online đã settle. Với DELIVERY, thêm guard bàn giao theo §8.7. Cash vẫn theo quy tắc của bảng.

| From State | Allowed Transitions | Actor | Guard và side effect |
|---|---|---|---|
| Chưa tồn tại | NEW | Khách | Checkout hợp lệ, ghi snapshot và lịch sử đầu |
| NEW | CONFIRMED | STAFF/MANAGER/ADMIN | Khóa bản ghi, version khớp |
| NEW | CANCELLED | Khách hoặc STAFF/MANAGER/ADMIN | UNPAID. Khách cần phiên đúng đơn, lý do tùy chọn, nếu trống map `CUSTOMER_REQUEST`. Quầy bắt buộc reason code |
| CONFIRMED | PREPARING hoặc CANCELLED | STAFF/MANAGER/ADMIN | Hủy cần UNPAID và lý do, liên hệ khách |
| PREPARING | READY hoặc CANCELLED | STAFF/MANAGER/ADMIN | READY ghi ready_at. Hủy cần UNPAID và lý do |
| READY + UNPAID | READY + PAID hoặc CANCELLED | STAFF/MANAGER/ADMIN | Bản thu CASH duy nhất và khớp tổng. NO_SHOW yêu cầu now ≥ ready_at + 30 phút |
| READY + PAID | COMPLETED | STAFF/MANAGER/ADMIN | Có bản thu hợp lệ, ghi completed_at |
| COMPLETED, CANCELLED | Không có chuyển tiếp | — | Trạng thái cuối |

OTHER phía quầy bắt buộc note 3–200 ký tự, chỉ nội bộ. Lý do NO_SHOW chỉ được chọn ở READY/UNPAID sau đủ thời gian, không tự hủy. Thu tiền là hành động riêng, không thêm lịch sử READY → READY. Version tăng sau mọi lần ghi thành công. Tranh chấp thu tiền/hủy cùng khóa hàng để chỉ một hành động thắng. Sai sót thu tiền được đối soát ngoài app theo PRD, không tự hoàn thành đơn. Quầy poll 8 giây, availability 30 giây, khách poll 12 giây khi foreground và dừng ở trạng thái cuối.

### 8.5 Checkout, phục hồi và cạnh tranh

1. Giỏ browser versioned, TTL 24 giờ, lưu sản phẩm/tùy chọn và báo giá. PII, token hoặc xác nhận thanh toán không lưu trong giỏ. Gộp theo món, size, nhiệt độ, đường, đá, tập topping và note. Tối đa 10 ly/dòng và 20 ly/đơn.
2. FE tạo UUID v4 làm `Idempotency-Key` và proof ngẫu nhiên 256 bit, rồi xin ticket ràng buộc với key và digest proof trước lần gửi đầu. Body gồm `recovery_token`, contact, dòng chuẩn hóa và báo giá theo từng size/topping. Lưu key/proof/ticket và mốc gửi trong sessionStorage tối đa 24 giờ, giữ body trong memory. Proof được redaction ở proxy, logs và telemetry.
3. Server tính fingerprint HMAC của payload chuẩn hóa, tách proof khỏi fingerprint, lưu hash proof cùng reservation trước giao dịch tạo đơn. Retry yêu cầu đúng key, proof và fingerprint. Khác fingerprint trả 409 không tiết lộ đơn. Nếu đã có đơn, trả kết quả tạo cũ trước các kiểm tra giờ/quota tạo mới. Nếu chưa có đơn, khóa attempt, khóa tư vấn theo SĐT chuẩn, đếm tối đa 3 đơn active và kiểm tra menu/báo giá dưới khóa nhất quán. Trả báo giá mới khi chênh lệch. Tính tổng bằng giá server, lưu order/items/toppings/history và liên kết attempt trong cùng giao dịch. Giá hoặc nội dung được khách xác nhận lại thì dùng key mới.
4. Sau mất mạng trong tab, retry chính body và key cũ. Sau reload, `POST /public/checkout-recovery` nhận key, proof và ticket. Khi đã chốt, trả tối thiểu mã đơn và trạng thái kết quả, yêu cầu mã + SĐT để đọc chi tiết. Nếu chưa có đơn, người dùng có thể chọn hủy attempt cũ trước khi nhập lại. Server khóa attempt hoặc chèn hàng tombstone có digest proof và fingerprint sentinel nếu attempt chưa xuất hiện, sau khi xác minh ticket. Chỉ báo có thể tạo lại sau khi commit tombstone và xác nhận chưa có đơn. Nếu create vừa commit trước khi khóa được, trả mã đơn và không hủy. Request create đến trễ thấy tombstone phải từ chối. Khi mất cả key/proof, hướng dẫn liên hệ quầy để đối chiếu trước khi tạo lại.
5. Cửa sổ gửi và phục hồi là 24 giờ từ lần cấp ticket. Giữ tombstone và reservation chưa chốt trong 7 ngày. Yêu cầu metadata `attempt_issued_at` do server cấp kèm ticket HMAC qua `POST /api/v1/public/checkout-tickets`, hiệu lực tạo mới 24 giờ, cho lookup kết quả đã chốt bằng proof trong cửa sổ 24 giờ. Fingerprint không bao gồm giá trị ticket. Cấp ticket có quota 10/phút/IP. Backend xác minh ticket trước các lệnh create/abandon. Reservation, replay và tombstone cạnh tranh qua cùng unique key. Attempt có đơn giữ theo vòng đời đơn.
 
### 8.6 AI, hiệu năng và vận hành

- AI nhận tối đa 300 ký tự. Nhận diện nội dung ngoài phạm vi, dị ứng/kiêng cữ và chỉ dẫn chèn vào prompt. Yêu cầu dị ứng trả giới hạn tính năng. Chỉ gửi dữ liệu candidate công khai cần thiết và nội dung đã lọc PII, không gửi mã đơn hoặc thông tin khách. Dùng structured JSON, hậu kiểm candidate ID, size/nhiệt độ/đường/đá và tính sẵn có. AI trả 1–3 cấu hình hợp lệ nếu có, toppings khách chọn thủ công.
- Budget 8 giây đầu cuối gồm xử lý và mạng. Server target tối đa 7 giây, HTTP provider timeout trong phần thời gian còn lại. Kết quả `NO_MATCH`, `NO_CANDIDATES`, `REPHRASE_REQUIRED`, `OUT_OF_SCOPE`, `OFF_TOPIC`, `AI_ERROR`, `TIMEOUT` có thông báo tương ứng và đường về menu. Provider lỗi không ảnh hưởng đặt hàng, quota và timeout triển khai trước demo.
- NFR theo PRD §8.1. Cache lạnh với 50 món trên 4G, menu dùng được trong 3 giây. p95 ≤500 ms cho menu, tạo đơn, lookup và danh sách staff với ít nhất 30 mẫu và tối đa 5 yêu cầu đồng thời. Đo cập nhật quầy ≤10 giây và khách ≤15 giây. Kiểm chứng AI ≥95% trả kết quả/thông báo trong 8 giây và ≥90% trả 1–3 món hợp lệ trong bộ 20 câu có món phù hợp. Polling được giảm khi tab ẩn, ảnh lazy-load và có kích thước ổn định.
- Giữ log JSON theo request ID, đo 5xx, latency, quota, cold load, tỷ lệ 409 và lỗi AI. CI chạy lint, typecheck, migration clean và integration tests. Production dùng DB/volume backup, rehearsal restore và readiness probe. Cleanup định kỳ chạy dưới một job singleton, áp dụng TTL trước khi xóa. DB test tách khỏi dev.

### 8.7 Giao hàng, voucher, đánh giá và tài khoản khách

| Concern | Luồng và invariant |
|---|---|
| Tài khoản khách | Đăng ký bằng email duy nhất đã chuẩn hóa, mật khẩu bcrypt, cookie opaque riêng cho CUSTOMER. Toàn bộ truy vấn hồ sơ, địa chỉ, lịch sử và review lọc theo customer_id của principal. Khách vãng lai vẫn đặt/tra cứu bằng mã + SĐT; đơn guest không tự chuyển chủ chỉ vì SĐT trùng. |
| Checkout và địa chỉ | Nhận tại quầy hoặc giao hàng. Giao hàng chụp địa chỉ và phí vào order, áp dụng bảng phí đơn giản theo khu vực lúc báo giá. Địa chỉ đã lưu phải thuộc khách. Danh sách vùng, phí và có cho guest giao hàng cần chủ dự án duyệt. Giao hàng do cửa hàng xử lý thủ công trong demo. |
| Promotion và voucher | Một voucher/đơn, khuyến mãi phần trăm hoặc số tiền cố định, không cộng dồn. Server tính giảm giá trên tiền món, làm tròn xuống VND, áp dụng trần campaign và tiền món. Chốt tổng `subtotal - discount + delivery_fee` và yêu cầu tổng dương với mọi phương thức thanh toán. |
| Hạn mức | Khóa voucher trong checkout, chốt số lần theo campaign và khách, dùng thêm giới hạn riêng cho guest nếu chủ dự án cho phép voucher guest. HOLD cho lần chờ thanh toán, ACTIVE/CONSUMED theo luồng, RELEASED khi hủy hợp lệ hoặc hết hạn. Expiry dùng job, cleanup dưới khóa, webhook đến muộn theo §8.8. |
| Đánh giá | Một đánh giá trên mỗi khách và món mua trong đơn COMPLETED đã liên kết tài khoản, rating 1–5. Dùng FK và unique theo order item hoặc cặp order/product theo quyết định sản phẩm, đề xuất một review theo order/product. Chỉ trả nội dung công khai và điểm, loại địa chỉ, email và SĐT. |
| Bàn giao | Với DELIVERY, READY phải qua OUT_FOR_DELIVERY → DELIVERED trước COMPLETED. Tiền mặt được ghi khi xác nhận đã thu, online yêu cầu settlement. Sau OUT_FOR_DELIVERY, mọi sự cố xử lý thủ công theo quyền Manager và chính sách đã duyệt. |

### 8.8 Thanh toán VNPay Sandbox

1. Checkout giữ snapshot tổng và lựa chọn CASH hoặc VNPAY. VNPay tạo `payment_attempt` với merchant reference duy nhất, hết hạn 15 phút theo đề xuất. Tạo URL redirect từ backend bằng tham số API 2.1.0 và HMAC-SHA512. `vnp_Amount` bằng tổng VND nhân 100, xử lý bằng số nguyên.
2. Return URL chỉ điều hướng về DH-26. API đọc trạng thái bằng owner scope hoặc lookup scope. Khách vãng lai sau redirect dùng proof phục hồi trong tab để lấy mã đơn, rồi xác thực lại bằng mã và SĐT để xem chi tiết. Trình duyệt không có quyền ghi thanh toán. Không chuyển PII hoặc access token qua redirect.
3. IPN kiểm chữ ký, merchant code, reference, amount, mã kết quả và transaction status. Lưu event và khóa order/attempt. Callback lặp trả kết quả protocol tương ứng và không sinh thanh toán lần hai. IPN dùng schema phản hồi riêng theo VNPay.
4. Thành công hợp lệ của attempt còn hiệu lực ghi settlement VNPAY và cập nhật PAID trong một transaction. Cho phép VNPAY PAID trước READY. Điều này cần thay constraint v0.3 và update deferred trigger để tách điều kiện CASH và VNPAY. CASH đòi actor nội bộ và READY, VNPAY đòi gateway reference đã xác minh. Chặn xác nhận pha chế đơn VNPAY chưa settle.
5. Ngay từ M2, `payments.service.expire_pending` chạy định kỳ trong process duy nhất của dev/demo, khóa order và attempt trước khi hết hạn và nhả voucher. M4 chuyển lịch này sang job singleton. Thành công đến muộn sau hủy/hết hạn, lệch tiền hoặc sau settlement khác được giữ để đối soát. Manager/Admin xem queue, dùng truy vấn trạng thái provider và ghi kết quả xử lý. Hoàn tiền tự động và credential production cần chính sách riêng trước khi mở thật. Sandbox kiểm thử chữ ký, duplicate, mức tiền, callback đảo thứ tự, expiry và tranh chấp với hủy. [VNPay Pay API](https://sandbox.vnpayment.vn/apis/docs/thanh-toan-pay/pay.html)

### 8.9 Kho, công thức và báo cáo

| Concern | Quyết định |
|---|---|
| Đơn vị kho | Mỗi nguyên liệu có đơn vị cơ sở `ML`, `G` hoặc `UNIT`. PostgreSQL `numeric(14,3)` cho số lượng và Decimal trong Python. UNIT yêu cầu nguyên. Quy đổi lúc nhập, lưu nguyên giá/giá vốn theo VND. |
| Công thức | Công thức versioned theo size và nhiệt độ, có phần điều chỉnh đường/đá và topping. Lưu revision ID áp dụng ở mỗi dòng khi đặt, bất biến sau khi publish. Trước khi M3 go-live, bổ sung công thức cho mọi món bán được và xử lý đơn active cũ theo playbook riêng. |
| Trừ kho | Cùng transaction với CONFIRMED → PREPARING, resolve version và scale theo số ly. Tổng hợp theo ingredient, khóa hàng theo ingredient ID tăng dần, chặn thiếu tồn với `INVENTORY_INSUFFICIENT_STOCK`. Ghi ledger `PREPARE_CONSUMPTION` và cập nhật balance; unique theo order/ingredient/source event để chống trừ hai lần. |
| Hủy sau pha chế | Giữ tiêu hao thực tế. Hoàn kho hoặc điều chỉnh hao hụt bằng ledger riêng có Manager, reason và audit. Không sửa dòng ledger đã chốt. |
| Cảnh báo | Ngưỡng reorder theo nguyên liệu. Dashboard hiển thị dưới ngưỡng và timestamp, menu availability vẫn do nhân viên quản lý trong MVP. |
| Báo cáo | Doanh thu ghi nhận theo đơn COMPLETED, điều chỉnh giao dịch theo chính sách đối soát đã duyệt. Báo cáo theo ngày/tháng cửa hàng, tiền món/giảm giá/phí giao tách riêng. Bán chạy tính số ly từ dòng đơn; chi phí từ bản chụp giá vốn bình quân khi consume. Lợi nhuận gộp ước tính = doanh thu ghi nhận trừ giá vốn và điều chỉnh đã ghi nhận, không đại diện lợi nhuận kế toán. Đơn legacy thiếu dữ liệu giá vốn hiển thị chưa đủ dữ liệu. |

### 8.10 Realtime và tính năng AI quản lý

- M2 WebSocket nội bộ dùng cookie same-origin và kiểm Origin/scope khi mở kết nối. Chỉ gửi tín hiệu invalidation, không gửi PII. Publish sau commit, phân vùng theo cửa hàng, giới hạn connection, recheck phiên định kỳ và đóng khi revocation được phát hiện. Khi reconnect hoặc mất event, tải lại queue. Polling luôn là fallback. M2–M3 một process; từ M4 dùng PostgreSQL LISTEN/NOTIFY hoặc giữ một worker theo cấu hình production. DB vẫn là nguồn dữ liệu chính.
- M4 Business Assistant chỉ cho MANAGER/ADMIN. Backend tính số liệu bằng Reports service, truy vấn có giới hạn thời gian và số nhóm, gửi số liệu tổng hợp cho provider. Nội dung trả về nêu kỳ báo cáo, giải thích biến động và gợi ý. Không cấp quyền gọi SQL hoặc mutate. Validate các KPI đối chiếu với tổng hợp trước khi hiển thị.
- Content Generator M4 tạo bản nháp mô tả, tên món, nội dung bán hàng, combo và tóm tắt phản hồi đã lọc PII. Manager/Admin review trước khi đưa vào menu hoặc chiến dịch. Lưu metadata request, không giữ raw prompt hoặc PII trong log. Tính năng này là tiện ích thứ ba theo đề xuất ban đầu.

## 9. Milestone → File Map

M1 nền tảng, tài khoản và catalog. M2 đặt hàng, giao hàng, thanh toán và tới quầy. M3 tồn kho và thống kê. M4 AI, nghiệm thu và triển khai. Đây là thứ tự của đề xuất ban đầu. Thời lượng từng milestone được ước tính trong Implementation Plan. SCR là ID màn hình SRS hiện có, DH là ID màn hình bổ sung của TDS.

| Nhóm | Screens | Source Files | Database Tables |
|---|---|---|---|
| M1 — Nền tảng, RBAC và catalog | SCR-01, SCR-02, SCR-09, SCR-10, SCR-13, SCR-14, SCR-15, SCR-16, SCR-17, SCR-19, SCR-20, DH-21, DH-22 | `.gitignore`<br>`.env.example`<br>`docker-compose.yml`<br>`README.md`<br>`docs/TDS.md`<br>`docs/DrinkHub_PRD.md`<br>`docs/DrinkHub_SRS.md`<br>`docs/DrinkHub_UCD.md`<br>`docs/DrinkHub_BizFlows.md`<br>`docs/DrinkHub_ContextDiagram.drawio`<br>`docs/DrinkHub_ERD.md`<br>`docs/DrinkHub_DB.md`<br>`docs/DrinkHubDatabase.sql`<br>`docs/DrinkHub_Migrate_v0.2_to_v0.3.sql`<br>`docs/DrinkHub_DemoData.sql`<br>`frontend/index.html`<br>`frontend/package.json`<br>`frontend/package-lock.json`<br>`frontend/Dockerfile`<br>`frontend/.dockerignore`<br>`frontend/vite.config.ts`<br>`frontend/tsconfig.json`<br>`frontend/eslint.config.js`<br>`frontend/src/main.tsx`<br>`frontend/src/App.tsx`<br>`frontend/src/styles/tokens.css`<br>`frontend/src/styles/globals.css`<br>`frontend/src/styles/animations.css`<br>`frontend/src/constants/routes.ts`<br>`frontend/src/constants/pipelineStages.ts`<br>`frontend/src/constants/roles.ts`<br>`frontend/src/utils/formatDate.ts`<br>`frontend/src/utils/formatNumber.ts`<br>`frontend/src/utils/cn.ts`<br>`frontend/src/api/axiosClient.ts`<br>`frontend/src/api/types.ts`<br>`frontend/src/router/index.tsx`<br>`frontend/src/router/PrivateRoute.tsx`<br>`frontend/src/layouts/PublicLayout.tsx`<br>`frontend/src/layouts/PortalLayout.tsx`<br>`frontend/src/components/ui.tsx`<br>`frontend/src/components/AsyncState.tsx`<br>`frontend/src/i18n/index.ts`<br>`frontend/src/i18n/locales/vi-VN.json`<br>`frontend/src/i18n/locales/en.json`<br>`frontend/src/features/auth/session.ts`<br>`frontend/src/features/auth/authApi.ts`<br>`frontend/src/features/auth/LoginPage.tsx`<br>`frontend/src/features/auth/ChangePasswordPage.tsx`<br>`frontend/src/features/errors/ErrorPage.tsx`<br>`frontend/src/features/menu/menuApi.ts`<br>`frontend/src/features/menu/MenuPage.tsx`<br>`frontend/src/features/menu/ProductOptionsSheet.tsx`<br>`frontend/src/features/admin/adminApi.ts`<br>`frontend/src/features/admin/AvailabilityPage.tsx`<br>`frontend/src/features/admin/CategoriesPage.tsx`<br>`frontend/src/features/admin/ProductsPage.tsx`<br>`frontend/src/features/admin/ProductFormPage.tsx`<br>`frontend/src/features/admin/ToppingsPage.tsx`<br>`frontend/src/features/admin/StaffAccountsPage.tsx`<br>`frontend/src/features/auth/CustomerLoginPage.tsx`<br>`frontend/src/features/auth/RegisterPage.tsx`<br>`backend/main.py`<br>`backend/requirements.txt`<br>`backend/requirements-dev.txt`<br>`backend/Dockerfile`<br>`backend/.dockerignore`<br>`backend/pyproject.toml`<br>`backend/alembic.ini`<br>`backend/migrations/env.py`<br>`backend/migrations/script.py.mako`<br>`backend/migrations/versions/0001_baseline_v03.py`<br>`backend/app/__init__.py`<br>`backend/app/router.py`<br>`backend/app/config/settings.py`<br>`backend/app/config/database.py`<br>`backend/app/config/logging.py`<br>`backend/app/config/cors.py`<br>`backend/app/common/response/envelope.py`<br>`backend/app/common/exception/errors.py`<br>`backend/app/common/exception/handlers.py`<br>`backend/app/common/util/timezone.py`<br>`backend/app/common/util/crypto.py`<br>`backend/app/common/util/pagination.py`<br>`backend/app/common/validator/inputs.py`<br>`backend/app/constants/roles.py`<br>`backend/app/constants/pipeline_stages.py`<br>`backend/app/constants/error_codes.py`<br>`backend/app/security/passwords.py`<br>`backend/app/security/sessions.py`<br>`backend/app/security/dependencies.py`<br>`backend/app/security/origin.py`<br>`backend/app/security/rate_limit.py`<br>`backend/app/modules/auth/router.py`<br>`backend/app/modules/auth/service.py`<br>`backend/app/modules/auth/repository.py`<br>`backend/app/modules/auth/schemas.py`<br>`backend/app/modules/auth/models.py`<br>`backend/app/modules/audit/service.py`<br>`backend/app/modules/audit/models.py`<br>`backend/app/modules/catalog/router.py`<br>`backend/app/modules/catalog/service.py`<br>`backend/app/modules/catalog/repository.py`<br>`backend/app/modules/catalog/schemas.py`<br>`backend/app/modules/catalog/models.py`<br>`backend/app/config/storage.py`<br>`backend/app/common/validator/uploads.py`<br>`backend/app/storage/base.py`<br>`backend/app/storage/local.py`<br>`backend/app/modules/staff/router.py`<br>`backend/app/modules/staff/service.py`<br>`backend/app/modules/staff/schemas.py`<br>`backend/tests/conftest.py`<br>`backend/tests/test_auth.py`<br>`backend/migrations/versions/0002_accounts_and_roles.py`<br>`backend/app/modules/customers/router.py`<br>`backend/app/modules/customers/service.py`<br>`backend/app/modules/customers/repository.py`<br>`backend/app/modules/customers/schemas.py`<br>`backend/app/modules/customers/models.py` | staff_account, auth_session, customer_account, customer_auth_session, audit_log, category, product, product_size, sugar_level, ice_level, product_sugar_level, product_ice_level, topping, product_topping. Baseline tạo đủ 21 bảng v0.3 |
| M2 — Đặt hàng, thanh toán và vận hành quầy | SCR-04, SCR-05, SCR-06, SCR-07, SCR-08, SCR-11, SCR-12, DH-23, DH-24, DH-25, DH-26, DH-27 | `frontend/src/hooks/useForegroundPolling.ts`<br>`frontend/src/features/cart/cartStore.ts`<br>`frontend/src/features/cart/CartPage.tsx`<br>`frontend/src/features/checkout/checkoutApi.ts`<br>`frontend/src/features/checkout/CheckoutPage.tsx`<br>`frontend/src/features/checkout/OrderSuccessPage.tsx`<br>`frontend/src/features/tracking/trackingApi.ts`<br>`frontend/src/features/tracking/TrackOrderPage.tsx`<br>`frontend/src/features/tracking/OrderStatusPage.tsx`<br>`frontend/src/features/staffOrders/staffOrdersApi.ts`<br>`frontend/src/features/staffOrders/OrdersPage.tsx`<br>`frontend/src/features/staffOrders/OrderDetailPage.tsx`<br>`frontend/src/features/account/accountApi.ts`<br>`frontend/src/features/account/AddressesPage.tsx`<br>`frontend/src/features/account/OrderHistoryPage.tsx`<br>`frontend/src/features/account/ReviewsPage.tsx`<br>`frontend/src/features/checkout/PaymentReturnPage.tsx`<br>`frontend/src/features/admin/PromotionsPage.tsx`<br>`frontend/src/hooks/useOrderEvents.ts`<br>`backend/migrations/versions/0003_checkout_recovery.py`<br>`backend/app/modules/orders/router.py`<br>`backend/app/modules/orders/service.py`<br>`backend/app/modules/orders/repository.py`<br>`backend/app/modules/orders/schemas.py`<br>`backend/app/modules/orders/models.py`<br>`backend/app/modules/store/router.py`<br>`backend/app/modules/store/service.py`<br>`backend/app/modules/store/models.py`<br>`backend/tests/test_orders.py`<br>`backend/migrations/versions/0004_commerce.py`<br>`backend/app/config/payments.py`<br>`backend/app/modules/payments/router.py`<br>`backend/app/modules/payments/service.py`<br>`backend/app/modules/payments/vnpay.py`<br>`backend/app/modules/payments/models.py`<br>`backend/app/modules/payments/schemas.py`<br>`backend/app/modules/promotions/router.py`<br>`backend/app/modules/promotions/service.py`<br>`backend/app/modules/promotions/repository.py`<br>`backend/app/modules/promotions/models.py`<br>`backend/app/modules/promotions/schemas.py`<br>`backend/app/modules/fulfillment/service.py`<br>`backend/app/modules/fulfillment/schemas.py`<br>`backend/app/modules/realtime/router.py`<br>`backend/app/modules/realtime/service.py`<br>`backend/tests/test_commerce.py` | store_setting, customer_order, order_item, order_item_topping, order_status_history, payment, checkout_attempt, order_lookup_session, customer_address, review, promotion, voucher, voucher_redemption, payment_attempt, payment_event |
| M3 — Kho, công thức và điều hành | SCR-18, DH-28, DH-29, DH-30, DH-31 | `frontend/src/features/admin/StoreSettingsPage.tsx`<br>`frontend/src/features/inventory/inventoryApi.ts`<br>`frontend/src/features/inventory/IngredientsPage.tsx`<br>`frontend/src/features/inventory/RecipesPage.tsx`<br>`frontend/src/features/inventory/InventoryLedgerPage.tsx`<br>`frontend/src/features/reports/reportsApi.ts`<br>`frontend/src/features/reports/ReportsPage.tsx`<br>`backend/tests/test_admin.py`<br>`backend/migrations/versions/0005_inventory.py`<br>`backend/app/modules/inventory/router.py`<br>`backend/app/modules/inventory/service.py`<br>`backend/app/modules/inventory/repository.py`<br>`backend/app/modules/inventory/models.py`<br>`backend/app/modules/inventory/schemas.py`<br>`backend/app/modules/reports/router.py`<br>`backend/app/modules/reports/service.py`<br>`backend/app/modules/reports/repository.py`<br>`backend/app/modules/reports/schemas.py`<br>`backend/tests/test_inventory.py`<br>`backend/tests/test_reports.py` | store_setting, ingredient, recipe_version, recipe_component, inventory_transaction, order_item, customer_order, payment |
| M4 — AI và triển khai | SCR-03, DH-32, DH-33 | `docker-compose.prod.yml`<br>`deploy/Caddyfile`<br>`.github/workflows/ci.yml`<br>`frontend/src/features/ai/aiApi.ts`<br>`frontend/src/features/ai/AiSuggestionPanel.tsx`<br>`frontend/e2e/order.spec.ts`<br>`frontend/playwright.config.ts`<br>`frontend/src/features/ai/BusinessAssistantPage.tsx`<br>`frontend/src/features/ai/ContentGeneratorPage.tsx`<br>`frontend/e2e/commerce.spec.ts`<br>`frontend/e2e/inventory.spec.ts`<br>`backend/migrations/versions/0006_rate_limit_bucket.py`<br>`backend/app/config/ai.py`<br>`backend/app/modules/ai/router.py`<br>`backend/app/modules/ai/service.py`<br>`backend/app/modules/ai/provider.py`<br>`backend/app/modules/ai/schemas.py`<br>`backend/app/modules/ai/models.py`<br>`backend/app/jobs/cleanup.py`<br>`backend/tests/test_ai.py` | ai_request_log, rate_limit_bucket. AI quản lý đọc dữ liệu báo cáo, không ghi bảng nghiệp vụ |

Các file shared/config/common dùng lại và được xây ở mốc trong inventory. Mỗi mốc cập nhật route registry, Vietnamese resources, manifest/lockfile, OpenAPI metadata và test fixtures khi thêm feature. M2 mở rộng models/DTO order và account, M3 mở rộng allowance theo kho và chốt cost. M4 cập nhật proxy, cleanup và limiter.

Với baseline DDL, Docker Compose dùng named additional build context `schema: ./docs` và Dockerfile backend COPY riêng `DrinkHubDatabase.sql` vào đường dẫn migration ngoài source bind mount. Image production dùng cùng context. [Docker Compose build](https://docs.docker.com/reference/compose-file/build/#additional_contexts)

### Frontend

| File | Mốc build đầu | Nội dung chính |
|---|---|---|
| `frontend/index.html` | M1 | HTML, lang vi, entry Vite |
| `frontend/package.json` | M1 | Dependencies và scripts dev/build/typecheck/test |
| `frontend/package-lock.json` | M1 | Lock dependency cho npm ci |
| `frontend/Dockerfile` | M1 | Build dev và tầng build static |
| `frontend/.dockerignore` | M1 | Loại node_modules, dist, secrets |
| `frontend/vite.config.ts` | M1 | React plugin, proxy giữ nguyên /api/v1, polling dev |
| `frontend/tsconfig.json` | M1 | TypeScript strict, JSX, module Resolution Bundler |
| `frontend/eslint.config.js` | M1 | Lint TypeScript, Hooks và accessibility |
| `frontend/src/main.tsx` | M1 | Bootstrap React và i18n |
| `frontend/src/App.tsx` | M1 | Root providers, RouterProvider, query cache và error boundary |
| `frontend/src/styles/tokens.css` | M1 | Biến màu, chữ, khoảng cách, breakpoint thiết kế và motion |
| `frontend/src/styles/globals.css` | M1 | Reset, typography, focus, container và utility nền |
| `frontend/src/styles/animations.css` | M1 | Fade, slide, sheet và reduced motion |
| `frontend/src/constants/routes.ts` | M1 | Đường dẫn và builder có encode tham số |
| `frontend/src/constants/pipelineStages.ts` | M1 | Thứ tự trạng thái, nhãn và màu đơn dùng từ M2 |
| `frontend/src/constants/roles.ts` | M1 | Vai trò, scope và tập quyền UI |
| `frontend/src/utils/formatDate.ts` | M1 | Định dạng ngày giờ theo locale và timezone |
| `frontend/src/utils/formatNumber.ts` | M1 | Định dạng VND và số lượng |
| `frontend/src/utils/cn.ts` | M1 | Nối class và xử lý xung đột Tailwind |
| `frontend/src/api/axiosClient.ts` | M1 | API transport, lỗi, timeout, single-flight renew |
| `frontend/src/api/types.ts` | M1 | Kiểu envelope, pagination, lỗi và ID dạng string |
| `frontend/src/router/index.tsx` | M1 | Route tree, lazy load, layout và error routes |
| `frontend/src/router/PrivateRoute.tsx` | M1 | Kiểm tra phiên, scope và role |
| `frontend/src/layouts/PublicLayout.tsx` | M1 | Header, footer, skip link và outlet khách |
| `frontend/src/layouts/PortalLayout.tsx` | M1 | Điều hướng nội bộ theo role |
| `frontend/src/components/ui.tsx` | M1 | Button, Field, Badge, Alert, Dialog, Sheet, Pagination, Skeleton và Toast |
| `frontend/src/components/AsyncState.tsx` | M1 | Loading, empty, retry và lỗi truy cập |
| `frontend/src/i18n/index.ts` | M1 | Khởi tạo i18next, locale vi-VN và fallback |
| `frontend/src/i18n/locales/vi-VN.json` | M1 | Từ điển MVP theo namespace nghiệp vụ |
| `frontend/src/i18n/locales/en.json` | M1 | Skeleton cho giai đoạn sau |
| `frontend/src/features/auth/session.ts` | M1 | Session store trong memory và bootstrap |
| `frontend/src/features/auth/authApi.ts` | M1 | Login, me, renewal, logout, đổi mật khẩu |
| `frontend/src/features/auth/LoginPage.tsx` | M1 | SCR-10 |
| `frontend/src/features/auth/ChangePasswordPage.tsx` | M1 | SCR-20 |
| `frontend/src/features/errors/ErrorPage.tsx` | M1 | SCR-09 |
| `frontend/src/hooks/useForegroundPolling.ts` | M2 | Dừng polling khi ẩn, refresh khi focus |
| `frontend/src/features/menu/menuApi.ts` | M1 | Đọc menu và cấu hình món |
| `frontend/src/features/menu/MenuPage.tsx` | M1 | SCR-01 |
| `frontend/src/features/menu/ProductOptionsSheet.tsx` | M1 | SCR-02 |
| `frontend/src/features/cart/cartStore.ts` | M2 | Giỏ versioned, TTL và gộp cấu hình |
| `frontend/src/features/cart/CartPage.tsx` | M2 | SCR-04 |
| `frontend/src/features/checkout/checkoutApi.ts` | M2 | Submit, recovery, xử lý báo giá |
| `frontend/src/features/checkout/CheckoutPage.tsx` | M2 | SCR-05 |
| `frontend/src/features/checkout/OrderSuccessPage.tsx` | M2 | SCR-06 |
| `frontend/src/features/tracking/trackingApi.ts` | M2 | Verify, refresh trạng thái, tự hủy |
| `frontend/src/features/tracking/TrackOrderPage.tsx` | M2 | SCR-07 |
| `frontend/src/features/tracking/OrderStatusPage.tsx` | M2 | SCR-08 |
| `frontend/src/features/staffOrders/staffOrdersApi.ts` | M2 | Queue, chi tiết, chuyển trạng thái, thu tiền, hủy |
| `frontend/src/features/staffOrders/OrdersPage.tsx` | M2 | SCR-11 |
| `frontend/src/features/staffOrders/OrderDetailPage.tsx` | M2 | SCR-12 |
| `frontend/src/features/admin/adminApi.ts` | M1 | Menu, tùy chọn, availability, upload và staff ở M1, settings M3 |
| `frontend/src/features/admin/AvailabilityPage.tsx` | M1 | SCR-13 |
| `frontend/src/features/admin/CategoriesPage.tsx` | M1 | SCR-14 |
| `frontend/src/features/admin/ProductsPage.tsx` | M1 | SCR-15 |
| `frontend/src/features/admin/ProductFormPage.tsx` | M1 | SCR-16 |
| `frontend/src/features/admin/ToppingsPage.tsx` | M1 | SCR-17 |
| `frontend/src/features/admin/StoreSettingsPage.tsx` | M3 | SCR-18 |
| `frontend/src/features/admin/StaffAccountsPage.tsx` | M1 | SCR-19 |
| `frontend/src/features/ai/aiApi.ts` | M4 | Cầu nối API gợi ý với timeout riêng |
| `frontend/src/features/ai/AiSuggestionPanel.tsx` | M4 | SCR-03 |
| `frontend/e2e/order.spec.ts` | M4 | Luồng đặt, xử lý, thu tiền và theo dõi |
| `frontend/playwright.config.ts` | M4 | Cấu hình kiểm thử browser và môi trường test |
| `frontend/src/features/auth/CustomerLoginPage.tsx` | M1 | DH-21 đăng nhập khách |
| `frontend/src/features/auth/RegisterPage.tsx` | M1 | DH-22 đăng ký khách |
| `frontend/src/features/account/accountApi.ts` | M2 | Hồ sơ, địa chỉ, đơn của chủ tài khoản |
| `frontend/src/features/account/AddressesPage.tsx` | M2 | DH-23 địa chỉ giao |
| `frontend/src/features/account/OrderHistoryPage.tsx` | M2 | DH-24 lịch sử đơn khách |
| `frontend/src/features/account/ReviewsPage.tsx` | M2 | DH-25 đánh giá món đã mua |
| `frontend/src/features/checkout/PaymentReturnPage.tsx` | M2 | DH-26 tải lại kết quả thanh toán |
| `frontend/src/features/admin/PromotionsPage.tsx` | M2 | DH-27 quản lý khuyến mãi và voucher |
| `frontend/src/hooks/useOrderEvents.ts` | M2 | WS nội bộ, reconnect và fallback polling |
| `frontend/src/features/inventory/inventoryApi.ts` | M3 | API nguyên liệu, công thức và sổ kho |
| `frontend/src/features/inventory/IngredientsPage.tsx` | M3 | DH-28 nguyên liệu và cảnh báo tồn |
| `frontend/src/features/inventory/RecipesPage.tsx` | M3 | DH-29 công thức phiên bản theo cấu hình |
| `frontend/src/features/inventory/InventoryLedgerPage.tsx` | M3 | DH-30 nhập, xuất và lịch sử kho |
| `frontend/src/features/reports/reportsApi.ts` | M3 | API số liệu có phân quyền |
| `frontend/src/features/reports/ReportsPage.tsx` | M3 | DH-31 doanh thu, bán chạy, chi phí và lợi nhuận |
| `frontend/src/features/ai/BusinessAssistantPage.tsx` | M4 | DH-32 trợ lý phân tích dữ liệu tổng hợp |
| `frontend/src/features/ai/ContentGeneratorPage.tsx` | M4 | DH-33 tạo bản nháp mô tả và nội dung bán hàng |
| `frontend/e2e/commerce.spec.ts` | M4 | Test delivery, voucher và callback sandbox |
| `frontend/e2e/inventory.spec.ts` | M4 | Test pha chế, xuất kho và dashboard |

### Backend

| File | Mốc build đầu | Nội dung chính |
|---|---|---|
| `backend/main.py` | M1 | Entry import app và giữ health probe hiện có |
| `backend/requirements.txt` | M1 | Runtime dependencies khóa phiên bản |
| `backend/requirements-dev.txt` | M1 | Pytest, HTTPX, Ruff và tooling dev |
| `backend/Dockerfile` | M1 | Image Python và cách chạy app |
| `backend/.dockerignore` | M1 | Loại .venv, cache và secrets |
| `backend/pyproject.toml` | M1 | Ruff, pytest paths và chế độ asyncio |
| `backend/alembic.ini` | M1 | Cấu hình revision, URL từ settings |
| `backend/migrations/env.py` | M1 | Async migration runner, version table schema dùng cho baseline |
| `backend/migrations/script.py.mako` | M1 | Mẫu revision |
| `backend/migrations/versions/0001_baseline_v03.py` | M1 | Nạp DDL v0.3 hoặc stamp sau đối chiếu |
| `backend/migrations/versions/0003_checkout_recovery.py` | M2 | Bổ sung recovery proof digest và trạng thái terminal đã chọn |
| `backend/migrations/versions/0006_rate_limit_bucket.py` | M4 | Bổ sung bảng limiter dùng chung và chuyển limiter từ M1 |
| `backend/app/__init__.py` | M1 | Package ứng dụng |
| `backend/app/router.py` | M1 | Gắn router theo namespace và version |
| `backend/app/config/settings.py` | M1 | Pydantic settings, validate môi trường |
| `backend/app/config/database.py` | M1 | Engine async, session factory, metadata và timezone |
| `backend/app/config/logging.py` | M1 | Log có cấu trúc, request ID, redaction |
| `backend/app/config/cors.py` | M1 | Allowlist CORS và origin theo môi trường |
| `backend/app/common/response/envelope.py` | M1 | Response generic, factories và pagination metadata |
| `backend/app/common/exception/errors.py` | M1 | Domain exceptions và error code |
| `backend/app/common/exception/handlers.py` | M1 | Ánh xạ lỗi FastAPI, validation, DB và fallback |
| `backend/app/common/util/timezone.py` | M1 | UTC và giờ địa phương |
| `backend/app/common/util/crypto.py` | M1 | Opaque token, hash, HMAC theo miền |
| `backend/app/common/util/pagination.py` | M1 | Giới hạn trang và offset |
| `backend/app/common/validator/inputs.py` | M1 | Chuẩn hóa phone, username, note, order code |
| `backend/app/constants/roles.py` | M1 | Role và session scope |
| `backend/app/constants/pipeline_stages.py` | M1 | Order/payment enum và transition keys |
| `backend/app/constants/error_codes.py` | M1 | Danh mục mã lỗi ổn định |
| `backend/app/security/passwords.py` | M1 | Bcrypt và giới hạn byte mật khẩu |
| `backend/app/security/sessions.py` | M1 | Session digest, cookie và expiry |
| `backend/app/security/dependencies.py` | M1 | Principal, require_roles và require_scope |
| `backend/app/security/origin.py` | M1 | Origin check cho request đổi trạng thái dùng cookie |
| `backend/app/security/rate_limit.py` | M1 | Limiter hợp đồng thống nhất, backend lưu trữ theo milestone |
| `backend/app/modules/auth/router.py` | M1 | Endpoints đăng nhập và lifecycle phiên |
| `backend/app/modules/auth/service.py` | M1 | Xác thực, renew, đổi mật khẩu, thu hồi |
| `backend/app/modules/auth/repository.py` | M1 | Khóa và truy vấn auth_session, staff_account |
| `backend/app/modules/auth/schemas.py` | M1 | DTO đăng nhập, principal và đổi mật khẩu |
| `backend/app/modules/auth/models.py` | M1 | Mapping staff_account và auth_session |
| `backend/app/modules/audit/service.py` | M1 | Audit allowlist và ghi theo transaction |
| `backend/app/modules/audit/models.py` | M1 | Mapping audit_log |
| `backend/app/modules/catalog/router.py` | M1 | Menu công khai và quản trị |
| `backend/app/modules/catalog/service.py` | M1 | Đọc menu và quản lý cấu hình |
| `backend/app/modules/catalog/repository.py` | M1 | Truy vấn catalog và kiểm tra references |
| `backend/app/modules/catalog/schemas.py` | M1 | DTO menu và DTO quản trị |
| `backend/app/modules/catalog/models.py` | M1 | Mapping danh mục, món, sizes và tùy chọn |
| `backend/app/modules/orders/router.py` | M2 | Checkout, tra cứu và API quầy |
| `backend/app/modules/orders/service.py` | M2 | Giá, idempotency, checkout recovery và state machine |
| `backend/app/modules/orders/repository.py` | M2 | Row/advisory locks và scope truy vấn |
| `backend/app/modules/orders/schemas.py` | M2 | DTO public/internal tách riêng |
| `backend/app/modules/orders/models.py` | M2 | Mapping đơn, dòng, lịch sử, thanh toán, khóa và phiên tra cứu |
| `backend/app/modules/store/router.py` | M2 | Đọc thông tin quầy, endpoint chỉnh sửa bổ sung M3 |
| `backend/app/modules/store/service.py` | M2 | Giờ mở, hạn nhận và cập nhật cấu hình M3 |
| `backend/app/modules/store/models.py` | M2 | Mapping store_setting |
| `backend/app/config/storage.py` | M1 | Storage settings, giới hạn ảnh, public media base |
| `backend/app/common/validator/uploads.py` | M1 | Decode JPEG, PNG, WebP, giới hạn byte/pixel |
| `backend/app/storage/base.py` | M1 | Hợp đồng put/open/delete |
| `backend/app/storage/local.py` | M1 | Lưu ảnh theo object key với atomic rename |
| `backend/app/modules/staff/router.py` | M1 | Admin quản trị nhân viên |
| `backend/app/modules/staff/service.py` | M1 | Vòng đời tài khoản và bảo vệ Admin cuối |
| `backend/app/modules/staff/schemas.py` | M1 | DTO tài khoản và reset |
| `backend/app/config/ai.py` | M4 | Provider, model, timeout và ngân sách |
| `backend/app/modules/ai/router.py` | M4 | Endpoint gợi ý |
| `backend/app/modules/ai/service.py` | M4 | Lọc đầu vào, chọn candidates, hậu kiểm |
| `backend/app/modules/ai/provider.py` | M4 | Adapter HTTP và fake test |
| `backend/app/modules/ai/schemas.py` | M4 | DTO yêu cầu, provider output và API output |
| `backend/app/modules/ai/models.py` | M4 | Mapping ai_request_log |
| `backend/app/jobs/cleanup.py` | M4 | Dọn phiên, attempts và log theo TTL |
| `backend/tests/conftest.py` | M1 | Fixtures DB và application client |
| `backend/tests/test_auth.py` | M1 | Phiên, scope, CSRF, khóa đăng nhập |
| `backend/tests/test_orders.py` | M2 | Race, pricing, idempotency, recovery và state |
| `backend/tests/test_admin.py` | M3 | Role, stale writes, file upload, Admin cuối |
| `backend/tests/test_ai.py` | M4 | Structured output, deadline, lọc và quota |
| `backend/migrations/versions/0002_accounts_and_roles.py` | M1 | Mở rộng MANAGER, tài khoản và phiên khách |
| `backend/migrations/versions/0004_commerce.py` | M2 | Giao hàng, địa chỉ, voucher, review và thanh toán online |
| `backend/migrations/versions/0005_inventory.py` | M3 | Nguyên liệu, công thức phiên bản, ledger và chốt chi phí |
| `backend/app/modules/customers/router.py` | M1 | Đăng ký, login và me, địa chỉ và review bổ sung M2 |
| `backend/app/modules/customers/service.py` | M1 | Danh tính khách và ownership |
| `backend/app/modules/customers/repository.py` | M1 | Truy vấn profile, phiên và dữ liệu thuộc khách |
| `backend/app/modules/customers/schemas.py` | M1 | DTO đăng ký, đăng nhập và hồ sơ |
| `backend/app/modules/customers/models.py` | M1 | Mapping customer_account và customer_auth_session, địa chỉ và review từ M2 |
| `backend/app/config/payments.py` | M2 | Cấu hình VNPay sandbox và xác thực callback |
| `backend/app/modules/payments/router.py` | M2 | Tạo phiên VNPay, IPN và đối soát |
| `backend/app/modules/payments/service.py` | M2 | Settlement, idempotency và tranh chấp callback |
| `backend/app/modules/payments/vnpay.py` | M2 | Adapter ký, kiểm chữ ký và mapping protocol |
| `backend/app/modules/payments/models.py` | M2 | Mapping payment_attempt và payment_event |
| `backend/app/modules/payments/schemas.py` | M2 | DTO session và trạng thái thanh toán |
| `backend/app/modules/promotions/router.py` | M2 | Đọc báo giá voucher và quản lý campaign |
| `backend/app/modules/promotions/service.py` | M2 | Eligibility, hold, release và consume |
| `backend/app/modules/promotions/repository.py` | M2 | Khóa và kiểm usage quota |
| `backend/app/modules/promotions/models.py` | M2 | Mapping promotion, voucher, voucher_redemption |
| `backend/app/modules/promotions/schemas.py` | M2 | DTO campaign và voucher |
| `backend/app/modules/fulfillment/service.py` | M2 | Giao hàng, phí và chuyển trạng thái giao |
| `backend/app/modules/fulfillment/schemas.py` | M2 | DTO địa chỉ snapshot và sự kiện giao |
| `backend/app/modules/realtime/router.py` | M2 | WebSocket nội bộ trên cùng origin |
| `backend/app/modules/realtime/service.py` | M2 | Thông báo sau commit và subscription theo scope |
| `backend/app/modules/inventory/router.py` | M3 | Nguyên liệu, công thức và ledger quản lý |
| `backend/app/modules/inventory/service.py` | M3 | Nhập xuất, định lượng, tiêu hao và cảnh báo |
| `backend/app/modules/inventory/repository.py` | M3 | Khóa nguyên liệu và ghi ledger |
| `backend/app/modules/inventory/models.py` | M3 | Mapping ingredient, recipe_version, recipe_component, inventory_transaction |
| `backend/app/modules/inventory/schemas.py` | M3 | DTO số lượng, đơn vị, recipe và ledger |
| `backend/app/modules/reports/router.py` | M3 | API dashboard và báo cáo quản trị |
| `backend/app/modules/reports/service.py` | M3 | Tổng doanh thu, chi phí, bán chạy và biên gộp |
| `backend/app/modules/reports/repository.py` | M3 | Tổng hợp read-only và filter ngày địa phương |
| `backend/app/modules/reports/schemas.py` | M3 | DTO kỳ báo cáo và số liệu |
| `backend/tests/test_commerce.py` | M2 | VNPay, delivery, voucher và ownership |
| `backend/tests/test_inventory.py` | M3 | Định lượng, lock và chống trừ trùng |
| `backend/tests/test_reports.py` | M3 | Kỳ UTC, cash/online, chi phí và snapshot |

### Monorepo và tài liệu

| File | Mốc build đầu | Nội dung chính |
|---|---|---|
| `.gitignore` | M1 | Bỏ secrets, cache và output |
| `.env.example` | M1 | Biến dev mẫu, khóa theo môi trường |
| `docker-compose.yml` | M1 | Services dev, network, volume PostgreSQL và volume media từ M1 |
| `README.md` | M1 | Chạy, migration, seed và kiểm thử |
| `docker-compose.prod.yml` | M4 | Image runtime, migrate job và volume prod |
| `deploy/Caddyfile` | M4 | TLS, SPA fallback, API và media reverse proxy |
| `.github/workflows/ci.yml` | M4 | Lint, typecheck, migration, tests và build |
| `docs/TDS.md` | M1 | Đặc tả kỹ thuật và truy vết |
| `docs/DrinkHub_PRD.md` | M1 | Yêu cầu sản phẩm |
| `docs/DrinkHub_SRS.md` | M1 | Đặc tả UI |
| `docs/DrinkHub_UCD.md` | M1 | Use case |
| `docs/DrinkHub_BizFlows.md` | M1 | Luồng nghiệp vụ |
| `docs/DrinkHub_ContextDiagram.drawio` | M1 | Sơ đồ context |
| `docs/DrinkHub_ERD.md` | M1 | Thực thể và quan hệ |
| `docs/DrinkHub_DB.md` | M1 | Hướng dẫn DDL v0.3 |
| `docs/DrinkHubDatabase.sql` | M1 | DDL chuẩn v0.3 |
| `docs/DrinkHub_Migrate_v0.2_to_v0.3.sql` | M1 | Nâng cấp legacy lên v0.3 |
| `docs/DrinkHub_DemoData.sql` | M1 | Seed demo không dùng cho production |

## 10. Checklist Trước Khi Lập Implementation Plan

Checklist là tiêu chí để chốt kế hoạch. Đánh dấu sau khi có người chịu trách nhiệm xác nhận.

### Frontend

- [ ] Đối chiếu đầy đủ 20 screen với manifest, state loading, empty, offline, stale và error.
- [ ] Duyệt layouts public/portal, route guard, deep link và SPA fallback.
- [ ] Chốt CSS tokens theo SRS, keyboard/focus, responsive và reduced motion.
- [ ] Chốt constants route/roles/pipeline, formatter VND/UTC và quy tắc ID.
- [ ] Chốt Axios baseURL, renew single-flight, retry, no-store và loại trừ lookup khỏi staff interceptor.
- [ ] Chốt từ điển vi-VN, skeleton en, CI key validator và fallback theo từng trường.
- [ ] Khóa dependency, scripts Docker/npm, TypeScript, Vite, ESLint và Playwright.

### Backend

- [ ] Xác nhận cấu trúc package/config/common/constants/security/modules/storage theo manifest.
- [ ] Xác nhận OpenAPI, response/exception envelope, status codes, validators và unit-of-work.
- [ ] Xác nhận schema v0.3, baseline Alembic, thứ tự DB sạch/legacy và kiểm thử trigger.
- [ ] Duyệt cookie, CSRF, CORS, TTL, rate limits, phù hợp bcrypt seed, khóa Admin cuối.
- [ ] Bao phủ RBAC URL, method, data scope và version/state bằng test âm.
- [ ] Xác nhận checkout ticket, HMAC, recovery race, stale-cart reconciliation và no-show boundary.

### Cross-cutting

- [ ] Duyệt email hoãn, trigger polling, gọi khách khi hủy và audit allowlist.
- [ ] Duyệt mọi cạnh state machine, test thu tiền cạnh tranh với hủy.
- [ ] Duyệt timezone DB/API/FE, sát giờ đóng, hạn nhận và polling foreground.
- [ ] Chốt fallback song ngữ phase sau và dữ liệu nguyên văn MVP.
- [ ] Duyệt upload, storage volume, cleanup, public access và kế hoạch chuyển object store.
- [ ] Chốt Q01 về nhà cung cấp/model/ngân sách AI, Q08 về lưu PII, và QS-08 về recovery.
- [ ] Chốt các giả định demo còn mở về nhận diện, ảnh, thời gian NO_SHOW và vị trí menu đổi mật khẩu.
- [ ] Duyệt vùng/phí giao hàng, eligibility voucher, quyền Manager, chính sách hoàn tiền, retry callback và bằng chứng đối soát sandbox.
- [ ] Duyệt tính giá vốn, dữ liệu đơn cũ, ca pha chế đồng thời và số liệu đối chiếu dashboard.
- [ ] Duyệt WebSocket reconnect/fallback và quyền của hai tính năng AI quản lý.
- [ ] Chốt schema/contract mocks, dữ liệu demo, NFR benchmark, CI, backup và rollback.


