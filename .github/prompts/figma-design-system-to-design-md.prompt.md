---
name: "Generate DESIGN.md from Figma MCP"
description: "Đọc design system live từ Figma qua MCP và xuất đúng 1 file DESIGN.md theo Stitch 9-section format"
argument-hint: "Figma file URL: https://www.figma.com/design/..."
agent: "agent"
---

Bạn đang kết nối với Figma MCP server.

Figma file URL: ${input:figmaFileUrl}

Hãy đọc và phân tích **TOÀN BỘ design system live** từ file Figma này qua MCP, bao gồm ít nhất:
- Variables / tokens
- Color modes (light/dark nếu có)
- Typography styles
- Component variants và states
- Spacing scale
- Border radius
- Shadows / elevation
- Layout rules / responsive behavior

Yêu cầu đầu ra:
- Sinh ra **chính xác 1 file DESIGN.md** theo đúng chuẩn 9 sections của getdesign.md (Stitch format).
- **Không đoán**, không dùng giá trị mặc định; chỉ dùng dữ liệu extract trực tiếp từ Figma MCP.
- Dùng semantic token names (ví dụ: `--accent-primary`, `--bg-surface`, `--text-primary`).
- Mọi bảng phải rõ ràng, dễ đọc.
- Mỗi rule phải có lý do ngắn gọn (agent-friendly).
- Section 9 phải có prompt mẫu để agent tuân thủ khi generate UI về sau.
- Nếu dữ liệu nào không tồn tại trong Figma, ghi rõ `Not defined in Figma` thay vì suy diễn.

Cấu trúc DESIGN.md bắt buộc (đúng thứ tự):

1. Visual theme and atmosphere
2. Color palette and roles
3. Typography rules
4. Component styles
5. Layout principles
6. Depth and elevation
7. Do's and don'ts
8. Responsive behavior
9. Agent prompt guide

Ràng buộc format:
- Output **chỉ** nội dung file `DESIGN.md`, không thêm lời dẫn, không thêm giải thích ngoài file.
- Giữ heading rõ ràng theo 9 sections trên.
- Ưu tiên Markdown tables cho token/rules/component states để dễ parse tự động.

Bắt đầu generate ngay.
