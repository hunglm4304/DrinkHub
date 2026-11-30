# DrinkHub — Software Requirements Specification: UI Specification

| Item | Content |
|---|---|
| Version | 0.2 (draft for review) |
| Date | 30/11/2026 |
| Project owner | Hung |
| Source documents | [PRD v0.2](DrinkHub_PRD.md), [Business Flows v0.2](DrinkHub_BizFlows.md), [Use Case v0.2](DrinkHub_UCD.md), [ERD v0.2](DrinkHub_ERD.md), [Context Diagram](DrinkHub_ContextDiagram.drawio) |
| Frontend | ReactJS (Node.js dev environment), mobile-first, Vietnamese UI |
| Document language | English. **All user-facing UI copy is Vietnamese** and is quoted in `"…"` |
| Audience | BA, UI/UX designer, frontend developer, QA |

---

## 0. Introduction

### 0.1 Purpose and scope

This is the UI specification of the DrinkHub MVP. It covers the design system, navigation, screens, interactions, permissions, Vietnamese copy and accessibility for one store with counter pickup, cash payment and AI suggestions. Use the PRD for business rules, Business Flows and UCD for process details, and the ERD for persisted data.

### 0.2 Application areas

DrinkHub has a public area and an internal portal. The public area accepts orders and supports verified tracking without a customer account. The internal portal is used by Staff and Admin.

The MVP UI is Vietnamese. Section 7 defines localization rules for later languages.

### 0.3 Conventions

- Screen IDs: `SCR-xx`. Element IDs inside a screen: `Exx` (for example `SCR-01.E06`). Component IDs: `CMP-xx`. Global patterns: `GP-xx`. UI assumptions: `GS-xx` (section 9).
- Related use cases (`UC-xx`) come from `DrinkHub_UCD.md`. Messages (`MSG-xx`) come from section 7 of `DrinkHub_BizFlows.md`.
- Visibility values: **Visible**, **Hidden** (not rendered), **Disabled** (rendered, not actionable, with reason), **Enabled**.
- Visibility values: **Visible**, **Hidden** (not rendered), **Disabled** (rendered, with an adjacent reason when needed), **Enabled**. A disabled native control is never required to reveal its reason.
- UI texts are placeholders `{name}` for dynamic values.

---

## 1. Design System and Style Guide

### 1.1 Brand direction

Young, friendly, easy to use on a phone. Product photography is the hero. Warm **cream** background with **green** accent (confirmed by the project owner). Wordmark "DrinkHub" in text is used as a temporary logo (PRD Q02). Colour values below are proposals pending final brand confirmation.

### 1.2 Color palette

#### 1.2.1 Brand and neutral colors

| Token | Hex | Usage |
|---|---|---|
| `--color-bg` | `#FFF8EC` | Page background (cream) |
| `--color-surface` | `#FFFFFF` | Cards, inputs, sheets, modals |
| `--color-surface-alt` | `#F6EEDC` | Sunken areas, skeleton base, table header |
| `--color-divider` | `#E6DCC8` | Dividers, decorative borders |
| `--color-primary-50` | `#EAF7EF` | Selected chip background, hover tint |
| `--color-primary-100` | `#D3EFDF` | Selected row background |
| `--color-primary-500` | `#2F9E5B` | Brand accent for icons, illustrations, large graphics only (not text) |
| `--color-primary-600` | `#258049` | **Primary action fill** (white text) |
| `--color-primary-700` | `#1E673C` | Primary hover, links, focus ring, text accents |
| `--color-primary-800` | `#174F2F` | Primary pressed |
| `--color-text` | `#1F2A24` | Primary text |
| `--color-text-secondary` | `#4A5A51` | Secondary text |
| `--color-text-muted` | `#5F6E65` | Captions, helper text, placeholders |
| `--color-border-input` | `#7D8B83` | Input, checkbox, radio borders (≥ 3:1) |
| `--color-scrim` | `rgba(31,42,36,0.48)` | Modal and sheet overlay |

#### 1.2.2 Status colors

| Status | Text/Icon | Background | Usage |
|---|---|---|---|
| Success | `#1B6E3F` | `#E3F4EA` | Success banners, "Ready" state, toast success |
| Error | `#B3261E` | `#FDECEA` | Errors, validation, destructive actions (solid fill `#B3261E`, white text) |
| Warning | `#92400E` | `#FEF3C7` | Closed-store banner, price changed, preparing |
| Info | `#1D4ED8` | `#E0EAFF` | Informational banners, "New" state |

#### 1.2.3 Order status badge colors

| Order status | Badge text | Badge background | Icon (Lucide) |
|---|---|---|---|
| New (`NEW`) | `#1D4ED8` | `#E0EAFF` | `CircleDot` |
| Confirmed (`CONFIRMED`) | `#4338CA` | `#E8E7FD` | `CheckCircle2` |
| Preparing (`PREPARING`) | `#92400E` | `#FEF3C7` | `CupSoda` |
| Ready (`READY`) | `#1B6E3F` | `#E3F4EA` | `BellRing` |
| Completed (`COMPLETED`) | `#3F4F46` | `#E8ECE9` | `PackageCheck` |
| Cancelled (`CANCELLED`) | `#B3261E` | `#FDECEA` | `Ban` |

Rule: status is never conveyed by color alone. Every badge has an icon and a text label.

#### 1.2.4 Contrast verification (WCAG 2.2 AA)

| Pair | Ratio | Requirement | Result |
|---|---|---|---|
| `--color-text` on `--color-bg` | 14.06 : 1 | 4.5 : 1 | Pass |
| `--color-text` on white | 14.84 : 1 | 4.5 : 1 | Pass |
| `--color-text-secondary` on `--color-bg` | 6.92 : 1 | 4.5 : 1 | Pass |
| `--color-text-muted` on `--color-bg` | 5.09 : 1 | 4.5 : 1 | Pass |
| `--color-primary-700` on `--color-bg` (links) | 6.50 : 1 | 4.5 : 1 | Pass |
| White on `--color-primary-600` (primary button) | 4.93 : 1 | 4.5 : 1 | Pass |
| White on `--color-primary-700` (hover) | 6.86 : 1 | 4.5 : 1 | Pass |
| White on error `#B3261E` | 6.54 : 1 | 4.5 : 1 | Pass |
| `--color-border-input` on white / on cream | 3.56 : 1 / 3.38 : 1 | 3 : 1 (UI components) | Pass |
| `--color-primary-500` on cream (graphics) | 3.23 : 1 | 3 : 1 (graphics only) | Pass for graphics |
| Badge text on badge background (all six) | 5.49 : 1 minimum | 4.5 : 1 | Pass |

