#!/usr/bin/env bash
# Cài Kafka 3.9.0 (chế độ ZooKeeper) và môi trường Python .venv cho Lab 5 trên Linux hoặc WSL.
#   bash scripts/setup_linux.sh
# Chạy lại an toàn: bước nào xong rồi thì bỏ qua. Không cần sudo, không tự khởi động Kafka.
set -euo pipefail
cd "$(dirname "$0")/.."

KAFKA_HOME=${KAFKA_HOME:-$HOME/kafka}
NAME=kafka_2.13-3.9.0
KAFKA_URL=${KAFKA_URL:-https://archive.apache.org/dist/kafka/3.9.0/$NAME.tgz}

die() { echo "LỖI: $*" >&2; exit 1; }

echo "[1/5] Kiểm tra tài liệu lab"
for f in data/Orders.csv examples/lab5lib.py examples/consumer_demo.py examples/sinklib.py \
         src/producer_orders.py src/consumer_sink.py setup/functions.sh setup/requirements-homework.txt; do
  [ -f "$f" ] || die "thiếu $f. Giải nén bộ tài liệu Lab 5 vào thư mục gốc của repo rồi chạy lại."
done

echo "[2/5] Kiểm tra Java"
command -v java >/dev/null || die "chưa có Java. Ubuntu/Debian: sudo apt install openjdk-17-jdk-headless"
java_major=$(java -version 2>&1 | sed -nE 's/.*version "([0-9]+).*/\1/p' | head -n 1)
[ "${java_major:-0}" -ge 11 ] && [ "$java_major" -le 23 ] || die "cần Java 11 đến 23 (nên dùng 17), máy đang dùng ${java_major:-?}."

echo "[3/5] Kafka ở $KAFKA_HOME"
if [ ! -x "$KAFKA_HOME/bin/kafka-server-start.sh" ]; then
  [ ! -e "$KAFKA_HOME" ] || die "$KAFKA_HOME đã tồn tại nhưng không phải Kafka. Đặt KAFKA_HOME sang chỗ khác."
  # Máy chủ lưu trữ của Apache có lúc rất chậm. File tải dở nằm trong .tai-ve, chạy lại sẽ tải tiếp.
  tmp=.tai-ve; mkdir -p "$tmp"
  echo "  Tải Kafka (khoảng 120 MB, có thể mất 5 đến 20 phút)"
  curl -fsSL --retry 5 -o "$tmp/sha512" "$KAFKA_URL.sha512"
  if [ ! -f "$tmp/$NAME.tgz" ]; then
    curl -fL --retry 5 -C - --progress-bar -o "$tmp/$NAME.tgz.part" "$KAFKA_URL"
    mv "$tmp/$NAME.tgz.part" "$tmp/$NAME.tgz"
  fi
  want=$(sed 's/^.*://' "$tmp/sha512" | tr -d ' \n\r' | tr 'A-F' 'a-f')
  got=$(sha512sum "$tmp/$NAME.tgz" | cut -d' ' -f1)
  [ "$want" = "$got" ] || { rm -f "$tmp/$NAME.tgz"; die "file Kafka tải về sai SHA512, đã xóa. Hãy chạy lại."; }
  rm -rf "$tmp/kafka"; mkdir -p "$tmp/kafka" "$(dirname "$KAFKA_HOME")"
  tar -xzf "$tmp/$NAME.tgz" -C "$tmp/kafka" --strip-components=1
  mv "$tmp/kafka" "$KAFKA_HOME"
  rm -rf "$tmp"
fi

echo "[4/5] Cấu hình Kafka"
set_prop() {  # set_prop file key value
  [ -f "$1.bak" ] || cp "$1" "$1.bak"
  local key=${2//./\\.}
  if grep -qE "^$key=" "$1"; then sed -i -E "s|^$key=.*|$2=$3|" "$1"
  elif grep -qE "^#$key=" "$1"; then sed -i -E "0,/^#$key=/s|^#$key=.*|$2=$3|" "$1"
  else echo "$2=$3" >> "$1"; fi
}
zk=$KAFKA_HOME/config/zookeeper.properties; sv=$KAFKA_HOME/config/server.properties
set_prop "$zk" dataDir "$KAFKA_HOME/data/zookeeper"
set_prop "$sv" log.dirs "$KAFKA_HOME/data/kafka-logs"
set_prop "$sv" listeners "PLAINTEXT://:9092"
set_prop "$sv" advertised.listeners "PLAINTEXT://localhost:9092"
set_prop "$sv" num.partitions 3
set_prop "$sv" auto.create.topics.enable false
set_prop "$sv" offsets.topic.replication.factor 1
set_prop "$sv" group.initial.rebalance.delay.ms 0

echo "[5/5] Python .venv"
if [ ! -x .venv/bin/python ]; then
  if command -v uv >/dev/null; then
    uv venv --seed --python 3.11 .venv
  else
    py=""
    for c in python3.11 python3.12 python3.13 python3.10; do command -v "$c" >/dev/null && { py=$c; break; }; done
    [ -n "$py" ] || die "cần Python 3.10 đến 3.13 (nên dùng 3.11), hoặc cài uv: https://docs.astral.sh/uv/"
    "$py" -m venv .venv || die "không tạo được .venv. Ubuntu/Debian: sudo apt install $py-venv, xóa .venv rồi chạy lại."
  fi
fi
if .venv/bin/python -m pip --version >/dev/null 2>&1; then
  .venv/bin/python -m pip install -q -r setup/requirements-homework.txt
else
  uv pip install -q --python .venv/bin/python -r setup/requirements-homework.txt
fi
.venv/bin/python -c "import kafka, pyarrow; print('kafka-python', kafka.__version__, '| pyarrow', pyarrow.__version__)"
echo "XONG. Bước tiếp theo: mở ZooKeeper và Kafka theo workflow/1-cai-dat.md"
