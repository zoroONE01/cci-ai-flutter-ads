A Nam, [11 Apr 2026 at 10:03:20]:
Các phần này mình đang research và làm lab nhé

1. Khả năng mình sẽ dùng, thử nghiệm thêm bạn claude code

2. Build skills theo framework mình đang xây dựng và ship cho agent xài

3. Về cửa sổ ngữ cảnh giới hạn thì hiện tại mình sẽ Single session = single tasks để tối ưu và đủ cửa sổ ngữ cảnh

4. Về memory thì mình sẽ quản lý và manage thông qua claude.md, agent.md, project_context.md, session.md

5. Knowledge graph sẽ build (team khác đang research) và sẽ bổ sung thêm cho team

6. Hiện mình là single agent và many agents, điều phối tuần tự bởi con người thông qua workflow (agent flutter mobile, agent design, agent api…)

=> Next là có Multile agent Orchestrator (Agent Team) => sẽ bổ sung

7. Quy trình phối hợp của agent sẽ thông qua CI pipeline và PR => hết hợp giữa Agent và Human + AI Advisor

Hiện các em focus build agent design và agent mobile flutter trước, bản chất là build, đóng gói các skills để ship cho agent



-----


## 📋 Phân Tích Yêu Cầu

Dựa trên tài liệu, đây là roadmap xây dựng hệ thống AI Agent với các giai đoạn:

**Hiện tại (Current State):**
- Single agents & many agents điều phối tuần tự bởi con người
- Focus: Agent Design + Agent Mobile Flutter
- Single session = single task (tối ưu context)
- Memory management qua file-based system

**Mục tiêu tiếp theo:**
- **Multiple Agent Orchestrator (Agent Team)** ← Đây là vai trò của Steven
- Knowledge Graph integration
- CI/CD với AI-Human collaboration
