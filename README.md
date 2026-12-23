# IE212 Lab 5 (Kafka): làm bài cùng Claude Code

Quy trình làm bài tập về nhà Lab 5 trên máy cá nhân, dùng được trên Windows và Linux. Claude Code cài môi trường, viết code, chạy thử, soạn lệnh và soát bài. Bạn chạy lệnh thật, chụp ảnh và duyệt câu trả lời.

Repo **không có** đề, dữ liệu, mã khung của giảng viên và không có bài giải.

## Cần có trước

- [Claude Code](https://claude.com/claude-code) và Git.
- Bộ tài liệu Lab 5 của lớp: `data/`, `examples/`, `setup/`, `src/` và các file Word.
- Java 17 và Python 3.11. Chưa có thì Claude sẽ hướng dẫn cài.
- Khoảng 1 GB ổ đĩa trống.

## Bắt đầu

1. Tải repo về:

   ```bash
   git clone https://github.com/paingoat/ie212-lab5-kafka-workflow.git
   ```

2. Giải nén bộ tài liệu Lab 5 vào thư mục vừa tải, sao cho có `ie212-lab5-kafka-workflow/data/Orders.csv`.
3. Mở Claude Code trong thư mục đó và gõ:

   > Bắt đầu làm Lab 5

Claude sẽ hỏi họ tên, MSSV, có làm Bài 7 không, điền bài ở Word hay Google Docs, rồi dẫn bạn qua bốn bước: [cài đặt](workflow/1-cai-dat.md), [viết code](workflow/2-code.md), [chạy và chụp ảnh](workflow/3-chay-va-chup.md), [trả lời và nộp](workflow/4-tra-loi-va-nop.md). Lần sau mở lại thì gõ "Làm tiếp Lab 5".

## Ba lỗi dễ mất điểm

- **Ảnh không thấy MSSV.** Gõ MSSV bằng số trong lệnh, đừng gõ `$MSSV`.
- **Chạy lệnh producer hai lần.** Topic nhận thêm bản tin và số liệu các bài sau bị lệch.
- **Tắt máy giữa chừng Bài 5.** Bài này cần ba cửa sổ mở cùng lúc, nên làm một mạch.

Bài nộp là bài của bạn: đọc hiểu code và câu trả lời trước khi nộp, và theo quy định của lớp về việc dùng AI.
