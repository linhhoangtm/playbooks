# CLAUDE.md — Quy ước project

Tất cả agent đều đọc file này. Viết càng cụ thể, agent làm càng đúng.
Không điền tay cũng được: chạy `/onboard` (project có sẵn) hoặc `/bootstrap` (project mới).
Còn chỗ đánh dấu chưa điền thì `/feature` và `/bugfix` sẽ từ chối chạy.

## Stack

CHƯA ĐIỀN — ngôn ngữ, framework, phiên bản, DB, hosting.
<!-- Ví dụ: Backend Go 1.23 + PostgreSQL 16 (pgx); Web Next.js 15 + TypeScript; Mobile Flutter 3.x -->

## Cấu trúc thư mục

CHƯA ĐIỀN — cây thư mục chính và nơi đặt test.
<!-- Ví dụ:
```
backend/internal/<feature>/handler.go | service.go | repository.go | *_test.go
web/src/features/<feature>/ ; web/src/features/<feature>/__tests__/
```
-->

## Lệnh

CHƯA ĐIỀN — mỗi phần của project một cột. Lệnh phải chạy được từ thư mục gốc
(dùng `cd <dir> && ...` nếu cần) và được cho phép trong `.claude/settings.json`.

| Việc | <phần 1> | <phần 2> |
| --- | --- | --- |
| Test | | |
| Lint | | |
| Format | | |
| Build | | |

## Quy ước

CHƯA ĐIỀN — luật cụ thể, kiểm chứng được.
<!-- Ví dụ:
- Handler không gọi DB trực tiếp: handler → service → repository.
- Mọi lỗi phải được wrap kèm ngữ cảnh, không nuốt lỗi.
- Không dùng print/console.log để log — dùng logger của project.
- Query SQL luôn dùng tham số, không nối chuỗi.
- Text hiển thị cho người dùng: tiếng Việt, đặt trong file l10n.
-->

## Vùng cấm

Agent KHÔNG được sửa những chỗ này; cần sửa thì dừng lại và hỏi.

- File sinh tự động: CHƯA ĐIỀN (ví dụ `*.g.dart`, `*.pb.go`, `generated/`)
- Migration đã chạy: tạo migration mới, không sửa file cũ
- Code legacy/dễ vỡ: CHƯA ĐIỀN (hoặc "không có")

## Không được làm

- Không commit, không push.
- Không thêm dependency mới khi chưa ghi rõ lý do trong NOTES.
- Không đọc hay in giá trị trong `.env`, keystore, file bí mật.

## Tài liệu liên quan

- `.claude/baseline.md` — kết quả test/lint trước khi agent bắt đầu làm
- `.claude/test-paths.txt` — mẫu đường dẫn file test (hook của tester dùng)
- `docs/PRD.md`, `docs/ARCHITECTURE.md`, `docs/adr/` — nếu có
