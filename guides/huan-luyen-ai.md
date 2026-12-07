# Huấn luyện AI

Cập nhật: 2026-12-07

Tài liệu kỹ thuật cho người làm công nghệ và kỹ thuật AI: khi nào cần huấn luyện, chọn cơ chế nào, chuẩn bị dữ liệu, hạ tầng và chi phí, đánh giá, vận hành và pháp lý. Trọng tâm là mô hình ngôn ngữ lớn (LLM); học máy truyền thống có một chương riêng ở cuối.

Chưa quen các khái niệm parameter (tham số), loss (độ sai), overfitting (học tủ), pre-training (huấn luyện trước), fine-tuning (tinh chỉnh)? Đọc [Huấn luyện AI: nhập môn](huan-luyen-ai-nhap-mon.md) trước, khoảng 20 phút.

**Ví dụ xuyên suốt:** xây hệ thống **dịch văn bản Hán Nôm sang tiếng Việt**. Mỗi chương có một mục "Áp dụng cho Hán Nôm". [Chương 13](#13-ví-dụ-xuyên-suốt-dịch-hán-nôm-sang-tiếng-việt) đi trọn từ đầu đến cuối.

## Đọc theo vai trò

| Bạn là | Đọc |
| --- | --- |
| Mới hoàn toàn | [Nhập môn](huan-luyen-ai-nhap-mon.md) → [chương 0](#0-bản-đồ-thang-7-bậc) → [chương 1](#1-có-cần-huấn-luyện-không) → [chương 13](#13-ví-dụ-xuyên-suốt-dịch-hán-nôm-sang-tiếng-việt) |
| Dev đã dùng AI qua API | Chương 0–4, rồi 8 (đánh giá) và 10 (bảo mật, pháp lý) |
| Kỹ sư ML | Chương 4–9 và các phụ lục |
| Người quyết định có làm hay không | Chương 0, 1, 2, 7 (chi phí), 12 (quy trình) |

## Mục lục

- [0. Bản đồ: thang 7 bậc](#0-bản-đồ-thang-7-bậc)
- [1. Có cần huấn luyện không](#1-có-cần-huấn-luyện-không)
- [2. Xác định bài toán và tiêu chí thành công](#2-xác-định-bài-toán-và-tiêu-chí-thành-công)
- [3. Chưa cần huấn luyện: prompt, RAG, tool use](#3-chưa-cần-huấn-luyện-prompt-rag-tool-use)
- [4. Dữ liệu huấn luyện](#4-dữ-liệu-huấn-luyện)
- [5. Các cơ chế huấn luyện](#5-các-cơ-chế-huấn-luyện)
- [6. Chọn model gốc](#6-chọn-model-gốc)
- [7. Hạ tầng và chi phí](#7-hạ-tầng-và-chi-phí)
- [8. Đánh giá](#8-đánh-giá)
- [9. Triển khai và vận hành](#9-triển-khai-và-vận-hành)
- [10. Bảo mật và pháp lý](#10-bảo-mật-và-pháp-lý)
- [11. Học máy truyền thống](#11-học-máy-truyền-thống)
- [12. Quy trình một vòng huấn luyện](#12-quy-trình-một-vòng-huấn-luyện)
- [13. Ví dụ xuyên suốt: dịch Hán Nôm sang tiếng Việt](#13-ví-dụ-xuyên-suốt-dịch-hán-nôm-sang-tiếng-việt)
- [Phụ lục A. Code mẫu](#phụ-lục-a-code-mẫu)
- [Phụ lục B. Công cụ](#phụ-lục-b-công-cụ)
- [Phụ lục C. Thuật ngữ](#phụ-lục-c-thuật-ngữ)
- [Nguồn](#nguồn)

## 0. Bản đồ: thang 7 bậc

Có nhiều cách làm một model giỏi hơn ở việc của bạn. Xếp từ rẻ đến đắt:

| Bậc | Cách | Model có đổi không | Hợp khi | Chi phí, công sức |
| --- | --- | --- | --- | --- |
| 0 | **Prompt** (yêu cầu), few-shot (kèm vài ví dụ mẫu) | Không | Luôn thử trước | Rất thấp |
| 1 | **RAG** (truy xuất tài liệu rồi đưa kèm câu hỏi) | Không | Cần kiến thức riêng, hay thay đổi, cần trích nguồn | Thấp–vừa |
| 2 | **Tool use** (cho model gọi công cụ, API, cơ sở dữ liệu) | Không | Cần dữ liệu thật, tính toán chính xác, thao tác hệ thống | Vừa |
| 3 | **Fine-tuning** (tinh chỉnh): SFT, LoRA, QLoRA | Có, một phần | Cần định dạng, văn phong, kỹ năng hẹp ổn định; muốn model nhỏ chạy rẻ | Vừa–cao |
| 4 | **Preference tuning** (tinh chỉnh theo ưu tiên): RLHF, DPO | Có | Cần chỉnh hành vi: chọn câu trả lời tốt hơn, an toàn hơn | Cao |
| 5 | **Continued pre-training** (huấn luyện trước tiếp) | Có, nhiều | Ngôn ngữ hoặc lĩnh vực model gần như chưa thấy | Rất cao |
| 6 | **Pre-training** từ đầu | Tạo model mới | Gần như chỉ dành cho tổ chức xây model nền | Cực cao |

Ngoài thang còn có **distillation** (chưng cất): dùng model lớn sinh dữ liệu để dạy model nhỏ, giữ phần lớn chất lượng mà chạy rẻ hơn. Xem [mục 5.4](#54-distillation-chưng-cất).

**Nguyên tắc:** chỉ lên bậc trên khi đã **đo được** bậc dưới không đủ. Các bậc cộng dồn, không thay thế nhau: model fine-tune vẫn thường dùng kèm prompt tốt và RAG.

**Áp dụng cho Hán Nôm:** bắt đầu ở bậc 0 (prompt model mạnh), lên bậc 1 (RAG với từ điển và các cặp câu đã dịch), rồi bậc 3 (LoRA trên kho câu song song) vì chữ Nôm là phần model chung làm kém. Bậc 5 chỉ cân nhắc khi có kho văn bản Hán Nôm số hoá rất lớn.

## 1. Có cần huấn luyện không

```mermaid
flowchart TD
    A["Đã có bộ đánh giá và kết quả bậc 0?"] -->|Chưa| B["Làm bộ đánh giá, thử prompt trước"]
    A -->|Có, chưa đạt| C{"Lỗi chủ yếu do đâu?"}
    C -->|"Thiếu kiến thức, tài liệu riêng"| D["Bậc 1: RAG"]
    C -->|"Cần dữ liệu thật, tính toán"| E["Bậc 2: Tool use"]
    C -->|"Sai định dạng, văn phong, kỹ năng hẹp"| F["Bậc 3: Fine-tuning"]
    C -->|"Đúng nhưng chọn câu chưa tốt, chưa an toàn"| G["Bậc 4: Preference tuning"]
    C -->|"Model không hiểu ngôn ngữ, ký hiệu của lĩnh vực"| H["Bậc 5: Continued pre-training"]
    C -->|"Chi phí, độ trễ quá cao"| I["Distillation, model nhỏ hơn"]
```

### Triệu chứng và cách xử lý

| Triệu chứng | Thường do | Thử trước |
| --- | --- | --- |
| Trả lời sai sự thật về sản phẩm, quy định nội bộ | Thiếu kiến thức | RAG |
| Kiến thức thay đổi hằng tuần | Thiếu kiến thức, cần cập nhật | RAG (fine-tune không theo kịp) |
| Trả lời đúng ý nhưng sai định dạng JSON, sai mẫu | Thiếu kỹ năng định dạng | Prompt + structured output; vẫn sai thì fine-tune |
| Văn phong không giống văn bản chuẩn của bạn | Thiếu kỹ năng văn phong | Few-shot; không đủ thì fine-tune |
| Model lớn làm tốt nhưng quá đắt, quá chậm | Chi phí | Distillation sang model nhỏ |
| Không đọc được ký hiệu, chữ viết đặc thù | Model chưa thấy dữ liệu loại này | Fine-tune; nặng thì continued pre-training |

### Lý do sai khi muốn huấn luyện

- **"Để model nhớ tài liệu của mình."** Fine-tune dạy kiến thức kém hiệu quả: model nhớ không đầy đủ, không trích được nguồn, tài liệu đổi phải huấn luyện lại. Dùng RAG.
- **"Để model không bịa nữa."** Fine-tune không loại bỏ hallucination (bịa thông tin). RAG kèm trích nguồn và đánh giá mới giảm được.
- **"Có dữ liệu thì phải dùng."** Không có bộ đánh giá thì không biết huấn luyện làm tốt lên hay tệ đi.
- **"Prompt dài quá, fine-tune cho gọn."** Đúng là một lý do hợp lệ, nhưng chỉ đáng khi lưu lượng lớn. Tính chi phí ở [chương 7](#7-hạ-tầng-và-chi-phí) trước.

**Áp dụng cho Hán Nôm:** lỗi của model chung chia hai loại. Hán văn: model lớn đã thấy nhiều văn bản chữ Hán, dịch khá nhưng hay sai tên riêng, điển cố, thuật ngữ triều chính, nên thử RAG (từ điển, các câu đã dịch). Chữ Nôm: model đọc sai hoặc không nhận ra nhiều chữ, đây là thiếu kỹ năng, nên cần fine-tune.

## 2. Xác định bài toán và tiêu chí thành công

Viết rõ trước khi làm bất cứ thứ gì:

| Mục | Câu hỏi | Ví dụ Hán Nôm |
| --- | --- | --- |
| Đầu vào | Dữ liệu vào là gì, dạng nào? | Văn bản Hán hoặc Nôm đã số hoá (Unicode), mỗi lần một câu hoặc một đoạn. Ảnh mộc bản cần OCR là bài toán riêng, ngoài phạm vi |
| Đầu ra | Cần trả ra gì? | Phiên âm (Hán Việt hoặc quốc ngữ) + dịch nghĩa + chú thích từ khó |
| Người dùng | Ai dùng, dùng để làm gì? | Người nghiên cứu cần bản dịch nháp để hiệu đính, không phải bản dịch xuất bản |
| Chỉ số nghiệp vụ | Thành công đo bằng gì? | Thời gian hiệu đính một trang giảm từ 60 xuống 20 phút |
| Chỉ số kỹ thuật | Đo tự động bằng gì? | Độ chính xác phiên âm theo từng chữ; chrF cho bản dịch; điểm chuyên gia 1–5 |
| Ngưỡng chấp nhận | Đạt bao nhiêu thì dùng được? | Phiên âm đúng ≥ 95% số chữ; điểm chuyên gia trung bình ≥ 3,5 |
| Baseline | Hiện làm thế nào, tốt cỡ nào? | Chuyên gia dịch tay; model chung chưa tinh chỉnh |
| Ràng buộc | Chi phí, độ trễ, chạy ở đâu? | Chạy được trên máy chủ riêng có 1 GPU; tài liệu không gửi ra ngoài |

### Làm bộ đánh giá trước khi huấn luyện

Bộ đánh giá (**eval set**) là tài sản quan trọng nhất của dự án. Không có nó, mọi quyết định "tốt hơn" đều là cảm tính.

- **Kích thước:** bắt đầu 100–300 mẫu đủ đa dạng; mở rộng dần khi gặp lỗi mới.
- **Phủ các trường hợp:** dễ, khó, ngoài phạm vi, trường hợp biên. Hán Nôm: thơ, văn xuôi, văn bia, văn bản hành chính; chữ dị thể; câu có tên riêng, điển cố.
- **Đáp án do chuyên gia làm hoặc duyệt**, không lấy từ output của model đang đánh giá.
- **Giữ kín:** không bao giờ đưa vào dữ liệu huấn luyện, không đưa vào ví dụ few-shot.
- **Có phiên bản:** đánh số `eval-v1`, `eval-v2`; so sánh model chỉ trên cùng một phiên bản.

## 3. Chưa cần huấn luyện: prompt, RAG, tool use

### 3.1 Prompt và few-shot

Làm hết những việc sau rồi mới kết luận bậc 0 không đủ:

- Mô tả vai trò, bối cảnh, định dạng đầu ra, cách xử lý khi không chắc chắn.
- Đưa 3–8 ví dụ mẫu (**few-shot**) gần với đầu vào thật.
- Bắt model trả về đúng cấu trúc (JSON schema, **structured output**) nếu API hỗ trợ.
- Thử model mạnh nhất có thể trước, để biết trần chất lượng. Sau đó mới tìm model rẻ hơn.

### 3.2 RAG

RAG (Retrieval-Augmented Generation, sinh câu trả lời có truy xuất) gồm hai pha:

```mermaid
flowchart LR
    subgraph prep ["Chuẩn bị (một lần, cập nhật định kỳ)"]
        D["Tài liệu"] --> C["Chia đoạn<br/>(chunking)"] --> E["Tạo embedding<br/>(vector biểu diễn nghĩa)"] --> V["Kho vector"]
    end
    subgraph ask ["Mỗi câu hỏi"]
        Q["Câu hỏi"] --> R["Tìm đoạn liên quan"] --> K["Xếp hạng lại<br/>(rerank)"] --> P["Đưa kèm vào prompt"] --> L["LLM trả lời, trích nguồn"]
    end
    V --> R
```

| Thành phần | Lựa chọn | Lưu ý |
| --- | --- | --- |
| Chia đoạn (chunking) | Theo cấu trúc tài liệu (mục, đoạn), 200–800 token, chồng lấn 10–20% | Cắt giữa câu, giữa bảng làm mất nghĩa |
| Embedding | Model embedding đa ngữ, hỗ trợ tiếng Việt | Đo trên dữ liệu của bạn, đừng chỉ nhìn bảng xếp hạng chung |
| Tìm kiếm | **Hybrid**: vector (theo nghĩa) + từ khoá (BM25) | Từ khoá bắt tốt tên riêng, mã số, chữ hiếm mà vector bỏ sót |
| Rerank | Model xếp hạng lại 20–50 đoạn đầu, giữ 3–8 đoạn | Thường tăng chất lượng rõ rệt với chi phí nhỏ |
| Phân quyền | Lọc theo quyền người hỏi **trước** khi đưa vào prompt | Không lọc thì model trả lời bằng tài liệu người hỏi không được xem |

Lỗi thường gặp:

- Tìm sai đoạn, model trả lời sai một cách tự tin. Đo riêng chất lượng truy xuất (recall@k: đoạn đúng có nằm trong k đoạn tìm được không).
- Đưa quá nhiều đoạn: model dùng thông tin ở đầu và cuối ngữ cảnh tốt hơn ở giữa ([Lost in the Middle](https://arxiv.org/abs/2307.03172)).
- Tài liệu cũ và mới mâu thuẫn, không có ngày hiệu lực để model chọn.

### 3.3 Tool use

Cho model gọi hàm, API, truy vấn cơ sở dữ liệu thay vì đoán. Hợp với số liệu, tính toán, trạng thái thời gian thực. Model chỉ quyết định **gọi gì với tham số gì**; kết quả do hệ thống trả về, nên chính xác.

**Áp dụng cho Hán Nôm:**

- **RAG từ điển:** với mỗi chữ hoặc cụm trong câu, tra từ điển Hán Việt, từ điển chữ Nôm, danh sách tên riêng, điển cố; đưa các mục tìm được vào prompt.
- **RAG bộ nhớ dịch (translation memory):** tìm 3–5 cặp câu đã dịch giống nhất làm ví dụ few-shot động.
- **Tool tra cứu:** hàm `tra_chu(c)` trả về các cách đọc và nghĩa của một chữ; model gọi khi gặp chữ không chắc. Tìm kiếm từ khoá theo đúng ký tự quan trọng hơn tìm theo nghĩa, vì chữ hiếm thường bị embedding biểu diễn kém.

## 4. Dữ liệu huấn luyện

### 4.1 Nguồn dữ liệu

| Nguồn | Chất lượng | Rủi ro |
| --- | --- | --- |
| Dữ liệu chuyên gia làm, đã duyệt | Cao nhất | Đắt, chậm |
| Log sử dụng thật (câu hỏi + câu trả lời đã được sửa) | Sát thực tế | Chứa dữ liệu cá nhân; cần đồng ý và ẩn danh |
| Dữ liệu công khai | Đa dạng | License, chất lượng không đều, trùng lặp |
| Dữ liệu tổng hợp (model lớn sinh ra) | Nhanh, rẻ | Lặp lỗi của model sinh; điều khoản sử dụng có thể cấm dùng output để huấn luyện model cạnh tranh, cần đọc kỹ |

### 4.2 Định dạng

Phổ biến nhất là **JSONL**: mỗi dòng một mẫu.

**SFT, dạng hội thoại** (mỗi mẫu là một cuộc hội thoại mẫu):

```json
{"messages": [
  {"role": "system", "content": "Bạn phiên âm và dịch văn bản Hán Nôm sang tiếng Việt."},
  {"role": "user", "content": "南國山河南帝居"},
  {"role": "assistant", "content": "Phiên âm: Nam quốc sơn hà Nam đế cư\nDịch nghĩa: Sông núi nước Nam thì vua Nam ở"}
]}
```

Trong file thật, mỗi mẫu nằm trên **một dòng**; ví dụ trên xuống dòng cho dễ đọc.

**Preference, dạng cặp ưu tiên** (cho DPO và các cách tương tự):

```json
{"prompt": "𤾓𢆥𥪞𡎝𠊛些", "chosen": "Trăm năm trong cõi người ta", "rejected": "Trăm năm trong cõi người kia"}
```

Câu Nôm trên là câu mở đầu Truyện Kiều, dùng làm ví dụ minh hoạ định dạng. Hãy kiểm lại từng chữ với bản Nôm gốc trước khi dùng làm dữ liệu thật.

### 4.3 Cần bao nhiêu dữ liệu

| Cơ chế | Quy mô thường gặp | Ghi chú |
| --- | --- | --- |
| Few-shot (bậc 0) | 3–8 ví dụ | Trong prompt |
| SFT / LoRA cho một việc hẹp | Vài trăm đến vài nghìn mẫu chất lượng cao | LIMA tinh chỉnh với 1.000 mẫu chọn lọc vẫn đạt kết quả tốt ([nguồn](https://arxiv.org/abs/2305.11206)) |
| SFT cho kỹ năng khó, ngôn ngữ ít tài nguyên | Hàng chục nghìn mẫu trở lên | Tăng dần, đo sau mỗi lần tăng |
| Preference (DPO) | Vài nghìn đến vài chục nghìn cặp | Cặp phải khác nhau rõ về chất lượng |
| Continued pre-training | Từ hàng trăm triệu token trở lên | Cần trộn dữ liệu chung để không quên kiến thức cũ |

Cách làm thực tế: huấn luyện với 25%, 50%, 100% dữ liệu và vẽ đường kết quả trên bộ đánh giá. Đường còn đi lên thì thêm dữ liệu còn đáng; đường đã phẳng thì nên cải thiện chất lượng dữ liệu hoặc đổi cách làm.

### 4.4 Làm sạch

- **Khử trùng lặp** (cả trùng gần đúng): dữ liệu lặp làm model học thuộc.
- **Kiểm tra rò rỉ:** không mẫu nào trong eval set được nằm trong dữ liệu huấn luyện (**contamination**).
- **Chuẩn hoá Unicode:** tiếng Việt có hai cách mã hoá dấu (NFC dựng sẵn và NFD tổ hợp). Văn bản từ nhiều nguồn trộn lẫn sẽ làm cùng một chữ thành hai chuỗi khác nhau. Chuẩn hoá hết về **NFC**.
- **Ẩn danh:** xoá hoặc thay thế tên, số điện thoại, email, số giấy tờ.
- **Kiểm định ngẫu nhiên:** đọc tay ít nhất 50–100 mẫu sau mỗi bước xử lý tự động.

### 4.5 Chia tập

Train / validation / test như trong [nhập môn](huan-luyen-ai-nhap-mon.md#chia-dữ-liệu-thành-ba-phần), thêm hai lưu ý:

- **Chia theo nhóm, không theo dòng:** các câu cùng một tác phẩm, một văn bản phải nằm cùng một tập. Chia theo dòng thì model gặp lại ngữ cảnh rất giống ở tập test, điểm cao giả tạo.
- Eval set ở [chương 2](#2-xác-định-bài-toán-và-tiêu-chí-thành-công) chính là test set; giữ cố định giữa các lần thử.

**Áp dụng cho Hán Nôm:**

- **Nguồn song song:** văn bản gốc (đã hết thời hạn bảo hộ) ghép với phiên âm, dịch nghĩa. Bản dịch hiện đại **có bản quyền**: chỉ dùng khi được phép, xem [chương 10](#10-bảo-mật-và-pháp-lý).
- **Gióng câu (alignment):** ghép đúng từng câu gốc với câu dịch; sai gióng là nguồn lỗi lớn nhất của dữ liệu dịch.
- **Chữ dị thể và chữ hiếm:** nhiều chữ Nôm nằm ở các vùng mở rộng của Unicode (CJK Extension B trở đi). Chuẩn hoá dị thể về một dạng theo quy ước thống nhất, ghi quy ước vào data card.
- **Tokenizer:** đếm số token cho một câu Nôm bằng tokenizer của model định dùng. Chữ hiếm thường bị tách thành nhiều token byte, làm câu dài ra và model học khó hơn.
- **Hai loại mẫu:** phiên âm (Nôm sang quốc ngữ, gần như một chữ một âm, nhưng một chữ có thể có nhiều cách đọc) và dịch nghĩa (Hán văn sang tiếng Việt hiện đại). Gắn nhãn loại mẫu để đánh giá riêng.

## 5. Các cơ chế huấn luyện

### 5.1 SFT: full fine-tuning, LoRA, QLoRA

**SFT** (Supervised Fine-Tuning, tinh chỉnh có giám sát): cho model học từ các cặp đầu vào và đầu ra mẫu. Loss chỉ tính trên phần trả lời, không tính trên phần câu hỏi.

| Cách | Cập nhật gì | Bộ nhớ | Chất lượng | Khi nào dùng |
| --- | --- | --- | --- | --- |
| **Full fine-tuning** | Toàn bộ parameter | Rất lớn, khoảng 16 byte mỗi parameter với Adam ([nguồn](https://arxiv.org/abs/1910.02054)) | Cao nhất khi đủ dữ liệu | Dữ liệu rất lớn, có cụm GPU |
| **LoRA** | Giữ nguyên model gốc, chỉ học hai ma trận nhỏ thêm vào mỗi lớp ([nguồn](https://arxiv.org/abs/2106.09685)) | Model gốc + một phần nhỏ | Gần full fine-tuning với phần lớn việc hẹp | Mặc định cho đa số trường hợp |
| **QLoRA** | Như LoRA, model gốc được nén 4-bit khi huấn luyện ([nguồn](https://arxiv.org/abs/2305.14314)) | Nhỏ nhất: bài báo gốc tinh chỉnh model 65 tỷ parameter trên một GPU 48 GB | Gần LoRA, chậm hơn một chút | GPU ít bộ nhớ |

**LoRA hoạt động thế nào:** thay vì cập nhật ma trận trọng số lớn W, LoRA học thêm hai ma trận nhỏ A và B sao cho phần thay đổi bằng B×A. Hai ma trận này có hạng (**rank**, ký hiệu r) thấp, nên số parameter cần học chỉ bằng một phần rất nhỏ. Sau khi huấn luyện, có thể gộp (**merge**) phần thay đổi vào model gốc, hoặc giữ riêng thành file **adapter** vài chục đến vài trăm MB.

Siêu tham số (**hyperparameter**) thường dùng làm điểm bắt đầu. Đây không phải giá trị chuẩn; luôn chỉnh theo kết quả trên validation set:

| Hyperparameter | Điểm bắt đầu phổ biến | Ảnh hưởng |
| --- | --- | --- |
| `r` (rank) | 8–64 | Lớn hơn thì học được nhiều hơn, dễ học tủ hơn |
| `lora_alpha` | Bằng 1–2 lần `r` | Độ mạnh của phần LoRA |
| Learning rate (tốc độ học) | 1e-4 đến 2e-4 với LoRA; nhỏ hơn nhiều với full fine-tuning | Cao quá thì loss dao động, model hỏng; thấp quá thì học chậm |
| Số epoch (lượt học) | 1–3 | Nhiều quá thì học tủ |
| Target modules | Tất cả lớp tuyến tính | Áp LoRA vào càng nhiều lớp thì càng giống full fine-tuning |

Rủi ro cần theo dõi:

- **Học tủ:** validation loss đi lên trong khi training loss vẫn giảm. Dừng sớm, giảm epoch, thêm dữ liệu.
- **Quên kiến thức cũ (catastrophic forgetting):** model giỏi việc mới nhưng kém đi ở việc khác ([nguồn](https://arxiv.org/abs/2308.08747)). Đánh giá thêm một bộ câu hỏi chung trước và sau khi huấn luyện; trộn thêm một ít dữ liệu chung nếu cần.
- **Sai chat template:** mỗi model có định dạng hội thoại riêng; huấn luyện và chạy thật phải dùng cùng một template.

### 5.2 Preference tuning: RLHF, DPO và các biến thể

Dùng khi model đã trả lời được, nhưng cần học **chọn câu tốt hơn** theo tiêu chí khó viết thành đáp án duy nhất: hữu ích hơn, tự nhiên hơn, an toàn hơn.

| Cách | Cách làm | Dữ liệu | Độ phức tạp |
| --- | --- | --- | --- |
| **RLHF** | Huấn luyện một reward model (model chấm điểm) từ đánh giá của người, rồi dùng học tăng cường (thường là PPO) để tối ưu model theo điểm đó ([InstructGPT](https://arxiv.org/abs/2203.02155)) | Cặp so sánh do người chấm | Cao: nhiều model, khó ổn định |
| **DPO** | Học trực tiếp từ cặp "chọn / loại", không cần reward model riêng ([nguồn](https://arxiv.org/abs/2305.18290)) | Cặp `prompt, chosen, rejected` | Thấp hơn nhiều, phổ biến nhất hiện nay |
| **ORPO** | Gộp SFT và học ưu tiên vào một bước ([nguồn](https://arxiv.org/abs/2403.07691)) | Cặp ưu tiên | Thấp |
| **KTO** | Chỉ cần nhãn "tốt / không tốt" cho từng câu, không cần ghép cặp ([nguồn](https://arxiv.org/abs/2402.01306)) | Câu trả lời + nhãn đúng/sai | Thấp; dễ thu thập từ nút thích/không thích |
| **RLAIF, Constitutional AI** | AI chấm hoặc góp ý theo bộ nguyên tắc thay cho người ([nguồn](https://arxiv.org/abs/2212.08073)) | Bộ nguyên tắc + model chấm | Giảm công người, cần kiểm chất lượng model chấm |

Thứ tự thường gặp: SFT trước để model biết làm việc, rồi DPO để chỉnh độ ưu tiên.

### 5.3 Continued pre-training

Tiếp tục huấn luyện kiểu pre-training (đoán token tiếp theo) trên khối văn bản thô lớn của một ngôn ngữ hoặc lĩnh vực, trước khi SFT.

- **Hợp khi:** model gần như chưa thấy loại văn bản này, kể cả few-shot cũng không hiểu.
- **Cần:** từ hàng trăm triệu token văn bản sạch; thường trộn thêm dữ liệu chung để giữ kiến thức cũ.
- **Cân nhắc mở rộng tokenizer** khi ngôn ngữ mới bị tách thành quá nhiều token; việc này phức tạp và cần huấn luyện thêm nhiều.

### 5.4 Distillation (chưng cất)

Dùng model lớn (**teacher**) sinh câu trả lời cho nhiều đầu vào, rồi SFT model nhỏ (**student**) trên dữ liệu đó ([ý tưởng gốc](https://arxiv.org/abs/1503.02531)).

- **Lợi ích:** model nhỏ rẻ hơn, nhanh hơn, tự chạy được.
- **Bắt buộc:** lọc output của teacher bằng bộ kiểm tra hoặc chuyên gia; student học cả lỗi của teacher.
- **Pháp lý:** đọc điều khoản của nhà cung cấp teacher về việc dùng output để huấn luyện model khác.

### 5.5 Pre-training từ đầu

Hầu như không dành cho dự án ứng dụng. Theo nghiên cứu Chinchilla, huấn luyện tối ưu về tính toán cần khoảng 20 token dữ liệu cho mỗi parameter ([nguồn](https://arxiv.org/abs/2203.15556)): model 7 tỷ parameter cần khoảng 140 tỷ token, chưa tính chi phí GPU, đội ngũ, nhiều lần thử. Chỉ cân nhắc khi xây model nền cho một ngôn ngữ hoặc lĩnh vực mà không model mở nào đáp ứng.

### So sánh nhanh

| | SFT / LoRA | DPO | Continued pre-training | Distillation |
| --- | --- | --- | --- | --- |
| Dạy gì | Kỹ năng, định dạng, văn phong | Chọn câu tốt hơn | Ngôn ngữ, lĩnh vực mới | Năng lực của model lớn cho model nhỏ |
| Dữ liệu | Cặp vào–ra | Cặp chọn–loại | Văn bản thô | Output của teacher đã lọc |
| GPU (model 7–8 tỷ) | 1 GPU 16–24 GB với QLoRA/LoRA | Tương tự SFT, nhiều bộ nhớ hơn một chút | Nhiều GPU | Như SFT |

**Áp dụng cho Hán Nôm:**

1. **LoRA SFT** trên cặp câu phiên âm và dịch nghĩa: phần chính, dạy model đọc chữ Nôm và văn phong dịch.
2. **DPO** khi chuyên gia hiệu đính: mỗi lần sửa bản dịch tạo ra một cặp "bản đã sửa (chosen) / bản của model (rejected)".
3. **Distillation:** dùng model lớn nhất dịch phần Hán văn, chuyên gia duyệt, rồi dạy model nhỏ tự chạy trên máy chủ riêng.
4. **Continued pre-training:** chỉ khi có kho văn bản Hán Nôm số hoá rất lớn và LoRA đã chạm trần.

## 6. Chọn model gốc

| | Model đóng qua API | Model open-weight (tải được weights) |
| --- | --- | --- |
| Chất lượng cao nhất | Thường mạnh nhất | Đã gần, tuỳ việc |
| Fine-tuning | Chỉ một số nhà cung cấp và một số model cho phép, qua API riêng; danh sách thay đổi thường xuyên, cần kiểm lại | Toàn quyền: LoRA, DPO, continued pre-training |
| Dữ liệu ra ngoài | Có, theo điều khoản nhà cung cấp | Không, nếu tự chạy |
| Vận hành | Nhà cung cấp lo | Tự lo GPU, serving, cập nhật |
| Chi phí | Theo token | Theo GPU, cố định hơn |

Tiêu chí chọn model open-weight:

- **License:** được dùng thương mại không, có giới hạn số người dùng không, có cấm dùng output để huấn luyện model khác không. Đọc file license trên trang model.
- **Năng lực tiếng Việt và lĩnh vực:** chạy thử trên eval set của bạn, đừng chỉ dựa vào bảng xếp hạng chung.
- **Kích thước:** chọn theo phần cứng chạy thật. Model 7–8 tỷ parameter nén 4-bit chạy được trên một GPU phổ thông.
- **Base hay instruct:** fine-tune việc hẹp thường bắt đầu từ bản **instruct** (đã biết hội thoại); continued pre-training thường bắt đầu từ bản **base**.
- **Context length** (độ dài ngữ cảnh) và **tokenizer:** đo số token cho văn bản của bạn.
- **Hệ sinh thái:** được Hugging Face, vLLM, Ollama hỗ trợ sẵn thì đỡ công rất nhiều.

**Áp dụng cho Hán Nôm:** chọn họ model đa ngữ được huấn luyện nhiều với chữ Hán (một số họ model của Trung Quốc và các model đa ngữ lớn), kiểm tra tokenizer có chứa chữ Nôm phổ biến không, và chạy eval set trên 2–3 ứng viên trước khi chọn.

## 7. Hạ tầng và chi phí

### 7.1 Bộ nhớ GPU cần cho từng việc

Ước lượng theo số byte mỗi parameter, **chưa tính** bộ nhớ cho activation (kết quả trung gian) và ngữ cảnh, thường cần thêm 20–50% hoặc hơn:

| Việc | Byte mỗi parameter | Model 8 tỷ parameter |
| --- | --- | --- |
| Chạy model, 16-bit | 2 | ~16 GB |
| Chạy model, nén 4-bit | ~0,5–0,6 | ~5 GB |
| LoRA, model gốc 16-bit | 2 + phần nhỏ cho adapter | ~16 GB + activation → GPU 24 GB, có bật gradient checkpointing |
| QLoRA, model gốc 4-bit | ~0,5–0,6 + phần nhỏ | ~5 GB + activation → GPU 12–16 GB |
| Full fine-tuning với Adam | ~16 ([nguồn](https://arxiv.org/abs/1910.02054)) | ~128 GB + activation → nhiều GPU 80 GB |

**Gradient checkpointing:** không lưu hết kết quả trung gian mà tính lại khi cần; giảm bộ nhớ, chậm hơn khoảng 20–30%.

### 7.2 Lựa chọn hạ tầng

| Lựa chọn | Hợp khi | Lưu ý |
| --- | --- | --- |
| Máy cá nhân có GPU 12–24 GB | Thử nghiệm QLoRA model nhỏ | Rẻ nhất để học và thử |
| Thuê GPU cloud theo giờ | Huấn luyện thật, model vừa | Tắt máy khi xong; lưu checkpoint ra ngoài |
| Dịch vụ fine-tune của nhà cung cấp model | Không muốn quản lý GPU | Ít quyền kiểm soát, dữ liệu gửi ra ngoài |
| Máy chủ riêng | Huấn luyện thường xuyên, dữ liệu không được ra ngoài | Chi phí đầu tư, cần người vận hành |

### 7.3 Công thức ước chi phí

```text
Chi phí huấn luyện ≈ số GPU × số giờ × giá thuê mỗi GPU mỗi giờ × số lần thử
```

**Số lần thử** là thừa số hay bị quên: thực tế thường cần 5–20 lần chạy để chọn dữ liệu và hyperparameter.

Ví dụ minh hoạ, giá thuê là **[GIẢ ĐỊNH]**, kiểm lại giá thực tế khi lập kế hoạch: QLoRA model 8 tỷ parameter, 5.000 mẫu, 2 epoch, chạy 3 giờ trên 1 GPU giá 2 USD/giờ, 10 lần thử → khoảng 60 USD tiền GPU. Chi phí lớn hơn thường nằm ở **làm dữ liệu và đánh giá** (công chuyên gia), không phải GPU.

Chi phí chạy thật cũng phải tính: model tự host tốn GPU 24/7 dù ít người dùng; model qua API tốn theo lượng dùng. So sánh hai cách ở mức lưu lượng dự kiến.

## 8. Đánh giá

| Loại | Đo gì | Ví dụ |
| --- | --- | --- |
| Tự động, có đáp án | Khớp đáp án | Exact match, F1, độ chính xác từng chữ; dịch máy: BLEU ([nguồn](https://aclanthology.org/P02-1040/)), chrF ([nguồn](https://aclanthology.org/W15-3049/)) |
| LLM-as-judge (model chấm) | Chất lượng khó đo bằng công thức | Model mạnh chấm 1–5 theo rubric (bảng tiêu chí) |
| Người chấm | Chất lượng thật | Chuyên gia chấm mù, không biết bản nào của model nào |
| Đo RAG riêng | Truy xuất và độ bám tài liệu | recall@k; câu trả lời có dựa trên đoạn được đưa vào không ([RAGAS](https://arxiv.org/abs/2309.15217)) |
| Red-teaming | An toàn, lạm dụng | Prompt injection, yêu cầu ngoài phạm vi, dữ liệu cá nhân |
| Hồi quy (regression) | Model mới có làm hỏng việc cũ không | Chạy lại toàn bộ eval set cũ cho mỗi phiên bản |

LLM-as-judge tiện nhưng có thiên lệch đã được ghi nhận: ưu tiên câu trả lời ở vị trí đầu, ưu tiên câu dài, ưu tiên output của chính nó ([nguồn](https://arxiv.org/abs/2306.05685)). Cách giảm: đảo thứ tự hai câu khi so sánh, rubric cụ thể, đối chiếu định kỳ với người chấm trên một mẫu nhỏ.

Quy tắc khi so sánh hai phiên bản:

- Cùng eval set, cùng prompt, cùng cấu hình sinh (temperature…).
- Báo cáo cả chỉ số tổng và chỉ số theo từng nhóm mẫu (dễ, khó, từng thể loại): điểm tổng tăng có thể che một nhóm bị tụt.
- Xem tận mắt 20–50 ví dụ thay đổi giữa hai phiên bản.

**Áp dụng cho Hán Nôm:**

- **Phiên âm:** độ chính xác theo từng chữ (character accuracy), vì đáp án gần như một–một.
- **Dịch nghĩa:** chrF hợp với tiếng Việt hơn BLEU khi chỉ có một bản dịch tham chiếu; luôn kèm chuyên gia chấm 1–5 về đúng nghĩa và văn phong, vì một câu Hán văn có nhiều cách dịch đúng.
- **Theo nhóm:** báo cáo riêng thơ, văn xuôi, văn bia; câu có chữ hiếm; câu có tên riêng, điển cố.

## 9. Triển khai và vận hành

### 9.1 Serving

| Công cụ | Hợp khi |
| --- | --- |
| [vLLM](https://docs.vllm.ai) | Phục vụ nhiều người dùng trên GPU, throughput cao, hỗ trợ nhiều adapter LoRA cùng lúc |
| [Ollama](https://ollama.com), [llama.cpp](https://github.com/ggml-org/llama.cpp) | Chạy trên máy cá nhân, CPU hoặc GPU nhỏ, định dạng GGUF |
| Dịch vụ của nhà cung cấp model | Không tự vận hành |

**Nén (quantization) khi chạy thật:** 8-bit hoặc 4-bit giảm bộ nhớ 2–4 lần. Luôn chạy lại eval set sau khi nén; việc hẹp, nhiều chữ hiếm như chữ Nôm có thể tụt rõ hơn mức trung bình.

**LoRA khi chạy thật:** gộp vào model gốc để đơn giản và nhanh hơn, hoặc giữ adapter riêng khi cần nhiều phiên bản, nhiều khách hàng dùng chung một model gốc.

### 9.2 Quản lý phiên bản

Một kết quả chỉ tái lập được khi biết đủ bốn thứ. Ghi lại cho mọi lần huấn luyện:

| Thành phần | Ghi gì |
| --- | --- |
| Dữ liệu | Phiên bản, hash, quy tắc làm sạch |
| Model | Model gốc + phiên bản, adapter, hyperparameter, seed |
| Prompt và cấu hình sinh | System prompt, chat template, temperature |
| Kết quả | Điểm trên từng eval set, ngày chạy |

Công cụ: [MLflow](https://mlflow.org) hoặc [Weights & Biases](https://wandb.ai) để theo dõi thí nghiệm; [Hugging Face Hub](https://huggingface.co/docs/hub) để lưu model và dữ liệu (đặt chế độ riêng tư).

### 9.3 Giám sát và vòng phản hồi

- **Theo dõi:** độ trễ, lỗi, tỉ lệ người dùng sửa hoặc đánh giá thấp, phân bố loại đầu vào.
- **Drift:** đầu vào thật lệch dần khỏi dữ liệu huấn luyện. Ví dụ Hán Nôm: hệ thống làm tốt văn thơ nhưng người dùng bắt đầu gửi nhiều văn bản hành chính, địa bạ.
- **Vòng phản hồi:** bản hiệu đính của người dùng → (được đồng ý) → dữ liệu SFT và DPO mới → huấn luyện lại định kỳ → đánh giá hồi quy → phát hành.
- **Rollback:** giữ phiên bản trước sẵn sàng; phát hành dần (một phần người dùng trước) khi có thể.

## 10. Bảo mật và pháp lý

### 10.1 Rủi ro kỹ thuật

| Rủi ro | Mô tả | Giảm thiểu |
| --- | --- | --- |
| Rò rỉ dữ liệu huấn luyện | Model có thể học thuộc và lặp lại nguyên văn dữ liệu huấn luyện, kể cả thông tin cá nhân | Ẩn danh trước khi huấn luyện; khử trùng lặp; thử trích xuất khi red-team |
| Đầu độc dữ liệu (data poisoning) | Dữ liệu bị cài mẫu xấu, nhất là dữ liệu thu từ người dùng | Kiểm duyệt dữ liệu phản hồi trước khi dùng huấn luyện |
| Prompt injection | Tài liệu RAG hoặc đầu vào chứa lệnh điều khiển model | Tách rõ dữ liệu và chỉ dẫn; giới hạn quyền của tool |
| Lộ dữ liệu khi dùng API | Dữ liệu gửi ra nhà cung cấp | Đọc điều khoản lưu trữ và dùng dữ liệu; tự host với dữ liệu nhạy cảm |

### 10.2 Pháp lý

- **Dữ liệu cá nhân (Việt Nam):** tuân thủ quy định về bảo vệ dữ liệu cá nhân hiện hành, bao gồm Luật Bảo vệ dữ liệu cá nhân và các văn bản hướng dẫn. Tra cứu văn bản và hiệu lực mới nhất tại [Cổng văn bản Chính phủ](https://vanban.chinhphu.vn); quy định về AI đang thay đổi nhanh, cần kiểm lại khi lập dự án.
- **Phục vụ người dùng ở châu Âu:** xem thêm [EU AI Act](https://artificialintelligenceact.eu/).
- **License model:** điều kiện dùng thương mại, giới hạn quy mô, ghi công.
- **License dữ liệu:** dữ liệu công khai không có nghĩa là được dùng để huấn luyện.
- **Điều khoản output:** một số nhà cung cấp cấm dùng output của họ để huấn luyện model cạnh tranh.

### 10.3 Tài liệu kèm theo

- **Data card:** nguồn, license, cách thu thập, làm sạch, ẩn danh, phân bố dữ liệu, giới hạn đã biết.
- **Model card:** model gốc, cách huấn luyện, kết quả đánh giá theo nhóm, giới hạn, cách dùng không phù hợp.

**Áp dụng cho Hán Nôm:** văn bản gốc cổ thường đã hết thời hạn bảo hộ, nhưng **bản phiên âm, bản dịch, chú thích hiện đại là tác phẩm có bản quyền** của người dịch hoặc đơn vị xuất bản. Ảnh chụp, bản số hoá của thư viện cũng có điều khoản sử dụng riêng. Ghi rõ nguồn và quyền sử dụng của từng phần dữ liệu trong data card; ưu tiên dữ liệu tự dịch, dữ liệu được cấp phép hoặc có giấy phép mở.

## 11. Học máy truyền thống

Không phải bài toán AI nào cũng cần LLM. Với **dữ liệu dạng bảng** (giao dịch, khách hàng, cảm biến), học máy truyền thống thường rẻ hơn, nhanh hơn, dễ giải thích hơn và chính xác hơn.

| Bài toán | Ví dụ | Hướng làm |
| --- | --- | --- |
| Phân loại | Giao dịch gian lận hay không, khách có rời bỏ không | Gradient boosting (XGBoost, LightGBM), hồi quy logistic |
| Dự báo số | Doanh số tuần sau, nhu cầu tồn kho | Gradient boosting, mô hình chuỗi thời gian |
| Phân nhóm | Nhóm khách hàng theo hành vi | K-means, phân cụm phân cấp |
| Gợi ý | Sản phẩm nên gợi ý | Lọc cộng tác, mô hình xếp hạng |
| Phát hiện bất thường | Cảm biến báo bất thường | Isolation Forest, thống kê |

Quy trình giống chương 12, với các khác biệt:

- **Feature engineering** (tạo đặc trưng) thường quan trọng hơn chọn model.
- Chỉ số theo bài toán: precision/recall/F1 hoặc AUC cho phân loại; MAE/RMSE cho dự báo. Với dữ liệu lệch lớp (ví dụ 1% gian lận), độ chính xác (accuracy) tổng gây hiểu nhầm.
- Huấn luyện thường chạy được trên CPU, vài phút đến vài giờ.
- Công cụ phổ biến: [scikit-learn](https://scikit-learn.org), XGBoost, LightGBM.

LLM vẫn hữu ích quanh bài toán dạng bảng: trích xuất dữ liệu có cấu trúc từ văn bản tự do, giải thích kết quả cho người dùng.

## 12. Quy trình một vòng huấn luyện

```mermaid
flowchart LR
    A["1. Bài toán<br/>tiêu chí"] --> B["2. Eval set<br/>baseline"] --> C["3. Bậc 0–2"] --> D{"Đạt?"}
    D -->|Có| H["8. Triển khai"]
    D -->|Không| E["4. Dữ liệu"] --> F["5. Huấn luyện"] --> G["6. Đánh giá"] --> I{"Đạt?"}
    I -->|Không| E
    I -->|Có| H --> J["9. Giám sát<br/>thu phản hồi"] --> E
```

| Bước | Đầu ra | Điều kiện đi tiếp (go/no-go) |
| --- | --- | --- |
| 1. Bài toán | Bảng ở [chương 2](#2-xác-định-bài-toán-và-tiêu-chí-thành-công) | Có chỉ số và ngưỡng chấp nhận được người quyết định đồng ý |
| 2. Eval set, baseline | `eval-v1`, điểm của cách làm hiện tại | Eval set được chuyên gia duyệt |
| 3. Bậc 0–2 | Điểm của prompt, RAG, tool use | Đạt ngưỡng thì dừng ở đây |
| 4. Dữ liệu | Dataset có phiên bản, data card | Đọc tay mẫu ngẫu nhiên đạt; không rò rỉ sang eval set |
| 5. Huấn luyện | Adapter hoặc model, nhật ký thí nghiệm | Loss hội tụ, không học tủ trên validation |
| 6. Đánh giá | Bảng điểm theo nhóm, so với baseline | Vượt bậc 0–2 rõ ràng; không tụt ở bộ hồi quy |
| 7. Review an toàn, pháp lý | Model card, kết quả red-team | Không còn vấn đề nghiêm trọng |
| 8. Triển khai | Model chạy thật, có rollback | Theo dõi được chỉ số chính |
| 9. Giám sát | Dữ liệu phản hồi, cảnh báo drift | Định kỳ quay lại bước 4 |

## 13. Ví dụ xuyên suốt: dịch Hán Nôm sang tiếng Việt

Một nhóm nghiên cứu cần bản dịch nháp cho các văn bản Hán Nôm đã số hoá, để chuyên gia hiệu đính nhanh hơn. Mọi con số dưới đây là **số liệu minh hoạ** cho cách ra quyết định, không phải kết quả đo thật.

### Bước 1: bài toán và eval set

- Đầu vào: câu hoặc đoạn Hán văn, chữ Nôm, Unicode. Đầu ra: phiên âm + dịch nghĩa.
- Eval set `eval-v1`: 300 câu do chuyên gia chọn và dịch; 150 câu Hán văn, 150 câu Nôm; phủ thơ, văn xuôi, văn bia, văn bản hành chính; 40 câu có chữ hiếm.
- Ngưỡng: phiên âm Nôm đúng ≥ 95% số chữ; dịch nghĩa được chuyên gia chấm trung bình ≥ 3,5/5.

### Bước 2: bậc 0, prompt

Model mạnh nhất có sẵn, prompt có vai trò, định dạng đầu ra, 5 ví dụ mẫu.

| | Phiên âm Nôm (đúng theo chữ) | Dịch nghĩa (chuyên gia, 1–5) |
| --- | --- | --- |
| Hán văn | — | 3,4 |
| Nôm | 71% | 2,6 |

Nhận xét: Hán văn gần đạt; lỗi chủ yếu ở tên riêng, điển cố, chức quan. Nôm kém xa ngưỡng: đọc sai nhiều chữ, có chữ bỏ qua.

### Bước 3: bậc 1, RAG

Thêm tra từ điển Hán Việt, từ điển chữ Nôm, danh sách tên riêng và điển cố; few-shot động lấy 5 cặp câu giống nhất từ 8.000 cặp đã có.

| | Phiên âm Nôm | Dịch nghĩa |
| --- | --- | --- |
| Hán văn | — | 3,8 (đạt) |
| Nôm | 83% | 3,1 |

Quyết định: **Hán văn dừng ở RAG**. Nôm vẫn dưới ngưỡng, lỗi còn lại là model không đọc đúng chữ, không phải thiếu tài liệu tra cứu → lên bậc 3.

### Bước 4: dữ liệu cho fine-tuning

- 8.000 cặp câu Nôm–quốc ngữ, đã gióng câu, chuẩn hoá NFC và dị thể; được phép sử dụng (tự làm hoặc được cấp phép).
- Chia theo tác phẩm: 90% train, 10% validation; `eval-v1` giữ nguyên, không trùng tác phẩm với train.
- Đọc tay 200 mẫu ngẫu nhiên: 3% sai gióng câu → sửa quy trình gióng, làm lại.

### Bước 5: huấn luyện

- Model gốc: model open-weight 7–8 tỷ parameter bản instruct, chọn sau khi chạy `eval-v1` trên 3 ứng viên.
- QLoRA, `r=16`, learning rate 2e-4, 2 epoch, 1 GPU 24 GB; mỗi lần chạy vài giờ, 8 lần thử để chọn dữ liệu và hyperparameter.
- Theo dõi validation loss: lần thử 3 epoch bắt đầu học tủ → giữ 2 epoch.

### Bước 6: đánh giá

| Cách làm | Phiên âm Nôm | Dịch nghĩa Nôm | Câu có chữ hiếm |
| --- | --- | --- | --- |
| Bậc 0 (prompt) | 71% | 2,6 | 48% |
| Bậc 1 (RAG) | 83% | 3,1 | 62% |
| Bậc 3 (QLoRA + RAG) | 96% | 3,6 | 81% |

Đạt ngưỡng tổng, nhưng nhóm chữ hiếm vẫn thấp → ghi vào model card là giới hạn đã biết, đưa vào kế hoạch thu thêm dữ liệu.

Bộ hồi quy: điểm dịch Hán văn của model sau fine-tune không tụt so với trước.

### Bước 7: triển khai và vòng tiếp theo

- Chạy model đã fine-tune bằng vLLM trên máy chủ riêng, nén 8-bit (chạy lại eval sau khi nén, tụt dưới 1 điểm phần trăm).
- Giao diện cho chuyên gia hiệu đính. Mỗi bản sửa tạo một mẫu SFT mới và một cặp DPO (bản đã sửa / bản của model).
- Mỗi quý: thêm dữ liệu mới, huấn luyện lại, chạy `eval-v1` và bộ hồi quy, chỉ phát hành khi không nhóm nào tụt.

## Phụ lục A. Code mẫu

### A.1 LoRA SFT với TRL

Code minh hoạ với thư viện [TRL](https://huggingface.co/docs/trl) và [PEFT](https://huggingface.co/docs/peft) của Hugging Face. API của các thư viện này thay đổi khá nhanh: kiểm lại theo tài liệu của phiên bản bạn cài.

```python
# pip install trl peft datasets
from datasets import load_dataset
from peft import LoraConfig
from trl import SFTConfig, SFTTrainer

# Mỗi dòng JSONL: {"messages": [{"role": ..., "content": ...}, ...]}
data = load_dataset("json", data_files={"train": "train.jsonl", "validation": "val.jsonl"})

peft_config = LoraConfig(
    r=16,
    lora_alpha=32,
    lora_dropout=0.05,
    target_modules="all-linear",
    task_type="CAUSAL_LM",
)

args = SFTConfig(
    output_dir="out/han-nom-lora",
    num_train_epochs=2,
    per_device_train_batch_size=4,
    gradient_accumulation_steps=4,   # batch hiệu dụng = 4 × 4 = 16
    learning_rate=2e-4,
    lr_scheduler_type="cosine",
    warmup_ratio=0.03,
    gradient_checkpointing=True,
    bf16=True,
    eval_strategy="steps",
    eval_steps=100,
    save_steps=100,
    logging_steps=10,
)

trainer = SFTTrainer(
    model="<model-id-tren-hugging-face>",  # model instruct đã chọn ở chương 6
    args=args,
    train_dataset=data["train"],
    eval_dataset=data["validation"],
    peft_config=peft_config,
)
trainer.train()
trainer.save_model()  # lưu adapter LoRA
```

Muốn chạy QLoRA trên GPU ít bộ nhớ hơn: nạp model gốc ở dạng 4-bit (ví dụ qua `bitsandbytes`) trước khi đưa vào `SFTTrainer`, xem phần QLoRA trong tài liệu PEFT.

### A.2 Đánh giá phiên âm theo từng chữ

```python
import unicodedata

def norm(s: str) -> str:
    return unicodedata.normalize("NFC", s).lower().split()

def char_accuracy(pred: str, ref: str) -> float:
    """Tỉ lệ âm tiết đúng vị trí; phiên âm Nôm gần như một chữ một âm tiết."""
    p, r = norm(pred), norm(ref)
    if not r:
        return 0.0
    correct = sum(1 for a, b in zip(p, r) if a == b)
    return correct / max(len(p), len(r))

print(char_accuracy("Trăm năm trong cõi người kia", "Trăm năm trong cõi người ta"))  # 0.833...
```

Hàm trên đơn giản, phạt nặng khi model thiếu hoặc thừa một âm tiết ở giữa câu. Dùng khoảng cách chỉnh sửa (edit distance) theo âm tiết nếu cần chính xác hơn. Dịch nghĩa dùng chrF qua thư viện [sacreBLEU](https://github.com/mjpost/sacrebleu).

## Phụ lục B. Công cụ

| Việc | Công cụ |
| --- | --- |
| Huấn luyện | [TRL](https://huggingface.co/docs/trl), [PEFT](https://huggingface.co/docs/peft), [Unsloth](https://github.com/unslothai/unsloth), [Axolotl](https://github.com/axolotl-ai-cloud/axolotl), [LLaMA-Factory](https://github.com/hiyouga/LLaMA-Factory) |
| Theo dõi thí nghiệm | [MLflow](https://mlflow.org), [Weights & Biases](https://wandb.ai) |
| Đánh giá | [RAGAS](https://arxiv.org/abs/2309.15217), [sacreBLEU](https://github.com/mjpost/sacrebleu), bộ chấm tự viết theo eval set |
| Serving | [vLLM](https://docs.vllm.ai), [Ollama](https://ollama.com), [llama.cpp](https://github.com/ggml-org/llama.cpp) |
| Lưu model, dữ liệu | [Hugging Face Hub](https://huggingface.co/docs/hub) |
| Học máy truyền thống | [scikit-learn](https://scikit-learn.org), XGBoost, LightGBM |

## Phụ lục C. Thuật ngữ

Bổ sung cho [bảng thuật ngữ của bài nhập môn](huan-luyen-ai-nhap-mon.md#9-thuật-ngữ-tối-thiểu).

| Thuật ngữ | Nghĩa |
| --- | --- |
| Adapter | File chứa phần LoRA đã học, gắn vào model gốc khi chạy |
| Base / instruct model | Model chỉ mới pre-training / model đã được dạy làm theo hướng dẫn và hội thoại |
| Catastrophic forgetting (quên kiến thức cũ) | Model kém đi ở việc cũ sau khi tinh chỉnh cho việc mới |
| Chat template | Định dạng hội thoại riêng của từng model; phải giống nhau khi huấn luyện và khi chạy |
| Contamination (rò rỉ dữ liệu đánh giá) | Mẫu của eval set lọt vào dữ liệu huấn luyện, làm điểm cao giả tạo |
| DPO | Tinh chỉnh theo cặp câu trả lời được chọn / bị loại, không cần reward model |
| Embedding | Vector số biểu diễn nghĩa của một đoạn văn bản |
| Eval set (bộ đánh giá) | Tập mẫu cố định, có đáp án, dùng để so sánh các cách làm |
| Gradient checkpointing | Tính lại kết quả trung gian thay vì lưu, để tiết kiệm bộ nhớ |
| Hyperparameter (siêu tham số) | Thiết lập do người chọn trước khi huấn luyện: learning rate, epoch, rank… |
| LoRA / QLoRA | Tinh chỉnh bằng cách học thêm ma trận nhỏ / như LoRA với model gốc nén 4-bit |
| Quantization (nén) | Lưu mỗi parameter bằng ít bit hơn để giảm bộ nhớ |
| Rerank (xếp hạng lại) | Bước chọn lại các đoạn liên quan nhất sau khi tìm kiếm |
| Reward model (model chấm điểm) | Model học cách chấm câu trả lời theo ưu tiên của người |
| SFT | Tinh chỉnh có giám sát trên cặp đầu vào–đầu ra mẫu |
| Teacher / student | Model lớn dạy / model nhỏ học trong distillation |

## Nguồn

**Cơ chế huấn luyện**

- [LoRA: Low-Rank Adaptation of Large Language Models – Hu và cộng sự, 2021](https://arxiv.org/abs/2106.09685)
- [QLoRA: Efficient Finetuning of Quantized LLMs – Dettmers và cộng sự, 2023](https://arxiv.org/abs/2305.14314)
- [Training language models to follow instructions with human feedback (InstructGPT) – Ouyang và cộng sự, 2022](https://arxiv.org/abs/2203.02155)
- [Direct Preference Optimization (DPO) – Rafailov và cộng sự, 2023](https://arxiv.org/abs/2305.18290)
- [ORPO: Monolithic Preference Optimization without Reference Model – Hong và cộng sự, 2024](https://arxiv.org/abs/2403.07691)
- [KTO: Model Alignment as Prospect Theoretic Optimization – Ethayarajh và cộng sự, 2024](https://arxiv.org/abs/2402.01306)
- [Constitutional AI: Harmlessness from AI Feedback – Bai và cộng sự (Anthropic), 2022](https://arxiv.org/abs/2212.08073)
- [Distilling the Knowledge in a Neural Network – Hinton và cộng sự, 2015](https://arxiv.org/abs/1503.02531)
- [Training Compute-Optimal Large Language Models (Chinchilla) – Hoffmann và cộng sự, 2022](https://arxiv.org/abs/2203.15556)
- [ZeRO: Memory Optimizations Toward Training Trillion Parameter Models – Rajbhandari và cộng sự, 2019](https://arxiv.org/abs/1910.02054)

**Dữ liệu và rủi ro**

- [LIMA: Less Is More for Alignment – Zhou và cộng sự, 2023](https://arxiv.org/abs/2305.11206)
- [An Empirical Study of Catastrophic Forgetting in LLMs During Continual Fine-tuning – Luo và cộng sự, 2023](https://arxiv.org/abs/2308.08747)
- [Lost in the Middle: How Language Models Use Long Contexts – Liu và cộng sự, 2023](https://arxiv.org/abs/2307.03172)

**Đánh giá**

- [BLEU – Papineni và cộng sự, 2002](https://aclanthology.org/P02-1040/)
- [chrF: character n-gram F-score – Popović, 2015](https://aclanthology.org/W15-3049/)
- [Judging LLM-as-a-Judge with MT-Bench and Chatbot Arena – Zheng và cộng sự, 2023](https://arxiv.org/abs/2306.05685)
- [RAGAS: Automated Evaluation of Retrieval Augmented Generation – Es và cộng sự, 2023](https://arxiv.org/abs/2309.15217)

**Pháp lý**

- [Cổng văn bản Chính phủ](https://vanban.chinhphu.vn)
- [EU Artificial Intelligence Act](https://artificialintelligenceact.eu/)

**Học thêm**

- [LLM Course – Hugging Face](https://huggingface.co/learn/llm-course)
- [Tài liệu TRL](https://huggingface.co/docs/trl), [PEFT](https://huggingface.co/docs/peft), [vLLM](https://docs.vllm.ai)
