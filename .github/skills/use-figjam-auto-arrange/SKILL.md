---
name: use-figjam-auto-arrange
description: "Use when organizing messy FigJam boards, aligning brainstorm artifacts, or standardizing spacing/layout before handoff. Trigger this when stickies/shapes overlap, connectors become hard to read, or board sections need consistent visual rhythm."
argument-hint: "Mô tả vùng cần sắp xếp (toàn board hay 1 section), mục tiêu layout (grid/flow), khoảng cách mong muốn"
user-invocable: true
---

# Use FigJam Auto Arrange (`mcp_figma-console_figjam_auto_arrange`)

Skill này chuẩn hóa cách dùng auto-arrange trong FigJam để:
- Dọn board nhanh nhưng vẫn giữ logic nội dung
- Giảm chồng chéo (overlap), tăng khả năng scan
- Tạo nhịp khoảng cách nhất quán trước khi review/handoff

## Khi nào dùng

Dùng skill này khi có một trong các dấu hiệu sau:
- Sticky/shape/text block bị lệch, không thẳng hàng
- Khoảng cách giữa các cụm ý tưởng thiếu nhất quán
- Board khó đọc sau brainstorming session
- Cần “polish nhanh” trước khi chia sẻ cho team

Không dùng skill này khi:
- Bạn cần bố cục pixel-perfect theo design spec cố định
- Board có các node neo vị trí chính xác theo timeline/map đặc thù (nên sắp thủ công từng cụm)

## Quy trình chuẩn

1. **Xác định phạm vi sắp xếp**
   - Toàn board hay chỉ 1 section/cụm node?
   - Nếu board lớn, ưu tiên theo section để tránh phá cấu trúc tổng.

2. **Đọc hiện trạng trước khi sắp xếp**
   - Lấy board contents để nhận diện nhóm node chính.
   - Nếu có connector quan trọng, ghi nhận để kiểm tra lại sau arrange.

3. **Chọn chiến lược layout**
   - **Grid**: phù hợp sticky brainstorm, backlog, card wall.
   - **Flow (hàng/cột)**: phù hợp luồng quy trình, journey map.
   - **Hybrid theo section**: mỗi section một chiến lược riêng.

4. **Chạy `mcp_figma-console_figjam_auto_arrange`**
   - Bắt đầu với spacing vừa phải.
   - Nếu kết quả quá dày/thoáng, tinh chỉnh spacing và chạy lại.

5. **Hậu kiểm chất lượng (bắt buộc)**
   - Không còn overlap giữa các node chính
   - Căn lề/nhịp khoảng cách nhìn nhất quán
   - Nội dung vẫn giữ đúng cụm ngữ nghĩa ban đầu
   - Connector không bị cắt nghĩa hoặc đảo logic đọc

6. **Chốt kết quả**
   - Nếu đạt: giữ nguyên và ghi chú “arranged”.
   - Nếu chưa đạt: lặp lại bước 3–5 với thông số nhẹ hơn hoặc thu hẹp phạm vi.

## Logic quyết định nhanh

- **Board nhỏ (< ~50 node):** có thể arrange toàn board
- **Board vừa/lớn:** arrange theo section theo thứ tự ưu tiên
- **Nhiều connector giao cắt:** ưu tiên flow theo trục chính thay vì grid cứng
- **Workshop board nhiều màu sticky:** khóa nhóm theo section trước, rồi arrange từng nhóm

## Tiêu chí hoàn thành (Definition of Done)

- Đọc từ trái sang phải hoặc trên xuống dưới rõ ràng
- Spacing nhất quán theo từng section
- Không có node bị che khuất/chồng lấp
- Cấu trúc nội dung không bị “xáo nghĩa” sau auto-arrange
- Team có thể dùng board ngay cho review mà không cần dọn thêm

## Prompt mẫu để gọi skill

- `/use-figjam-auto-arrange Dọn lại section "Ideation" theo grid, spacing vừa, giữ cụm theo màu sticky`
- `/use-figjam-auto-arrange Sắp lại toàn board theo flow trái->phải, ưu tiên dễ đọc cho buổi review`
- `/use-figjam-auto-arrange Chỉ arrange các node trong khu vực retrospective, không động vào timeline`

## Lỗi thường gặp và cách tránh

- **Arrange toàn board quá sớm** → mất cấu trúc cục bộ
  - Cách tránh: luôn thử theo section trước
- **Spacing quá nhỏ** → board vẫn rối
  - Cách tránh: tăng spacing theo bước nhỏ và so sánh
- **Spacing quá lớn** → board loãng, khó theo dõi
  - Cách tránh: giảm spacing đến khi còn nhịp thị giác hợp lý
- **Bỏ qua hậu kiểm connector** → luồng ý nghĩa bị vỡ
  - Cách tránh: luôn kiểm tra connection sau mỗi lần arrange
