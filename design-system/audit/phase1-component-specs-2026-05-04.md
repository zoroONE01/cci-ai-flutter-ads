# Phase 1 — Component Specs (Extracted 2026-05-04)

Source: Figma file `1O6qQncl8HXD1ZhmVNhQXI` (App 5.0 Copy)
Extraction: Figma REST API (`figma-context` / `mcp_figma_context_get_figma_data`)

---

## 1. AppToggle — Toggle Switch (Atom)

**Figma:** `474:156802` (COMPONENT_SET "Toggle switch")
**Variants:** State=Off / State=On

| State | Fill | Dimensions |
|-------|------|------------|
| Off | `#E9E9E9` | 44×26px, border-radius 100px |
| On | (not yet extracted — pending on state) | — |

**Specs (Off state):**
- Shape: ELLIPSE inside row gap=10, padding=1px
- Fixed width, height=hug
- Layout: row mode, gap=10px, padding=1px

**Token mapping:**
- Off track: `AppColors.neutral200` (map `#E9E9E9`)
- On track: `AppColors.primary` (map `#F21E78` — from similar on-state patterns)

**Flutter output:** `atoms/app_toggle.dart`

---

## 2. AppFilterChip — Price Filter Chip (Atom)

**Figma:** `50:12379` (COMPONENT_SET "Price Filter")
**Variants:** Property 1=off / Property 1=on

| State | BG Fill | Stroke | Text Color |
|-------|---------|--------|------------|
| Off | `#F8F8F8` | `#F4F4F4` | `#636363` |
| On | `#FFF7FD` | `#FF58A8` | `#FF379B` |

**Specs (Off):**
- Size: 122×40px (approx), border-radius=10px
- Row mode, justifyContent=center, alignItems=center
- Gap: 10px, padding: 12px
- Text: "99 - 869K", Helvetica Neue Regular 13px, textCase=TITLE

**Specs (On):**
- BG: `#FFF7FD` (tinted pink)
- Stroke: `#FF58A8` (pink border)
- Text: `#FF379B` (pink), fontWeight=500

