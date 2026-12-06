---
description: Khởi tạo project MỚI — chọn stack theo PRD, ghi ADR/CLAUDE.md, dựng khung chạy được, tách backlog.
argument-hint: <đường dẫn PRD, ví dụ docs/PRD.md — hoặc mô tả ngắn ý tưởng>
model: sonnet
---
Khởi tạo project mới. Đầu vào: $ARGUMENTS

Bạn là người ĐIỀU PHỐI. Không có stack mặc định — stack do PRD quyết định và TÔI chốt.
Luôn chuyển NGUYÊN VĂN output giữa các agent.

## Bước 1 — PRD

- Đầu vào là đường dẫn file → đọc nó.
- Đầu vào là mô tả ngắn → hỏi tôi tối đa 5–7 câu then chốt (người dùng, nền tảng đích
  web/iOS/Android/desktop, tính năng MVP, dữ liệu & đăng nhập, offline/realtime, ngân sách
  vận hành, hạn ra mắt), rồi viết `docs/PRD.md`. Nếu có `docs/templates/PRD.md` thì theo khung đó.
DỪNG cho tôi duyệt PRD.

## Bước 2 — Chọn stack (architect, lần 1)

Gọi subagent `architect` với `MODE: OPTIONS` + đường dẫn PRD.
Trình bày OPTIONS, RECOMMENDATION, QUESTIONS cho tôi. DỪNG cho tôi chốt phương án.

## Bước 3 — Ghi tài liệu (architect, lần 2)

Gọi `architect` với `MODE: WRITE` + phương án tôi chốt + câu trả lời cho QUESTIONS.
Kiểm tra CLAUDE.md không còn dòng "CHƯA ĐIỀN".

Chưa có git (`git rev-parse HEAD` lỗi) → chạy `git init`, rồi HỎI TÔI cho phép tạo commit đầu tiên
chứa docs/, CLAUDE.md, .claude/. Reviewer cần có HEAD để chạy `git diff HEAD`.

## Bước 4 — Khung chạy được (walking skeleton)

Chạy chuỗi implementer → tester → reviewer → fixer như Bước 2 của `/feature`
(giới hạn 3 vòng fix, vòng 3 fixer dùng opus). Bỏ qua Bước 0 của /feature.
Dặn implementer: generator thường từ chối thư mục không rỗng hoặc ghi đè file — hãy chạy
generator vào thư mục tạm rồi chép sang, KHÔNG ghi đè CLAUDE.md, docs/, .claude/; gộp
.gitignore và README thay vì thay thế. Acceptance criteria:

- [ ] Tạo project bằng SCAFFOLD_COMMAND (generator chính thức), không tự viết tay khung
- [ ] Cấu trúc thư mục đúng như docs/ARCHITECTURE.md
- [ ] Có 1 màn hình/endpoint "hello" đi xuyên các tầng chính (UI → logic → data nếu có)
- [ ] Có ít nhất 1 test thật cho phần "hello", lệnh test trong CLAUDE.md chạy PASS
- [ ] Lệnh lint/format trong CLAUDE.md chạy sạch
- [ ] CI (GitHub Actions hoặc tương đương) chạy test + lint
- [ ] `.gitignore` đúng stack, có `.ai-logs/`, không track file bí mật (.env, keystore…)
- [ ] README có cách chạy local
Sau đó chạy lệnh test một lần và ghi `.claude/baseline.md` (mọi test phải PASS).

## Bước 5 — Backlog

Gọi `planner` chia các tính năng MVP trong PRD thành danh sách feature theo thứ tự
làm hợp lý (phụ thuộc trước). Ghi vào `docs/ROADMAP.md`, mỗi feature một dòng
có thể dán thẳng vào `/feature`.

## Bước 6 — Tổng kết

Báo: stack đã chốt, file đã tạo, kết quả test/lint, feature đầu tiên nên làm.
KHÔNG commit, KHÔNG push — tôi tự xem và commit.
