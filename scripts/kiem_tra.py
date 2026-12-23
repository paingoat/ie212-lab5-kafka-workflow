"""Chạy thử code của Bài 2 đến Bài 7 trên topic riêng, không đụng tới topic hw-* của bài nộp.

    python scripts/kiem_tra.py              # đủ Bài 2, 3, 4, 6, 7
    python scripts/kiem_tra.py --bo-bai-7   # không làm bài tự chọn

Cần ZooKeeper và Kafka đang chạy. Bài 5 cần quan sát nhiều cửa sổ nên không kiểm tra ở đây.
"""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import time

from kafka.admin import KafkaAdminClient, NewTopic
from kafka.errors import KafkaError

ROOT = Path(__file__).resolve().parents[1]
loi = 0


def chay(script, *args):
    env = {**os.environ, "PYTHONIOENCODING": "utf-8"}
    r = subprocess.run([sys.executable, str(ROOT / script), "--bootstrap", BOOTSTRAP, *map(str, args)],
                       cwd=ROOT, env=env, capture_output=True, encoding="utf-8")
    if r.returncode:
        raise SystemExit(f"LỖI khi chạy {script}:\n{r.stderr.strip()[-1500:]}")
    return [json.loads(d) for d in r.stdout.splitlines() if d.startswith("{")]


def dat(ten, dung, thuc_te=""):
    global loi
    loi += not dung
    print(("ĐẠT  " if dung else "SAI  ") + ten + ("" if dung else f" | thực tế: {thuc_te}"), flush=True)


def loc(ds, su_kien):
    return [d for d in ds if d["event"] == su_kien]


if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")
p = argparse.ArgumentParser()
p.add_argument("--bootstrap", default="localhost:9092")
p.add_argument("--bo-bai-7", action="store_true")
a = p.parse_args()
BOOTSTRAP = a.bootstrap

ma = f"thu-{int(time.time())}"
chinh, khong_key, mot_p = ma, f"{ma}-nokey", f"{ma}-1p"
kho = ROOT / "output" / ma
admin = KafkaAdminClient(bootstrap_servers=BOOTSTRAP)
admin.create_topics([NewTopic(chinh, 3, 1), NewTopic(khong_key, 3, 1), NewTopic(mot_p, 1, 1)])
time.sleep(2)

try:
    # Partition của bản tin có key không đổi giữa các lần chạy, nên so được với số mẫu trong đề.
    b2 = chay("src/producer_orders.py", "--topic", chinh, "--rate", 1000, "--limit", 500)
    tong = loc(b2, "SUMMARY")[0]
    dat("Bài 2: gửi 500 đơn, chia 184/160/156",
        tong["sent"] == 500 and tong["by_partition"] == {"0": 184, "1": 160, "2": 156}, tong)

    b3 = chay("examples/consumer_demo.py", "--topic", chinh, "--group", f"{ma}-check", "--limit", 500, "--idle-timeout", 15)
    nhan = loc(b3, "RECEIVED")
    dat("Bài 3: đọc lại đủ 500 đơn", len(nhan) == 500, len(nhan))
    truong = {"Order_ID", "Customer_Trx_ID", "Order_Status", "Order_Purchase_Timestamp"}
    dat("Bài 2: mỗi đơn có đúng bốn trường, key là Order_ID",
        all(set(d["value"]) == truong and d["key"] == d["value"]["Order_ID"] for d in nhan), nhan[:1])

    b4 = chay("src/producer_orders.py", "--topic", chinh, "--rate", 1000, "--limit", 5)
    cap = lambda ds: [(d["key"], d["partition"]) for d in loc(ds, "SENT")]
    dat("Bài 4: cùng key vào cùng partition", cap(b4) == cap(b2), cap(b4))
    b4k = chay("src/producer_orders.py", "--topic", khong_key, "--rate", 1000, "--limit", 500, "--key-field", "none")
    dat("Bài 4: --key-field none gửi key null",
        loc(b4k, "SUMMARY")[0]["sent"] == 500 and all(d["key"] is None for d in loc(b4k, "SENT")), loc(b4k, "SENT")[:1])

    chay("src/producer_orders.py", "--topic", mot_p, "--rate", 1000, "--limit", 10)
    doc = lambda n: [d["offset"] for d in loc(chay("examples/consumer_demo.py", "--topic", mot_p, "--group",
                                                   f"{ma}-commit", "--limit", n, "--idle-timeout", 15), "RECEIVED")]
    lan1, lan2 = doc(4), doc(6)
    dat("Bài 6: offset 0-3 rồi 4-9", lan1 == [0, 1, 2, 3] and lan2 == [4, 5, 6, 7, 8, 9], (lan1, lan2))

    if not a.bo_bai_7:
        import pyarrow.parquet as pq
        chay("src/producer_orders.py", "--topic", chinh, "--rate", 1000, "--limit", 30)
        b7 = chay("src/consumer_sink.py", "--topic", chinh, "--group", f"{ma}-sink", "--sink", "parquet",
                  "--batch-size", 200, "--idle-timeout", 10, "--output", kho)
        s = loc(b7, "SUMMARY")[0]
        dong = pq.read_table(kho).num_rows if any(kho.glob("*.parquet")) else 0
        dat("Bài 7: received = stored = số dòng Parquet = 535", s["received"] == s["stored"] == dong == 535, (s, dong))
finally:
    shutil.rmtree(kho, ignore_errors=True)
    # Kafka trên Windows có thể dừng đột ngột khi xóa topic, nên ở đó giữ lại các topic thu-*.
    if os.name != "nt":
        admin.delete_topics([chinh, khong_key, mot_p])
        try:
            admin.delete_consumer_groups([f"{ma}-check", f"{ma}-commit"] + ([] if a.bo_bai_7 else [f"{ma}-sink"]))
        except KafkaError:
            pass  # code lỗi sớm thì chưa có group nào để xóa
    admin.close()

print("\nCODE ĐẠT, có thể chạy thật và chụp ảnh." if not loi else f"\nCÒN {loi} MỤC SAI.")
sys.exit(bool(loi))
