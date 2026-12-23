# Bước 4. Trả lời, soát và đóng gói

## 1. Soạn câu trả lời

Soạn vào `tra-loi.local.md`, gồm bảng Bài 4 và câu trả lời của từng bài.

- Mỗi câu 1 đến 3 câu văn, trả lời đủ từng ý được hỏi. Nêu nguyên nhân trực tiếp, thêm một câu làm rõ nếu cần.
- Dùng số trong ảnh của sinh viên. Viết số kiểu Việt Nam: `99.441`, `25,0`.
- Câu nào hỏi về code (Bài 6, Bài 7) thì đọc đúng dòng được nhắc trong `examples/` trước khi trả lời.

Sinh viên đọc, sửa theo cách hiểu của mình rồi mới dán vào bài. Nếu bài nằm trên Google Docs và Claude có kết nối ghi được thì có thể điền giúp khi sinh viên đồng ý.

## 2. Hoàn thiện file bài làm

- Thêm Họ tên và MSSV ở đầu bài.
- Dán ảnh vào đúng khung, xóa các dòng "Dán ảnh chụp màn hình vào khung này." và "Viết câu trả lời ngắn gọn vào khung này."
- Giữ nguyên lời đề. Cập nhật mục lục nếu số trang thay đổi.
- Xuất PDF vào thư mục `submit/`.

## 3. Soát PDF

Claude xem **từng trang bằng hình**, không chỉ đọc chữ:

- [ ] Đủ ảnh theo danh sách ở [bước 3](3-chay-va-chup.md#danh-sách-ảnh), đúng khung, đọc rõ, không bị cắt.
- [ ] Phóng to từng ảnh terminal: tên topic hoặc group có MSSV bằng số. Chỉ thấy `$MSSV` thì **báo ngay** để chụp lại.
- [ ] Bảng Bài 4 khớp ảnh 2.2 và 4.2, tổng mỗi hàng là 500.
- [ ] Câu trả lời khớp số trong ảnh, đủ ý.
- [ ] Code trong ảnh giống file trong `src/`.
- [ ] Không còn dòng hướng dẫn hay khung trống.

Báo kết quả theo thang điểm ở Phần D của đề, nêu rõ chỗ có thể bị trừ điểm.

## 4. Đóng gói

```
python scripts/dong_goi.py --mssv <MSSV> --pdf "submit/<file PDF>"
```

Có làm Bài 7 thì thêm `--bai-7`. Kết quả là `submit/<MSSV>-Lab5.zip`, gồm PDF và code trong `src/`. Sinh viên tự nộp lên LMS.

Nộp xong vẫn giữ thư mục dữ liệu Kafka, vì Lab 6 dùng lại.
