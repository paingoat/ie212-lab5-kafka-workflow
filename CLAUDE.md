# IE212 Lab 5 (Kafka): hướng dẫn cho Claude

Repo này là quy trình làm bài tập về nhà Lab 5 trên máy cá nhân (Windows hoặc Linux). Nói chuyện với sinh viên bằng tiếng Việt, ngắn gọn.

## Bắt đầu phiên làm việc

1. Đọc `thong-tin.local.md`. Nếu chưa có thì làm mục "Hỏi thông tin" bên dưới trước.
2. Xem mục "Tiến độ" trong file đó, rồi làm tiếp từ bước đang dở:

| Bước | Tài liệu | Ai làm |
|---|---|---|
| 1. Cài đặt | [workflow/1-cai-dat.md](workflow/1-cai-dat.md) | Claude, sinh viên mở cửa sổ Kafka |
| 2. Viết code, chạy thử | [workflow/2-code.md](workflow/2-code.md) | Claude, sinh viên đọc hiểu |
| 3. Chạy thật, chụp ảnh | [workflow/3-chay-va-chup.md](workflow/3-chay-va-chup.md) | Sinh viên, Claude soạn lệnh |
| 4. Trả lời, soát, đóng gói | [workflow/4-tra-loi-va-nop.md](workflow/4-tra-loi-va-nop.md) | Claude soạn và soát, sinh viên duyệt |

Xong mỗi bước thì cập nhật "Tiến độ".

## Hỏi thông tin

Hỏi một lượt, không tự đoán. Hệ điều hành thì tự nhận biết.

- Họ tên và MSSV (chỉ gồm chữ số).
- Có làm Bài 7 tự chọn không (cộng tối đa 0,5 điểm, tổng vẫn tối đa 10).
- Điền bài ở đâu: file Word của đề, hay bản Google Docs (xin link).
- Bộ tài liệu Lab 5 của giảng viên đang để ở đâu, nếu thư mục gốc chưa có `data/`, `examples/`, `setup/`, `src/`.
- Lớp có quy định gì về việc dùng AI không.

Ghi vào `thong-tin.local.md` (Git bỏ qua file này):

```markdown
- Họ tên:
- MSSV:
- Hệ điều hành:
- Làm Bài 7: có/không
- Nơi điền bài:
- Quy định về AI:

## Tiến độ
- [ ] 1. Cài đặt
- [ ] 2. Code
- [ ] 3. Chạy thật và chụp ảnh (ghi bài đang làm)
- [ ] 4. Trả lời, soát, đóng gói
```

## Quy tắc

- **Đề là nguồn chuẩn.** Đọc `Lab 5 - Bài tập về nhà.docx` trước khi làm. Đề khác tài liệu này thì theo đề và báo cho sinh viên.
- **Topic có trạng thái.** Mỗi lệnh producer vào topic `hw-*` chỉ chạy một lần, và do sinh viên chạy. Claude chỉ dùng lệnh đọc trên `hw-*`. Muốn thử code thì dùng `scripts/kiem_tra.py`, script này tạo topic `thu-*` riêng.
- **MSSV phải hiện bằng số trong ảnh.** Terminal hiện đúng những gì đã gõ, nên gõ `hw-$MSSV` thì ảnh chỉ có chữ `$MSSV` và phần đó có thể không được tính điểm. Mọi lệnh đưa cho sinh viên phải viết sẵn MSSV bằng số.
- **Số liệu lấy từ lần chạy của sinh viên**, không lấy số mẫu trong đề, không sửa cho giống.
- Chỉ sửa `src/producer_orders.py` và `src/consumer_sink.py`. Không sửa `examples/`, `setup/`, `data/`.
- Không xóa dữ liệu Kafka hay topic khi sinh viên chưa đồng ý. Lab 6 dùng lại cụm này.
- Giải thích ngắn code và câu trả lời để sinh viên tự trình bày lại được. Lớp yêu cầu khai báo dùng AI thì nhắc sinh viên khai báo.
- Không đưa tài liệu của giảng viên, bài làm hay thông tin cá nhân lên Git. `.gitignore` chỉ cho phép file của quy trình, không dùng `git add -f`.
