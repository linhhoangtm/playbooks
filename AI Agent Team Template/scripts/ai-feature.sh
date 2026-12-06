#!/bin/bash
# Chạy đội AI agent ở chế độ headless (không cần ngồi canh).
# Dùng: ./scripts/ai-feature.sh "mô tả feature kèm acceptance criteria"
# Vòng lặp nằm trong bash nên giới hạn số vòng là cứng, không phụ thuộc AI.
#
# Biến môi trường:
#   MAX_FIXES=3       số lần fix tối đa (từ lần 3 — hoặc lần cuối nếu MAX_FIXES < 3 — fixer dùng opus)
#   ORCH_MODEL=sonnet model của phiên điều phối (subagent dùng model trong frontmatter)
#   ALLOW_DIRTY=1     cho chạy khi working tree còn thay đổi chưa commit
#   FORCE=1           bỏ qua RISKS của planner (không khuyên dùng)
#
# Lệnh test/lint phải được cho phép trong .claude/settings.json (permissions.allow),
# vì ở headless không có ai bấm duyệt. /onboard và /bootstrap sẽ tự thêm.

set -u
TASK="${1:?Cách dùng: $0 \"mô tả feature\"}"
MAX_FIXES="${MAX_FIXES:-3}"
ORCH_MODEL="${ORCH_MODEL:-sonnet}"
LOG_DIR=".ai-logs/$(date +%Y%m%d-%H%M%S)-$$"

# ---- Kiểm tra trước khi chạy ----
[[ "$MAX_FIXES" =~ ^[0-9]+$ ]] || { echo "❌ MAX_FIXES phải là số nguyên"; exit 1; }
if grep -q "CHƯA ĐIỀN" CLAUDE.md 2>/dev/null; then
  echo "❌ CLAUDE.md chưa được điền. Chạy /onboard (project có sẵn) hoặc /bootstrap (project mới) trước."
  exit 1
fi
if ! git rev-parse --verify -q HEAD >/dev/null 2>&1; then
  echo "❌ Chưa có git repo hoặc chưa có commit nào — reviewer cần 'git diff HEAD'. Tạo commit đầu tiên trước."
  exit 1
fi
if [ "${ALLOW_DIRTY:-0}" != 1 ] && [ -n "$(git status --porcelain)" ]; then
  echo "❌ Working tree còn thay đổi chưa commit — reviewer sẽ thấy lẫn với thay đổi cũ."
  echo "   Commit/stash trước, hoặc chạy lại với ALLOW_DIRTY=1."
  exit 1
fi
if ! grep -Eq '"Bash\(' .claude/settings.json 2>/dev/null \
   || ! grep -E '"Bash\(' .claude/settings.json | grep -vq '"Bash(git '; then
  echo "⚠ .claude/settings.json chưa cho phép lệnh test/lint nào — tester có thể không chạy được test ở headless."
fi
mkdir -p "$LOG_DIR"

# $1 = tên log, phần còn lại = prompt. Prompt đi qua stdin để tránh giới hạn độ dài dòng lệnh (Windows ~32K).
# Lỗi hoặc output rỗng (ví dụ hết hạn mức) → dừng hẳn, không đốt vòng fix.
run() {
  local name="$1"; shift
  local out rc
  out=$(printf '%s\n\nCuối câu trả lời, in NGUYÊN VĂN output của subagent (giữ đúng các dòng TEST_RESULT/VERDICT...).\n' "$*" \
    | claude -p --model "$ORCH_MODEL" --permission-mode acceptEdits)
  rc=$?
  printf '%s\n' "$out" > "$LOG_DIR/$name.md"
  if [ "$rc" -ne 0 ] || [ -z "$out" ]; then
    echo "❌ claude lỗi ở bước $name (exit $rc hoặc output rỗng — có thể do hết hạn mức). Log: $LOG_DIR" >&2
    exit 3
  fi
  printf '%s\n' "$out"
}

