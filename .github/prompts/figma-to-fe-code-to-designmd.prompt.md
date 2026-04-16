---
name: "Figma → FE Code → DESIGN.md"
description: "Đọc 1 Figma design qua MCP, convert sang FE code theo stack mục tiêu, rồi sinh DESIGN.md semantic từ chính code vừa tạo"
argument-hint: "Figma URL (bắt buộc) + options target_stack/output_dir/design_md_output_path/language"
agent: "agent"
---

Mục tiêu: thực thi trọn workflow **Figma → FE code → DESIGN.md** theo đặc tả ngay trong prompt này.

## Inputs
- `figma_url` (required): ${input:figma_url}
- `target_stack` (optional, default `react-tailwind-vite`): ${input:target_stack}
- `output_dir` (optional, default `frontend/`): ${input:output_dir}
- `design_md_output_path` (optional, default `DESIGN.md`): ${input:design_md_output_path}
- `language` (optional, default `vi`, options `vi|en`): ${input:language}

## Thực thi bắt buộc
1. Parse `figma_url` để lấy `fileKey` và `nodeId` (nếu có).
2. Đọc design từ Figma MCP (`get_design_context`) để lấy hierarchy, screenshot/context hints, token/styling hints.
3. Convert design sang FE code theo `target_stack` trong `output_dir`:
   - Ưu tiên 1:1 layout/typography/color hierarchy theo Figma, không tự ý redesign.
   - Tách component rõ ràng (entry + sections/components chính).
   - Map token màu/chữ/spacing/radius theo bằng chứng từ Figma (tránh hardcode ngẫu nhiên).
4. Từ **chính FE code vừa tạo**, sinh `DESIGN.md` kiểu getdesign.md semantic tại `design_md_output_path` gồm đủ:
   1) `# Design System: <Project Name>`
   2) `## 1. Visual Theme & Atmosphere`
   3) `## 2. Color Palette & Roles`
   4) `## 3. Typography Rules`
   5) `## 4. Component Stylings`
   6) `## 5. Layout Principles`
   7) `## 6. Interaction & Motion Principles`
   8) `## 7. Accessibility & Contrast Rules`
   9) `## 8. Do / Don't Guidelines`
5. Ghi file FE vào `output_dir` và ghi đè/tạo mới `DESIGN.md` tại `design_md_output_path`.

## Ràng buộc chất lượng
- Không bịa token: mọi giá trị quan trọng phải có bằng chứng từ Figma hoặc FE code vừa sinh.
- Mọi màu quan trọng phải có **hex + vai trò** (primary/secondary/surface/text/border/state).
- `DESIGN.md` phải semantic, cụ thể, usable cho generate màn mới nhất quán.

## Output contract (bắt buộc trả về)
- Figma source đã dùng: `fileKey`, `nodeId`.
- Cấu hình dùng để generate: `target_stack`, `output_dir`.
- Tóm tắt cấu trúc FE code đã tạo: entry + components chính.
- Trạng thái `DESIGN.md`: đường dẫn + ghi đè hay tạo mới.

Nếu thiếu dữ liệu đầu vào bắt buộc (`figma_url`) thì yêu cầu bổ sung rồi mới chạy.