The ratios use sRGB relative luminance and the unrounded value to determine the result. Recheck rendered states, focus rings and overlays when implementing. The table verifies the listed color pairs. [WCAG 2.2 text contrast](https://www.w3.org/TR/WCAG22/#contrast-minimum) · [Non-text contrast](https://www.w3.org/TR/WCAG22/#non-text-contrast)

### 1.3 Typography

| Property | Specification |
|---|---|
| Font family | **Be Vietnam Pro** (designed for Vietnamese diacritics), loaded from Google Fonts with `vietnamese` and `latin` subsets, `font-display: swap`. Fallback stack: `"Be Vietnam Pro", "Nunito", system-ui, -apple-system, "Segoe UI", Roboto, sans-serif` |
| Weights | 400 Regular (body), 500 Medium (labels, buttons), 600 SemiBold (headings, prices), 700 Bold (display, order code) |
| Numerals | `font-variant-numeric: tabular-nums` for prices, quantities, order codes and tables |
| Code / order code | Order code uses Be Vietnam Pro 700 with `letter-spacing: 0.04em` (no monospace font needed) |

| Style | Mobile size / line height | Desktop size / line height | Weight | Usage |
|---|---|---|---|---|
| Display | 28 / 36 | 36 / 44 | 700 | Order success title, order code |
| H1 | 24 / 32 | 32 / 40 | 700 | Page title |
| H2 | 20 / 28 | 24 / 32 | 600 | Section title |
| H3 | 16 / 24 | 18 / 26 | 600 | Product name, card title |
| Body L | 16 / 24 | 16 / 24 | 400 | Default body, input text |
| Body M | 14 / 20 | 14 / 20 | 400 | Secondary text, table cells |
| Label | 14 / 20 | 14 / 20 | 500 | Form labels, buttons (md) |
| Caption | 12 / 16 | 12 / 16 | 400 | Helper text, timestamps, badges |
| Price L | 18 / 24 | 20 / 28 | 600 | Price on cards and totals |

Rules:

- Minimum text size is **12 px** (captions only). Body text is at least 14 px.
- Inputs use **16 px** on mobile to prevent iOS zoom-on-focus.
- Line height is never below 1.4 for body text so Vietnamese diacritics are not clipped.
- Text must remain readable at 200% zoom and with OS text-size increase.

### 1.4 Spacing and grid

| Token | Value | Token | Value |
|---|---|---|---|
| `--space-1` | 4 px | `--space-6` | 24 px |
| `--space-2` | 8 px | `--space-8` | 32 px |
| `--space-3` | 12 px | `--space-10` | 40 px |
| `--space-4` | 16 px | `--space-12` | 48 px |
| `--space-5` | 20 px | `--space-16` | 64 px |

Base unit is **4 px**; layout rhythm uses 8 px steps.

| Breakpoint | Range | Columns | Margin | Gutter | Container |
|---|---|---|---|---|---|
| Mobile | 360 to 599 px (supported down to 320 px) | 4 | 16 px | 16 px | fluid |
| Tablet | 600 to 1023 px | 8 | 24 px | 24 px | fluid |
| Desktop | 1024 px and above | 12 | 32 px | 24 px | max 1200 px, centered |

- Design baseline is **360 × 800** (mobile first, NFR-01).
- Product grid: 2 columns on mobile, 3 on tablet, 4 on desktop.
- Minimum touch target is **44 × 44 px** with at least 8 px between adjacent targets.
- Page vertical rhythm: section gap 24 px (mobile) and 32 px (desktop); card inner padding 16 px.

### 1.5 Border radius, shadow, elevation

| Token | Value | Usage |
|---|---|---|
| `--radius-sm` | 4 px | Badges, tooltips |
| `--radius-md` | 12 px | Buttons, inputs, chips (small), toasts |
| `--radius-lg` | 16 px | Cards, banners, dialogs |
| `--radius-xl` | 24 px | Bottom sheet top corners |
| `--radius-full` | 9999 px | Pills, category chips, avatars, switches |

| Elevation | Shadow | Usage |
|---|---|---|
| 0 | none (1 px `--color-divider` border) | Flat cards in lists |
| 1 | `0 1px 2px rgba(31,42,36,0.08)` | Product card, order card |
| 2 | `0 4px 12px rgba(31,42,36,0.12)` | Card hover, dropdown, tooltip, sticky header on scroll |
| 3 | `0 8px 24px rgba(31,42,36,0.16)` | Modal, drawer, bottom sheet |
| Sticky bar | `0 -2px 12px rgba(31,42,36,0.10)` | Sticky cart bar, sticky action footers |

| Layer | z-index |
|---|---|
| Base content | 0 |
| Sticky elements (header, chips, bars) | 100 |
| Dropdown, tooltip | 200 |
| Drawer, bottom sheet | 300 |
| Modal dialog | 400 |
| Toast | 500 |

### 1.6 Iconography

| Property | Specification |
|---|---|
| Library | **Lucide** (`lucide-react`), outline style, 1.75 px stroke, `currentColor` |
| Sizes | 16 px (inline, badges), **20 px (default)**, 24 px (navigation, icon buttons), 32 px (empty states), 48 px (illustrations in state screens) |
| Touch target | Icon-only controls are wrapped in a 44 × 44 px button |
| Rules | Decorative icons use `aria-hidden="true"`. Icon-only buttons always have `aria-label`. Do not mix icon libraries |

Icons used: `ShoppingBag`, `Plus`, `Minus`, `Trash2`, `Pencil`, `X`, `ChevronLeft`, `ChevronRight`, `ChevronDown`, `Menu`, `Sparkles` (AI), `Clock`, `Phone`, `MapPin`, `Flame` (hot), `Snowflake` (cold), `Milk`, `Coffee`, `CupSoda`, `Search`, `ClipboardList`, `PackageCheck`, `BellRing`, `CircleDot`, `CheckCircle2`, `AlertTriangle`, `AlertCircle`, `Info`, `Loader2` (spinner), `Copy`, `RefreshCw`, `WifiOff`, `Eye`, `EyeOff`, `Lock`, `LogOut`, `User`, `Users`, `Store`, `Settings`, `Tags`, `LayoutList`, `ImagePlus`, `ArrowUp`, `ArrowDown`, `Ban`, `Banknote`.

### 1.7 Imagery and illustration

- Product images: ratio **4:3**, minimum 640 × 480 px, WebP preferred, `loading="lazy"`, explicit width and height to avoid layout shift, `alt` = product name.
- Missing image: neutral `--color-surface-alt` placeholder with `CupSoda` icon in `--color-primary-500`.
- Empty and error states use simple line illustrations in `--color-primary-500` and `--color-divider`, maximum 160 px high.

### 1.8 Layout templates

| Template | Used by | Structure |
|---|---|---|
| **Public layout** | SCR-01 to SCR-09 | App header (logo, track order, cart), main content (max 1200 px), footer with store info; sticky cart bar on mobile and tablet |
| **Auth layout** | SCR-10, SCR-20 when password change is required | Centered card (max 400 px) on `--color-bg`, no navigation |
| **Admin layout** | SCR-11 to SCR-19 | Top bar (logo or page title, user menu), navigation (sidebar on desktop, icon rail on tablet, bottom tab bar on mobile), breadcrumb (menu-management pages), main content (max 1280 px), no footer |

### 1.9 Component library

States apply to all interactive components unless stated: **default, hover** (desktop pointers only), **focus-visible, active/pressed, disabled**. Focus ring is `outline: 3px solid #1E673C; outline-offset: 2px`.

| ID | Component | Variants | States and notes |
|---|---|---|---|
| CMP-01 | **Button** | Primary (fill `primary-600`, white text), Secondary (white fill, 1.5 px `primary-600` border, `primary-700` text), Tertiary/Ghost (text only), Danger (fill `#B3261E`), Danger-outline. Sizes: sm 36 px, **md 44 px (default)**, lg 52 px (page-level CTA). Radius 12 px. Optional leading icon | default, hover (`primary-700`), pressed (`primary-800`, scale 0.98), focus-visible, **loading** (spinner replaces icon, label stays, width fixed, `aria-busy`), disabled (50% opacity, `aria-disabled`, no pointer events, reason text nearby when it is state-based) |
| CMP-02 | **Icon button** | Plain, filled, destructive. 44 × 44 px hit area | Same as button. Requires `aria-label` |
| CMP-03 | **Text input** | text, tel (`inputmode="tel"`), password (with show/hide), numeric (`inputmode="numeric"`), time. Height 48 px, radius 12 px, border `--color-border-input` | default, hover, **focus** (2 px `primary-700` border + ring), filled, **error** (2 px `#B3261E` border, error icon, message below), disabled, read-only. Label above (14 px Medium), optional helper text below, required marker "(bắt buộc)" text, never placeholder-as-label |
| CMP-04 | **Textarea** | With character counter "n/300" bottom-right | Same as input. Counter turns error color when limit exceeded. Auto-grow up to 6 rows |
| CMP-05 | **Select / dropdown field** | Native `<select>` on mobile, custom listbox on desktop | default, open, focus, error, disabled |
| CMP-06 | **Checkbox / Radio** | 24 px control with 44 px label row; checkbox group, radio group | unchecked, checked, indeterminate (checkbox), focus, error, disabled |
| CMP-07 | **Switch** | Label left, switch right. `role="switch"` | off, on, focus, **saving** (small spinner), disabled. Text label always present ("Còn hàng"/"Hết hàng") |
| CMP-08 | **Chip / Segmented control** | Single-select (size, sugar, ice, temperature), multi-select (topping), filter chip (category, status). Height 44 px, radius full | default, hover, **selected** (`primary-50` fill, 2 px `primary-600` border, check icon), disabled (strikethrough label with "Hết" tag), focus |
| CMP-09 | **Quantity stepper** | Compact (cart line), standard (sheet) | `−` disabled at 1, `+` disabled at max (10 per line or 20 per order). Value is `aria-live="polite"` text between two 44 px buttons |
| CMP-10 | **Badge** | Status badge (order status, section 1.2.3), tag badge (Nóng, Lạnh, Hết hàng, Đã thanh toán, Chưa thanh toán, Đang ẩn), count badge (cart) | Height 24 px, radius 4 px, icon 16 px + 12 px/500 text. Count badge: min 20 px circle, `primary-600` fill |
| CMP-11 | **Product card** | Customer (grid), compact (admin availability row) | default, hover (elevation 2, image scale 1.03), focus-visible, pressed, **sold-out** (image 60% opacity and grayscale, "Hết hàng" badge, add button disabled), loading (skeleton) |
| CMP-12 | **Order card** | Admin list item (mobile/tablet) | default, hover, focus-visible, **new** (4 px `info` left border, `#F3F7FF` fill), selected, loading (skeleton) |
| CMP-13 | **Cart line item** | Normal, unavailable, price-changed | default, **unavailable** (error border, message, stepper disabled), **price changed** (old price struck through, new price in warning color with badge "Giá đã thay đổi") |
| CMP-14 | **Data table** | Admin tables (sticky header, row hover, row actions) | default, hover row, selected row, loading (skeleton rows), empty, sortable header with `aria-sort`. Becomes card list on mobile |
| CMP-15 | **Modal dialog** | Confirm (≤ 400 px), Form (≤ 560 px), Alert | Scrim, elevation 3, radius 16 px, header with title and close, body, footer with actions (primary on the right, secondary on the left on desktop; stacked full width on mobile). Behavior in section 5.4 |
| CMP-16 | **Bottom sheet** | Standard, full-height (AI) | Mobile only (< 600 px): top radius 24 px, drag handle 40 × 4 px, max height 92 vh, sticky footer. Converts to modal or drawer on larger screens |
| CMP-17 | **Drawer (side panel)** | Right drawer 440 to 480 px | Desktop and tablet. Elevation 3, slide from right. Used for AI suggestions and order detail |
| CMP-18 | **Dropdown menu** | Action menu (kebab), user menu | closed, open, item hover, item focus, item disabled, destructive item (error text) |
| CMP-19 | **Tooltip** | Text only, max 240 px | Shown on hover (500 ms delay) and keyboard focus. Not used on touch devices; critical info is also shown inline |
| CMP-20 | **Toast** | Success, error, warning, info; optional action button | Position and timing in section 5.2. `role="status"` (success, info) or `role="alert"` (error) |
| CMP-21 | **Inline alert / banner** | Info, success, warning, error | Icon, title (optional), message, optional action, optional dismiss. Radius 16 px |
| CMP-22 | **Skeleton** | Text line, image block, card, table row | Base `--color-surface-alt`, shimmer 1.2 s. Static when reduced motion is on |
| CMP-23 | **Spinner** | 16 / 20 / 32 px | `Loader2` rotating 0.8 s linear. Never alone without text for operations longer than 1 s |
| CMP-24 | **Order progress tracker** | Horizontal (≥ 600 px), vertical (< 600 px) | Five steps; step states: done, current, upcoming; cancelled variant replaces the tracker |
| CMP-25 | **Empty state** | With or without action | Illustration (≤ 160 px), title (H3), text (Body M), optional primary action |
| CMP-26 | **Tabs** | Underline tabs (admin), pill tabs (filters) | selected, hover, focus, disabled; `role="tablist"` |
| CMP-27 | **Sticky cart bar** | Mobile and tablet | Fixed bottom, elevation "Sticky bar", icon with count badge, total, "Xem giỏ hàng" button. Respects `env(safe-area-inset-bottom)` |
| CMP-28 | **Image uploader** | Admin product form | empty (dashed border, `ImagePlus`), preview, uploading (progress), error (format/size), replace/remove actions |
| CMP-29 | **Pagination** | Admin lists | Previous/next and page numbers, `aria-label="Phân trang"`, current page `aria-current="page"` |
| CMP-30 | **Breadcrumb** | Admin menu management | `nav aria-label="Breadcrumb"`, last item is plain text with `aria-current="page"`, collapses to "Back to {parent}" link on mobile |
| CMP-31 | **Step indicator** | Cart → Checkout → Done | Desktop and tablet only; mobile shows "Bước 1/2" text |
| CMP-32 | **User menu** | Avatar with initials, name, role badge, "Đăng xuất" | Dropdown (CMP-18) |

---

## 2. Sitemap and Navigation Structure

### 2.1 Sitemap

```mermaid
flowchart TD
    ROOT["DrinkHub"]

    ROOT --> PUB["PUBLIC AREA - Customer, no login"]
    ROOT --> INT["INTERNAL PORTAL - /admin, Staff and Admin"]

    PUB --> S01["SCR-01 Menu  /"]
    S01 --> S02["SCR-02 Product option sheet  overlay"]
    S01 --> S03["SCR-03 AI suggestion panel  overlay"]
    PUB --> S04["SCR-04 Cart  /cart"]
    PUB --> S05["SCR-05 Checkout  /checkout"]
    PUB --> S06["SCR-06 Order confirmation  /order/success"]
    PUB --> S07["SCR-07 Track order  /track"]
    S07 --> S08["SCR-08 Order status  /track/:code"]
    PUB --> S09["SCR-09 Error pages  404 / 403 / 500"]

    INT --> S10["SCR-10 Login /admin/login"]
    S10 --> S20["SCR-20 Change password /admin/change-password"]
    INT --> STAFF["STAFF + ADMIN"]
    INT --> ADM["ADMIN ONLY"]

    STAFF --> S11["SCR-11 Orders  /admin/orders"]
    S11 --> S12["SCR-12 Order detail  /admin/orders/:id"]
    STAFF --> S13["SCR-13 Availability  /admin/availability"]

    ADM --> S14["SCR-14 Categories  /admin/categories"]
    ADM --> S15["SCR-15 Products  /admin/products"]
    S15 --> S16["SCR-16 Product form  /admin/products/new, /:id"]
    ADM --> S17["SCR-17 Toppings  /admin/toppings"]
    ADM --> S18["SCR-18 Store settings  /admin/settings"]
    ADM --> S19["SCR-19 Staff accounts  /admin/staff"]
```

### 2.2 Areas and access

| Area | Base route | Authentication | Roles | Screens |
|---|---|---|---|---|
| Public Area | `/` | None | Customer (anonymous). Staff and Admin may also open it | SCR-01 to SCR-09 |
| Internal Portal, shared | `/admin` | Required for protected routes | Staff, Admin | SCR-10 sign-in, SCR-20 password change, SCR-11, SCR-12, SCR-13 |
| Internal Portal, admin only | `/admin` | Required | Admin | SCR-14 to SCR-19 |

Route guards:

- Unauthenticated access to any `/admin/*` route (except `/admin/login`) redirects to `/admin/login?next={route}`.
- A Staff user opening an Admin-only route sees the **403 page** (SCR-09) and the route is not offered in navigation.
- `/admin` alone redirects to `/admin/orders`.
- Unknown routes show the **404 page** (SCR-09).

### 2.3 Navigation structure

#### Public Area

| Pattern | Mobile (< 600) | Tablet (600 to 1023) | Desktop (≥ 1024) |
|---|---|---|---|
| Top nav | App bar 56 px: logo left, "Tra cứu đơn" icon button (`ClipboardList`) right. On inner pages (cart, checkout, track) the logo is replaced by a back arrow and the page title | Logo left; links "Thực đơn" and "Tra cứu đơn"; cart icon with count badge right | Same as tablet; links have text and active underline |
| Cart access | Sticky cart bar at bottom when cart is not empty | Sticky cart bar and header cart icon | Header cart icon only (no sticky bar) |
| Breadcrumb | Not used. Step text "Bước 1/2" in cart and checkout | Step indicator CMP-31 | Step indicator CMP-31 |
| Footer | Store name, address, phone (tap to call), opening hours, copyright. Shown on SCR-01, SCR-04, SCR-07, SCR-09 | Same | Same, three columns |

#### Internal Portal

| Pattern | Mobile (< 600) | Tablet (600 to 1023) | Desktop (≥ 1024) |
|---|---|---|---|
| Top bar | Page title left, user menu right (56 px) | Logo and page title, user menu | Page title, store open/closed pill, user menu |
| Primary nav | **Bottom tab bar**: Staff: "Đơn hàng", "Tình trạng món", "Tài khoản". Admin: "Đơn hàng", "Tình trạng món", "Thực đơn", "Thêm" (opens a sheet with Danh mục, Món, Topping, Cài đặt, Nhân viên and the account actions) | **Icon rail** 72 px with icon and tooltip, expandable to 240 px by a toggle | **Sidebar** 240 px, always expanded, active item `primary-50` with 4 px left bar |
| Breadcrumb | "Back to {parent}" link only | Full breadcrumb on menu-management pages | Full breadcrumb on menu-management pages |
| Sub-navigation | Pill tabs inside pages | Same | Underline tabs |

Navigation items by role are listed in section 6.

---

## 3. Screen Specifications

### 3.0 Screen index

| ID | Screen | Route | Area | Actors | Related UC |
|---|---|---|---|---|---|
| SCR-01 | Menu | `/` | Public | Customer | UC-01, UC-02 (entry), UC-03 (entry) |
| SCR-02 | Product option sheet | `/?item={id}` (overlay) | Public | Customer | UC-03, UC-04 (edit line) |
| SCR-03 | AI suggestion panel | `/?suggest=1` (overlay) | Public | Customer | UC-02, UC-03 |
| SCR-04 | Cart | `/cart` | Public | Customer | UC-04 |
| SCR-05 | Checkout | `/checkout` | Public | Customer | UC-05 |
| SCR-06 | Order confirmation | `/order/success` | Public | Customer | UC-05 |
| SCR-07 | Track order | `/track` | Public | Customer | UC-06 |
| SCR-08 | Order status | `/track/:code` | Public | Customer | UC-06, UC-07 |
| SCR-09 | Error pages (404, 403, 500) | `*` | Both | Any | – |
| SCR-10 | Staff login | `/admin/login` | Internal | Staff, Admin | UC-08 |
| SCR-11 | Orders | `/admin/orders` | Internal | Staff, Admin | UC-10, UC-11 |
| SCR-12 | Order detail | `/admin/orders/:id` | Internal | Staff, Admin | UC-10, UC-11, UC-12, UC-13 |
| SCR-13 | Availability | `/admin/availability` | Internal | Staff, Admin | UC-14 |
| SCR-14 | Categories | `/admin/categories` | Internal | Admin | UC-15 |
| SCR-15 | Products | `/admin/products` | Internal | Admin | UC-16 |
| SCR-16 | Product form | `/admin/products/new`, `/admin/products/:id` | Internal | Admin | UC-16 |
| SCR-17 | Toppings | `/admin/toppings` | Internal | Admin | UC-17 |
| SCR-18 | Store settings | `/admin/settings` | Internal | Admin | UC-18 |
| SCR-19 | Staff accounts | `/admin/staff` | Internal | Admin | UC-19 |
| SCR-20 | Change password | `/admin/change-password` | Internal | Staff, Admin | UC-08, UC-19 (temporary password) |
| – | Logout (user menu in Admin layout) | – | Internal | Staff, Admin | UC-09 |

Feature grouping used below: A. Browse and order (SCR-01 to SCR-06), B. Track and cancel (SCR-07, SCR-08), C. Common (SCR-09, SCR-10), D. Order handling (SCR-11, SCR-12), E. Menu administration (SCR-13 to SCR-17), F. Store and accounts (SCR-18 to SCR-20).

### 3.0.1 Global patterns referenced by every screen

| ID | Pattern | Specification |
|---|---|---|
| GP-01 | **Loading (content)** | Skeleton (CMP-22) mirroring the final layout; header and navigation render immediately. A request slower than 300 ms shows skeletons; under 300 ms shows nothing to avoid flicker. Skeleton is announced once as `aria-busy="true"` |
| GP-02 | **Loading (action)** | The action button shows a loading label. The client explicitly blocks duplicate submission and edits to an in-flight request. Mark the relevant region `aria-busy` and keep focus stable. A spinner is accompanied by text, for example "Đang đặt hàng…" |
| GP-03 | **API error (content)** | Inline error block replaces the content: `AlertCircle` icon, title "Không thể tải dữ liệu", text "Đã có lỗi xảy ra. Vui lòng thử lại.", button "Thử lại". Previously loaded data stays visible if it exists, with a warning banner instead |
| GP-04 | **API error (action)** | Field-level errors map to the matching input. Other errors appear as an inline alert at the top of the form or as an error toast (section 5.2). The user's input is preserved |
| GP-05 | **Network error / offline** | Show "Mất kết nối mạng. Dữ liệu có thể chưa được cập nhật." Block server writes until connectivity is restored. Local cart edits still work. When connection returns, refresh reads and offer the relevant retry. Never silently repeat a write with a different key or payload |
| GP-06 | **Server validation error** | A response with a business message code (MSG-xx) is rendered with that message text in the context where it occurred |
| GP-07 | **Session expired (internal)** | For a previously signed-in user on a protected screen, clear protected data and show "Phiên đăng nhập đã hết hạn" with "Đăng nhập lại". Go to `/admin/login?next={route}` for a known allowed internal route. Login credential errors stay on SCR-10. A restricted temporary-password session opens SCR-20 (MSG-28) |
| GP-08 | **Rate limited** | MSG-20 as a warning toast, and the triggering control is disabled for the indicated time |
| GP-09 | **Unsaved changes guard** | On forms, leaving with unsaved changes shows a confirm dialog "Bạn có thay đổi chưa lưu. Rời khỏi trang?" with "Ở lại" and "Rời khỏi" |

---

## A. Browse and Order

### SCR-01 — Menu

| Field | Value |
|---|---|
| Screen ID and name | SCR-01 Menu |
| Route | `/` (optional `?category={id}`) |
| Purpose | Let the customer browse drinks by category, see price, options and availability, know whether the store is open, and start adding items or asking for AI suggestions |
| Actors | Customer (anonymous). Staff and Admin can also open it |
| Related UC | UC-01; entry points to UC-02, UC-03 |

**Layout**

- **Header** (public layout): logo, "Tra cứu đơn" (mobile icon, tablet and desktop text), cart icon with badge (tablet and desktop).
- **Closed-store banner** (conditional) under the header.
- **AI suggestion card** at the top of the main content.
- **Sticky category chip bar** under the header while scrolling.
- **Product grid**: 2 columns on mobile, 3 on tablet, 4 on desktop; grouped by category when "Tất cả" is selected.
- **Footer** with store info.
- **Sticky cart bar** at the bottom (mobile and tablet) when the cart has items.

**UI elements**

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | App header | Container | Logo "DrinkHub" (link to `/`), links per section 2.3 | Enabled | Always |
| E02 | Closed-store banner | Inline alert (warning) | "Cửa hàng đã đóng cửa. Mở cửa lúc {giờ mở}." with `Clock` icon | – | Visible only when current time is outside opening hours (BR-09) |
| E03 | AI suggestion card | Card with textarea and button | "Chưa biết uống gì?", example "Đồ uống lạnh, ít ngọt, không cà phê, dưới 50.000đ", counter "0/300", button "Gợi ý". Helper "Vui lòng bỏ tên và thông tin liên hệ khỏi mô tả." | Submit disabled for invalid input | Visible once menu data is available, including the no-candidate state |
| E04 | Category chip bar | Scrollable filter chips (CMP-08) | "Tất cả" followed by visible categories in `display_order` | Selected chip highlighted | Visible when the menu has products |
| E05 | Category section heading | H2 | Category name | – | Visible in "Tất cả" mode only |
| E06 | Product card | CMP-11 | Image (4:3), name (max 2 lines), description (max 2 lines, 1 line on mobile), price (`Price L`, "Từ 45.000đ" when sizes differ), badges "Nóng" (`Flame`), "Lạnh" (`Snowflake`), "Hết hàng" | Default, sold-out | One per visible product |
| E07 | Choose button on card | Icon button (CMP-02, filled) `Plus`, `aria-label="Chọn {tên món}"` | Opens SCR-02. The cart changes after confirming options | Enabled for a selectable product. Disabled when sold out | On each product card |
| E08 | Sticky cart bar | CMP-27 | Bag icon + count badge, "{n} ly", total "Tạm tính 110.000đ", button "Xem giỏ hàng" | Enabled | Mobile and tablet, only when cart is not empty |
| E09 | Footer store info | Text block | Store name, address, phone link (`tel:`), hours "08:00 – 22:00" | – | Always |
| E10 | Empty-menu state | CMP-25 | See Empty state | – | When there is no visible product |

**Interactions and behaviors**

- **Click or tap** on a product card (anywhere) or E07 opens SCR-02 for that product and pushes `?item={id}` to history. Tapping a sold-out card opens SCR-02 in read-only sold-out state (section SCR-02).
- On desktop hover, use card elevation 2 and scale the image to 1.03 in 200 ms. The chooser button shows "Chọn món".
- **Focus**: visible focus ring on the card; the add button is a separate tab stop. Enter or Space on the card opens SCR-02.
- **Category chip**: filters the grid, scrolls the grid top into view smoothly, updates `?category=`. The selection survives reload. "Tất cả" removes the parameter.
- **Scroll**: header shadow switches to elevation 2 after 8 px; chip bar stays sticky; no infinite scrolling (the whole menu is loaded once).
- **AI card**: submit button or Ctrl/Cmd + Enter opens SCR-03 and sends the query. Empty or over-limit text blocks submission with inline error.
- **Data freshness**. Reloading the menu shows the latest availability. Opening the cart or option sheet revalidates the relevant items. The passive public menu has no polling interval (FR-14 AC1, X-03).
- Closed store: product cards and the cart remain fully usable; only ordering is blocked later (SCR-04, SCR-05).

**Form validation (AI input, E03)**

| Field | Rule | Error text |
|---|---|---|
| Description | Required after trimming; 1 to 300 characters | "Vui lòng nhập mô tả đồ uống bạn muốn." / "Mô tả tối đa 300 ký tự." |

**Empty state:** CMP-25 with `CupSoda` illustration, title "Thực đơn đang được cập nhật", text "Vui lòng quay lại sau nhé." No action. A category with no visible products does not appear (BF-01-A1).

**Loading state:** header and footer render immediately; skeleton chip bar (4 chips) and 8 skeleton cards (GP-01). AI card is shown disabled until data is available.

**Error state:** GP-03 inside the grid area with "Thử lại" (BF-01-E2); GP-05 when offline. Header and footer remain.

**Responsive:** mobile 2 columns, chip bar scrolls horizontally with fade edge, cart bar fixed; tablet 3 columns with header cart icon plus cart bar; desktop 4 columns, hover effects, no cart bar, AI card is a horizontal bar (textarea and button side by side).

---

### SCR-02 — Product option sheet

| Field | Value |
|---|---|
| Screen ID and name | SCR-02 Product option sheet |
| Route | `/?item={productId}` (overlay on SCR-01; also reachable from SCR-03 and SCR-04 edit with `&line={lineId}`) |
| Purpose | Configure one drink (size, temperature, sugar, ice, toppings, quantity, note) and add it to, or update it in, the cart |
| Actors | Customer |
| Related UC | UC-03, UC-04 (edit line) |

**Layout**

- **Mobile**: bottom sheet (CMP-16), max height 92 vh, drag handle, scrollable body, **sticky footer** with stepper and add button.
- **Tablet and desktop**: centered modal (CMP-15, 560 px) with the same content; image on top.
- Order of content: image, name and badges, description, size, temperature (conditional), sugar, ice (conditional), toppings (conditional), note, footer.

**UI elements**

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | Close button | Icon button `X`, `aria-label="Đóng"` | Closes the sheet | Enabled | Always |
| E02 | Product image | Image 4:3 | Product photo | – | Always (placeholder if missing) |
| E03 | Title and badges | H2 + badges | Product name, "Nóng"/"Lạnh" badges | – | Always |
| E04 | Description | Body M | Product description | – | When description exists |
| E05 | Sold-out banner | Inline alert (error) | "Món này hiện đã hết." | – | Only when the product is sold out (MSG-02) |
| E06 | Size selector | Radio chips (CMP-08), required | Each chip: size name and price, for example "M · 45.000đ". Default size preselected | Enabled; disabled when sold out | Always (one size still shown) |
| E07 | Temperature selector | Radio chips | "Nóng" / "Lạnh" | Enabled | **Only when product temperature is "Cả hai"** |
| E08 | Sugar selector | Radio chips, required | Allowed levels, for example "0%", "30%", "50%" (default preselected) | Enabled | When the product has allowed sugar levels |
| E09 | Ice selector | Radio chips, required | "Không đá", "Ít đá", "Vừa" (default preselected) | Enabled | Only when the drink is cold: product is "Lạnh", or "Cả hai" with E07 set to "Lạnh" |
| E10 | Topping list | Checkbox chips (multi-select) | "Trân châu +5.000đ", etc. A visible sold-out topping has the tag "Hết" | Sold-out choices are disabled. Hidden or unlinked toppings are omitted | When the product has visible linked toppings |
| E11 | Note | Textarea (CMP-04) | Label "Ghi chú cho món (không bắt buộc)", counter "0/100" | Enabled | Always |
| E12 | Quantity stepper | CMP-09 | Value 1 to 10, default 1 | `−` disabled at 1; `+` disabled at 10 | Always |
| E13 | Quantity helper / error | Helper text | "Mỗi cấu hình món trong giỏ tối đa 10 ly." (MSG-06) or total-limit error (MSG-07) | – | Helper always. Error after an attempted change that exceeds the limits |
| E14 | Primary action | Button lg | "Thêm vào giỏ · {thành tiền}" (edit mode: "Cập nhật giỏ hàng · {thành tiền}") | Enabled; **Disabled** when sold out or any required choice missing | Always |

**Interactions and behaviors**

- On open, refetch the current product and move focus to the sheet title (section 8.3). For an AI suggestion, restore the validated size, temperature, sugar and ice selection. In edit mode, restore available line options and flag those that can no longer be selected. Otherwise apply product defaults.
- Changing size, toppings or quantity recalculates the footer total instantly: (size price + toppings) × quantity (BR-02). The number cross-fades in 120 ms and the change is announced politely (`aria-live`).
- Switching temperature from "Lạnh" to "Nóng" hides the ice selector and clears its value; switching back restores the default ice level.
- **Add or update**. Merge lines with the same product, size, sugar, ice, temperature, topping set and note, then enforce 10 cups per merged line and 20 per cart. If the change exceeds a limit, keep the cart intact and show MSG-06 or MSG-07. On success, close the sheet and show "Đã thêm vào giỏ" or "Đã cập nhật giỏ hàng".
- **Close**: close button, scrim click, ESC key, or swipe down (drag more than 80 px or fast flick) on mobile. Browser back also closes. Selections are discarded without confirmation.
- Sold-out products keep options read-only and show MSG-02. If the product, category or selected configuration is no longer sold, show MSG-23 and prompt the customer to edit or choose another item.

**Form validation**

| Field | Rule | Error / helper text |
|---|---|---|
| Size | Required, must be one of the product sizes | "Vui lòng chọn size." |
| Temperature | Required when the product is "Cả hai" | "Vui lòng chọn nóng hoặc lạnh." |
| Sugar | Required when levels exist | "Vui lòng chọn mức đường." |
| Ice | Required when visible | "Vui lòng chọn mức đá." |
| Topping | Optional; sold-out toppings cannot be selected | – |
| Note | Optional, maximum 100 characters | "Ghi chú tối đa 100 ký tự." |
| Quantity | Integer 1–10 after merging, maximum 20 cups per cart (BR-10) | MSG-06 or MSG-07 |
| Cart total | Total cups in cart after adding ≤ 20 | "Mỗi đơn tối đa 20 ly. Vui lòng bớt {n} ly." (MSG-07) |

Defaults are preselected so a customer can add a drink in two taps.

**Empty state:** not applicable. A product with no allowed toppings simply omits E10.

**Loading state:** the sheet opens immediately from list data. When opened by deep link before the menu is loaded, the sheet shows skeletons for image, title and chips (GP-01).

**Error state:** if the product no longer exists or is hidden (deep link, stale list), the sheet closes and a warning toast "Món này không còn được bán." appears (MSG-02 variant). Offline: GP-05 banner at the top of the sheet and E14 remains enabled because adding to the local cart needs no network.

**Responsive:** mobile bottom sheet full width; tablet and desktop modal 560 px wide with options in a single column; image height 200 px (mobile) and 240 px (modal).

---

### SCR-03 — AI suggestion panel

| Field | Value |
|---|---|
| Screen ID and name | SCR-03 AI suggestion panel |
| Route | `/?suggest=1` (overlay on SCR-01) |
| Purpose | Show up to 3 menu drinks that match the customer's natural-language request, with a short reason and a one-tap way to add them |
| Actors | Customer |
| Related UC | UC-02, UC-03 |

**Layout**

- **Mobile**: full-height bottom sheet (CMP-16). **Tablet and desktop**: right drawer 440 px (CMP-17).
- Sections: header (title, close), request area (textarea and button), result area (changes by state), footer link "Xem toàn bộ menu".

**UI elements**

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | Title | H2 with `Sparkles` | "Gợi ý đồ uống" | – | Always |
| E02 | Close button | Icon button `X` | Closes panel and cancels any in-flight request | Enabled | Always |
| E03 | Request textarea | CMP-04 | Prefilled from SCR-01; counter "n/300" and helper "Vui lòng bỏ tên và thông tin liên hệ khỏi mô tả." | Enabled; read-only while loading | Always |
| E04 | Example chips | Chips (CMP-08) | "Ít ngọt, không cà phê", "Dưới 40.000đ", "Trà trái cây lạnh" (GS-02). Tapping fills the textarea | Enabled | Initial state only (no request sent yet) |
| E05 | Submit button | Button primary md | "Gợi ý" | Disabled when text invalid, while loading, or during rate-limit countdown | Always |
| E06 | Loading indicator | Spinner + text + 3 skeleton cards | "Đang tìm món phù hợp…" | – | While waiting for the response |
| E07 | Suggestion card (up to 3) | CMP-11 variant | Product image, name, size, temperature, sugar/ice where applicable, price of that selection, one short reason, button "Chọn món" | Opening the option sheet revalidates the selection | Success state |
| E08 | Empty result message | CMP-25 | MSG-11 when no candidate matches, MSG-25 when the menu has no eligible candidate | – | Empty state |
| E09 | Error message | Inline alert (error) | MSG-12 text | – | AI error or timeout |
| E10 | Input guidance | Inline alert (info) | MSG-14 for unrelated input. MSG-24 when the input needs rephrasing. Allergy or dietary needs: "Gợi ý không hỗ trợ yêu cầu dị ứng hoặc kiêng cữ. Vui lòng hỏi cửa hàng." Toppings: "Bạn có thể tự chọn topping khi chọn món." | – | Server response for the applicable input |
| E11 | Rate-limit message | Inline alert (warning) | MSG-13 text with live countdown "Vui lòng thử lại sau {n} giây" | – | Rate limited |
| E12 | "Xem menu" button | Button secondary | "Xem menu" closes the panel | Enabled | No-match, no candidates, unsupported needs and error; footer link in success |

**Interactions and behaviors**

- On open with text from SCR-01 the request is sent automatically; otherwise the textarea is focused with example chips shown.
- Submit shows loading with an **8-second end-to-end** budget from the gesture to a visible result or fallback. Dismissal cancels the client request or discards its result. The server limits upstream work to the same budget (AI-07).
- **Chọn món** opens SCR-02 with the exact validated configuration. The cart changes only after the customer chooses **Thêm vào giỏ**. Escape closes only the top overlay.
- Results and messages are announced to screen readers (`aria-live="polite"`).
- Ctrl/Cmd + Enter submits from the textarea. Plain Enter inserts a new line (touch keyboards cannot submit with Enter reliably).
- Display validated product data and the reason supplied through the server. With mixed valid and invalid recommendations, render the valid ones. With only unusable output and eligible candidates, show MSG-12. With an allergy/dietary request, show guidance without suggestions. Toppings are chosen separately in the option sheet (AI-05, AI-08).

**Form validation**

| Field | Rule | Error text |
|---|---|---|
| Description | Required after trim; 1 to 300 characters | "Vui lòng nhập mô tả đồ uống bạn muốn." / "Mô tả tối đa 300 ký tự." |

**Empty state:** show MSG-25 when there are no eligible menu items; the provider is not called. If eligible items exist but none match, show MSG-11 with the hardest constraint and actions "Chỉnh yêu cầu" and "Xem menu".

**Loading state:** E06. The textarea stays visible but read-only.

**Error state:** AI failure or timeout shows E09 "Gợi ý tự động đang tạm gián đoạn. Bạn vẫn có thể xem menu và đặt hàng bình thường." with **"Xem menu"** (primary) and "Thử lại" (secondary, GS-02). Network error: GP-05. Cart, menu and ordering are unaffected (X-10).

**Responsive:** mobile full-height sheet with sticky "Xem menu" footer; tablet and desktop 440 px drawer on the right; result cards are single column in all sizes.

---

### SCR-04 — Cart

| Field | Value |
|---|---|
| Screen ID and name | SCR-04 Cart |
| Route | `/cart` |
| Purpose | Review, change and remove items before ordering; see price and availability issues early |
| Actors | Customer |
| Related UC | UC-04 |

**Layout**

- **Header** with back arrow (to previous page or `/`) and title "Giỏ hàng ({n} ly)"; step indicator (desktop and tablet) or "Bước 1/2" (mobile).
- **Main**: list of cart lines (CMP-13). **Summary card** with subtotal and CTA.
- **Desktop**: two columns, lines (8 of 12 columns) and sticky summary (4 columns). **Mobile**: single column with sticky bottom bar (total and CTA).

**UI elements**

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | Page title and cup count | H1 | "Giỏ hàng ({n} ly)" | – | Always |
| E02 | Store-closed banner | Inline alert (warning) | MSG-01 from Business Flows | – | Outside opening hours |
| E03 | Cart expired notice | Inline alert (info), dismissible | "Giỏ hàng đã hết hạn và được làm trống." | – | After auto-clear (BF-03-E5) |
| E04 | Refresh warning | Inline alert (warning) | "Không thể cập nhật giá mới nhất. Giá sẽ được kiểm tra lại khi đặt hàng." | – | Price refresh failed (BF-03-E6) |
| E05 | Cart line | CMP-13 | Thumbnail 64 px, name, option summary "Size M · 30% đường · Ít đá · Trân châu", note (italic), unit price, quantity stepper, line total | Normal / **unavailable** / **price changed** | One per line |
| E06 | Unavailable message | Inline error in line | MSG-02 for sold out. MSG-23 for hidden, unlinked or invalid configurations | – | A line cannot be purchased |
| E07 | Edit link | Tertiary button `Pencil` | "Sửa" opens SCR-02 in edit mode | Enabled | Every line |
| E08 | Remove button | Icon button `Trash2`, `aria-label="Xóa {tên món}"` | Removes the line with undo toast | Enabled | Every line |
| E09 | Summary card | Card | "Tạm tính" amount, "Tổng số ly: {n}/20", pickup note "Nhận tại quầy: {địa chỉ}", payment note "Thanh toán tiền mặt khi nhận đồ" | – | Cart not empty |
| E10 | Continue button | Button primary lg | "Tiếp tục" → `/checkout` | **Disabled** when the cart is empty, any line is unavailable, total cups exceed 20, or the store is closed; reason shown in text above the button | Cart not empty |
| E11 | Continue shopping link | Tertiary button | "Thêm món khác" → `/` | Enabled | Cart not empty |
| E12 | Empty cart | CMP-25 | See Empty state | – | Cart empty |

**Interactions and behaviors**

- On open, prices and availability are refreshed from the server (GB-05). Price skeletons appear for 300 ms or more only.
- Quantity stepper: `+` and `−` change the quantity (1 to 10); the line total and subtotal update immediately; `−` is disabled at 1; deleting is only through E08.
- **Remove and undo**. Show "Đã xóa {tên món}." with "Hoàn tác" for 5 s. Restore the previous position when eligible. Apply current configuration and quantity limits before restoring (GS-03).
- **Edit** opens SCR-02. Saving merges equivalent lines. A change that would exceed 10 cups per merged line or 20 cups in total is rejected and the previous cart stays visible.
- Mark unavailable lines as they are discovered and show the reason above the disabled "Tiếp tục" control. Provide an enabled "Xem món cần sửa" link to focus the first affected line. An unavailable line can still be edited or removed.
- Price-changed lines show the old price struck through, the new price in warning text, and badge "Giá đã thay đổi"; the customer is also asked to confirm at checkout (SCR-05).

**Form validation**

| Field | Rule | Error text |
|---|---|---|
| Line quantity | 1 to 10 per merged configuration | MSG-06 |
| Cart total quantity | ≤ 20 cups | "Mỗi đơn tối đa 20 ly. Vui lòng bớt {n} ly." |

**Empty state:** `ShoppingBag` illustration, title "Giỏ hàng trống", text "Hãy chọn vài món đồ uống ngon nhé.", button "Xem menu".

**Loading state:** lines render from local storage immediately; price and availability areas show shimmer placeholders while refreshing. The page is usable during the refresh.

**Error state:** E04 for refresh failure; GP-05 when offline (all editing still works locally). A corrupted or expired cart is cleared with E03.

**Responsive:** mobile single column, thumbnails 64 px, summary becomes a sticky bottom bar with total and "Tiếp tục"; tablet single column with inline summary under the list and sticky CTA; desktop two columns with sticky summary card.

---

### SCR-05 — Checkout

| Field | Value |
|---|---|
| Screen ID and name | SCR-05 Checkout |
| Route | `/checkout` |
| Purpose | Collect the customer's name and phone, show pickup and payment information, and place the order |
| Actors | Customer |
| Related UC | UC-05 |

**Layout**

- Header with back arrow ("Giỏ hàng"), title "Đặt hàng", step indicator or "Bước 2/2".
- **Left column (desktop)**: contact form, pickup card, payment card. **Right column**: order summary and CTA. Mobile: stacked, with the CTA in a sticky bottom bar.

**UI elements**

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | Page error summary | Inline alert (error) | All lines the server rejects with MSG-02 or MSG-23. "Sửa giỏ hàng" opens SCR-04 | – | BF-04-E4/E5 |
| E02 | Store-closed banner | Inline alert (warning) | MSG-01 | – | Outside opening hours or server closed rejection |
| E03 | Full name | Text input (CMP-03), `autocomplete="name"` | Label "Họ và tên", placeholder "Nguyễn Văn A" | Enabled | Always |
| E04 | Phone number | Tel input, `inputmode="tel"`, `autocomplete="tel"` | Label "Số điện thoại", placeholder "0901 234 567", helper "Dùng để tra cứu đơn của bạn" | Enabled | Always |
| E05 | Order note | Textarea | Label "Ghi chú cho cửa hàng (không bắt buộc)", counter "0/200" | Enabled | Always |
| E06 | Pickup card | Read-only card | "Nhận tại quầy", store address and phone, "Lấy sớm nhất có thể", current hours and the latest pickup time for the offer | – | Always |
| E07 | Payment card | Read-only card | "Thanh toán tiền mặt tại quầy khi nhận đồ" (`Banknote`) | – | Always |
| E08 | Order summary | Collapsible card | Each line (name, options, quantity, line total), cups "{n} ly", total "Tổng cộng" | Expanded on desktop, collapsed on mobile with total visible | Always |
| E09 | Place order button | Button primary lg | "Đặt hàng · {tổng tiền}" | Disabled when offline, unavailable, closed or submitting. A pending attempt with an unknown result has a separate retry action | Always |
| E10 | Price-change dialog | Modal (CMP-15, alert) | "Giá đã thay đổi", changed size and topping prices per line, old and new line amounts, "Tổng tiền mới: {tổng}". Include component changes even if the total stays the same. Actions "Xác nhận giá mới" and "Quay lại giỏ hàng" | – | BF-04-A1, MSG-03 |
| E11 | Contact-use note | Caption | "Cửa hàng dùng số điện thoại này để tra cứu đơn và liên hệ khi cần." | – | Always |
| E12 | Unknown submission result | Inline alert and action | "Chưa xác định đơn đã được đặt. Thử lại để kiểm tra." and "Thử lại lần đặt này" | Enabled when back online | A write may have reached the server, but no definitive response was received |

**Interactions and behaviors**

- Submit with a fresh key for the new attempt, lock the submitted payload and navigate to SCR-06 only after confirmed success. When the outcome is unknown, keep the cart and retry the same canonical payload with its original key. This retry remains available after closing. Reconcile the pending attempt before offering a fresh submission. MSG-22 signals a key/payload conflict and never displays details of a previous order. Keep the pending key and submitted payload in memory for reconciliation while this checkout remains open. The service contract for recovering an interrupted checkout after a full reload is a TDS decision (QS-08).
- **Confirm revised prices** submits the exact displayed quote with a fresh key after a definitive quote-change response. Revalidate the order before committing. Repeat the dialog if prices changed again. Returning to the cart preserves selections.
- Unavailable items: E01 appears and the offending lines are marked in E08; "Sửa giỏ hàng" navigates to SCR-04.
- On blur, accept both leading 0 and +84 and display the familiar local format. Use the canonical number for server comparison. Keep the raw phone out of URLs and client storage.
- If the cart is empty or expired when the page loads, redirect to `/cart`.

**Form validation**

| Field | Rule | Timing | Error text |
|---|---|---|---|
| Full name | Required; 2 to 50 characters after trimming | On blur, then on change | "Vui lòng nhập tên từ 2 đến 50 ký tự." (MSG-05) |
| Phone | Required; Vietnamese 10 digits starting with 0 after normalization (+84 accepted) | On blur, then on change | "Số điện thoại chưa đúng. Vui lòng nhập số 10 chữ số bắt đầu bằng 0." (MSG-04) |
| Order note | Optional; maximum 200 characters | On change | "Ghi chú tối đa 200 ký tự." |
| Cart | At most 10 cups per merged configuration and 20 per order | Server on submit | MSG-06, MSG-07 |
| Active orders | At most 3 orders in NEW, CONFIRMED, PREPARING or READY per normalized phone | Server on submit | MSG-08 |

On submit with errors, focus moves to the first invalid field and its message is announced.

**Empty state:** not applicable (empty cart redirects to SCR-04).

**Loading state:** page renders from the local cart; summary prices refresh with shimmer (GP-01). Submit uses GP-02.

**Error state:** Keep the form and cart for field errors, closure, rate limits and other definitive failures. For an ambiguous network failure use E12 after connectivity returns. GP-05 prevents submitting new writes while offline.

**Responsive:** mobile single column with sticky bottom CTA showing the total; tablet single column; desktop two columns (form 7, summary 5, sticky).

---

### SCR-06 — Order confirmation

| Field | Value |
|---|---|
| Screen ID and name | SCR-06 Order confirmation |
| Route | `/order/success` (temporary, non-contact summary available in this tab) |
| Purpose | Confirm the order, show the order code prominently, explain counter payment and pickup |
| Actors | Customer |
| Related UC | UC-05 |

**Layout:** centered card (max 480 px) on `--color-bg`; public header and footer. Sections: success icon and title, order code block, instructions, order summary, actions.

**UI elements**

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | Success icon and title | `CheckCircle2` 48 px, Display text | "Đặt hàng thành công!" | – | Always |
| E02 | Order code | Display text | `DH-XXXXXX`, large, tabular numerals | – | Always |
| E03 | Copy code button | Button secondary sm with `Copy` | "Sao chép mã" → toast "Đã sao chép mã đơn." | Enabled | Always |
| E04 | Instruction card | Inline alert (info) | "Đến quầy, đọc mã đơn và thanh toán tiền mặt khi nhận đồ." Show the latest counter handoff time for an active order and a reminder to retain the code | – | Always |
| E05 | Order summary | Card | Lines, cup count, total, store name, pickup address, phone and saved handoff limit. A restored tab summary omits customer contact and notes | – | Always |
| E06 | Track button | Button primary lg | "Theo dõi đơn hàng" opens SCR-07 with only the order code prefilled | Enabled | Always |
| E07 | Back to menu | Button tertiary | "Quay lại thực đơn" → `/` | Enabled | Always |

**Interactions and behaviors:** announce "Đặt hàng thành công. Mã đơn {code}." on arrival. Copy the code with a select-text fallback. Tracking requires verifying the code and phone through SCR-07.

**Form validation:** not applicable.

**Empty state:** if the order data is missing (new tab, cleared storage), redirect to `/track` with the code prefilled when it is known.

**Loading state:** none (data is local).

**Error state:** none expected; if the clipboard fails, toast "Không thể sao chép. Hãy chọn và sao chép mã thủ công."

**Responsive:** card is full width minus margins on mobile, max 480 px centered on larger screens; buttons are full width on mobile.

---

## B. Track and Cancel

### SCR-07 — Track order

| Field | Value |
|---|---|
| Screen ID and name | SCR-07 Track order |
| Route | `/track` (optional `?code=DH-XXXXXX`) |
| Purpose | Let the customer look up an order by code and phone number |
| Actors | Customer |
| Related UC | UC-06 |

**Layout:** public header, centered form card (max 480 px), explanatory text, footer.

**UI elements**

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | Title and intro | H1 + Body M | "Tra cứu đơn hàng", "Nhập mã đơn và số điện thoại bạn đã dùng khi đặt." | – | Always |
| E02 | Order code | Text input, uppercase transform, `autocapitalize="characters"` | Label "Mã đơn", placeholder "DH-ABC234" | Enabled | Always |
| E03 | Phone | Tel input | Label "Số điện thoại", placeholder "0901 234 567" | Enabled | Always |
| E04 | Search button | Button primary lg | "Tra cứu" | Enabled; loading | Always |
| E05 | Result alert | Inline alert (error) | MSG-09: "Không tìm thấy đơn. Vui lòng kiểm tra mã đơn và số điện thoại." | – | When lookup fails |
| E06 | Help text | Caption | "Mã đơn hiển thị ngay sau khi đặt hàng thành công." | – | Always |

**Interactions and behaviors:** trim and uppercase the code. Accept the `DH-` prefix or insert it for a six-character pasted code. Verify both values with the server. On success, the server establishes a session scoped to this order and the app opens SCR-08. Clear the phone from form memory after navigation. Use MSG-09 for either credential mismatch and a separate quota for verification (FR-06).

**Form validation**

| Field | Rule | Error text |
|---|---|---|
| Order code | Required; 6 characters after the `DH-` prefix from letters A to Z (without I and O) and digits 2 to 9 | "Mã đơn chưa đúng định dạng. Ví dụ: DH-ABC234." |
| Phone | Required; Vietnamese 10 digits starting with 0 (+84 accepted) | "Số điện thoại chưa đúng. Vui lòng nhập số 10 chữ số bắt đầu bằng 0." |

**Empty state:** not applicable.

**Loading state:** button shows spinner and "Đang tra cứu…" (GP-02).

**Error state:** E05 for not found; "Bạn thao tác quá nhanh. Vui lòng thử lại sau ít phút." (MSG-20, GP-08) when rate limited; GP-04 and GP-05 for other failures.

**Responsive:** single centered column on all sizes, full-width fields on mobile.

---

### SCR-08 — Order status

| Field | Value |
|---|---|
| Screen ID and name | SCR-08 Order status |
| Route | `/track/:code` |
| Purpose | Show live status, items, payment state and pickup info for one order; allow cancelling while the order is New |
| Actors | Customer (with a verified code and phone) |
| Related UC | UC-06, UC-07 |

**Layout:** header; status banner; progress tracker; two blocks on desktop (left: tracker and items, right: payment, store contact and actions); stacked on mobile.

**UI elements**

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | Order code and copy | H1 + icon button | `DH-XXXXXX`, copy button | Enabled | Always |
| E02 | Status banner | Inline alert with status badge | Message per status, for example NEW: "Đơn đang chờ cửa hàng xác nhận." CONFIRMED: "Cửa hàng đã xác nhận đơn." PREPARING: "Đơn của bạn đang được pha chế." **READY** unpaid: "Đơn của bạn đã sẵn sàng, vui lòng đến quầy và đọc mã đơn." READY paid: "Cửa hàng đã ghi nhận thanh toán cho đơn này." (success color, `BellRing`) COMPLETED: "Đơn đã hoàn thành. Cảm ơn bạn!" CANCELLED: "Đơn đã bị hủy." | – | Always |
| E03 | Progress tracker | CMP-24 | Mới → Đã xác nhận → Đang pha chế → Sẵn sàng nhận → Hoàn thành with timestamps | Done/current/upcoming | Hidden when the order is cancelled |
| E04 | Cancelled panel | Card (error tone) | "Đơn đã hủy lúc {thời gian}" and the public reason when present. For store reason `OTHER`, show "Cửa hàng đã hủy đơn". Exclude the store's internal note | – | When cancelled |
| E05 | Item list | List | Each line: quantity × name, option summary, note, line total | – | Always |
| E06 | Total and payment | Card | "Tổng cộng", payment badge "Chưa thanh toán" / "Đã thanh toán", text "Thanh toán tiền mặt tại quầy khi nhận đồ" | – | Always |
| E07 | Store contact | Card | Name, address, phone via "Gọi cửa hàng", saved counter handoff limit. When Ready and unpaid, also show the earliest time the store may cancel for no-show, separately from the handoff limit | Enabled | Always |
| E08 | Cancel button | Button danger-outline | "Hủy đơn" | Enabled | Only if New and a verified session is valid for this order |
| E09 | Contact-to-cancel note | Inline alert (info) | MSG-10: "Đơn đã được cửa hàng xác nhận nên không thể tự hủy. Vui lòng liên hệ cửa hàng qua {SĐT cửa hàng}." + "Gọi cửa hàng" | – | Status Confirmed, Preparing or Ready |
| E10 | Last updated | Caption with `RefreshCw` | "Cập nhật lúc {HH:mm:ss}" | – | While order is not final |
| E11 | Cancel dialog | Modal (CMP-15, confirm) | Title "Hủy đơn hàng?", text "Bạn chắc chắn muốn hủy đơn {code}?", optional textarea "Lý do (không bắt buộc)" 0/200, buttons "Giữ đơn" (secondary) and "Hủy đơn" (danger) | – | When E08 is pressed |

**Interactions and behaviors**

- Poll every **12 seconds** in the foreground while the order is active. Refresh on returning to the page and stop automatic refresh at a final status. Poll using the order-scoped session with its separate quota. The end-to-end demo target is 15 seconds from a saved change (G09). Announce status changes politely.
- When the status becomes **Ready** the banner animates once (fade and slide, 200 ms) and the document title becomes "Đơn sẵn sàng – DrinkHub".
- **Cancel flow**. E08 opens E11. Confirm once using the valid session for this order. If staff already confirmed the order, show MSG-10 and refresh. For expired or mismatched sessions, clear the protected view and request verification again with MSG-26.
- Copy button behaves like SCR-06.

**Form validation (cancel dialog)**

| Field | Rule | Error text |
|---|---|---|
| Reason | Optional; maximum 200 characters | "Lý do tối đa 200 ký tự." |

**Empty state:** not applicable (an order always has lines).

**Loading state:** skeleton for banner, tracker and list (GP-01).

**Error state:** missing, expired or invalid session returns to SCR-07 with MSG-26 and only the code prefilled. Credential verification errors use MSG-09 on SCR-07. Network failure keeps the latest authorized data, shows its timestamp, and disables cancellation until connectivity returns.

**Responsive:** mobile vertical tracker and stacked cards; tablet horizontal tracker; desktop two columns (tracker and items on the left 8, payment, contact and actions on the right 4).

---

## C. Common Screens

### SCR-09 — Error pages (404, 403, 500)

| Field | Value |
|---|---|
| Screen ID and name | SCR-09 Error pages |
| Route | `*` (404), shown in place for 403 and 500 |
| Purpose | Explain a missing page, missing permission or unexpected failure and give a clear way out |
| Actors | Any user |
| Related UC | – |

**Layout:** centered state (CMP-25) inside the layout of the area (public or admin); no data panels.

**UI elements**

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | Illustration | SVG ≤ 160 px | Line illustration of a cup | – | Always |
| E02 | Title | H1 | 404: "Không tìm thấy trang". 403: "Bạn không có quyền truy cập". 500: "Đã có lỗi xảy ra" | – | Per variant |
| E03 | Description | Body M | 404: "Trang bạn tìm không tồn tại hoặc đã được chuyển." 403: "Chức năng này chỉ dành cho chủ cửa hàng." (MSG-19) 500: "Vui lòng thử lại sau ít phút." | – | Per variant |
| E04 | Primary action | Button | Public: "Về trang chủ". Admin: "Về đơn hàng" (`/admin/orders`) | Enabled | Always |
| E05 | Secondary action | Button | 500: "Thử lại" (reload) | Enabled | 500 only |

**Interactions and behaviors:** the title receives focus on render; the page sets the HTTP-equivalent document title ("404 – DrinkHub"). **Validation, empty, loading:** not applicable. **Error state:** this screen is the error state. **Responsive:** same layout on all sizes with full-width buttons on mobile.

---

### SCR-10 — Staff login

| Field | Value |
|---|---|
| Screen ID and name | SCR-10 Staff login |
| Route | `/admin/login` (optional `?next={route}`) |
| Purpose | Authenticate Staff and Admin to enter the Internal Portal |
| Actors | Staff, Admin (not yet authenticated) |
| Related UC | UC-08 |

**Layout:** auth layout; centered card (max 400 px) with logo, title, form.

**UI elements**

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | Logo and title | Image/text + H1 | "DrinkHub", "Đăng nhập quản lý" | – | Always |
| E02 | Session notice | Inline alert (info) | "Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại." | – | When redirected after expiry |
| E03 | Error alert | Inline alert (error), `role="alert"` | MSG-18: "Tên đăng nhập hoặc mật khẩu không đúng." or MSG-20 lockout text | – | After a failed attempt |
| E04 | Username | Text input, `autocomplete="username"`, `autocapitalize="none"` | Label "Tên đăng nhập" | Enabled | Always |
| E05 | Password | Password input with show/hide toggle (`Eye`/`EyeOff`, `aria-label="Hiện mật khẩu"`), `autocomplete="current-password"` | Label "Mật khẩu" | Enabled | Always |
| E06 | Login button | Button primary lg | "Đăng nhập" | Enabled; loading; disabled during lockout | Always |
| E07 | Help text | Caption | "Quên mật khẩu? Vui lòng liên hệ chủ cửa hàng." | – | Always |

**Interactions and behaviors:** Enter submits. A temporary-password session opens SCR-20 before any internal screen. Otherwise route to a known allowed `next` or `/admin/orders`. Use MSG-20 for lockout and MSG-18 for invalid credentials without identifying the wrong field. Leave the form available for correcting input.

**Form validation**

| Field | Rule | Error text |
|---|---|---|
| Username | Required (format is not validated on the client to avoid hints) | "Vui lòng nhập tên đăng nhập." |
| Password | Required | "Vui lòng nhập mật khẩu." |

**Empty state:** not applicable. **Loading state:** GP-02 on the login button ("Đang đăng nhập…"). **Error state:** E03 and GP-05. An existing full session goes to the Orders screen. A restricted session goes to SCR-20.

**Responsive:** the card is full width with 16 px margins on mobile and centered on larger screens.

---

## D. Order Handling

### SCR-11 — Orders

| Field | Value |
|---|---|
| Screen ID and name | SCR-11 Orders |
| Route | `/admin/orders` (optional `?status=`, `?q=`, `?tab=`) |
| Purpose | Work queue for the counter: see new and in-progress orders, find an order, and advance its status quickly |
| Actors | Staff, Admin |
| Related UC | UC-10, UC-11 (quick actions) |

**Layout:** Admin layout. Content: page title with live-status line, search field, tabs, status chips, then **data table** (desktop) or **order cards** (mobile and tablet). Order detail opens as a drawer (SCR-12).

**UI elements**

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | Page title and live status | H1 + caption | "Đơn hàng", "Cập nhật {n} giây trước" with refresh button (`RefreshCw`) | Enabled | Always |
| E02 | Connection banner | Inline alert (warning) | "Mất kết nối, dữ liệu có thể cũ." (BF-07-E2) | – | When refresh fails |
| E03 | Search input | Text input with `Search` icon | Placeholder "Tìm theo mã đơn hoặc số điện thoại" (GB-03) | Enabled | Always |
| E04 | Tabs | CMP-26 | "Đang xử lý" (default), "Hoàn thành", "Đã hủy" | Selected | Always |
| E05 | Status filter chips | CMP-08 | "Tất cả ({n})", "Mới ({n})", "Đã xác nhận ({n})", "Đang pha chế ({n})", "Sẵn sàng ({n})" | Selected | Only on tab "Đang xử lý" |
| E06 | Orders table | CMP-14 | Columns: Mã đơn, Giờ đặt (relative and absolute), Khách (name, phone), Số ly, Tổng tiền, Thanh toán (badge), Trạng thái (badge), Thao tác | Row hover, row selected | Desktop (≥ 1024 px) |
| E07 | Order card | CMP-12 | Code, status badge, time, customer, cups, total, payment badge, quick action | New order highlighted | Mobile and tablet |
| E08 | Quick action button | Button primary sm | Mới → "Xác nhận", Đã xác nhận → "Bắt đầu pha chế", Đang pha chế → "Sẵn sàng nhận". Ready and unpaid → "Thu tiền" opens SCR-12. Ready and paid → "Hoàn thành" opens SCR-12 | Disabled offline, on stale reads or while submitting | Active orders |
| E09 | Pagination | CMP-29 | 20 orders per page | – | Tabs "Hoàn thành" and "Đã hủy" with more than 20 orders (GS-04) |
| E10 | Empty state | CMP-25 | See Empty state | – | No orders match |

**Interactions and behaviors**

- Poll every **8 seconds** in the foreground and refresh immediately on return. Keep scroll position. The demo target is to show an order within 10 seconds from a successful save (G09). Highlight new orders and show their count in the tab title (GS-05).
- Sort order for "Đang xử lý": **oldest first**. "Hoàn thành" and "Đã hủy": newest first.
- Click or tap a row/card opens SCR-12 (route `/admin/orders/{id}`) as a drawer on desktop and as a full page on mobile.
- **Quick action**: sends the status change with the button in loading state; on success the row updates (badge change, 200 ms background flash) and a toast confirms "Đơn {code} đã chuyển sang {trạng thái}." If the status changed elsewhere, toast "Đơn vừa được người khác cập nhật. Danh sách đã được làm mới." (MSG-15) and the list refreshes.
- Search is applied after 300 ms of idle typing, matches code (case-insensitive) or phone (digits only, normalized), and searches across all tabs.
- Hover shows row highlight; focus shows ring; Enter on a focused row opens the detail.

**Form validation:** search accepts any text up to 30 characters; no error state beyond "Không có đơn phù hợp".

**Empty state:** tab "Đang xử lý": "Chưa có đơn đang xử lý" with text "Đơn mới sẽ xuất hiện ở đây tự động." Tabs "Hoàn thành" or "Đã hủy": "Chưa có đơn nào". With search: "Không tìm thấy đơn phù hợp" and button "Xóa tìm kiếm".

**Loading state:** table with 8 skeleton rows (desktop) or 4 skeleton cards (mobile) (GP-01); later refreshes are silent.

**Error state:** GP-03 with "Thử lại" when the first load fails; E02 when a refresh fails after data is shown (status-changing buttons disabled until the connection returns); GP-07 on session expiry.

**Responsive:** desktop table with sticky header; tablet 2-column card grid; mobile single column cards, chip bar and tabs scroll horizontally, quick action button full width inside each card.

---

### SCR-12 — Order detail

| Field | Value |
|---|---|
| Screen ID and name | SCR-12 Order detail |
| Route | `/admin/orders/:id` |
| Purpose | See everything needed to make the order, then confirm, prepare, collect payment, complete or cancel it |
| Actors | Staff, Admin |
| Related UC | UC-10, UC-11, UC-12, UC-13 |

**Layout:** right **drawer** 480 px over SCR-11 on desktop and tablet (the list stays visible); full-screen page on mobile with back arrow. Structure: header, customer block, items, totals, timeline, sticky **action footer**.

**UI elements**

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | Header | Container | Order code (H1), status badge, payment badge, close button (`X`) or back arrow | Enabled | Always |
| E02 | Customer block | Card | Name, phone as `tel:` link, order note (if any), placed time | – | Always |
| E03 | Item list | List | Each line: **quantity × name** (18 px, bold), size, temperature, sugar, ice, toppings, item note, line total. Notes highlighted with `AlertCircle` | – | Always |
| E04 | Totals | Card | "{n} ly", "Tổng cộng" (Price L), payment line "Chưa thu tiền" or "Đã thu {số tiền} lúc {giờ} bởi {tên}" | – | Always |
| E05 | Timeline | Vertical list | Each status change: from → to, time (dd/MM/yyyy HH:mm), actor ("Khách" or staff name), reason if cancelled | – | Always |
| E06 | Primary action | Button primary lg | Mới → "Xác nhận"; Đã xác nhận → "Bắt đầu pha chế"; Đang pha chế → "Sẵn sàng nhận"; Sẵn sàng nhận and unpaid → "Đã thu tiền"; Sẵn sàng nhận and paid → "Hoàn thành" | Enabled; loading | Order not final |
| E07 | Complete helper | Caption | "Cần ghi nhận đã thu tiền trước khi hoàn thành." (MSG-16) | – | Status Ready and unpaid (the Complete button is shown disabled below the Paid button, or hidden) |
| E08 | Cancel button | Button danger-outline | "Hủy đơn". On a paid active order, show MSG-21 as helper text | Enabled for active unpaid orders | Hidden if paid or final |
| E09 | Payment confirm dialog | Modal (CMP-15, confirm) | "Xác nhận đã thu {tổng tiền} tiền mặt cho đơn {code}?" with "Chưa" and "Đã thu tiền" | Active only for the already collected cash of this order | After the payment action |
| E10 | Cancel dialog | Modal (CMP-15, form) | "Hủy đơn {code}?", reason select and "Ghi chú nội bộ" (required for "Khác"). The customer sees the public reason only | – | After E08 |
| E11 | Conflict message | Toast / inline alert | MSG-15 | – | When the status changed concurrently |

Cancel reasons (GB-07) are "Khách yêu cầu", "Khách không đến nhận", "Hết nguyên liệu", "Đặt nhầm hoặc trùng đơn", and "Khác". Disable "Khách không đến nhận" until Ready and unpaid for at least 30 minutes, with MSG-27 and the eligible time when known.

**Interactions and behaviors**

- The primary action changes the status and updates E01, E04, E05 and E06 in place; the drawer stays open (so the barista can continue with the same order) and a toast confirms. Opening a **final** order (Completed or Cancelled) shows no action footer.
- **Payment step** (UC-12). Confirm the saved amount and order code. The order stays Ready and changes to paid; show "Hoàn thành" and the saved receipt details. If the response is lost, refresh the order before offering another action; a saved receipt resumes at "Hoàn thành". Reconcile entry mistakes outside the app according to PRD §6.3.
- **Completion**: "Hoàn thành" sets the order Completed without extra confirmation, closes the drawer (desktop) or returns to the list (mobile), and the list shows the toast "Đơn {code} đã hoàn thành."
- **Cancel**: E10 requires a reason; the "Hủy đơn" button stays disabled until a reason is chosen (and a note when "Khác" is selected).
- Submit the expected order and payment states with the action. A stale state for either or a concurrent update triggers MSG-15 and a refresh. If a modal becomes invalid after refresh, close it, announce why and move focus to a valid control.
- Refresh this panel every 8 seconds while visible in the foreground. Pause in the background and refresh on return.
- Customer phone `tel:` link lets the staff call the customer from a mobile device.

**Form validation (cancel dialog)**

| Field | Rule | Error text |
|---|---|---|
| Reason | Required | "Vui lòng nhập lý do hủy đơn." (MSG-17) |
| Note | Required when reason is "Khác"; 3 to 200 characters | "Vui lòng ghi rõ lý do (3 đến 200 ký tự)." |

**Empty state:** not applicable.

**Loading state:** skeletons for header, customer block, items and timeline (GP-01); action footer disabled until data loads.

**Error state:** order not found → inline error "Không tìm thấy đơn này" with "Về danh sách"; failed action → error toast and buttons re-enabled; offline → GP-05 and action buttons disabled; GP-07 on session expiry.

**Responsive:** desktop and tablet drawer 480 px with the sticky footer inside; mobile full page, sticky footer with the primary action full width and "Hủy đơn" as a text-style secondary button above it; item text is larger (18 px) for counter use.

---

## E. Menu Administration

### SCR-13 — Availability

| Field | Value |
|---|---|
| Screen ID and name | SCR-13 Availability |
| Route | `/admin/availability` (optional `?tab=toppings`) |
| Purpose | Quickly mark drinks and toppings as in stock or sold out |
| Actors | Staff, Admin |
| Related UC | UC-14 |

**Layout:** Admin layout. Tabs "Món" and "Topping"; filter bar; list of rows with a switch on each.

**UI elements**

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | Page title | H1 | "Tình trạng món" | – | Always |
| E02 | Tabs | CMP-26 | "Món", "Topping" | Selected | Always |
| E03 | Name filter | Text input with `Search` | Placeholder "Lọc theo tên" (client-side, GS-06) | Enabled | Always |
| E04 | Category chips | CMP-08 | "Tất cả" and categories | Selected | Tab "Món" only |
| E05 | Product row | CMP-11 compact | Thumbnail 48 px, name, category, temperature badge, switch "Còn hàng" / "Hết hàng" | Switch on, off, saving | Tab "Món"; visible (not hidden) products only |
| E06 | Topping row | List row | Name, price, switch | Switch on, off, saving | Tab "Topping"; active toppings only |
| E07 | Sold-out summary | Caption | "{n} món đang hết" | – | When at least one item is off |
| E08 | Save status | Live region | "Đã cập nhật {tên}: Hết hàng" | – | After each toggle |

**Interactions and behaviors**

- Toggling a switch is **optimistic**: the state changes at once, a small spinner shows on the switch, and a polite status message confirms ("Đã cập nhật Trà đào: Hết hàng", 3 s). If the request fails, the switch **rolls back** and an error toast "Không thể cập nhật. Vui lòng thử lại." appears (BF-10-E2).
- Sold-out rows are tinted `--color-surface-alt` and sorted to the top within their category when the "Hết hàng" filter chip is on.
- Concurrent toggles by two users: the last write wins and the list shows the current value after the next refresh (BF-10-E1); the list refreshes every 30 seconds and on tab focus.
- A switch is a 44 px row-wide tap target (the whole row toggles only through the switch, not the row, to avoid accidental taps).

**Form validation:** not applicable.

**Empty state:** "Chưa có món nào" (products) or "Chưa có topping nào" (toppings), with the text "Chủ cửa hàng có thể thêm trong mục Thực đơn." (Staff) or the button "Thêm món" / "Thêm topping" (Admin). Filter with no result: "Không có món phù hợp".

**Loading state:** 8 skeleton rows (GP-01).

**Error state:** GP-03 with "Thử lại"; a failed toggle rolls back as above; GP-05 disables the switches while offline.

**Responsive:** mobile single column rows (48 px thumbnails), tabs and chips scroll horizontally; tablet and desktop use a two-column row grid on tablet and a table with columns (Món, Danh mục, Nhiệt độ, Còn hàng) on desktop.

---

### SCR-14 — Categories

| Field | Value |
|---|---|
| Screen ID and name | SCR-14 Categories |
| Route | `/admin/categories` |
| Purpose | Create, order, hide and delete menu categories |
| Actors | Admin |
| Related UC | UC-15 |

**Layout:** Admin layout with breadcrumb "Thực đơn > Danh mục"; toolbar with primary button; table (desktop) or list (mobile).

**UI elements**

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | Breadcrumb and title | CMP-30 + H1 | "Thực đơn / Danh mục" | – | Always |
| E02 | Add button | Button primary md with `Plus` | "Thêm danh mục" | Enabled | Always |
| E03 | Categories table | CMP-14 | Columns: Thứ tự (with `ArrowUp`/`ArrowDown` buttons), Tên danh mục, Số món, Hiển thị (switch), Thao tác | Row hover | Always |
| E04 | Move up/down | Icon buttons | `aria-label="Di chuyển {tên} lên"` / `xuống` | **Disabled** at first/last row | Each row |
| E05 | Visibility switch | CMP-07 | "Hiển thị" / "Đang ẩn" | Saving | Each row |
| E06 | Edit button | Icon button `Pencil` | Opens form modal | Enabled | Each row |
| E07 | Delete button | Icon button `Trash2` | Opens confirm dialog | **Disabled** with tooltip "Danh mục đang có món. Hãy ẩn danh mục hoặc chuyển món sang danh mục khác." when the category has products (GU-05) | Each row |
| E08 | Category form modal | CMP-15 (form) | Fields: Tên danh mục, Thứ tự hiển thị, Hiển thị (switch); buttons "Hủy", "Lưu" | – | Add or edit |
| E09 | Delete confirm dialog | CMP-15 (confirm) | "Xóa danh mục {tên}?", "Hành động này không thể hoàn tác.", buttons "Hủy", "Xóa" (danger) | – | After E07 |

**Interactions and behaviors:** moving a row swaps its `display_order` with the neighbour and re-sorts in place (200 ms), with undo-free confirmation toast; the visibility switch hides the category and all its products from the customer menu immediately (an info line in the row reads "Ẩn cả {n} món"); form opens as a modal on desktop and a bottom sheet on mobile; successful save closes the form and shows toast "Đã lưu danh mục."

**Form validation**

| Field | Rule | Error text |
|---|---|---|
| Tên danh mục | Required; 2 to 40 characters; unique (case-insensitive) | "Vui lòng nhập tên từ 2 đến 40 ký tự." / "Tên danh mục đã tồn tại." |
| Thứ tự hiển thị | Integer ≥ 0 | "Thứ tự phải là số nguyên không âm." |

**Empty state:** "Chưa có danh mục nào" with text "Tạo danh mục đầu tiên để bắt đầu xây dựng thực đơn." and button "Thêm danh mục".

**Loading state:** 5 skeleton rows (GP-01); saving uses GP-02 inside the modal.

**Error state:** GP-03; save errors via GP-04 (duplicate name appears under the field); deleting a category that has products is blocked in the UI and by the server (error toast "Danh mục đang có món, không thể xóa."); GP-07.

**Responsive:** desktop table; mobile card list where each card shows name, product count, switch and a kebab menu (CMP-18) containing "Sửa", "Lên", "Xuống", "Xóa".

---

### SCR-15 — Products

| Field | Value |
|---|---|
| Screen ID and name | SCR-15 Products |
| Route | `/admin/products` (optional `?q=`, `?category=`, `?status=`, `?page=`) |
| Purpose | List, find, show/hide and delete drinks; entry point to create or edit |
| Actors | Admin |
| Related UC | UC-16 |

**Layout:** Admin layout, breadcrumb "Thực đơn > Món", toolbar (search, filters, add), table or cards, pagination.

**UI elements**

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | Breadcrumb and title | CMP-30 + H1 | "Thực đơn / Món" | – | Always |
| E02 | Search | Text input | Placeholder "Tìm theo tên món" | Enabled | Always |
| E03 | Category filter | Select | "Tất cả danh mục" and categories | Enabled | Always |
| E04 | Status filter | Select | "Tất cả", "Đang hiển thị", "Đang ẩn", "Hết hàng" | Enabled | Always |
| E05 | Add product | Button primary md | "Thêm món" → `/admin/products/new` | Enabled | Always |
| E06 | Products table | CMP-14 | Columns: Ảnh (48 px), Tên món, Danh mục, Size và giá ("S 35.000đ · M 40.000đ"), Nhiệt độ, Còn hàng (badge), Hiển thị (switch), Thao tác | Row hover | Desktop |
| E07 | Product card (list) | Card | Same data stacked, kebab menu | – | Mobile and tablet |
| E08 | AI attribute warning | Icon `AlertTriangle` with tooltip | "Thiếu thuộc tính cho gợi ý AI. Món này sẽ không được gợi ý." | – | When the product lacks AI attributes (FR-15 AC5) |
| E09 | Row actions | Buttons / kebab | "Sửa" (→ SCR-16), "Ẩn"/"Hiện", "Xóa" | Enabled | Each row |
| E10 | Delete confirm dialog | CMP-15 (confirm) | "Xóa món {tên}?", "Hành động này không thể hoàn tác.", buttons "Hủy", "Xóa" (danger) | – | After "Xóa" on a product never ordered |
| E11 | Hide-only dialog | CMP-15 (alert) | "Món {tên} đã có trong đơn hàng nên chỉ có thể ẩn khỏi thực đơn.", buttons "Hủy", "Ẩn món" | – | After "Xóa" on a product that has been ordered (G12) |
| E12 | Pagination | CMP-29 | 20 per page | – | More than 20 products |

**Interactions and behaviors:** search applies after 300 ms idle and is stored in the URL; the visibility switch hides or shows the product on the customer menu immediately with an optimistic update and rollback on failure; "Xóa" either deletes (E10) or offers hiding (E11) depending on the server's answer (UC-16 A3, A4); clicking a row opens the edit form; hovering the thumbnail enlarges it in a tooltip-sized preview (desktop only).

**Form validation:** search up to 50 characters.

**Empty state:** no products: "Chưa có món nào" with "Thêm món đầu tiên cho thực đơn." and button "Thêm món"; filters with no result: "Không tìm thấy món phù hợp" and "Xóa bộ lọc".

**Loading state:** 8 skeleton rows (GP-01).

**Error state:** GP-03; failed toggle rolls back with toast; delete failure shows toast "Không thể xóa món. Vui lòng thử lại."; GP-07.

**Responsive:** desktop table; tablet 2-column cards; mobile single column cards with the actions in a kebab menu; filters collapse into a "Bộ lọc" button opening a bottom sheet on mobile.

---

### SCR-16 — Product form

| Field | Value |
|---|---|
| Screen ID and name | SCR-16 Product form |
| Route | `/admin/products/new` and `/admin/products/:id` |
| Purpose | Create or edit a drink: basics, image, AI attributes, sizes and prices, sugar and ice options, allowed toppings |
| Actors | Admin |
| Related UC | UC-16 |

**Layout:** Admin layout; breadcrumb "Thực đơn / Món / {Thêm món | Sửa {tên}}"; single form with section cards; sticky footer with "Hủy" and "Lưu". Desktop adds a right column with a **live preview** of the customer product card (GS-07).

**UI elements**

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | Name | Text input | "Tên món" (required) | Enabled | Always |
| E02 | Description | Textarea | "Mô tả ngắn" 0/200 | Enabled | Always |
| E03 | Category | Select | "Danh mục" (required) | Enabled | Always |
| E04 | Image | Image uploader (CMP-28) | "Ảnh món" with helper "JPG, PNG hoặc WebP, tối đa 2 MB. Tỉ lệ 4:3." | Empty, preview, uploading, error | Always |
| E05 | Display order | Numeric input | "Thứ tự hiển thị" | Enabled | Always |
| E06 | Visibility | Switch | "Hiển thị trên thực đơn" | On/off | Always |
| E07 | Temperature | Segmented control | "Nóng", "Lạnh", "Cả hai" (required) | Enabled | Always |
| E08 | Has coffee | Radio group | "Có cà phê" with "Có", "Không", "Chưa khai báo" | Enabled; default "Chưa khai báo" for new items | Always |
| E09 | Has milk | Radio group | "Có sữa" with "Có", "Không", "Chưa khai báo" | Enabled; default "Chưa khai báo" for new items | Always |
| E10 | Sizes and prices | Repeater (1 to 3 rows) | Per row: "Tên size", "Giá (đ)", radio "Mặc định", remove button; button "Thêm size" | "Thêm size" disabled at 3 rows; remove disabled with one row | Always |
| E11 | Sugar levels | Checkbox group + default radio | "Không có tùy chỉnh đường" when no levels selected. Choose one default when any levels are selected | Enabled | Always |
| E12 | Ice levels | Checkbox group + default radio | "Không đá", "Ít đá", "Vừa" | Enabled | **Hidden when temperature is "Nóng"** (FR-16 AC1) |
| E13 | Toppings | Checkbox list with search | Active toppings with price | Enabled | Always (shows "Chưa có topping" with link to SCR-17 when none) |
| E14 | Availability note | Caption with link | "Tình trạng còn hàng được chỉnh ở màn hình Tình trạng món." | – | Edit mode |
| E15 | Price note | Inline alert (info) | "Thay đổi giá chỉ áp dụng cho đơn đặt sau đó." | – | Edit mode |
| E16 | Live preview | Card (CMP-11) | Customer card preview | – | Desktop only |
| E17 | Footer actions | Sticky bar | "Hủy" (secondary), "Lưu" (primary) | **Disabled** while saving or when nothing changed (edit) | Always |
| E18 | Conflict dialog | CMP-15 (alert) | "Món vừa được người khác cập nhật. Vui lòng tải lại để xem phiên bản mới nhất." with "Tải lại" | – | Concurrent edit (GB-08) |

**Interactions and behaviors**

- Choosing "Nóng" hides E12 and keeps the previous selection in form memory. Switching back restores it. Saving a hot-only product stores no ice levels. [ERD DC-14](DrinkHub_ERD.md#71-ràng-buộc-toàn-vẹn)
- Selecting a sugar or ice level makes its "Mặc định" radio appear; the first selected level becomes the default automatically and the Admin may change it. Unchecking the default moves the default to the next selected level.
- Prices are typed digits only and displayed with thousand separators ("45.000"); `inputmode="numeric"`.
- Image: choosing a file validates type and size immediately and shows a preview; "Thay ảnh" and "Xóa ảnh" appear after choosing.
- Save: validates everything; on error the form scrolls to and focuses the first invalid field and shows an error summary at the top ("Có {n} lỗi cần sửa"). Success: toast "Đã lưu món." and navigation to SCR-15. Leaving with unsaved changes triggers GP-09.

**Form validation**

| Field | Rule | Error text |
|---|---|---|
| Tên món | Required; 2 to 80 characters | "Vui lòng nhập tên món từ 2 đến 80 ký tự." |
| Mô tả | Optional; ≤ 200 characters | "Mô tả tối đa 200 ký tự." |
| Danh mục | Required | "Vui lòng chọn danh mục." |
| Ảnh | Optional; JPG, PNG or WebP; ≤ 2 MB | "Ảnh phải là JPG, PNG hoặc WebP." / "Ảnh tối đa 2 MB." |
| Thứ tự hiển thị | Integer ≥ 0 | "Thứ tự phải là số nguyên không âm." |
| Nhiệt độ | Required | "Vui lòng chọn nhiệt độ." |
| Size | 1 to 3 rows; name 1 to 10 characters; unique within the product | "Vui lòng thêm ít nhất một size." / "Tên size 1 đến 10 ký tự." / "Tên size bị trùng." |
| Giá | Required; integer > 0 | "Giá phải lớn hơn 0." |
| Size mặc định | Exactly one | "Vui lòng chọn một size mặc định." |
| Mức đường | Optional. Exactly one default if one or more levels are selected | "Vui lòng chọn một mức đường mặc định." |
| Có cà phê / Có sữa | Optional to sell. If either is undeclared, the product is excluded from AI suggestions | "Món vẫn bán được. Gợi ý AI cần đủ thông tin cà phê và sữa." |
| Mức đá | When temperature is "Lạnh" or "Cả hai": at least one level; exactly one default | "Vui lòng chọn ít nhất một mức đá và một mức mặc định." |

**Empty state:** not applicable (create mode shows a blank form with defaults: visibility on, one empty size row).

**Loading state:** edit mode shows skeletons for each section card until the product loads (GP-01); saving uses GP-02 on "Lưu".

**Error state:** not-found product → inline error "Không tìm thấy món này" with "Về danh sách"; save errors via GP-04 (server field errors under fields; generic failure as error toast with data preserved); E18 for conflicts; GP-05 and GP-07.

**Responsive:** mobile single column with sections as stacked cards and a sticky footer; tablet single column; desktop two columns (form 8, preview 4 sticky).

---

### SCR-17 — Toppings

| Field | Value |
|---|---|
| Screen ID and name | SCR-17 Toppings |
| Route | `/admin/toppings` |
| Purpose | Create and edit toppings, set prices, assign them to drinks, stop using them |
| Actors | Admin |
| Related UC | UC-17 |

**Layout:** Admin layout, breadcrumb "Thực đơn / Topping", toolbar with add button, table or list.

**UI elements**

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | Breadcrumb and title | CMP-30 + H1 | "Thực đơn / Topping" | – | Always |
| E02 | Add button | Button primary md | "Thêm topping" | Enabled | Always |
| E03 | Toppings table | CMP-14 | Columns: Tên topping, Giá cộng thêm, Số món áp dụng, Còn hàng (switch), Đang dùng (switch), Thao tác | Row hover | Always |
| E04 | Edit button | Icon button `Pencil` | Opens form modal | Enabled | Each row |
| E05 | Delete button | Icon button `Trash2` | Opens confirm dialog | Enabled | Each row |
| E06 | Topping form modal | CMP-15 (form) | Fields: "Tên topping", "Giá cộng thêm (đ)", "Còn hàng" switch, "Áp dụng cho món" (searchable checklist of products with "Chọn tất cả"); buttons "Hủy", "Lưu" | – | Add or edit |
| E07 | Delete confirm dialog | CMP-15 | Offer "Xóa topping {tên}?" only when the topping is unlinked and has never appeared in an order. Otherwise show why and offer "Ngừng sử dụng" (FR-16 AC4) | – | After E05 |
| E08 | Price note | Inline alert (info) | "Giá mới chỉ áp dụng cho đơn đặt sau đó." | – | In the form when editing a price |

**Interactions and behaviors:** the "Còn hàng" switch is the same state as SCR-13 (optimistic with rollback); the "Đang dùng" switch removes a topping from the customer menu entirely; removing a topping from drinks updates the customer option sheet and flags cart lines that contain it (UC-04 E1); a saved price is reflected to customers immediately.

**Form validation**

| Field | Rule | Error text |
|---|---|---|
| Tên topping | Required; 2 to 40 characters; unique | "Vui lòng nhập tên từ 2 đến 40 ký tự." / "Tên topping đã tồn tại." |
| Giá cộng thêm | Required; integer ≥ 0 | "Giá phải là số nguyên không âm." |

**Empty state:** "Chưa có topping nào" with "Thêm topping để khách tùy chọn thêm cho đồ uống." and button "Thêm topping".

**Loading state:** 5 skeleton rows (GP-01).

**Error state:** GP-03; duplicate name under the field; delete failure toast; GP-07.

**Responsive:** desktop table; mobile card list with kebab menu; the product checklist is a scrollable list inside the modal (bottom sheet on mobile).

---

## F. Store and Accounts

### SCR-18 — Store settings

| Field | Value |
|---|---|
| Screen ID and name | SCR-18 Store settings |
| Route | `/admin/settings` |
| Purpose | Maintain store name, address, phone and opening hours |
| Actors | Admin |
| Related UC | UC-18 |

**Layout:** Admin layout; single form card (max 640 px) with sections "Thông tin cửa hàng" and "Giờ nhận đơn"; sticky save footer; preview block on desktop.

**UI elements**

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | Title | H1 | "Cài đặt cửa hàng" | – | Always |
| E02 | Store name | Text input | "Tên cửa hàng" | Enabled | Always |
| E03 | Address | Text input | "Địa chỉ" | Enabled | Always |
| E04 | Phone | Tel input | "Số điện thoại cửa hàng", helper "Hiển thị cho khách khi tra cứu và hủy đơn" | Enabled | Always |
| E05 | Opening time | Time input (`type="time"`, 24 h) | "Giờ mở cửa", default 08:00 | Enabled | Always |
| E06 | Closing time | Time input | "Giờ đóng cửa", default 22:00 | Enabled | Always |
| E07 | Timezone | Read-only field | "Múi giờ: Asia/Ho_Chi_Minh (UTC+7)" | Read-only | Always |
| E08 | Preview | Card | "Khách sẽ thấy: Mở cửa 08:00 – 22:00" and the footer block | – | Desktop |
| E09 | Save button | Button primary md | "Lưu thay đổi" | **Disabled** when nothing changed or while saving | Always |
| E10 | Info note | Inline alert (info) | "Thay đổi giờ mở cửa áp dụng ngay cho đơn đặt sau đó. Đơn đang xử lý không bị ảnh hưởng." | – | Always |

**Interactions and behaviors:** preview opening hours as the Admin types and include the counter handoff limit. Orders are accepted from opening up to the closing time, with the closing time itself excluded. Updating hours affects new orders; existing orders keep their saved handoff limit. Save shows "Đã lưu cài đặt." and unsaved changes use GP-09.

**Form validation**

| Field | Rule | Error text |
|---|---|---|
| Tên cửa hàng | Required; 2 to 60 characters | "Vui lòng nhập tên từ 2 đến 60 ký tự." |
| Địa chỉ | Required; ≤ 200 characters | "Vui lòng nhập địa chỉ (tối đa 200 ký tự)." |
| Số điện thoại | Required; Vietnamese phone format | "Số điện thoại chưa đúng." |
| Giờ mở cửa / đóng cửa | Required; closing time must be later than opening time | "Giờ đóng cửa phải sau giờ mở cửa." |

**Empty state:** not applicable (settings exist from seed data). **Loading state:** skeleton form fields (GP-01); saving uses GP-02. **Error state:** GP-03 for load failure; GP-04 for save errors; GP-07.

**Responsive:** mobile single column with sticky save bar; tablet the same; desktop form (7 columns) and preview (5 columns).

---

### SCR-19 — Staff accounts

| Field | Value |
|---|---|
| Screen ID and name | SCR-19 Staff accounts |
| Route | `/admin/staff` |
| Purpose | Create staff accounts, disable or re-enable them, and reset passwords |
| Actors | Admin |
| Related UC | UC-19 |

**Layout:** Admin layout; toolbar with add button; table (desktop) or cards (mobile); form and confirm dialogs.

**UI elements**

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | Title | H1 | "Tài khoản nhân viên" | – | Always |
| E02 | Add button | Button primary md | "Thêm nhân viên" | Enabled | Always |
| E03 | Accounts table | CMP-14 | Columns: Họ tên, Tên đăng nhập, Vai trò (badge "Chủ cửa hàng"/"Nhân viên"), Trạng thái (badge "Đang hoạt động"/"Đã vô hiệu hóa"), Đăng nhập gần nhất, Thao tác | Row hover | Always |
| E04 | Reset password button | Button tertiary sm | "Đặt lại mật khẩu" | Enabled | Each row |
| E05 | Disable / enable button | Button tertiary sm (danger text for disable) | "Vô hiệu hóa" / "Kích hoạt lại" (GU-04) | **Disabled** with tooltip "Phải còn ít nhất một chủ cửa hàng đang hoạt động." for the last active Admin (FR-18 AC3); disabled for the signed-in account with "Bạn không thể vô hiệu hóa tài khoản đang đăng nhập." (GS-08) | Each row |
| E06 | Create account modal | CMP-15 (form) | Fields: "Họ tên", "Tên đăng nhập", "Mật khẩu tạm" with show/hide and "Tạo mật khẩu ngẫu nhiên" (GS-09), helper "Mật khẩu chỉ hiển thị khi nhập và sẽ không xem lại được."; buttons "Hủy", "Tạo tài khoản" | – | After E02 |
| E07 | Reset password modal | CMP-15 (form) | "Mật khẩu tạm mới", helper "Tài khoản sẽ bị đăng xuất và phải đổi mật khẩu khi đăng nhập lại.", actions "Hủy" and "Đặt lại mật khẩu" | – | After E04 |
| E08 | Disable confirm dialog | CMP-15 (confirm) | "Vô hiệu hóa {tên}?", "Tài khoản sẽ bị đăng xuất ngay và không thể đăng nhập.", buttons "Hủy", "Vô hiệu hóa" (danger) | – | After E05 (disable) |

**Interactions and behaviors:** create and reset set a temporary password that must be changed on next sign-in. Reset and disable revoke all existing sessions. Reactivation allows a new login. A generated password is visible/copyable only before submission. Clear it after saving and never display it again (FR-18).

**Form validation**

| Field | Rule | Error text |
|---|---|---|
| Họ tên | Required; 2 to 50 characters | "Vui lòng nhập họ tên từ 2 đến 50 ký tự." |
| Tên đăng nhập | Required and unique; 4 to 30 characters; plain lowercase username or lowercase email-shaped identifier (GU-03) | "Nhập tên đăng nhập hoặc định danh dạng email chữ thường, từ 4 đến 30 ký tự." / "Tên đăng nhập đã tồn tại." |
| Mật khẩu tạm | Required; at least 8 characters with at least one letter and one digit | "Mật khẩu tối thiểu 8 ký tự, gồm cả chữ và số." |

**Empty state:** the list always contains the signed-in Admin, so it is never empty; when there are no staff accounts besides Admin, show a hint below the table: "Chưa có nhân viên nào. Hãy thêm nhân viên để chia sẻ việc xử lý đơn."

### SCR-20 — Change password

| Field | Value |
|---|---|
| Screen ID and name | SCR-20 Change password |
| Route | `/admin/change-password` |
| Purpose | Replace a temporary password or change an existing password after reauthentication |
| Actors | Staff, Admin |
| Related UC | UC-08, UC-19 |

**Layout:** use the SCR-10 layout when a change is required. From a full session, use the internal account layout and link "Đổi mật khẩu".

| ID | Element | Type | Content / display | State | Visibility condition |
|---|---|---|---|---|---|
| E01 | Title and required notice | H1 + inline alert | "Đổi mật khẩu" and MSG-28 when required | – | Always |
| E02 | Current password | CMP-03 | "Mật khẩu hiện tại" with `autocomplete="current-password"` | Required | Full session reauthentication |
| E03 | New password | CMP-03 | "Mật khẩu mới", helper "Ít nhất 8 ký tự, gồm chữ và số", `autocomplete="new-password"` | Required | Always |
| E04 | Confirmation | CMP-03 | "Nhập lại mật khẩu mới", `autocomplete="new-password"` | Must match E03 | Always |
| E05 | Save action | CMP-01 | "Đổi mật khẩu" | Disabled while saving or offline | Always |
| E06 | Exit action | Button | "Đăng xuất" in restricted mode, "Quay lại" in full-session mode | Enabled | Always |

**Interactions and validation:** a restricted session permits this form and logout only. In voluntary mode, the server verifies the current password. Allow paste and password managers. Show field errors for missing, invalid or mismatching passwords and preserve focus on the first error. On success clear password fields, replace the session and show "Đã đổi mật khẩu.". Navigate to an allowed destination or SCR-11. An expired session returns to SCR-10.
**Loading state:** 4 skeleton rows (GP-01).

**Error state:** GP-03; duplicate username under the field; failure of disable or reset shows an error toast; GP-07.

**Responsive:** desktop table; mobile cards with the two actions in a kebab menu.

---

## 4. User Flows / Screen Flow Diagrams

These diagrams complement the business flows in `DrinkHub_BizFlows.md` (BF-01 to BF-13). Rectangles are screens, diamonds are decisions, rounded boxes are overlays or dialogs.

### 4.1 Customer order journey (BF-01, BF-03, BF-04, BF-05)

```mermaid
flowchart TD
    A["SCR-01 Menu"] -->|"tap a drink"| B(["SCR-02 Option sheet"])
    B -->|"Add to cart"| C{"Within cart limits?"}
    C -->|"No"| B
    C -->|"Yes"| A
    A -->|"Sticky cart bar or cart icon"| D["SCR-04 Cart"]
    D -->|"Edit line"| B
    D -->|"Continue"| E["SCR-05 Checkout"]
    E -->|"New key, or retry with same key and payload"| F{"Server checks"}
    F -->|"Item sold out"| D
    F -->|"Price changed"| G(["Price-change dialog"])
    G -->|"Confirm quote with new key"| F
    G -->|"Back to cart"| D
    F -->|"Store closed"| E
    F -->|"OK"| H["SCR-06 Confirmation with order code"]
    H -->|"Track order"| T["SCR-07 Verify code and phone"]
    T -->|"Session authorized for this order"| I["SCR-08 Order status"]
    I -->|"Status Ready"| J["Customer goes to the counter and pays cash"]
```

### 4.2 AI suggestion (BF-02)

```mermaid
flowchart TD
    A["SCR-01 Menu: type request in AI card"] --> B(["SCR-03 AI suggestion panel"])
    B --> C{"Response within 8 s?"}
    C -->|"No or error"| D["Error message + Xem menu"]
    C -->|"Yes"| E{"Matching drinks?"}
    E -->|"None or no eligible menu items"| F["MSG-11 or MSG-25 + Xem menu"]
    E -->|"1 to 3"| G["Suggestion cards"]
    G -->|"Chọn món"| H(["SCR-02 Option sheet, options preselected"])
    H -->|"Thêm vào giỏ"| I["SCR-01 Menu with updated cart"]
    D --> I
    F -->|"Chỉnh yêu cầu"| B
    F --> I
```

### 4.3 Track and cancel (BF-05, BF-06)

```mermaid
flowchart TD
    A["SCR-07 Track order form"] -->|"Code and phone"| B{"Match?"}
    B -->|"No"| A
    B -->|"Yes, create order-scoped session"| C["SCR-08 Order status, foreground poll 12 s"]
    C --> D{"Status"}
    D -->|"New"| E["Show Cancel button"]
    E --> F(["Cancel dialog"])
    F -->|"Confirm"| G{"Valid session and still New?"}
    G -->|"Yes"| H["Order cancelled"]
    G -->|"Already confirmed"| I["Message: contact the store"]
    G -->|"Expired or wrong order"| A
    D -->|"Confirmed, Preparing, Ready"| I
    D -->|"Completed or Cancelled"| J["Final state shown"]
```

### 4.4 Staff order processing (BF-07, BF-08, BF-09)

```mermaid
flowchart TD
    A["SCR-10 Login"] -->|"Full session"| B["SCR-11 Orders"]
    A -->|"Temporary password"| P["SCR-20 Change password"]
    P -->|"Success"| B
    B -->|"New order appears"| C["Highlighted New order"]
    C -->|"Open"| D(["SCR-12 Order detail"])
    D -->|"Xác nhận"| E["Confirmed"]
    E -->|"Bắt đầu pha chế"| F["Preparing"]
    F -->|"Sẵn sàng nhận"| G["Ready"]
    G -->|"Customer arrives: Đã thu tiền"| H(["Payment confirm dialog"])
    H -->|"Confirm"| I["Paid"]
    I -->|"Hoàn thành"| J["Completed"]
    D -->|"Hủy đơn, not paid"| K(["Cancel dialog with reason"])
    K -->|"Confirm"| L["Cancelled"]
    J --> B
    L --> B
```

### 4.5 Availability management (BF-10)

```mermaid
flowchart TD
    A["SCR-11 Orders or navigation"] --> B["SCR-13 Availability"]
    B -->|"Toggle switch"| C{"Request succeeds?"}
    C -->|"Yes"| D["Status saved; public menu updates on reload"]
    C -->|"No"| E["Switch rolls back + error toast"]
```

### 4.6 Menu administration (BF-11)

```mermaid
flowchart TD
    A["SCR-14 Categories"] --> B["SCR-15 Products"]
    B -->|"Thêm món or Sửa"| C["SCR-16 Product form"]
    C -->|"Lưu: valid"| B
    C -->|"Lưu: invalid"| C
    C -->|"Concurrent edit"| D(["Conflict dialog: Tải lại"])
    D --> C
    B -->|"Xóa"| E{"Ever ordered?"}
    E -->|"No"| F(["Delete confirm"])
    E -->|"Yes"| G(["Hide-only dialog"])
    B --> H["SCR-17 Toppings"]
    H -->|"Gán topping cho món"| C
```

### 4.7 Store settings and accounts (BF-12, BF-13)

```mermaid
flowchart TD
    A["SCR-10 Login"] -->|"Admin with full session"| B["SCR-11 Orders"]
    B --> C["SCR-18 Store settings"]
    B --> D["SCR-19 Staff accounts"]
    D -->|"Thêm nhân viên"| E(["Create account modal"])
    D -->|"Đặt lại mật khẩu"| F(["Reset password modal"])
    D -->|"Vô hiệu hóa"| G(["Disable confirm"])
    G --> H["Active sessions revoked"]
    F --> H
    B -->|"Đổi mật khẩu"| P["SCR-20 Change password"]
    B -->|"Session expired"| I(["Session expired modal"])
    I --> A
```

---

## 5. Interaction and Micro-interaction Specification

### 5.1 Motion tokens and transitions

| Token | Value | Usage |
|---|---|---|
| `--motion-fast` | 120 ms | Hover, number cross-fade, switch |
| `--motion-base` | 200 ms | Page fade, modal, tooltip, list changes |
| `--motion-slow` | 300 ms | Bottom sheet, drawer |
| `--ease-standard` | `cubic-bezier(0.2, 0, 0, 1)` | Enter and move |
| `--ease-exit` | `cubic-bezier(0.4, 0, 1, 1)` | Exit (200 ms or faster) |

| Transition | Specification |
|---|---|
| Page to page (public) | Outgoing fades out in 100 ms, incoming fades in 200 ms with an 8 px upward slide. Back navigation does not slide |
| Page to page (admin) | Cross-fade 150 ms. The sidebar and top bar never animate |
| Bottom sheet (CMP-16) | Slides up 300 ms with the scrim fading in 200 ms; exits in 200 ms; follows the finger while dragging |
| Modal (CMP-15) | Fade in with scale 0.96 → 1 in 200 ms; exit fade 150 ms |
| Drawer (CMP-17) | Slides from the right in 300 ms with scrim; exits in 200 ms |
| Toast | Slides 16 px and fades in 200 ms; exits by fading in 150 ms |
| List item add / remove | Height collapse and fade 200 ms |
| Skeleton | Shimmer gradient 1.2 s loop |
| Button press | Scale 0.98 for 120 ms |
| Cart badge bump | Scale 1.0 → 1.15 → 1.0 in 200 ms when an item is added |
| Status change highlight | Row background flashes `primary-100` for 600 ms |
| Order-ready banner | Fade and 8 px slide in 200 ms, once |

**Reduced motion:** when `prefers-reduced-motion: reduce` is set, all slides, scales and shimmer are replaced by an instant state change or a fade of at most 100 ms; the cart badge bump and status flash use a color change without movement.

### 5.2 Feedback on user actions

| Situation | Feedback |
|---|---|
| Item added to cart | Success toast "Đã thêm vào giỏ" with "Xem giỏ" action, badge bump |
| Item removed from cart | Toast "Đã xóa {tên món}." with "Hoàn tác" (5 s) |
| Order placed | Navigation to SCR-06 with confirmation |
| Order status updated by staff | Success toast "Đơn {code} đã chuyển sang {trạng thái}." and in-place row update |
| Save of an admin form | Success toast ("Đã lưu món.", "Đã lưu danh mục.", "Đã lưu cài đặt.") and navigation or modal close |
| Switch toggled | Optimistic change, small spinner, polite status message; rollback with error toast on failure |
| Copy to clipboard | Toast "Đã sao chép mã đơn." |
| Validation failure | Inline messages, focus on first invalid field, error summary on long forms |
| Offline | Persistent banner (GP-05) |
| Conflict | Toast or dialog with MSG-15 and automatic refresh |

**Toast specification (CMP-20)**

| Property | Specification |
|---|---|
| Position | Mobile: top center below the app bar (above the keyboard-free area), max width `100% − 32 px`. Desktop: top right, 360 px wide |
| Duration | Success and info 4 s; warning 6 s; **error 6 s, or persistent when it carries a retry action**. Hover or focus pauses the timer |
| Stacking | Max 3 visible; new toasts push older ones; duplicates within 2 s are merged |
| Dismiss | Close button `X` (44 px target), swipe on touch, or timeout |
| Semantics | `role="status"` for success and info (polite); `role="alert"` for errors (assertive); never the only place a critical message appears |

**Inline validation**

- Validate a field **on blur**; once a field has shown an error, re-validate **on every change** so the error clears as soon as it is fixed.
- Do not show errors on untouched fields while typing.
- Error message sits directly below the field, in `#B3261E`, with `AlertCircle` icon, linked with `aria-describedby`.
- Formatting helpers (phone grouping, price separators) apply on blur, never while the caret is inside the field.
- Submit with errors: focus the first invalid field, announce the first message.

**Progress indicators**

| Indicator | Use |
|---|---|
| Button spinner | Single action in progress, under 10 s |
| Skeleton | Initial load of lists, cards and pages |
| Top linear progress (2 px, `primary-600`) | Route transitions that take more than 300 ms |
| AI "thinking" state | Spinner, text "Đang tìm món phù hợp…" and 3 skeleton cards, up to 8 s |
| Order progress tracker | CMP-24 on SCR-08 |
| Image upload progress | Percentage ring in the uploader |

### 5.3 Auto-refresh and live updates

| Surface | Mechanism | Interval |
|---|---|---|
| SCR-11 Orders | Foreground polling, refresh on return | 8 s; demo target ≤10 s end to end |
| SCR-12 Order detail (open) | Foreground polling, refresh on return | 8 s |
| SCR-13 Availability | Polling and refresh on focus | 30 s |
| SCR-08 Order status | Authorized foreground polling for active orders | 12 s; demo target ≤15 s end to end; stops at final status |
| SCR-01 Menu, SCR-02 Options, SCR-04 Cart | Reload menu, revalidate on opening cart or options | On those events |

Keep scroll, focus and typed text stable when refreshing. When the underlying state invalidates an open action, announce the change, close or disable that action and focus the next relevant control. Show staff when the data was last refreshed.

### 5.4 Behavior of modal, drawer, bottom sheet, dropdown, tooltip

| Component | Open | Close | Focus and scroll | Other rules |
|---|---|---|---|---|
| **Modal dialog** (CMP-15) | By user action only (never auto-open except session-expired and price-change alerts). Fade and scale in | Close button, ESC, scrim click (**disabled** for alert and destructive confirmations), action buttons | Focus moves to the first focusable element (or the title for alerts); focus is trapped; background `inert`; page scroll locked; focus returns to the trigger on close | Max 560 px; body scrolls inside when taller than 90 vh; one modal at a time (a dialog opened from a sheet stacks above it) |
| **Bottom sheet** (CMP-16) | Slides up from the bottom; pushes a history entry so browser back closes it | Close button, ESC, scrim tap, swipe-down (more than 80 px or fast flick), browser back | Same trap and return rules; sticky footer never covered by the keyboard (`visualViewport` aware) | Max 92 vh; drag handle is decorative and not the only way to close |
| **Drawer** (CMP-17) | Slides from the right | Close button and Escape; modal drawers may also close from their scrim | Trap focus and make the background inert for modal drawers. Desktop SCR-12 is non-modal, permits Tab back to the list and restores focus when closed | Width 440 to 480 px, full width on mobile |
| **Dropdown / menu** (CMP-18) | Click or Enter or Space on trigger; arrow keys open from keyboard | ESC, outside click, selecting an item, Tab out | Focus moves to the first item; Up and Down arrows move; Home and End jump; typing a letter jumps to a matching item; focus returns to the trigger | Opens below the trigger, flips above when space is short; max height 320 px with scroll |
| **Tooltip** (CMP-19) | Hover for 500 ms or keyboard focus | Mouse leave, blur, ESC, scroll | Never takes focus; shown with `role="tooltip"` and `aria-describedby` | Not used on touch devices; the same information is visible inline wherever it is essential |
| **Toast** | Automatic | See toast specification | Never steals focus | – |

**Destructive actions:** use a confirm dialog with the danger button on the right (desktop) or on top (mobile). Cancel is the default focus target for destructive confirmations. Exception: cart line removal uses undo instead of a dialog.

---

## 6. Permission-based UI Rules

### 6.1 Principles

1. **Hide** whole features the role can never use (navigation items, buttons for admin-only actions). Do not render them.
2. **Disable** (render, with a reason) controls that the role can use but that are blocked by data state, for example cancelling a paid order. State the reason next to the control or in a tooltip plus visible text.
3. The **server is the authority**. Every permission rule is enforced again by the API (HTTP 403, MSG-19); the UI rules are for clarity only.
4. A user who opens a URL outside their role sees the **403 page** (SCR-09), not an empty or half-loaded screen.
5. Roles are resolved after login; the UI never shows an Admin item "flashing" before the role is known.
6. Clear protected data when a session expires (GP-07). For a temporary-password session, SCR-20 and logout are the only internal actions available. Verify role and session scope on the server.

### 6.2 Navigation visibility

| Navigation item | Customer (anonymous) | Staff | Admin |
|---|:-:|:-:|:-:|
| Public menu, cart, checkout, track order | ✓ | ✓ (view) | ✓ (view) |
| "Đơn hàng" (`/admin/orders`) | Hidden | ✓ | ✓ |
| "Tình trạng món" (`/admin/availability`) | Hidden | ✓ | ✓ |
| "Thực đơn" group: "Danh mục", "Món", "Topping" | Hidden | **Hidden** | ✓ |
| "Cài đặt cửa hàng" | Hidden | **Hidden** | ✓ |
| "Tài khoản nhân viên" | Hidden | **Hidden** | ✓ |
| User menu with "Đổi mật khẩu" and "Đăng xuất" | Hidden | ✓ | ✓ |
| Link to the Internal Portal from the public footer | Hidden (the portal is not advertised) | Hidden | Hidden |

### 6.3 Element-level rules

| Screen | Element | Customer | Staff | Admin |
|---|---|:-:|:-:|:-:|
| SCR-01 to SCR-03 | Browse and AI suggestion | ✓ | ✓ | ✓ |
| SCR-02 | Add items in the customer journey | ✓ | Use the public site as a visitor | Use the public site as a visitor |
| SCR-05 | "Đặt hàng" button | Enabled in opening hours | Not applicable | Not applicable |
| SCR-08 | "Hủy đơn" button | Visible **only** when the order is New and the lookup is verified | Hidden (different screen) | Hidden |
| SCR-11 | Quick action buttons | – | Enabled by status | Enabled by status |
| SCR-11 | Tabs "Hoàn thành" and "Đã hủy" | – | ✓ (view) | ✓ (view) |
| SCR-12 | "Xác nhận", "Bắt đầu pha chế", "Sẵn sàng nhận" | – | Visible, enabled by status | Same |
| SCR-12 | "Đã thu tiền", "Hoàn thành" | – | Visible; "Đã thu tiền" only when Ready and unpaid; "Hoàn thành" only after paid | Same |
| SCR-12 | "Hủy đơn" | – | Visible only for active and unpaid orders. Show MSG-21 for active paid orders | Same |
| SCR-12 | Final orders (Completed, Cancelled) | – | Read-only, no action footer | Read-only |
| SCR-13 | Availability switches (products and toppings) | – | ✓ | ✓ |
| SCR-13 | Empty-state action "Thêm món" / "Thêm topping" | – | **Hidden** (text only) | Visible |
| SCR-14 | Entire screen; "Thêm danh mục", "Sửa", "Xóa", visibility switch, reorder | – | **Hidden / 403** | ✓ ("Xóa" disabled when the category has products) |
| SCR-15, SCR-16 | Entire screens; "Thêm món", "Sửa", "Ẩn/Hiện", "Xóa" | – | **Hidden / 403** | ✓ |
| SCR-16 | Price fields | – | Not reachable | ✓ |
| SCR-17 | Entire screen; "Thêm topping", price edit, "Xóa/Ngừng sử dụng" | – | **Hidden / 403** | ✓ |
| SCR-18 | Entire screen; "Lưu thay đổi" | – | **Hidden / 403** | ✓ |
| SCR-19 | Entire screen and every action | – | **Hidden / 403** | ✓ (disable and reset subject to the rules below) |
| SCR-19 | "Vô hiệu hóa" on the last active Admin | – | – | **Disabled** with reason (FR-18 AC3) |
| SCR-19 | "Vô hiệu hóa" on the signed-in account | – | – | **Disabled** with reason (GS-08) |

### 6.4 State-based disabling summary (applies to allowed roles)

| Control | Disabled when | Reason shown |
|---|---|---|
| Cart "Tiếp tục" and checkout "Đặt hàng" | Store closed, unavailable line, or more than 20 cups | MSG-01, MSG-02, MSG-07 |
| SCR-02 "Thêm vào giỏ" | Product sold out or required option missing | MSG-02 or field errors |
| SCR-11 quick actions and SCR-12 action footer | Offline, request in flight, or order final | Banner (GP-05) / loading state |
| SCR-12 "Khách không đến nhận" | Order is not ready and unpaid for at least 30 minutes | MSG-27 |
| SCR-12 "Hoàn thành" | Not yet paid | MSG-16 |
| SCR-14 "Xóa" | Category has products | Tooltip and helper text |
| SCR-10 "Đăng nhập" | During lockout | MSG-20 |

---

## 7. Internationalization (i18n) UI Notes

### 7.1 Scope and approach

- The MVP UI language is **Vietnamese (`vi-VN`)** only (PRD NFR-01). There is **no language switcher** in the MVP. The document language attribute is `lang="vi"`.
- The UI is nevertheless built **i18n-ready** so that adding English or another language needs no layout changes. If a switcher is added later, it goes in the public footer and in the admin user menu, and the choice is stored per device.
- All user-facing strings live in resource files with stable keys (for example `cart.empty.title`). No text is hard-coded in components, concatenated from fragments, or embedded in images.

### 7.2 Text expansion and layout

| Rule | Detail |
|---|---|
| Expansion budget | Design for ±35% text length change. Buttons, chips, tabs and table headers grow with content (`min-width`, padding), never fixed width |
| Truncation | Product names wrap to 2 lines then ellipsis; descriptions 2 lines; order codes and prices never truncate. Truncated text exposes the full value via accessible name or tooltip |
| Wrapping | Multi-word labels wrap rather than overflow; chips wrap to the next line in groups (size, sugar, ice, topping) |
| Vertical metrics | Line height ≥ 1.4 and no `overflow: hidden` on single-line text boxes that could clip diacritics |
| Icons and directions | Directional icons (`ChevronLeft`/`ChevronRight`) are the only ones that would mirror for RTL; **RTL is out of scope** for the MVP |
| Fonts | The font must include the Vietnamese subset; any future language needs a font check before release |
| Concatenation | Messages with variables use whole-sentence templates with named placeholders, for example `"Đơn {code} đã chuyển sang {status}."`, so word order can change per language |
| Plurals | Use ICU plural rules per locale. Vietnamese has one plural form ("2 ly"); English needs "1 cup" / "2 cups". Never append "s" in code |

### 7.3 Date, time, number and currency formats

| Item | Vietnamese (`vi-VN`, MVP) | Future English (`en-GB` style) | Implementation |
|---|---|---|---|
| Date | `dd/MM/yyyy`, for example 30/11/2026 | `dd/MM/yyyy` | `Intl.DateTimeFormat` |
| Time | 24 h `HH:mm`, for example 08:00; with seconds `HH:mm:ss` where noted | 24 h | `Intl.DateTimeFormat` |
| Date and time | `30/11/2026 14:35` | `30/11/2026 14:35` | – |
| Relative time | "5 giây trước", "2 phút trước", "hôm qua" | "5 seconds ago" | `Intl.RelativeTimeFormat` |
| Time zone | Always `Asia/Ho_Chi_Minh`; stored in UTC, converted for display (NFR-10). Opening hours are compared in this zone, not the device zone | Same | – |
| Number | Thousands separator `.`, decimal separator `,` | `,` and `.` | `Intl.NumberFormat` |
| Currency | VND, no decimals, suffix: `45.000đ` (symbol `đ`, no space) | `45,000 ₫` | `Intl.NumberFormat` with `currency: "VND"`, formatting wrapper |
| Phone number | Stored as `0xxxxxxxxx`, displayed grouped `0901 234 567`, `+84` accepted on input | Same | Custom formatter |
| Sequence and counts | "Bước 1/2", "{n} ly", "Gợi ý 1", "Dòng 1". Ordinals are written as numbers, never as "1st/2nd" | "Step 1 of 2", "{n} cups" | ICU messages |
| Sorting | Vietnamese collation (`localeCompare("vi")`) for category, product and staff names | Locale-aware | `Intl.Collator` |

### 7.4 Placeholders, labels and messages

| Rule | Detail |
|---|---|
| Placeholders | Localized like other strings and show a **format example**, not instructions; for example phone "0901 234 567", order code "DH-ABC234". Placeholders never replace labels |
| Labels | Visible label above every field, localized; the required marker is text ("bắt buộc"), not only an asterisk |
| Error messages | Come from the message catalogue (`MSG-xx`) so the same code shows the same text everywhere |
| Examples in prose | AI example prompts are localized content, not hard-coded constants |
| User-entered text | Names, notes and AI requests are shown exactly as typed, with `dir="auto"` where mixed-script input is possible |
| Search and match | Order code and phone matching are case-insensitive and format-insensitive. If name search is added later it must be diacritic-insensitive for Vietnamese |
| Images | No text baked into images or illustrations |
| Testing | Pseudo-localization build (+35% length, accented characters) is run before release to catch clipping and overflow |

---

## 8. Accessibility (a11y) Notes

### 8.1 Target and scope

Target conformance is **WCAG 2.2 Level AA** on all screens (mobile and desktop). The customer area is the priority because it is used by the general public.

### 8.2 Contrast and color

- Text contrast ≥ **4.5 : 1**; large text (≥ 24 px, or ≥ 18.66 px bold) and UI components and graphics ≥ **3 : 1**. All token pairs in section 1.2.4 meet this; new combinations must be checked before use.
- Never use color alone: statuses carry an icon and text; errors carry an icon and message; selected chips show a check icon; required fields are marked in text.
- Focus indicator: `outline: 3px solid #1E673C` with 2 px offset, at least 3 : 1 against adjacent colors; never removed (`outline: none` is forbidden without a replacement).
- Text must remain readable with browser zoom to **200%** and text spacing overrides; layouts reflow at 320 px width without horizontal scrolling (except data tables on desktop, which scroll inside their container).
- `prefers-reduced-motion` is respected (section 5.1). No content flashes more than 3 times per second.

### 8.3 Keyboard navigation and focus management

| Topic | Requirement |
|---|---|
| Tab order | Follows visual and DOM order, with no positive `tabindex`. Use separately named controls when a card has distinct actions. Avoid nesting interactive controls |
| Skip link | First focusable element on every page: "Bỏ qua đến nội dung chính", visible on focus, jumps to `<main id="main">` |
| Landmarks | `header`, `nav` (labelled), `main`, `footer`; admin uses `nav aria-label="Điều hướng quản lý"` |
| Headings | One `h1` per page, no skipped levels; the page title changes on route change |
| Route changes | On navigation, focus moves to the page `h1` (with `tabindex="-1"`) and the document title updates; a polite live region announces "Đã chuyển đến {tên trang}" for single-page transitions |
| Shortcuts | Ctrl/Cmd + Enter submits AI text; ESC closes the top overlay. No single-key shortcuts that could trigger by accident |
| Target size | Interactive targets ≥ 44 × 44 CSS px for DrinkHub (NFR-01). Verify small screens and 200% zoom |
| Pointer gestures | Every drag or swipe (bottom sheet swipe-down, chip bar scrolling) has a button or keyboard alternative |

**Modal, drawer and bottom sheet focus management**

1. On open: move focus to the first focusable element, or to the dialog title (`tabindex="-1"`) for alert dialogs; do not focus a destructive button first.
2. For modal overlays, trap focus, make the background inert and lock page scroll. Desktop SCR-12 is non-modal and uses the focus behavior below.
3. Keyboard: Tab and Shift + Tab cycle; **ESC closes** (except alert/destructive dialogs where ESC maps to the safe "Cancel" action).
4. On close: **return focus to the element that opened it**; if that element no longer exists (for example a deleted row), focus goes to the nearest logical heading or the list container.
5. Stacked overlays (for example SCR-02 above SCR-03): ESC closes only the top layer; closing it returns focus to its trigger inside the lower layer.
6. Desktop SCR-12 moves focus into the non-modal drawer on open, lets Tab move to the list, and returns focus to the originating row on close. Escape closes the active drawer when focus is inside it.

### 8.4 Semantics, ARIA and labels

| Element | Requirement |
|---|---|
| Dialogs and sheets | Use a labelled dialog or alert dialog. Set `aria-modal="true"` on modal overlays only. The non-modal desktop order drawer has a label and preserves access to the list |
| Icon-only buttons | Use Vietnamese labels such as "Đóng", "Xóa {tên món}", "Chọn {tên món}", "Sao chép mã đơn" and "Hiện mật khẩu" |
| Form fields | Visible `<label for>`; helper and error text linked with `aria-describedby`; `aria-invalid="true"` on errors; `aria-required="true"`; correct `autocomplete`, `inputmode`, `type` |
| Error summary | Container `role="alert"` or focus moved to it; links to each invalid field |
| Switch (CMP-07) | `role="switch"`, `aria-checked`, accessible name includes the item ("Còn hàng: Trà đào"); the saving state uses `aria-busy` |
| Radio chips and checkbox chips | Use native `input[type=radio]` or `input[type=checkbox]` in a `fieldset` with a `legend` such as "Chọn size" |
| Quantity stepper | Group labelled "Số lượng"; buttons "Giảm số lượng", "Tăng số lượng"; value in `aria-live="polite"` |
| Tabs and category chips | Tabs use `role="tablist"`, `role="tab"`, `aria-selected`, arrow-key navigation, `role="tabpanel"`; filter chips use `aria-pressed` |
| Progress tracker | Ordered list; current step has `aria-current="step"`; each step exposes its state text ("đã xong", "đang thực hiện", "chưa tới") |
| Status badges | Text label is always in the DOM; icon is `aria-hidden` |
| Toasts and live regions | Success and info use `role="status"`. Use `role="alert"` for blocking errors. Announce revised totals and changed lines even when the total has not changed. Keep automatic refresh announcements limited to meaningful state changes |
| Tables | Real `<table>` with `<caption>` (visually hidden), `<th scope>`, `aria-sort` on sortable headers; on mobile the card list uses a `<ul>` with clear item names |
| Images | Product images `alt` = product name; decorative images `alt=""`; illustrations in empty states are decorative |
| Links | Descriptive text ("Gọi cửa hàng"), `tel:` links announce the number; links opening a new tab (none in MVP) must say so |
| Language | `lang="vi"` on `<html>`; a different language fragment gets its own `lang` |
| Loading | Skeleton areas are `aria-busy="true"`; a visually hidden "Đang tải…" message is provided for long loads |
| Timeouts | Admin sessions last 8 hours (GU-04). Announce expiry and provide the sign-in action (GP-07). For customer tracking, request the code and phone again when the order-scoped session expires (MSG-26) |

### 8.5 Accessibility acceptance and testing

| Check | Method |
|---|---|
| Automated | axe-core (or Lighthouse) with zero critical or serious violations on every screen in CI |
| Keyboard only | Complete the full customer order flow (SCR-01 to SCR-06), the staff order flow (SCR-10 to SCR-12) and the product form (SCR-16) without a mouse |
| Screen reader | VoiceOver (iOS Safari) and TalkBack (Android Chrome) for the customer flow; NVDA with Firefox or Chrome for the admin flow |
| Zoom and reflow | 200% browser zoom and 320 px viewport with no loss of content or function |
| Contrast | Re-verify the token table in 1.2.4 whenever colors change |
| Reduced motion | Run key flows with the OS setting on |
| Touch | Verify all targets are at least 44 × 44 px on a 360 px wide device |

---

## 9. Assumptions and Open Questions

### 9.1 UI assumptions (GS)

These are UI assumptions in addition to PRD, BizFlows, UCD and ERD v0.2. The project owner should confirm outstanding design choices.

| ID | Assumption | Reason |
|---|---|---|
| GS-01 | The menu page has an "Tất cả" category chip (default) that shows all categories grouped; selecting a category filters | Faster browsing for a small menu |
| GS-02 | The AI panel offers three example prompt chips and a secondary "Thử lại" button on error | Helps customers phrase requests; PRD requires "Xem menu" on error, retry is additive |
| GS-03 | Removing a cart line uses an **undo toast** (5 s) instead of a confirm dialog | Fewer taps on mobile while remaining recoverable |
| GS-04 | Completed and Cancelled order lists are paginated at 20 per page | Keeps the counter screen fast |
| GS-05 | The browser tab title shows the number of New orders on SCR-11 | Cheap alert for staff without sound (sound is a later phase, PRD 3.2) |
| GS-06 | SCR-13 has a client-side name filter | Helps staff find an item quickly during rush hours |
| GS-07 | SCR-16 shows a live customer-card preview on desktop | Helps the Admin judge image, name and price |
| GS-08 | An Admin cannot disable their own signed-in account | Prevents accidental lock-out beyond the last-Admin rule (FR-18 AC3) |
| GS-09 | The create-account and reset-password forms offer a "Tạo mật khẩu ngẫu nhiên" helper | Faster than inventing temporary passwords; password is not shown after save |
| GS-10 | Keep only the confirmation summary needed for this tab. Keep the verified phone and session secret out of URLs, `localStorage` and `sessionStorage`. Use the original key and payload to reconcile an unknown submission | Keep the recovery path consistent with FR-04 and FR-06 |
| GS-11 | The customer product grid is 2 / 3 / 4 columns (mobile / tablet / desktop) | Photo-led, thumb-friendly layout |
| GS-12 | Admin bottom tab bar on mobile: Staff sees three tabs; Admin sees "Thêm" for secondary items | Counter staff mainly use Orders and Availability |

### 9.2 Open questions

Use the current status of each upstream question in PRD, BizFlows, UCD and ERD v0.2.

| ID | Question | Impact |
|---|---|---|
| QS-01 | Final logo and brand colors (PRD Q02): keep the proposed palette in section 1.2 or provide brand assets? | Design tokens, logo placement |
| QS-02 | Consider an audible new-order alert in the later phase defined in PRD §3.2 | SCR-11 behavior and accessibility |
| QS-03 | Is a printable order slip or cup label needed for the counter (PRD Q09)? | SCR-12 actions |
| QS-04 | Should the customer see an estimated preparation time on SCR-08 (BizFlows Q-B04)? | SCR-08 layout, data model |
| QS-05 | Will the owner want an English UI soon? If yes, which strings and date formats need localisation first? | Section 7 priorities |
| QS-06 | Self-service password change is covered by SCR-20 under FR-09 AC5. Confirm the account-menu placement during design review | Internal navigation |
| QS-07 | Should the customer menu show product photos from real photography or stock images (PRD Q04)? | Image guidelines in 1.7 |
| QS-08 | How should an interrupted checkout be recovered after a full page reload when contact details are no longer in memory? | Define an API recovery or re-entry flow for the original attempt in TDS before supporting reload recovery |

### 9.3 Critical UI acceptance cases

| ID | Given and action | Expected result |
|---|---|---|
| UI-AC-01 | Checkout lines change from 30.000đ + 40.000đ to 35.000đ + 35.000đ | SCR-05 shows both price differences and asks for confirmation although the total remains 70.000đ (FR-04 AC3) |
| UI-AC-02 | The order saves, the response is lost, then the store closes | Retrying the same attempt returns the original code and clears the cart once. A new checkout stays unavailable while closed (TH-02) |
| UI-AC-03 | Customer opens `/track/{code}` for B while verified only for A | No order B data or cancel action appears. SCR-07 requests verification for B (FR-06, FR-07) |
| UI-AC-04 | Staff lose a response after confirming cash or another user changes the payment state | Reload shows the saved receipt and the permitted next action, including "Hoàn thành" when applicable (FR-12, TH-01/TH-02) |
| UI-AC-05 | Sign in with a temporary password or reset an active account | Restricted users reach SCR-20. The old session loses access immediately. A successful password change opens the permitted internal area (FR-09, FR-18) |
| UI-AC-06 | AI returns one valid and one invalid item, the menu has no candidates, or the request cannot be sanitized | Show the valid item, MSG-25, or MSG-24 respectively. On the valid item, "Chọn món" opens the validated configuration and does not change the cart until confirmed (AI-05, AI-06, AI-10) |
| UI-AC-07 | Keyboard and 200% zoom for checkout, editing an unavailable line and desktop order detail | All actions are reachable, reasons are in reading order, focus stays visible above sticky elements, and Tab can leave the non-modal drawer (section 8) |
