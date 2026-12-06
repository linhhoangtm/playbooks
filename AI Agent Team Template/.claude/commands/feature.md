---
description: Làm một feature hoàn chỉnh bằng đội AI agent (plan → code → test → review → fix)
argument-hint: <mô tả feature>
model: sonnet
---
Implement feature: $ARGUMENTS

Bạn là người ĐIỀU PHỐI. Bạn không tự viết code — bạn giao việc cho subagent
và chuyển kết quả giữa chúng. Luôn chuyển NGUYÊN VĂN output của agent trước
cho agent sau (đừng tóm tắt làm mất chi tiết).

## Bước 0 — Kiểm tra trước khi bắt đầu

1. Nếu CLAUDE.md vẫn còn dòng "CHƯA ĐIỀN" → DỪNG, bảo tôi chạy `/onboard`
   (project có sẵn) hoặc `/bootstrap` (project mới) trước.
2. `git rev-parse --verify HEAD` lỗi (chưa có git hoặc chưa có commit) → DỪNG, bảo tôi tạo
   commit đầu tiên (reviewer cần `git diff HEAD`).
3. Chạy `git status --porcelain`. Nếu có thay đổi chưa commit → DỪNG và hỏi tôi:
   commit/stash trước, hay vẫn làm tiếp (reviewer sẽ thấy lẫn thay đổi cũ).

## Bước 1 — Lập kế hoạch

Gọi subagent `planner` với yêu cầu trên.
Nếu RISKS có điểm chưa rõ ảnh hưởng tới thiết kế, hoặc IMPACT cho thấy phá tương thích
→ DỪNG và hỏi tôi trước.

## Bước 2 — Với từng task theo thứ tự phụ thuộc

a. Gọi `implementer` với: mô tả task + acceptance criteria + files + IMPACT.
b. Gọi `tester` với: acceptance criteria + danh sách FILES_CHANGED.
c. Nếu TEST_RESULT: FAIL → gọi `fixer` với nguyên văn FAILURES → quay lại (b).
d. Nếu TEST_RESULT: PASS → gọi `reviewer` với: acceptance criteria + output của tester
   kèm FILES_CHANGED của task này (diff còn chứa các task đã APPROVED trước — reviewer chỉ
   đánh giá file của task hiện tại, file khác chỉ xem khi bị task này ảnh hưởng).
e. Nếu VERDICT: CHANGES_REQUESTED → gọi `fixer` với nguyên văn ISSUES → quay lại (b)
   (code đã đổi thì phải test lại).
f. Nếu fixer có DISPUTED → gửi cho `reviewer` phân xử.
g. VERDICT: APPROVED → đánh dấu task xong, sang task tiếp.

Nếu output của agent không đúng format (không có TEST_RESULT / VERDICT) → coi là FAIL,
gọi lại agent đó một lần và nhắc format; vẫn sai → DỪNG và báo tôi.

Giới hạn: mỗi task tối đa 3 vòng fix (đếm cả fix do tester và do reviewer).

- Vòng 1–2: gọi `fixer` như bình thường (sonnet).
- Vòng 3: gọi `fixer` với tham số `model: "opus"` — lỗi khó, cần model mạnh hơn.

Quá 3 vòng → DỪNG, báo tôi: task nào, lỗi còn lại, các lần đã thử.

## Bước 3 — Tổng kết

- Chạy toàn bộ test suite của project (lệnh trong CLAUDE.md), so với `.claude/baseline.md`.
- Báo cáo: task đã xong, số vòng fix mỗi task, coverage, các MINOR còn lại,
  test nào fail sẵn từ trước (không phải do feature này).
- KHÔNG commit, KHÔNG push. Tôi sẽ tự xem diff và commit.
