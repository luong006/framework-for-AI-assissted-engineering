# Ship skills

Một bộ skill cho AI agent, dẫn dắt một người **không rành kỹ thuật** từ ý tưởng tới sản phẩm
chạy thật trên internet, do chính họ vận hành.

Đây là **bộ khuôn dùng lại**: cài một lần, rồi mỗi người dùng tạo dự án riêng. Bộ khuôn giữ
quy trình và luật; dự án giữ sự thật và code.

## Ý tưởng trong một câu

Biến việc xây sản phẩm thành **11 bước có giấy tờ** (đánh số 0–11, bước 7–8 chung một): agent
không sang bước sau khi chưa ghi ra file, và mỗi phiên bắt đầu bằng việc đọc `docs/STATE.md` +
10 mục cuối `docs/PROGRESS.md` — nên agent không quên và không nói suông.

## Cấu trúc

```
ship-skills/
  src/en/ship/                 ← bản duy nhất trong git, cũng là bản được cài vào máy
    SKILL.md                   bìa: cách làm việc, định tuyến, luật chính
    architecture/README.md     bản đồ hệ thống: các lớp, cấu trúc dự án, bố cục code, host
    stages/
      0-access.md              bước 0: ý định local/online, Git local, checklist tài khoản cho bước 6
      1-idea.md                bước 1: brief, chỉ số, ba điều không làm, brand
      2-behavior.md            bước 2: hành vi kiểm được, 3–7 tiêu chí, trần 5 hành vi
      3-erd.md                 bước 3: ERD crow's foot, từ điển một dòng, sáu câu review
      4-database.md            bước 4: engine, migration, seed, reset, bằng chứng
      5-safety.md              bước 5: bí mật, database riêng tư, bảng quyền, validate
      6-deploy.md              bước 6: bộ xương hosted hoặc local, URL, rollback
      7-slice.md               bước 7–8: lát cắt dọc, test, preview, merge
      9-ops.md                 bước 9: sổ vận hành, rollback, backup, cảnh báo
      10-prelaunch.md          bước 10: đo lường, hardening, chi phí, pháp lý
      11-launch.md             bước 11: go/no-go, khai trương, review, sổ tay
    scripts/check-erd.sh       kiểm hình ERD; được copy vào dự án mới
    scripts/check-map.sh       kiểm bản đồ hệ thống M0/M1/M2; được copy vào dự án mới
    references/
      pipeline.md              11 bước: mục đích, đầu ra, tiêu chí xong
      rules.md                 35 luật, đánh số để trích dẫn
      decisions.md             các nhánh khi user chỉ có ý tưởng: đề xuất hay hỏi, ràng buộc, dừng cứng
      craft.md                 code đúng cho một lát: API, 4 trạng thái màn hình, tranh chấp, tiền, tiếp cận
      ontology.md              bản đồ: 4 lớp, 5 cột quan hệ, 7 câu hỏi, script kiểm, giao thức đánh giá
      memory.md                định dạng STATE.md + PROGRESS.md
      quality.md               bằng chứng, mức test, ba lần thử, tìm nguyên nhân gốc
      free-tier.md             chọn nền tảng + database, số đã kiểm ngày 2026-12-11
    templates/                 sinh ra khi scaffold project
      AGENTS.md  docs-README.md  skills-README.md
  scripts/
    install.sh                 cài bản EN (backup vào .backups/, giữ 3 bản)
    check-parity.sh            báo khi VI và EN lệch nhau (chỉ có ở bản local)
    new-project.sh             tạo cây dự án theo pipeline
  tests/run.sh                 test hồi quy: checker ERD + đủ file giai đoạn
  .gitignore                   bỏ qua bản VI, trial, backup và rác hệ điều hành
```

## Chỉ push bản EN

Repo trên git chỉ có `src/en/ship`, `scripts/install.sh`, `scripts/new-project.sh`, `tests/` và
`README.md`. `.gitignore` giữ những thứ sau ở lại máy, không đẩy lên:

| Bị bỏ qua | Vì sao |
|---|---|
| `src/vi/` | bản tiếng Việt bạn dùng để sửa; bản cài và bản push là EN |
| `trials/` | ba kịch bản thử, có thư mục `.git` lồng nhau, không thuộc bộ kit |
| `TODOS.md` | ghi chú nội bộ, không phải tài liệu cho người dùng bộ kit |
| `scripts/check-parity.sh` | chỉ có nghĩa khi `src/vi/` còn trên máy |

`tests/run.sh` tự bỏ qua phần kiểm VI khi không thấy `src/vi/`, nên một bản clone chỉ có EN vẫn
chạy test xanh.

## Dùng

```bash
./scripts/install.sh                          # cài global cho OpenCode
./scripts/new-project.sh ../du-an-cua-toi      # tạo dự án mới ở bước 0
./scripts/new-project.sh ../api --engineer     # cùng cây, dòng chủ sản phẩm là kỹ sư
./scripts/check-parity.sh                     # kiểm VI/EN (chỉ khi còn src/vi)
./tests/run.sh                                # test checker ERD + cấu trúc bộ kit
```

Sau khi cài, mở phiên mới và nói việc cần làm. Agent thấy skill `ship` và đi theo pipeline.

## Nguyên tắc

1. **Giấy tờ trên đĩa, không phải lời nói.** Không có file thì không tính là xong.
2. **Hai bộ nhớ, hai việc.** `STATE.md` là ảnh chụp, `PROGRESS.md` là nhật ký.
3. **Viết nháp trước, hỏi sau.** Đa số người dùng chỉ đưa ý tưởng: agent viết giấy tờ từ mặc
   định, ghi giả định, rồi hỏi tối đa 2 câu để sửa. Phỏng vấn đầy đủ chỉ khi họ muốn.
4. **Triển khai sớm.** Bước 6 đã có URL thật, không phải bước cuối.
5. **Đi dọc, không đi ngang.** Mỗi lượt một hành vi, xuyên database → API → giao diện.
6. **Không mặc định thương hiệu.** Nền tảng chọn theo free tier, lý do ghi vào ADR.
7. **Không bịa.** Giá, giới hạn, phiên bản phải tra, có nguồn và ngày.

## Trạng thái

**Đã xong — khung chạy được:** pipeline 11 bước, 35 luật, định dạng bộ nhớ, bản đồ kiến trúc,
bố cục code có ranh giới web/api, 3 template dự án, 3 script, scaffold tạo đúng cây thư mục.
Lõi viết ít code của Ponytail nằm sẵn trong `craft.md` và `quality.md` — không cần cài skill ngoài.

**Đã xong — nội dung bước 0–11:** mỗi bước có bộ câu hỏi, quy trình, khuôn giấy tờ, tiêu chí
xong và lỗi thường gặp. `quality.md` giữ bằng chứng và chống lặp lỗi; `check-erd.sh` kiểm hình
ERD; bước 4 chứng minh database dựng lại từ 0; bước 5 chốt quyền và validate; bước 6 có URL
thật hoặc profile local; bước 7–8 là vòng lát cắt; bước 9–11 lo vận hành, khai trương và bảo trì.

**Chưa xong:** bộ eval, một dự án pilot thật, và recipe từng nền tảng.
Không còn bước nào chỉ dựa vào văn bản `pipeline.md`.

Nghĩa là: chạy hôm nay thì agent đi đúng thứ tự, bước nào cũng có quy trình riêng và khuôn giấy
tờ. Xem `TODOS.md` để biết việc còn lại.