# Giá trị của DÒNG CUỐI dạng "FIELD: X" (bỏ ** markdown) — tránh khớp nhầm dòng mô tả format
# kiểu "VERDICT: APPROVED | CHANGES_REQUESTED".
result() {
  printf '%s\n' "$1" | grep -E "^[*[:space:]]*$2:" | tail -1 \
    | sed -E "s/^[*[:space:]]*$2:[*[:space:]]*//; s/[*[:space:]]*\$//"
}

# ---- Planner ----
echo "▶ Planner"
PLAN=$(run "00-planner" "Dùng subagent planner lập kế hoạch cho yêu cầu sau:
$TASK") || exit 3
# Các gạch đầu dòng ngay sau RISKS:, dừng ở dòng trống hoặc field kế tiếp (VD "NOTES:")
RISKS=$(printf '%s\n' "$PLAN" \
  | awk '/^[*[:space:]]*RISKS:/{f=1;next} f && (/^[[:space:]]*$/ || /^[*[:space:]]*[A-Z_]+:/){exit} f && /^[[:space:]]*-/' \
  | grep -viE '^[[:space:]]*-[[:space:]]*không( có)?[[:space:]]*\.?[[:space:]]*$')
if [ -n "$RISKS" ] && [ "${FORCE:-0}" != 1 ]; then
  echo "⏸ Planner có điểm cần bạn trả lời trước:"
  echo "$RISKS"
  echo "Bổ sung vào mô tả rồi chạy lại (hoặc FORCE=1). Log: $LOG_DIR"
  exit 2
fi

# ---- Implementer ----
echo "▶ Implementer"
IMPL_FIRST=$(run "01-implementer" "Dùng subagent implementer làm lần lượt các task trong kế hoạch sau:
$PLAN") || exit 3
IMPL="$IMPL_FIRST"

fixes=0
fix() { # $1 = tên log, $2 = nội dung lỗi
  fixes=$((fixes + 1))
  local hint="" out
  if [ "$fixes" -ge 3 ] || [ "$fixes" -ge "$MAX_FIXES" ]; then
    hint=" Gọi subagent với model opus (lỗi đã qua nhiều vòng)."
  fi
  echo "✗ Fixer (lần $fixes/$MAX_FIXES)"
  out=$(run "f$fixes-$1" "Dùng subagent fixer sửa các lỗi sau.$hint
$2") || exit 3
  # Giữ FILES_CHANGED của implementer để tester vẫn biết phạm vi thay đổi
  IMPL="$IMPL_FIRST
--- FIXER lần $fixes ---
$out"
}

round=0
while :; do
  round=$((round + 1))
  echo "▶ Vòng $round — Tester"
  TEST=$(run "r$round-tester" "Dùng subagent tester test thay đổi hiện tại.
KẾ HOẠCH (acceptance criteria):
$PLAN
KẾT QUẢ IMPLEMENTER/FIXER:
$IMPL") || exit 3

  TR=$(result "$TEST" TEST_RESULT)
  if [ "$TR" != PASS ]; then
    [ "$fixes" -ge "$MAX_FIXES" ] && break
    [ -n "$TR" ] || TEST="Tester không trả đúng format (thiếu TEST_RESULT). Output:
$TEST"
    fix "test" "$TEST"
    continue
  fi

  echo "▶ Vòng $round — Reviewer"
  REVIEW=$(run "r$round-reviewer" "Dùng subagent reviewer review thay đổi hiện tại.
KẾ HOẠCH (acceptance criteria):
$PLAN
KẾT QUẢ TEST:
$TEST") || exit 3

  if [ "$(result "$REVIEW" VERDICT)" = APPROVED ]; then
    echo "✅ APPROVED sau $fixes lần fix. Log: $LOG_DIR"
    exit 0
  fi
  [ "$fixes" -ge "$MAX_FIXES" ] && break
  fix "review" "$REVIEW"
done

echo "❌ Hết $MAX_FIXES lần fix mà chưa APPROVED. Xem log: $LOG_DIR"
exit 1
