---
name: ds-compose
description: Tạo hoặc sửa component theo đúng DS governance
---

# DS Compose Skill

**Quy trình bắt buộc:**

1. Xác nhận component cần tạo/sửa
2. Query figma-console để lấy exact tokens + variants
3. Query memory ds_governance để lấy rules
4. Generate code (React/Tailwind/...) tuân thủ 100%
5. Đề xuất Figma update nếu cần (qua figma-console)
6. Ghi vào audit_logs: "Composed successfully"

Không bao giờ hard-code màu/số. Luôn dùng token từ Figma.
