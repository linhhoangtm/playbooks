# AI Agent Team cho Claude Code

Đội AI agent làm việc theo vai: **planner → implementer → tester → reviewer → fixer**,
thêm **architect** cho project mới. Không gắn với stack nào: stack, lệnh và quy ước
của từng project nằm trong `CLAUDE.md` của project đó.

## Cài vào project

```bash
cp -r .claude CLAUDE.md scripts  /đường/dẫn/project-của-bạn/
cd /đường/dẫn/project-của-bạn
chmod +x .claude/hooks/*.sh scripts/*.sh
echo ".ai-logs/" >> .gitignore
echo "*.sh text eol=lf" >> .gitattributes   # giữ LF cho script bash trên Windows
```

Project đã có `CLAUDE.md` hoặc `.claude/settings.json` thì đừng ghi đè — gộp tay,
hoặc copy riêng `.claude/agents`, `.claude/commands`, `.claude/hooks`, rồi chạy `/onboard`.

**Windows:** hook và script là bash — cần Git Bash.
`jq` không bắt buộc.

## Chọn luồng theo tình huống

| Tình huống | Chạy gì |
| --- | --- |
| Project **mới**, chưa có code | `/bootstrap docs/PRD.md` (hoặc mô tả ý tưởng) → rồi `/feature` từng mục trong `docs/ROADMAP.md` |
| Project **có sẵn**, lần đầu dùng bộ agent | `/onboard` một lần → xác nhận "Vùng cấm" → rồi `/feature` hoặc `/bugfix` |
| Thêm tính năng | `/feature <mô tả + acceptance criteria>` |
| Sửa bug | `/bugfix <bước tái hiện, mong đợi, thực tế>` |
| Sửa nhỏ 1–2 file | Nói thẳng với Claude, xong gọi `@agent-reviewer review thay đổi hiện tại` — không cần cả đội |
| Chạy không cần ngồi canh / CI | `./scripts/ai-feature.sh "..."` |

### Project mới — `/bootstrap`

1. PRD: đọc file có sẵn, hoặc hỏi bạn vài câu rồi viết `docs/PRD.md`. **Dừng cho bạn duyệt.**
2. `architect` đưa 2–3 phương án stack kèm ưu/nhược theo đúng PRD. **Bạn chốt.**
3. `architect` ghi ADR, `docs/ARCHITECTURE.md`, `CLAUDE.md`, `.claude/test-paths.txt`,
   cho phép lệnh test/lint trong `.claude/settings.json`.
4. Dựng khung chạy được bằng generator chính thức của stack: 1 luồng "hello" xuyên các tầng,
   có test, lint sạch, có CI.
5. `planner` tách MVP thành `docs/ROADMAP.md`.

Có bộ Playbooks thì copy `templates/PRD.md`, `ARCHITECTURE.md`, `ADR.md` vào `docs/templates/` trước.

### Project có sẵn — `/onboard`

- Quét codebase → điền `CLAUDE.md` bằng lệnh, cấu trúc, quy ước **thật** (kèm nguồn).
- Chạy test/lint một lần → `.claude/baseline.md`. Test fail sẵn không bị đổ cho code mới.
- Đề xuất "Vùng cấm": file sinh tự động, migration đã chạy, code legacy dễ vỡ.

Sau đó `/feature` tự làm thêm những việc riêng cho code cũ:
planner phân tích ảnh hưởng (ai gọi, tương thích API/dữ liệu), tester viết test chốt hành vi
cũ trước khi sửa, reviewer kiểm diff gọn và không đổi hành vi ngoài phạm vi.

## Chọn model (gói Claude Max)

Gói Max không tính tiền theo token mà có **giới hạn lượt dùng**, và Opus tiêu hạn mức
nhanh hơn Sonnet nhiều. Nguyên tắc: **Opus cho chỗ cần phán đoán hoặc viết code chính,
Sonnet cho việc làm theo chỉ dẫn rõ ràng.**