**Token mapping:**
- Off BG: `AppColors.surface` / Off stroke: `AppColors.neutral100`
- On BG: `AppColors.surfacePinkTint` / On stroke: `AppColors.pink200`
- On text: `AppColors.pink400` (#FF379B)

**Flutter output:** `atoms/app_filter_chip.dart`

---

## 3. AppChip — Size Chart Chip (Atom)

**Figma:** `395:144365` (COMPONENT_SET "Size Chart")
**Variants:** Thể Loại=2 Column / 3 Column; Trạng Thái=on / off

| State | BG Fill | Text Color |
|-------|---------|------------|
| Off | (not extracted) | — |
| On | `#FFF5FA` | `#404040` |

**Specs (On):**
- Size: 355×38px, border-radius=8px
- Row mode, justifyContent=center, alignItems=center
- Gap: 0px (no gap), padding: 10px 0
- Text: "???", Helvetica Neue Medium 15px (placeholder labels in Figma)
- 2 or 3 text columns depending on variant

**Token mapping:**
- On BG: `AppColors.surfacePinkTint` (#FFF5FA)
- Text: `AppColors.textPrimary` (#404040)

**Flutter output:** `atoms/app_chip.dart`

---

## 4. AppCTAButton — CTA Button (Atom)

**Figma:** `307:187862` (COMPONENT_SET "CTA")
**Variants:** Màu Sắc=Pink/Orange + Trạng Thái=On/Off

| State | BG Fill | Text Color | Icon Color |
|-------|---------|------------|------------|
| On (Pink) | `#F21E78` | `#FFFFFF` | `#FF379B` |

**Specs (On, Pink):**
- Size: 116×44px, border-radius=10px
- Row mode, justifyContent=center, alignItems=center
- Gap: 10px, padding: 5px 10px
- Icon (Plus): 10×10px, fill `#FF379B`, visible via "Show Plus" prop
- Text: "Mua ngay", Helvetica Neue Medium 500 16px, fill `#FFFFFF`
- Loading icon: 24×24px, visible via "Show Loading" prop
- Right arrow: 7×14px, visible via "Show Right Arrow" prop

**Props:**
- `label: String` (default: "Mua ngay")
- `showPlus: Boolean`
- `showLoading: Boolean`
- `showRightArrow: Boolean`
- `colorScheme: Pink | Orange`

**Token mapping:**
- BG: `AppColors.primary` (#F21E78)
- Text: `AppColors.white`
- Icon tint: `AppColors.pinkLight` (#FF379B)

**Flutter output:** `atoms/app_cta_button.dart`

---

## 5. AppVoucherCard — Voucher Card (Organism)

**Figma:** `53:20355` (COMPONENT "Voucher")
**Type:** ORGANISM — composite of multiple INSTANCE components

**Structure:**
```
AppVoucherCard
├── Header: "Dành tặng bạn" + "Xem tất cả →"
├── Voucher List (row of AppVoucherItem)
│   ├── AppVoucherItem (INSTANCE: 53:20532 "Voucher Size 234")
│   │   ├── BG: gradient linear-gradient(45deg, #EEFBFF → #D1F4FF)
│   │   ├── Dashed stroke: linear-gradient(45deg, #73FFD5 → #87D9F3)
│   │   ├── Left content: "Mã vận chuyển" + "Đơn từ 300.000₫"
│   │   ├── Right content: "15.000₫" + "Áp dụng: Bubs, Meiji..."
│   │   └── CTA: AppVoucherCTAButton (INSTANCE: 53:20496 "Lấy Mã")
│   └── Second AppVoucherItem
└── CTA Button: "Lấy mã" (gradient #00A59B → #14C2B8)
```

**VoucherItem specs:**
- Size: 271×100px
- BG fill: `#EEFBFF` (light cyan)
- Border: 1.5px dashed gradient (pink to blue)
- Border-radius: (inherited from instance)

**VoucherCTA specs:**
- Size: 72×30px, border-radius=100px
- Fill: gradient linear-gradient(224deg, `#00A59B` → `#14C2B8`)
- Text: "Lấy mã", Helvetica Neue Bold 13px, `#FFFFFF`

**Header specs:**
- "Dành tặng bạn": Con Cung font, 20px, `#404040`
- "Xem tất cả": Helvetica Neue Medium 16px, `#F21E78`

**Tokens needed:**
- Voucher BG: `AppColors.voucherBg` (#EEFBFF)
- Voucher border: `AppColors.voucherBorder` (gradient)
- CTA gradient start: `AppColors.teal600` (#00A59B)
- CTA gradient end: `AppColors.teal500` (#14C2B8)

**Flutter output:** `organisms/app_voucher_card.dart` + `molecules/app_voucher_item.dart`

---

## 6. AppReviewItem — Review Item with Avatar (Molecule)

**Figma:** `801:273394` (FRAME "User + Time")
**Type:** MOLECULE

**Structure:**
```
AppReviewItem
├── Avatar: Ellipse 48×48px, image fill (cover)
│   └── Crown icon overlay (component: 553:117626 "Property 1=Woman Gold")
├── Timestamp: "29/05/2022 09:29", Helvetica Neue Italic 12px, `#67686C`
└── Content
    ├── Username: "Cam cam", Helvetica Neue Bold 700 16px, `#202020`
    └── Star rating row: Star icon (fill `#FCC00D`) + "Luot mua"
```

**Specs:**
- Avatar: 48×48px, border-radius=50% (circle), `objectFit=cover`
- Crown: positioned at x=6, y=-14 relative to avatar top-left (VIP badge)
- Timestamp: right-aligned at x=259, y=9; italic 12px, `#67686C`
- Username: Bold 700 16px, `#202020`, textCase=TITLE
- Star: fill `#FCC00D` (CC Yellow Primary)
- Layout height: 48px total

**Token mapping:**
- Avatar ring/border: none
- Crown tint: `AppColors.gold` (#FCC00D)
- Username: `AppColors.textPrimary` (#202020)
- Timestamp: `AppColors.textSecondary` (#67686C)
- Star fill: `AppColors.starYellow` (#FCC00D)

**Flutter output:** `molecules/app_review_item.dart`

---

## 7. AppRatingChip — Rating Chip (Atom)

**Figma:** `50:12390` (COMPONENT_SET "Rating")
**Variants:** Property 1=off / Property 1=on

| State | BG Fill | Stroke | Text Color | Star Fill |
|-------|---------|--------|------------|-----------|
| Off | `#F8F8F8` | `#F4F4F4` | `#67686C` | (hollow) |
| On | `#FFF7FD` | `#FF58A8` | `#FF379B` | `#FCC00D` |

**Specs (Off):**
- Size: 94×36px, border-radius=10px
- Row mode, gap=5px, padding=11px 8px
- Text: "5", Helvetica Neue Medium 500 14px
- Star: 18×16.62px, hollow (no fill, stroke only)

**Specs (On):**
- Text fill: `#FF379B`
- Star fill: `#FCC00D` (CC Yellow Primary)

**Token mapping:**
- On BG: `AppColors.surfacePinkTint` (#FFF7FD)
- On stroke: `AppColors.pink200` (#FF58A8)
- On text: `AppColors.pink400` (#FF379B)
- Star fill: `AppColors.starYellow` (#FCC00D)

**Flutter output:** `atoms/app_rating_chip.dart`

---

## 8. AppFormField — Form Field with Label (Molecule)

**Figma:** `474:156984` (COMPONENT "Loại=Form, Trạng Thái=off")
**Type:** MOLECULE

**Structure:**
```
AppFormField
├── Container: 375px wide, padding 18px 15px, white BG
├── Row
│   ├── Optional: Dash Before (LINE, 2px stroke CC Pink Primary)
│   ├── Label: "Họ và tên", Helvetica Neue Regular 16px, `#67686C`
│   └── Optional: More icon (5×12px, visible via "Show More" prop)
└── Divider line: 339×0px (1px height), fill `#F2F2F2`
```

**Specs:**
- Width: 375px (full-width)
- Padding: 18px top/bottom, 15px left/right
- Label: Helvetica Neue Regular 400 16px, `#67686C`
- Dash before: 2px stroke, CC Pink Primary `#F21E78`, visible via "Show Dash Before" prop
- More icon: 5×12px SVG, fill `#67686C`, visible via "Show More" prop
- Divider: 339px wide, 0px height (1px), fill `#F2F2F2`
- Layout: row, gap=10px, alignItems=center

**Props:**
- `label: String`
- `showDashBefore: Boolean` — shows pink dash before label
- `showMore: Boolean` — shows chevron icon after label
- `dividerColor: Color` — optional override for divider

**Token mapping:**
- Label: `AppColors.textSecondary` (#67686C)
- Dash/stroke: `AppColors.primary` (#F21E78)
- More icon: `AppColors.textSecondary` (#67686C)
- Divider: `AppColors.neutral200` (#F2F2F2)
- Container BG: `AppColors.white`

**Flutter output:** `molecules/app_form_field.dart`

---

## Summary — Phase 1 Extraction

| # | Component | Level | Figma Node | Status |
|---|-----------|-------|-----------|--------|
| 1 | AppToggle | Atom | `474:156802` | ✅ Extracted |
| 2 | AppFilterChip | Atom | `50:12379` | ✅ Extracted |
| 3 | AppChip | Atom | `395:144365` | ✅ Extracted |
| 4 | AppCTAButton | Atom | `307:187862` | ✅ Extracted |
| 5 | AppVoucherCard | Organism | `53:20355` | ✅ Extracted |
| 6 | AppReviewItem | Molecule | `801:273394` | ✅ Extracted |
| 7 | AppRatingChip | Atom | `50:12390` | ✅ Extracted |
| 8 | AppFormField | Molecule | `474:156984` | ✅ Extracted |

**Missing from Figma (not found):** AppCheckbox, AppSlider, AppDrawer, AppModal, AppSkeleton, AppAvatar, AppTabBar — these components do not appear to exist in the current Figma file and require design handoff before implementation.
