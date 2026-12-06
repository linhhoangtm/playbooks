#!/bin/bash
# Chặn agent `tester` ghi/sửa file KHÔNG phải file test.
# Được gọi bởi hook PreToolUse (Write|Edit|Bash) khai báo trong .claude/agents/tester.md
# Input: JSON qua stdin. Write/Edit: .tool_input.file_path. Bash: .tool_input.command
# Exit 2 = chặn, nội dung stderr được gửi lại cho agent.
#
# Mẫu file test lấy từ .claude/test-paths.txt (mỗi dòng 1 glob, # là chú thích).
# Không có file đó thì dùng DEFAULT_PATTERNS bên dưới.
# Không cần jq: có jq thì dùng, không thì tách bằng sed.

INPUT=$(cat)
PROJECT_DIR="${CLAUDE_PROJECT_DIR:-.}"

DEFAULT_PATTERNS='
*/test/*
*/tests/*
*/__tests__/*
*/spec/*
*/integration_test/*
*/testdata/*
*/fixtures/*
*/src/test/*
*/src/androidTest/*
*Tests/*
*_test.go
*_test.dart
*_test.py
*/test_*.py
*.test.ts
*.test.tsx
*.test.js
*.test.jsx
*.spec.ts
*.spec.tsx
*.spec.js
*Test.java
*Test.kt
*Tests.swift
*Tests.cs
*Test.php
*_spec.rb
'

json_field() { # $1 = tên field trong tool_input
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$INPUT" | jq -r ".tool_input.$1 // empty"
  else
    printf '%s' "$INPUT" | tr -d '\n' \
      | sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\(\([^\"\\\\]\|\\\\.\)*\)\".*/\1/p"
  fi
}

block() {
  echo "Blocked (tester-guard): $1" >&2
  exit 2
}

if command -v jq >/dev/null 2>&1; then
  TOOL=$(printf '%s' "$INPUT" | jq -r '.tool_name // empty')
else
  TOOL=$(printf '%s' "$INPUT" | tr -d '\n' | sed -n 's/.*"tool_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
fi

# ---- Bash: chặn các lệnh có thể ghi/xóa file ----
if [ "$TOOL" = "Bash" ]; then
  CMD=$(json_field command)
  [ -z "$CMD" ] && CMD="$INPUT"   # không tách được thì soi cả JSON — thà chặn nhầm
  # Bỏ các redirect vô hại trước khi soi: 2>&1, >/dev/null, 2>/dev/null
  CLEAN=$(printf '%s' "$CMD" | sed -E 's/[0-9]?>&[0-9]//g; s#[0-9]?>+ ?/dev/null##g')
  WRITE_RE='(^|[^<])>|\btee\b|\bsed\b[^|;&]*[[:space:]](-i|--in-place)|\bperl\b[^|;&]*[[:space:]]-p?i'
  WRITE_RE+='|\b(rm|mv|cp|truncate|dd|install|patch)\b|\bgit[[:space:]]+(checkout|restore|stash|reset|apply|rm|mv|clean)\b'
  WRITE_RE+='|Set-Content|Out-File|Add-Content'
  # Lệnh lint/format tự sửa file
  WRITE_RE+='|--write|--fix\b|--in-place|(^|[[:space:]])-w([[:space:]]|$)|\bgofmt\b|(^|[[:space:]])(fmt|format)([[:space:]]|$)'
  # Chạy code tùy ý (có thể ghi file)
  WRITE_RE+='|\b(python[0-9.]*|py|node|deno|bun|ruby|php|perl)\b[^|;&]*[[:space:]]-[ce][[:space:]]|\b(bash|sh|pwsh|powershell)\b[[:space:]]+-c'
  if printf '%s' "$CLEAN" | grep -Eq "$WRITE_RE"; then
    block "tester chỉ được dùng Bash để CHẠY test và lint ở chế độ CHỈ KIỂM TRA (không --fix/--write/format), không được ghi/xóa file. Lệnh: $CMD. Hãy tạo/sửa file test bằng Write/Edit, chạy test thì để output ra màn hình."
  fi
  exit 0
fi

# ---- Write/Edit: chỉ cho phép file test ----
FILE=$(json_field file_path)
[ -z "$FILE" ] && exit 0

# Chuẩn hóa đường dẫn: C:\\a\\b, C:\a\b, /c/a/b → c:/a/b (chữ ổ đĩa viết thường), bỏ "/" thừa và "./"
lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }
norm() {
  local p
  p=$(printf '%s' "$1" | sed -E 's#\\\\#/#g; s#\\#/#g; s#^/([A-Za-z])/#\1:/#; s#/+#/#g; s#/\./#/#g; s#^\./##; s#/$##')
  case "$p" in [A-Za-z]:/*) p="$(lower "${p:0:1}")${p:1}" ;; esac
  printf '%s' "$p"
}
FILE=$(norm "$FILE")
ROOT=$(norm "$PROJECT_DIR")

# Không cho ".." — tránh lách kiểu test/../src/a.go
case "/$FILE/" in */../*) block "đường dẫn có '..' không được phép: '$FILE'." ;; esac

# Đổi thành đường dẫn tương đối với project, thêm "/" ở đầu để mẫu */test/* khớp cả thư mục gốc.
# Windows không phân biệt hoa thường nên so tiền tố bằng chữ thường.
case "$FILE" in
  /*|[a-z]:/*)
    case "$(lower "$FILE")" in
      "$(lower "$ROOT")"/*) REL="/${FILE:${#ROOT}+1}" ;;
      *) block "'$FILE' nằm ngoài project ($ROOT)." ;;
    esac ;;
  *) REL="/$FILE" ;;
esac

PATTERNS="$DEFAULT_PATTERNS"
[ -f "$PROJECT_DIR/.claude/test-paths.txt" ] && PATTERNS=$(cat "$PROJECT_DIR/.claude/test-paths.txt")

while IFS= read -r pat; do
  pat="${pat%$'\r'}"
  case "$pat" in ''|'#'*) continue ;; esac
  # shellcheck disable=SC2053  # cố ý so khớp glob
  [[ "$REL" == $pat ]] && exit 0
done <<< "$PATTERNS"

block "tester chỉ được tạo/sửa file test. '$FILE' không khớp mẫu nào trong .claude/test-paths.txt — hãy ghi lỗi vào FAILURES thay vì tự sửa source."
