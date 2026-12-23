# Bước 2. Viết code và chạy thử

## 1. Viết code

Đọc yêu cầu trong đề và phần dùng chung trong `examples/` trước.

- **Bài 2, `src/producer_orders.py`:** hoàn thành `build_payload` và `select_key`. Giữ đúng tên bốn trường vì Lab 6 đọc các tên này.
- **Bài 7, `src/consumer_sink.py`** (nếu làm): hoàn thành `StudentSink` theo khung trong đề. Vòng lặp đọc, gom lô và commit đã có ở `examples/sinklib.py`.

Xóa các dòng `raise NotImplementedError` và `TODO`. Giữ tên hàm, tên lớp của mã khung. Code cần gọn, chỉ comment khi thật cần.

Viết xong thì giải thích cho sinh viên từng hàm làm gì, và hỏi xem có chỗ nào chưa rõ.

## 2. Chạy thử

Kafka phải đang chạy. Dùng Python trong `.venv`:

```
python scripts/kiem_tra.py
```

Không làm Bài 7 thì thêm `--bo-bai-7`.

Script gửi và đọc trên topic `thu-*` riêng, không đụng tới `hw-*`. Trên Linux các topic này được xóa khi xong. Trên Windows chúng được giữ lại, vì Kafka trên Windows có thể dừng đột ngột khi xóa topic; để đó không ảnh hưởng gì.

Mọi dòng phải là `ĐẠT` mới sang bước 3. Có dòng `SAI` thì sửa code trong `src/` rồi chạy lại.

Ghi chú:

- `data/Orders.csv` phân cách bằng dấu `;`. Tự viết code đọc file bằng dấu phẩy sẽ gặp `KeyError`.
- Gửi có key thì partition cố định, nên số của Bài 2 giống số mẫu trong đề. Gửi không có key thì mỗi lần mỗi khác.
