# Bước 3. Chạy thật và chụp ảnh

## Việc của Claude

1. Soạn `lenh.local.md`: đủ lệnh Bài 1 đến Bài 6 (và Bài 7 nếu làm) theo thứ tự của đề, đúng hệ điều hành, **MSSV viết sẵn bằng số**, mỗi lệnh trên một dòng. Kèm cửa sổ cần dùng và những gì phải thấy trong ảnh.
2. Đưa lệnh từng bài một. Sinh viên gửi ảnh hoặc output thì đối chiếu với bảng bên dưới rồi mới sang bài tiếp.
3. Không tự chạy lệnh nào ghi vào `hw-*`.

Đổi lệnh PowerShell của đề sang bash:

| PowerShell trong đề | Bash |
|---|---|
| `` ` `` ở cuối dòng | Gõ liền một dòng |
| `\| Select-Object -Last N` | `\| tail -n N` |
| `kg --describe --group ...` | Thêm `; echo` ở cuối, nếu không dấu nhắc lệnh có thể che mất dòng cuối của bảng |

## Quy tắc chụp

- Gõ `clear` trước mỗi ảnh. Ảnh phải thấy **cả lệnh lẫn kết quả**, đọc rõ chữ.
- Tên topic hoặc group trong ảnh phải có **MSSV bằng số**. Gõ `$MSSV` thì ảnh chỉ hiện chữ `$MSSV`.
- Mỗi lệnh producer chỉ chạy một lần. Chụp hỏng thì cuộn lên chụp lại, không chạy lại lệnh.
- Làm đúng thứ tự, vì bài sau dùng topic của bài trước.

## Danh sách ảnh

| Ảnh | Cửa sổ | Phải thấy |
|---|---|---|
| 1.1 | Kafka | `[KafkaServer id=0] started` |
| 1.2 | Làm bài | Hai lệnh `kt`, topic có 3 partition |
| 2.1 | Trình soạn code | Hai hàm đã điền |
| 2.2 | Làm bài | 5 dòng `SENT`, `SUMMARY` có `sent` 500 |
| 3.1 | Làm bài | `received` 500 |
| 3.2 | Làm bài | Bảng offset, LAG 0, tổng CURRENT-OFFSET 500 |
| 4.1 | Làm bài | 5 dòng `SENT` cùng key, cùng partition với ảnh 2.2; đặt hai ảnh cạnh nhau |
| 4.2 | Làm bài | `Created topic` và `SUMMARY` của topic không key; **ghi lại ba số partition để điền bảng** |
| 5.1 | Quan sát | Một thành viên C1 giữ 3 partition |
| 5.2 | Quan sát | Hai thành viên, chia 2 + 1 |
| 5.3 | C1, C2 và Quan sát | Dòng `RECEIVED` mới ở hai consumer, mỗi bên chỉ có partition của mình |
| 5.4 | Quan sát | Chỉ còn C1, giữ 3 partition |
| 6.2 | Làm bài | Offset 0 đến 3, `received` 4 |
| 6.3 | Làm bài | Offset 4 đến 9, `received` 6 |
| 6.4 | Làm bài | CURRENT-OFFSET 10, LAG 0 |
| 7.2 | Trình soạn code | Lớp `StudentSink` đã điền |
| 7.3 | Làm bài | Các dòng `BATCH_COMMITTED`, `received` bằng `stored` bằng số dòng đếm được |

Bài 6 Bước 1 không có ảnh nhưng vẫn phải chạy.

## Bài 5: ba cửa sổ

Xếp C1 trên trái, C2 trên phải, Quan sát ở dưới. Cửa sổ nào cũng chạy phần chuẩn bị ở [bước 1, mục 4](1-cai-dat.md#4-chuẩn-bị-cửa-sổ-làm-bài).

1. Mở C1, chờ `ASSIGNED`, chạy `kg` ở Quan sát, chụp 5.1.
2. Mở C2, chờ C1 in `ASSIGNED` mới, chạy `kg`, chụp 5.2. Bảng chỉ có 2 partition hoặc báo đang rebalance thì chờ vài giây rồi chạy lại `kg`.
3. Phát 30 đơn ở Quan sát, chụp **cả ba cửa sổ trong một ảnh**. Dòng `RECEIVED` không có tên topic, nên lệnh ở Quan sát là chỗ cho thấy MSSV.
4. Ctrl+C ở C2, chờ khoảng 10 giây, chạy `kg`, chụp 5.4. Sau đó Ctrl+C ở C1.

## Lỡ phát thừa hoặc chụp thiếu MSSV

- **Ảnh của lệnh chỉ đọc** (`kt --describe`, `kg`): chạy lại lệnh với MSSV bằng số rồi chụp lại.
- **Ảnh của lệnh producer hoặc consumer:** phải làm lại từ topic đó, và mọi ảnh phía sau dùng chung topic cũng phải chụp lại. Hỏi sinh viên trước khi xóa, và nói rõ những ảnh nào phải chụp lại.
  - Linux: xóa đúng topic (`kt --delete --topic ...`) và các group liên quan (`kg --delete --group ...`), rồi tạo lại topic.
  - Windows: không xóa topic. Tắt Kafka và ZooKeeper, đổi tên `C:\kafka\data` để giữ bản cũ, mở lại và làm từ Bài 1. Cách này bỏ **mọi** topic đang có.
- Làm lại Bài 7 thì chuyển thư mục `output/parquet-<MSSV>` đi chỗ khác, nếu không số dòng đếm được sẽ cộng dồn.
