---
name: "Stitch: Create Design from DESIGN.md"
description: "Kết nối Google Stitch MCP, tạo mới screens/components theo yêu cầu và bám chặt 9 sections trong DESIGN.md"
argument-hint: "Project Stitch name + yêu cầu màn hình"
agent: "agent"
---

Bạn đang kết nối trực tiếp với Google Stitch MCP.

Project Stitch: ${input:projectName}

Tôi có file [DESIGN.md](../../DESIGN.md) ở root project. Hãy đọc và tuân thủ nghiêm ngặt toàn bộ 9 sections của DESIGN.md (color palette, typography, component styles, layout principles…).

Hãy dùng Stitch MCP để **tạo mới** design theo yêu cầu sau:

${input:featureRequest}

Yêu cầu:
- Sinh đầy đủ screens/components trong Stitch.
- Extract ra DESIGN.md mới (nếu cần update) + HTML/CSS/Tailwind code.
- Giữ 100% match semantic tokens từ DESIGN.md hiện tại.
- Không thêm style mới ngoài những gì đã định nghĩa trong DESIGN.md.

Output bắt buộc:
1) Link screen Stitch
2) Code HTML/CSS/Tailwind
3) DESIGN.md đã cập nhật (chỉ khi thực sự cần)

Ràng buộc thực thi:
- Ưu tiên tái sử dụng component patterns đã có trong DESIGN.md.
- Nếu yêu cầu mâu thuẫn với DESIGN.md, phải nêu rõ điểm mâu thuẫn và chọn phương án bám DESIGN.md.
- Không suy diễn token mới; nếu thiếu token, ghi rõ thiếu và yêu cầu bổ sung thay vì tự tạo.
