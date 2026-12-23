"""Đóng gói bài nộp thành submit/<MSSV>-Lab5.zip.

    python scripts/dong_goi.py --mssv 2352xxxx --pdf "submit/ten file xuat ra.pdf"
    (thêm --bai-7 nếu làm bài tự chọn)
"""
import argparse
import ast
from pathlib import Path
import sys
import zipfile

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")
ROOT = Path(__file__).resolve().parents[1]
p = argparse.ArgumentParser()
p.add_argument("--mssv", required=True)
p.add_argument("--pdf", type=Path, required=True)
p.add_argument("--bai-7", action="store_true")
a = p.parse_args()
if not a.mssv.isdigit():
    p.error("MSSV chỉ gồm chữ số")

pdf = a.pdf.read_bytes()
if not pdf.startswith(b"%PDF"):
    raise SystemExit(f"LỖI: {a.pdf} không phải file PDF")
noi_dung = {f"{a.mssv}-Lab5.pdf": pdf}
for ten in ["producer_orders.py"] + (["consumer_sink.py"] if a.bai_7 else []):
    ma = (ROOT / "src" / ten).read_bytes()
    ast.parse(ma)
    if b"NotImplementedError" in ma:
        raise SystemExit(f"LỖI: src/{ten} vẫn còn NotImplementedError, chưa làm xong")
    noi_dung[f"src/{ten}"] = ma

dich = ROOT / "submit" / f"{a.mssv}-Lab5.zip"
dich.parent.mkdir(exist_ok=True)
with zipfile.ZipFile(dich, "w", zipfile.ZIP_DEFLATED) as z:
    for ten, du_lieu in noi_dung.items():
        z.writestr(ten, du_lieu)
with zipfile.ZipFile(dich) as z:
    assert z.testzip() is None and {n: z.read(n) for n in z.namelist()} == noi_dung
print(f"Đã tạo {dich.relative_to(ROOT)}:")
for ten, du_lieu in noi_dung.items():
    print(f"  {ten}  ({len(du_lieu):,} byte)")
