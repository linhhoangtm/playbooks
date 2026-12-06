---
description: Sửa một bug theo kiểu "tái hiện bằng test trước, sửa sau" (tester → fixer → tester → reviewer)
argument-hint: <mô tả bug: bước tái hiện, kết quả mong đợi, kết quả thực tế>
model: sonnet
---
Sửa bug: $ARGUMENTS

Bạn là người ĐIỀU PHỐI. Không tự viết code. Chuyển NGUYÊN VĂN output giữa các agent.

## Bước 0 — Kiểm tra

Giống Bước 0 của `/feature`: CLAUDE.md đã điền, working tree sạch (không thì hỏi tôi).
Nếu mô tả bug thiếu bước tái hiện hoặc kết quả mong đợi → hỏi tôi trước.

## Bước 1 — Tái hiện bằng test

Gọi `tester` với mô tả bug, yêu cầu:

- Viết test tái hiện đúng bug (test phải FAIL trên code hiện tại).
- Ghi rõ test fail vì lý do gì; nếu không tái hiện được thì nói rõ đã thử những gì.
Kết quả:
- Test FAIL đúng vì bug → sang Bước 2.
- Không tái hiện được → DỪNG, báo tôi kèm các giả thuyết.

## Bước 2 — Sửa

Gọi `fixer` với nguyên văn FAILURES của Bước 1 + mô tả bug.
Yêu cầu: tìm nguyên nhân gốc, sửa tối thiểu, không sửa test tái hiện.

## Bước 3 — Kiểm lại

a. Gọi `tester`: chạy test tái hiện + toàn bộ test liên quan; thêm edge case quanh bug.
b. FAIL → `fixer` → quay lại (a).
c. PASS → gọi `reviewer` với mô tả bug + output tester. Thêm yêu cầu:
   kiểm sửa đúng nguyên nhân gốc, không phải vá triệu chứng; chỗ khác có cùng lỗi không.
d. CHANGES_REQUESTED → `fixer` → quay lại (a).
Giới hạn 3 lần gọi `fixer`, tính cả lần sửa ở Bước 2. Lần thứ 3 gọi `fixer` với `model: "opus"`.
Hết 3 lần mà chưa APPROVED → DỪNG, báo tôi.

## Bước 4 — Tổng kết

Báo: nguyên nhân gốc, file đã sửa, test tái hiện, chỗ khác có nguy cơ tương tự.
KHÔNG commit, KHÔNG push.
