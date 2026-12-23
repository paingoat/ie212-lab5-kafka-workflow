# Bước 1. Cài đặt

## 1. Kiểm tra tài liệu lab

Thư mục gốc phải có `data/Orders.csv`, `examples/`, `setup/`, `src/`. Nếu file zip giải nén ra một thư mục con thì chuyển nội dung lên thư mục gốc, không ghi đè `CLAUDE.md` và `README.md` của repo.

## 2. Chạy script cài đặt

Linux hoặc WSL:

```bash
bash scripts/setup_linux.sh
```

Windows (PowerShell):

```powershell
powershell -ExecutionPolicy Bypass -File scripts\setup_windows.ps1
```

Script tải Kafka 3.9.0 (kiểm SHA512), cấu hình, tạo `.venv` và cài thư viện. Chạy lại không sao.

Máy chủ của Apache có lúc rất chậm, tải Kafka có thể mất 5 đến 20 phút. Claude chạy script ở chế độ nền để không bị ngắt giữa chừng. Nếu bị ngắt thì chạy lại, script sẽ tải tiếp phần còn thiếu.

Kafka nằm ở `~/kafka` hoặc `C:\kafka`. Muốn đặt chỗ khác thì khai báo `KAFKA_HOME` ở mọi cửa sổ; trên Windows đường dẫn phải ngắn.

| Báo lỗi | Cách xử lý |
|---|---|
| Chưa có Java | Ubuntu: `sudo apt install openjdk-17-jdk-headless`. Windows: `winget install EclipseAdoptium.Temurin.17.JDK`, rồi mở cửa sổ mới |
| Cần Python 3.10 đến 3.13 | Linux: cài [uv](https://docs.astral.sh/uv/) rồi chạy lại. Windows: `winget install Python.Python.3.11`, rồi mở cửa sổ mới |
| `The input line is too long` (Windows) | Đặt Kafka ở `C:\kafka` |

## 3. Mở ZooKeeper và Kafka

Sinh viên tự mở hai cửa sổ và giữ nguyên suốt buổi. Cửa sổ Kafka cần cho ảnh đầu tiên của Bài 1.

| | Linux | Windows (PowerShell) |
|---|---|---|
| Cửa sổ ZooKeeper | `cd ~/kafka && bin/zookeeper-server-start.sh config/zookeeper.properties` | `cd C:\kafka; .\bin\windows\zookeeper-server-start.bat .\config\zookeeper.properties` |
| Cửa sổ Kafka | `cd ~/kafka && KAFKA_HEAP_OPTS="-Xmx1G -Xms1G" bin/kafka-server-start.sh config/server.properties` | `cd C:\kafka; $env:KAFKA_HEAP_OPTS = "-Xmx1G -Xms1G"; .\bin\windows\kafka-server-start.bat .\config\server.properties` |

- ZooKeeper sẵn sàng khi có dòng `binding to port`. Dòng này có thể trôi lên trên, cuộn lên tìm.
- Kafka sẵn sàng khi có dòng `[KafkaServer id=0] started`. **Chụp ngay ảnh này cho Bài 1**, trước khi log trôi mất.
- Windows thiếu `KAFKA_HEAP_OPTS` thì Kafka thoát với mã 255.

Tắt: Ctrl+C ở cửa sổ Kafka trước, chờ tắt hẳn, rồi Ctrl+C ở cửa sổ ZooKeeper. Topic và offset vẫn còn cho lần sau.

## 4. Chuẩn bị cửa sổ làm bài

Chạy ở mỗi cửa sổ mới, tại thư mục gốc của repo.

Linux:

```bash
source .venv/bin/activate && source setup/functions.sh
```

Windows:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force; .\.venv\Scripts\Activate.ps1; . .\setup\functions.ps1
```

## 5. Kiểm tra

```
python examples/check_environment.py
```

Đạt khi in được `Broker reachable`. `NoBrokersAvailable` nghĩa là Kafka chưa chạy xong hoặc đã tắt.
