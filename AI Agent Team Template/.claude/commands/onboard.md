---
description: Chuẩn bị project ĐÃ CÓ SẴN cho đội AI agent — quét codebase, điền CLAUDE.md, lấy baseline test. Chạy 1 lần.
argument-hint: [ghi chú thêm, ví dụ "chỉ làm phần backend/"]
model: sonnet
---
Onboard project hiện tại cho đội AI agent. Ghi chú thêm: $ARGUMENTS

Mục tiêu: các agent làm việc dựa trên SỰ THẬT của project, không đoán.

## Bước 1 — Quét codebase (chỉ đọc)

Dùng subagent `Explore` (mức "very thorough") để tìm và trả về, kèm đường dẫn làm bằng chứng:

- Stack: ngôn ngữ, framework, phiên bản (từ go.mod, package.json, pubspec.yaml,
  pyproject.toml, *.csproj, build.gradle, Cargo.toml, composer.json…)
- Cấu trúc thư mục và pattern lặp lại (ví dụ handler/service/repository, feature folder)
- Lệnh test / lint / format / build thật (từ Makefile, package.json scripts, CI config,
  README). Ưu tiên lệnh mà CI đang chạy.
- Framework test và nơi đặt test (mẫu tên file test)
- Quy ước thấy được: xử lý lỗi, logging, đặt tên, l10n, cách gọi DB
- File sinh tự động (generated, `*.g.dart`, `*.pb.go`, migrations đã chạy, vendor/, build/)
- Vùng dễ vỡ: code không có test, file rất lớn, chỗ có comment "do not touch"/"legacy"/"hack"

## Bước 2 — Lấy baseline

Hỏi tôi trước nếu lệnh test cần DB/dịch vụ ngoài hoặc chạy lâu.
Chạy lệnh test và lint một lần, ghi `.claude/baseline.md`:

- Ngày, commit (`git rev-parse --short HEAD`)
- Lệnh đã chạy → PASS/FAIL, số test, coverage nếu có
- Danh sách test FAIL sẵn và cảnh báo lint sẵn có (để agent không đổ lỗi cho code mới)

## Bước 3 — Ghi cấu hình

1. `CLAUDE.md`: điền theo khung sẵn có. Nếu file đã có nội dung do người viết
   (không còn "CHƯA ĐIỀN") → chỉ BỔ SUNG mục thiếu, không xóa nội dung cũ.
   Mục "Vùng cấm" ghi những gì Bước 1 tìm thấy, đánh dấu "(đề xuất — chờ xác nhận)".
2. `.claude/test-paths.txt`: mẫu glob file test của project, mỗi dòng một mẫu
   (bắt đầu bằng `*/` hoặc `*`), có comment ghi stack.
3. `.claude/settings.json`: thêm vào `permissions.allow` các lệnh test/lint/format/build
   dạng `Bash(<lệnh>:*)`. Giữ nguyên `deny`/`ask` đang có.

## Bước 4 — Báo cáo

- Stack và lệnh đã nhận diện, kèm nguồn
- Kết quả baseline
- Danh sách "Vùng cấm" đề xuất → hỏi tôi xác nhận, thêm hay bớt
- Chỗ không chắc chắn (ví dụ có 2 lệnh test khác nhau)

KHÔNG sửa source code. KHÔNG commit.
