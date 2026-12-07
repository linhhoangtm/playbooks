# Huấn luyện AI: nhập môn

Cập nhật: 2026-12-06

Tài liệu này dành cho người **chưa biết huấn luyện AI là gì**. Không cần biết toán, không cần biết lập trình. Đọc khoảng 20 phút.

Đọc xong, bạn sẽ hiểu:

- AI "học" từ dữ liệu như thế nào, và "model" thực chất là gì.
- Vì sao huấn luyện AI cần nhiều dữ liệu và máy tính mạnh.
- ChatGPT, Claude và các AI trò chuyện khác được tạo ra qua những giai đoạn nào.
- Khác nhau giữa **huấn luyện** AI và **dùng** AI, và vì sao phần lớn trường hợp không cần tự huấn luyện.

Phần kỹ thuật (các cơ chế huấn luyện, chuẩn bị dữ liệu, đánh giá, chi phí) nằm ở tài liệu [Huấn luyện AI](huan-luyen-ai.md).

## Mục lục

- [1. AI học như thế nào](#1-ai-học-như-thế-nào)
- [2. Model là gì](#2-model-là-gì)
- [3. Một vòng huấn luyện diễn ra thế nào](#3-một-vòng-huấn-luyện-diễn-ra-thế-nào)
- [4. Ba nguyên liệu: dữ liệu, model, máy tính](#4-ba-nguyên-liệu-dữ-liệu-model-máy-tính)
- [5. Các kiểu học chính](#5-các-kiểu-học-chính)
- [6. ChatGPT, Claude được tạo ra thế nào](#6-chatgpt-claude-được-tạo-ra-thế-nào)
- [7. Huấn luyện khác dùng AI thế nào](#7-huấn-luyện-khác-dùng-ai-thế-nào)
- [8. Hiểu lầm thường gặp](#8-hiểu-lầm-thường-gặp)
- [9. Thuật ngữ tối thiểu](#9-thuật-ngữ-tối-thiểu)
- [10. Tự kiểm tra](#10-tự-kiểm-tra)
- [Nguồn và đọc thêm](#nguồn-và-đọc-thêm)

## 1. AI học như thế nào

Có hai cách để máy tính làm được một việc.

| | Lập trình truyền thống | Huấn luyện AI (học máy) |
| --- | --- | --- |
| Ai viết ra luật? | Con người viết từng luật | Máy tự rút ra luật từ ví dụ |
| Đầu vào cho máy | Luật + dữ liệu | Rất nhiều ví dụ có sẵn kết quả |
| Ví dụ lọc email rác | `Nếu tiêu đề có "trúng thưởng" thì là rác` | Cho máy xem 100.000 email đã được đánh dấu rác / không rác |
| Điểm mạnh | Dễ hiểu, dễ kiểm soát | Làm được việc khó mô tả bằng luật |
| Điểm yếu | Không viết hết được luật cho việc phức tạp | Cần nhiều dữ liệu tốt; khó giải thích vì sao máy quyết định vậy |

Hãy nghĩ tới cách một đứa trẻ học nhận ra con mèo. Không ai đưa cho bé định nghĩa "động vật bốn chân, có ria, tai nhọn…". Bé được chỉ cho xem nhiều con mèo, thỉnh thoảng gọi nhầm con chó là mèo và được sửa. Dần dần bé nhận ra mèo, kể cả con mèo chưa từng thấy.

Huấn luyện AI cũng như vậy: **cho máy xem thật nhiều ví dụ, để máy đoán, rồi sửa khi máy đoán sai.**

Luật mà máy rút ra không được viết thành câu chữ. Chúng nằm trong hàng triệu đến hàng tỷ con số. Đó chính là **model** (mô hình).

## 2. Model là gì

**Model là một "hàm" biến đầu vào thành đầu ra**, bên trong có rất nhiều con số có thể điều chỉnh.

| Model | Đầu vào | Đầu ra |
| --- | --- | --- |
| Lọc email rác | Nội dung email | Rác / không rác |
| Nhận diện ảnh | Bức ảnh | "mèo", "chó", "xe máy"… |
| Dự đoán giá nhà | Diện tích, vị trí, số phòng | Giá dự kiến |
| AI trò chuyện, LLM (mô hình ngôn ngữ lớn) | Đoạn văn bản bạn gõ | Từ tiếp theo, rồi từ tiếp theo nữa… |

Mỗi con số đó gọi là một **parameter** (tham số). Parameter quyết định model biến đầu vào thành đầu ra ra sao: cùng một đầu vào, bộ parameter khác nhau sẽ cho kết quả khác nhau. Huấn luyện là quá trình **tìm giá trị đúng cho từng parameter** để đầu ra khớp với mong muốn.

Số parameter thường rất lớn:

- Model lọc email rác đơn giản: vài nghìn đến vài triệu parameter.
- GPT-3 (2020): 175 tỷ parameter ([nguồn](https://arxiv.org/abs/2005.14165)).
- Llama 3 lớn nhất (2024): 405 tỷ parameter ([nguồn](https://arxiv.org/abs/2407.21783)).

Không ai chỉnh tay được hàng tỷ parameter. Vì vậy cần một quy trình tự động: **vòng huấn luyện**.

Khi huấn luyện xong, các con số được lưu lại thành một file. Người ta gọi file đó là **model đã huấn luyện**, hay **weights** (trọng số). "Tải model về máy" nghĩa là tải file các con số này.

## 3. Một vòng huấn luyện diễn ra thế nào

Mọi kiểu huấn luyện, từ lọc email đến ChatGPT, đều lặp lại 4 bước:

```mermaid
flowchart LR
    A["1. Đoán<br/>model đưa ra kết quả"] --> B["2. So với đáp án đúng"]
    B --> C["3. Đo sai bao nhiêu<br/>(loss)"]
    C --> D["4. Cập nhật parameter một chút<br/>để lần sau sai ít hơn"]
    D --> A
```

### Ví dụ: dạy máy đoán giá căn hộ

Giả sử model chỉ có **một parameter**: giá mỗi mét vuông, gọi là `a`. Công thức: `giá = a × diện tích`.

Dữ liệu có 3 căn hộ (số liệu giả định):

| Căn | Diện tích | Giá thật |
| --- | --- | --- |
| 1 | 50 m² | 2,0 tỷ |
| 2 | 80 m² | 3,2 tỷ |
| 3 | 100 m² | 4,0 tỷ |

Máy bắt đầu bằng một con số ngẫu nhiên, rồi chỉnh dần:

| Lần thử | `a` (triệu/m²) | Đoán căn 1 / 2 / 3 | Sai trung bình | Máy làm gì tiếp |
| --- | --- | --- | --- | --- |
| 1 | 20 | 1,0 / 1,6 / 2,0 tỷ | 1,53 tỷ | Đoán thấp quá, tăng `a` |
| 2 | 30 | 1,5 / 2,4 / 3,0 tỷ | 0,77 tỷ | Vẫn thấp, tăng tiếp |
| 3 | 40 | 2,0 / 3,2 / 4,0 tỷ | 0 | Khớp, dừng |

Con số "sai trung bình" chính là **loss** (độ sai, còn gọi là hàm mất mát). Mục tiêu của huấn luyện là **làm loss nhỏ nhất có thể**.

Model thật khác ví dụ này ở ba điểm:

1. **Có hàng tỷ parameter, không phải một.** Máy dùng toán (đạo hàm) để tính mỗi parameter nên tăng hay giảm, và bao nhiêu. Kỹ thuật này gọi là **gradient descent** (giảm dần theo độ dốc). Có thể hình dung như người đi xuống núi trong sương mù: không thấy chân núi, nhưng mỗi bước đều chọn hướng dốc xuống.
2. **Mỗi lần chỉ cập nhật một chút.** Mức cập nhật mỗi lần gọi là **learning rate** (tốc độ học). Cập nhật mạnh quá thì nhảy qua đáp án; cập nhật nhẹ quá thì học rất lâu.
3. **Lặp hàng triệu lần trên rất nhiều dữ liệu.** Mỗi lần máy xem một nhóm ví dụ, gọi là **batch** (lô). Xem hết toàn bộ dữ liệu một lượt gọi là một **epoch** (lượt học).

## 4. Ba nguyên liệu: dữ liệu, model, máy tính

### Dữ liệu: quan trọng nhất

Model chỉ học được những gì có trong dữ liệu. Câu quen thuộc trong ngành là **"rác vào, rác ra"** (garbage in, garbage out).

| Vấn đề của dữ liệu | Hậu quả | Ví dụ |
| --- | --- | --- |
| Gán nhãn sai | Model học theo cái sai | 10% email rác bị đánh dấu "không rác" thì model để lọt email rác |
| Thiếu đa dạng | Model kém với trường hợp chưa gặp | Chỉ có ảnh mèo chụp ban ngày thì đoán sai ảnh chụp ban đêm |
| Thiên lệch | Model lặp lại thiên lệch | Dữ liệu tuyển dụng cũ ưu tiên một nhóm người thì model cũng ưu tiên nhóm đó |
| Quá ít | Model học thuộc lòng thay vì hiểu | 20 ví dụ thì model chỉ nhớ đúng 20 ví dụ đó |

Thường **ít dữ liệu nhưng sạch** tốt hơn **nhiều dữ liệu nhưng bẩn**.

### Chia dữ liệu thành ba phần

Giống việc học thi ở trường:

| Phần | Giống như | Dùng để |
| --- | --- | --- |
| Tập huấn luyện (training set), thường 70–80% | Bài tập về nhà có lời giải | Model học |
| Tập kiểm định (validation set), 10–15% | Đề thi thử | Theo dõi trong lúc học, chọn cách học tốt nhất |
| Tập kiểm tra (test set), 10–15% | Đề thi thật, giữ kín | Chấm điểm cuối cùng, chỉ dùng một lần |

Nếu đề thi thật lọt vào bài tập về nhà, điểm thi sẽ cao giả tạo. Model gặp bài thật vẫn làm sai.

### Học tủ (overfitting) và học chưa tới (underfitting)

- **Overfitting:** model học thuộc dữ liệu huấn luyện, kể cả các chi tiết vô nghĩa, nên gặp dữ liệu mới thì sai. Giống học sinh thuộc lòng đáp án đề cũ, đổi số là không làm được. Dấu hiệu: điểm trên tập huấn luyện rất cao, điểm trên tập kiểm định thấp.
- **Underfitting:** model quá đơn giản hoặc học chưa đủ, nên sai cả trên dữ liệu đã thấy.

Phần lớn công sức huấn luyện là tìm điểm cân bằng giữa hai trường hợp này.

### Model: kiến trúc

**Kiến trúc** là "khung" của model: các parameter được sắp xếp thành các lớp tính toán và nối với nhau thế nào. Bạn chỉ cần biết ba tên:

- **Mạng nơ-ron (neural network):** nhiều lớp phép tính chồng lên nhau, lấy cảm hứng (rất lỏng lẻo) từ cách nơ-ron trong não truyền tín hiệu.
- **Học sâu (deep learning):** mạng nơ-ron có rất nhiều lớp.
- **Transformer:** kiến trúc ra đời năm 2017 ([nguồn](https://arxiv.org/abs/1706.03762)), nền tảng của hầu hết AI trò chuyện hiện nay. Điểm mạnh là xét cùng lúc mọi từ trong câu để hiểu từ nào liên quan đến từ nào.

### Máy tính: vì sao cần GPU

Huấn luyện là làm **rất nhiều phép nhân đơn giản** lặp đi lặp lại. GPU (bộ xử lý đồ hoạ, nằm trên card đồ hoạ) có hàng nghìn lõi nhỏ làm phép nhân **song song**, nên nhanh hơn CPU hàng chục đến hàng trăm lần cho loại việc này.

| Việc | Cần bao nhiêu máy (ước lượng) |
| --- | --- |
| Model nhỏ (lọc email, dự đoán giá) | Laptop, vài phút đến vài giờ |
| Tinh chỉnh một model ngôn ngữ cỡ vừa | 1 GPU mạnh, vài giờ đến vài ngày |
| Huấn luyện từ đầu một LLM lớn | Hàng nghìn đến hàng chục nghìn GPU, nhiều tuần đến nhiều tháng |

Cách ước bộ nhớ GPU và chi phí: xem [Huấn luyện AI, chương 7](huan-luyen-ai.md#7-hạ-tầng-và-chi-phí).

## 5. Các kiểu học chính

| Kiểu học | Cách học | Ví dụ đời thường | Ví dụ AI |
| --- | --- | --- | --- |
| **Có giám sát** (supervised) | Mỗi ví dụ có sẵn đáp án | Học với thầy, làm bài có lời giải | Lọc email rác, đoán giá nhà, nhận diện ảnh |
| **Không giám sát** (unsupervised) | Không có đáp án, máy tự tìm cấu trúc | Tự xếp tủ quần áo thành nhóm mà không ai dặn | Phân nhóm khách hàng theo hành vi mua sắm |
| **Tự giám sát** (self-supervised) | Máy tự tạo đáp án từ chính dữ liệu | Che một từ trong câu rồi đoán | Cách LLM học từ văn bản trên Internet |
| **Tăng cường** (reinforcement) | Thử, nhận thưởng hoặc phạt, tự điều chỉnh | Dạy chó: làm đúng được bánh thưởng | AI chơi cờ; chỉnh AI trò chuyện trả lời tốt hơn |

Kiểu **tự giám sát** là chìa khoá của AI trò chuyện. Gán nhãn hàng tỷ câu bằng tay là không thể. Nhưng mọi đoạn văn đều tự chứa đáp án: che từ cuối, đáp án chính là từ bị che.

> "Hôm nay trời mưa to, nhớ mang theo ___" → đáp án trong văn bản gốc: "áo mưa".

## 6. ChatGPT, Claude được tạo ra thế nào

Các AI trò chuyện như ChatGPT, Claude, Gemini là **mô hình ngôn ngữ lớn** (Large Language Model, **LLM**). Về cốt lõi, LLM chỉ làm một việc: **đoán phần tiếp theo của văn bản**, từng mảnh một.

Mỗi mảnh gọi là một **token** (mảnh văn bản): có thể là một từ, một phần của từ hoặc một dấu câu. Câu trả lời dài bạn thấy là kết quả của việc đoán token tiếp theo hàng trăm, hàng nghìn lần liên tiếp.

Để có một LLM dùng được, cần ba giai đoạn. Có thể so sánh với việc đào tạo một nhân viên mới:

```mermaid
flowchart LR
    P["1. Pre-training<br/>Đọc cả thư viện"] --> S["2. Fine-tuning<br/>Học việc theo mẫu"]
    S --> R["3. Alignment<br/>Được góp ý để làm tốt hơn"]
    R --> M["Trợ lý AI<br/>dùng được"]
```

| Giai đoạn | Giống như | Máy làm gì | Dữ liệu | Kết quả |
| --- | --- | --- | --- | --- |
| **1. Pre-training** (huấn luyện trước) | Nhân viên đọc hết thư viện trước khi đi làm | Đoán từ tiếp theo trên khối văn bản khổng lồ | Hàng nghìn tỷ token: web, sách, code. Llama 3 dùng khoảng 15 nghìn tỷ token ([nguồn](https://arxiv.org/abs/2407.21783)) | Biết rất rộng, nhưng chỉ biết "viết tiếp". Hỏi một câu, nó có thể viết thêm câu hỏi khác thay vì trả lời |
| **2. Fine-tuning** (tinh chỉnh, học việc) | Được người hướng dẫn chỉ mẫu: hỏi thế này thì đáp thế kia | Học từ các cặp câu hỏi và câu trả lời mẫu do người viết | Hàng chục nghìn đến hàng triệu ví dụ chất lượng cao | Biết trả lời theo dạng hội thoại, làm theo yêu cầu |
| **3. Alignment** (căn chỉnh) | Được sếp góp ý: câu này tốt hơn câu kia | Người chấm so sánh các câu trả lời; model học ưu tiên câu được chọn (RLHF, học tăng cường từ phản hồi của con người). Có thể dùng AI chấm theo bộ nguyên tắc (ví dụ Constitutional AI của Anthropic) | Các cặp "câu tốt hơn / câu kém hơn" | Trả lời hữu ích hơn, trung thực hơn, từ chối việc nguy hiểm |

Giai đoạn 1 tốn nhiều nhất, chiếm phần lớn chi phí và thời gian. Giai đoạn 2 và 3 tốn ít hơn rất nhiều, nhưng tạo ra khác biệt lớn với người dùng. Nghiên cứu InstructGPT của OpenAI cho thấy model 1,3 tỷ parameter đã qua giai đoạn 2 và 3 được người dùng đánh giá cao hơn model GPT-3 175 tỷ parameter chưa qua ([nguồn](https://arxiv.org/abs/2203.02155)).

### Hai hệ quả bạn nên biết

- **Kiến thức có ngày chốt (knowledge cutoff).** Model chỉ biết những gì có trong dữ liệu đến lúc huấn luyện. Sự kiện xảy ra sau đó model không biết, trừ khi được cho tra cứu thêm.
- **Bịa thông tin (hallucination).** Model được huấn luyện để đoán đoạn văn **nghe hợp lý**, không phải để kiểm tra sự thật. Khi không biết, nó vẫn có thể trả lời trôi chảy và tự tin nhưng sai. Vì vậy thông tin quan trọng luôn phải kiểm lại.

## 7. Huấn luyện khác dùng AI thế nào

| | Huấn luyện (training) | Dùng (inference) |
| --- | --- | --- |
| Việc gì | Cập nhật parameter của model | Đưa đầu vào, nhận đầu ra; parameter giữ nguyên |
| Bao lâu một lần | Một lần, hoặc định kỳ | Mỗi lần bạn hỏi |
| Chi phí | Rất lớn, trả một lần | Nhỏ cho mỗi lần, nhưng cộng dồn theo lượng dùng |
| Ai làm | Nhà phát triển model | Bất kỳ ai dùng model |

Khi bạn chat với Claude hay ChatGPT, bạn đang **dùng** model, không **huấn luyện** nó. Parameter không thay đổi trong lúc trò chuyện.

### Bốn cách làm AI giỏi hơn ở việc của bạn

Giả sử bạn muốn AI trả lời câu hỏi về sản phẩm của công ty. Có bốn cách, xếp từ rẻ đến đắt. Hãy so sánh với việc giao việc cho một nhân viên giỏi:

| Cách | Giống như | Model có thay đổi không | Chi phí |
| --- | --- | --- | --- |
| **Prompt** (viết yêu cầu tốt) | Dặn dò kỹ trước khi giao việc | Không | Gần như bằng 0 |
| **RAG** (cho tra cứu tài liệu) | Đưa nhân viên bộ tài liệu, cần thì tra | Không | Thấp |
| **Fine-tuning** (tinh chỉnh) | Cho nhân viên đi học khoá nghiệp vụ chuyên sâu | Có, chỉnh một phần | Vừa đến cao |
| **Pre-training từ đầu** | Nuôi dạy một người từ lúc mới sinh | Tạo model mới hoàn toàn | Rất cao |

**RAG** (Retrieval-Augmented Generation) nghĩa là trước khi trả lời, hệ thống tìm các đoạn tài liệu liên quan rồi đưa kèm vào câu hỏi cho model. Model không cần "nhớ" tài liệu; nó đọc tài liệu ngay lúc trả lời.

Nguyên tắc chung: **thử cách rẻ trước, chỉ lên cách đắt hơn khi đã đo được là cách rẻ không đủ.** Phần lớn nhu cầu thực tế dừng ở prompt hoặc RAG. [Huấn luyện AI](huan-luyen-ai.md#1-có-cần-huấn-luyện-không) trình bày chi tiết khi nào nên lên từng bậc.

## 8. Hiểu lầm thường gặp

| Hiểu lầm | Thực tế |
| --- | --- |
| "Chat càng nhiều, AI càng học được từ mình." | Model **không thay đổi** trong lúc chat. AI "nhớ" được trong một cuộc trò chuyện là vì đoạn hội thoại được gửi kèm mỗi lần hỏi; tính năng "bộ nhớ" của một số ứng dụng là lưu ghi chú rồi gửi kèm, không phải huấn luyện. Nhà cung cấp có thể dùng hội thoại cho các lần huấn luyện **sau này**, tuỳ chính sách và cài đặt. Hãy kiểm lại cài đặt quyền riêng tư của dịch vụ bạn dùng. |
| "Muốn AI biết tài liệu của mình thì phải fine-tune." | Để AI **trả lời dựa trên tài liệu**, RAG thường tốt hơn: rẻ hơn, cập nhật ngay khi tài liệu đổi, trích được nguồn. Fine-tuning hợp để dạy **cách làm** (giọng văn, định dạng, quy trình), không phải để nhồi **kiến thức**. |
| "Phải tự huấn luyện mới có AI riêng." | Phần lớn "AI riêng" là model có sẵn + prompt tốt + tài liệu riêng (RAG) + kết nối hệ thống. Tự huấn luyện từ đầu chỉ dành cho rất ít tổ chức. |
| "Càng nhiều dữ liệu càng tốt." | Chất lượng quan trọng hơn số lượng. Vài nghìn ví dụ sạch, đúng trọng tâm thường hơn vài trăm nghìn ví dụ lộn xộn. |
| "Model càng to càng tốt." | Model to hơn thường giỏi hơn ở việc tổng quát, nhưng chậm và đắt hơn. Với việc hẹp, model nhỏ được tinh chỉnh tốt có thể ngang hoặc hơn (xem ví dụ InstructGPT ở mục 6). |
| "AI hiểu như con người." | Model học quy luật thống kê từ dữ liệu. Nó có thể làm được việc rất ấn tượng, nhưng vẫn sai một cách tự tin. Luôn cần kiểm tra với việc quan trọng. |
| "Huấn luyện xong là xong." | Thế giới thay đổi, dữ liệu thực tế lệch dần khỏi dữ liệu huấn luyện (**drift**). Model cần được đo lại và cập nhật định kỳ. |

## 9. Thuật ngữ tối thiểu

| Thuật ngữ | Giải thích một câu | Ví dụ |
| --- | --- | --- |
| Model (mô hình) | Hàm biến đầu vào thành đầu ra, gồm rất nhiều con số đã được chỉnh | Model lọc email rác |
| Parameter (tham số) / weights (trọng số) | Các con số bên trong model, được cập nhật khi huấn luyện. Weights là phần lớn parameter, nên hai từ hay được dùng thay nhau | GPT-3 có 175 tỷ parameter |
| Dữ liệu huấn luyện (training data) | Các ví dụ cho model học | 100.000 email đã gán nhãn |
| Nhãn (label) | Đáp án đúng đi kèm mỗi ví dụ | "rác" / "không rác" |
| Loss | Con số đo model sai bao nhiêu; huấn luyện là làm nó nhỏ lại | Sai trung bình 0,77 tỷ trong ví dụ giá nhà |
| Gradient descent | Cách tự động tìm hướng cập nhật parameter để giảm loss | Đi xuống núi trong sương mù |
| Learning rate (tốc độ học) | Mỗi lần cập nhật parameter nhiều hay ít | Cập nhật mạnh quá dễ vượt qua đáp án |
| Epoch | Model xem hết toàn bộ dữ liệu một lượt | Huấn luyện 3 epoch = xem dữ liệu 3 lần |
| Batch | Nhóm ví dụ model xem trong một bước | Mỗi bước xem 32 email |
| Overfitting (học tủ) | Thuộc dữ liệu cũ, kém với dữ liệu mới | Điểm bài tập 99, điểm thi thật 60 |
| Tập kiểm tra (test set) | Dữ liệu giữ kín để chấm điểm cuối | Đề thi thật |
| GPU | Chip làm rất nhiều phép tính song song, cần cho huấn luyện | Card đồ hoạ NVIDIA |
| Token | Mảnh văn bản nhỏ nhất mà LLM xử lý | Một từ hoặc một phần của từ |
| LLM | Model ngôn ngữ lớn, đoán phần tiếp theo của văn bản | Claude, GPT, Gemini, Llama |
| Pre-training | Giai đoạn học rộng trên khối dữ liệu khổng lồ | Đọc cả thư viện |
| Fine-tuning | Huấn luyện thêm trên dữ liệu nhỏ, chuyên biệt | Học khoá nghiệp vụ |
| Inference | Dùng model đã huấn luyện để trả lời | Mỗi lần bạn chat |
| RAG | Tìm tài liệu liên quan rồi đưa kèm câu hỏi cho model | Trợ lý trả lời theo sổ tay nội bộ |
| Hallucination | Model trả lời trôi chảy nhưng sai hoặc bịa | Trích dẫn một bài báo không tồn tại |

## 10. Tự kiểm tra

Trả lời được 5 câu dưới đây là bạn đã nắm phần nhập môn. Bấm vào từng câu để xem đáp án.

<details>
<summary>1. Huấn luyện AI khác lập trình truyền thống ở điểm nào?</summary>

Lập trình truyền thống: con người viết luật. Huấn luyện AI: máy tự rút ra luật từ rất nhiều ví dụ có sẵn kết quả. Luật đó được lưu dưới dạng các con số (parameter) trong model.

</details>

<details>
<summary>2. Model của bạn đạt 99% trên tập huấn luyện nhưng chỉ 60% trên tập kiểm tra. Chuyện gì đang xảy ra?</summary>

Overfitting (học tủ). Model đã thuộc dữ liệu huấn luyện thay vì học được quy luật chung. Cách xử lý thường gặp: thêm dữ liệu đa dạng hơn, dùng model đơn giản hơn, hoặc dừng huấn luyện sớm hơn.

</details>

<details>
<summary>3. Vì sao LLM học được từ văn bản trên Internet mà không cần người gán nhãn?</summary>

Vì LLM học theo kiểu tự giám sát: che phần tiếp theo của văn bản và đoán. Đáp án chính là phần bị che trong văn bản gốc, nên dữ liệu tự có nhãn.

</details>

<details>
<summary>4. Bạn chat với AI cả tuần về dự án của mình. Model có được huấn luyện thêm từ cuộc chat đó ngay không?</summary>

Không. Trong lúc chat, model chỉ được dùng (inference), parameter không đổi. Nhà cung cấp có thể dùng dữ liệu đó cho lần huấn luyện sau, tuỳ chính sách và cài đặt của bạn.

</details>

<details>
<summary>5. Bạn muốn AI trả lời đúng theo bộ tài liệu hướng dẫn nội bộ, tài liệu cập nhật hằng tuần. Nên bắt đầu bằng cách nào?</summary>

Bắt đầu bằng prompt tốt + RAG: cho AI tra cứu đúng đoạn tài liệu liên quan lúc trả lời. Tài liệu đổi thì chỉ cần cập nhật kho tài liệu, không phải huấn luyện lại. Fine-tuning chỉ cân nhắc khi đã đo được là cách này không đủ.

</details>

## Nguồn và đọc thêm

**Học tiếp miễn phí, theo thứ tự dễ đến khó**

- [Neural networks – 3Blue1Brown](https://www.3blue1brown.com/topics/neural-networks): video minh hoạ trực quan mạng nơ-ron và gradient descent, gần như không cần toán.
- [Intro to Large Language Models – Andrej Karpathy](https://www.youtube.com/watch?v=zjkBMFhNj_g): một giờ giải thích LLM được tạo ra thế nào, rất dễ theo.
- [Machine Learning Crash Course – Google](https://developers.google.com/machine-learning/crash-course): khoá nhập môn học máy có bài tập.
- [LLM Course – Hugging Face](https://huggingface.co/learn/llm-course): bước tiếp theo nếu bạn muốn tự tay thử với model ngôn ngữ.

**Số liệu và nghiên cứu được trích trong bài**

- [Language Models are Few-Shot Learners (GPT-3) – Brown và cộng sự, 2020](https://arxiv.org/abs/2005.14165)
- [The Llama 3 Herd of Models – Meta, 2024](https://arxiv.org/abs/2407.21783)
- [Attention Is All You Need (Transformer) – Vaswani và cộng sự, 2017](https://arxiv.org/abs/1706.03762)
- [Training language models to follow instructions with human feedback (InstructGPT) – Ouyang và cộng sự, 2022](https://arxiv.org/abs/2203.02155)
- [Constitutional AI: Harmlessness from AI Feedback – Anthropic, 2022](https://www.anthropic.com/research/constitutional-ai-harmlessness-from-ai-feedback)