| Vai | Model | Lý do |
| --- | --- | --- |
| architect | opus | Quyết định stack — sai thì cả project sai |
| planner | opus | Ít token mà ảnh hưởng mọi bước sau |
| implementer | opus | Viết code chính, chất lượng code quyết định số vòng fix |
| reviewer | opus | Cần đánh giá độc lập, bắt lỗi tinh vi |
| tester | sonnet | Viết test theo acceptance criteria đã có |
| fixer | sonnet → **opus ở lần fix thứ 3** | Sửa theo danh sách lỗi cụ thể; 2 lần chưa xong là lỗi khó |
| Phiên điều phối (`/feature`, `/bugfix`, `/onboard`, `/bootstrap`) | sonnet | Chỉ chuyển kết quả giữa agent nhưng ngốn context lớn — đặt bằng `model:` trong frontmatter của command |

Mẹo:

- Gần chạm giới hạn: tạm đổi `reviewer` sang `sonnet` (sửa `model:` trong file agent),
  giữ `opus` cho planner và implementer.
- Đổi model một agent: sửa dòng `model:` trong `.claude/agents/<tên>.md`
  (`opus` / `sonnet` / `haiku` / `inherit` = theo phiên đang chạy).
- Headless: phiên điều phối dùng `ORCH_MODEL` (mặc định `sonnet`).

## Headless

```bash
./scripts/ai-feature.sh "API GET /orders có phân trang. Criteria: page/size, trả total, size tối đa 100"
MAX_FIXES=5 ./scripts/ai-feature.sh "..."
```

- Chạy planner trước; planner có RISKS chưa rõ thì dừng (exit 2) để bạn bổ sung mô tả.
- Chỉ coi là đạt khi thấy rõ `TEST_RESULT: PASS` và `VERDICT: APPROVED`.
- Từ chối chạy khi chưa có commit nào, hoặc working tree còn thay đổi chưa commit (`ALLOW_DIRTY=1` để bỏ qua).
- `claude` lỗi hoặc trả output rỗng (ví dụ hết hạn mức) → dừng ngay (exit 3), không đốt vòng fix.
- Lệnh test/lint phải có trong `permissions.allow` của `.claude/settings.json`,
  vì headless không có ai bấm duyệt.
- Log từng bước nằm trong `.ai-logs/<thời-gian>/`.

## Cấu trúc

```
.claude/
  agents/
    architect.md    # chọn stack, ghi ADR/CLAUDE.md cho project mới  (opus)
    planner.md      # chia task, acceptance criteria, phân tích ảnh hưởng (chỉ đọc, opus)
    implementer.md  # viết code + unit test cơ bản                    (opus)
    tester.md       # test độc lập, chỉ sửa file test                 (sonnet + hook)
    reviewer.md     # review code & test, kể cả file mới chưa track   (chỉ đọc, opus)
    fixer.md        # sửa theo FAILURES / ISSUES                      (sonnet, lần 3 opus)
  commands/
    bootstrap.md    # /bootstrap — project mới
    onboard.md      # /onboard   — project có sẵn, chạy 1 lần
    feature.md      # /feature   — làm 1 feature
    bugfix.md       # /bugfix    — tái hiện bằng test rồi sửa
  hooks/
    tester-guard.sh # chặn tester ghi source (Write/Edit và lệnh Bash ghi file)
  settings.json     # quyền: chặn đọc .env/keystore, chặn push, cho phép lệnh test
  test-paths.txt    # (do /onboard hoặc /bootstrap tạo) mẫu đường dẫn file test
  baseline.md       # (do /onboard hoặc /bootstrap tạo) kết quả test trước khi làm
scripts/
  ai-feature.sh     # vòng lặp headless, giới hạn số lần fix cứng
CLAUDE.md           # quy ước project — mọi agent đều đọc
```

## Giới hạn đã biết

- Hook chặn lệnh Bash ghi file của tester theo mẫu (`>`, `sed -i`, `tee`, `cp`, `mv`, `rm`…).
  Cách này chặn được lỗi vô ý, không phải hàng rào tuyệt đối. Reviewer vẫn kiểm diff.
- Các agent dùng chung working tree, nên đừng chạy hai `/feature` song song trong cùng thư mục.
  Cần song song thì dùng git worktree riêng cho mỗi feature.
