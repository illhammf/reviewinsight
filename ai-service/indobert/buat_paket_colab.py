# Membuat paket zip berisi data dan kode untuk dibawa ke Google Colab.
#
# Ada dua paket, sesuai dua fase eksperimen IndoBERT (laporan 022):
# - paket_fase1.zip: latih.csv, validasi.csv, kode, dan manifest_fase1.json.
#   Dipakai untuk melatih semua konfigurasi dan memprediksi VALIDASI saja.
# - paket_fase2.zip: teks uji dan lintas domain TANPA label (kolom nomor,teks),
#   pilihan_fase1.json, kode, dan manifest_fase2.json. Hanya bisa dibuat
#   setelah evaluasi_indobert.py pilih menulis pilihan_fase1.json, supaya
#   teks uji baru keluar dari laptop setelah konfigurasi dikunci.
#
# Manifest mencatat SHA-256 setiap berkas. Skrip Colab menolak berjalan jika
# isi paket tidak cocok dengan manifest.
#
# Paket ditulis ke ai-service/keluaran/indobert/, yang diabaikan Git. Unggah
# ke folder Google Drive PRIBADI tanpa tautan berbagi: lisensi data
# Multilabel belum dipastikan (laporan 017 dan 020).
#
# Jalankan dari folder root project:
#   ai-service/.venv/bin/python ai-service/indobert/buat_paket_colab.py fase1
#   ai-service/.venv/bin/python ai-service/indobert/buat_paket_colab.py fase2

import argparse
import csv
import json
import sys
import tempfile
import zipfile
from datetime import datetime, timezone
from pathlib import Path

FOLDER_INI = Path(__file__).resolve().parent
FOLDER_AI = FOLDER_INI.parent
ROOT = FOLDER_AI.parent
for _jalur in (FOLDER_AI, FOLDER_INI):
    if str(_jalur) not in sys.path:
        sys.path.insert(0, str(_jalur))

import alat_indobert as alat
from prapemrosesan import sha256_berkas

DATA_BAWAAN = ROOT / "data" / "olahan" / "siap"
KELUARAN_BAWAAN = FOLDER_AI / "keluaran" / "indobert"
# Kode yang ikut ke Colab. Di dalam paket semuanya ada di satu folder kode/.
BERKAS_KODE = {
    "kode/latih_indobert_colab.py": FOLDER_INI / "latih_indobert_colab.py",
    "kode/alat_indobert.py": FOLDER_INI / "alat_indobert.py",
    "kode/metrik.py": FOLDER_AI / "metrik.py",
    "kode/prapemrosesan.py": FOLDER_AI / "prapemrosesan.py",
}
CATATAN_LISENSI = (
    "Lisensi data Multilabel belum dipastikan. Simpan paket ini hanya di folder Google Drive pribadi "
    "tanpa tautan berbagi, dan hapus setelah eksperimen selesai."
)


def _jumlah_baris(jalur: Path) -> int:
    """Banyaknya baris data (tanpa kepala kolom) di CSV."""
    with open(jalur, encoding="utf-8", newline="") as f:
        return sum(1 for _ in csv.DictReader(f))


def _tulis_zip(tujuan: Path, berkas: dict, nama_manifest: str, manifest: dict) -> Path:
    """Menulis zip berisi [berkas] (jalur di zip -> jalur di disk) ditambah manifest-nya."""
    tujuan.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(tujuan, "w", zipfile.ZIP_DEFLATED) as z:
        for rel, jalur in berkas.items():
            z.write(jalur, rel)
        z.writestr(nama_manifest, json.dumps(manifest, indent=2, ensure_ascii=False) + "\n")
    return tujuan


def _sidik(berkas: dict) -> dict:
    """SHA-256 setiap berkas, dengan kunci jalur di dalam zip."""
    return {rel: sha256_berkas(jalur) for rel, jalur in berkas.items()}


def _kamus_sha(folder_data: Path):
    """SHA-256 kamus yang dipakai untuk membagi data, dari ringkasan.json, untuk ditelusuri nanti."""
    ringkasan = json.loads((folder_data / "ringkasan.json").read_text(encoding="utf-8"))
    return ringkasan.get("kunci_ulasan", {}).get("kamus_sha256")


def kemas_fase1(folder_data=DATA_BAWAAN, keluaran=KELUARAN_BAWAAN) -> Path:
    """Membuat paket_fase1.zip: latih dan validasi beserta kode. Data uji tidak disertakan."""
    folder_data, keluaran = Path(folder_data), Path(keluaran)
    data = {"data/latih.csv": folder_data / "latih.csv", "data/validasi.csv": folder_data / "validasi.csv"}
    manifest = {
        "fase": 1,
        "dibuat": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "data": _sidik(data),
        "kode": _sidik(BERKAS_KODE),
        "jumlah_baris": {rel: _jumlah_baris(j) for rel, j in data.items()},
        "kamus_sha256": _kamus_sha(folder_data),
        "catatan": CATATAN_LISENSI,
    }
    return _tulis_zip(keluaran / "paket_fase1.zip", {**data, **BERKAS_KODE}, "manifest_fase1.json", manifest)


def _tulis_teks_bernomor(sumber: Path, tujuan: Path) -> int:
    """Menyalin kolom teks saja dari [sumber] ke CSV `nomor,teks`. Label sengaja tidak disalin."""
    teks = alat.baca_kolom(sumber, ["teks"])["teks"]
    with open(tujuan, "w", encoding="utf-8", newline="") as f:
        penulis = csv.writer(f, lineterminator="\n")
        penulis.writerow(["nomor", "teks"])
        penulis.writerows([i, t] for i, t in enumerate(teks, start=1))
    return len(teks)


def kemas_fase2(folder_data=DATA_BAWAAN, keluaran=KELUARAN_BAWAAN) -> Path:
    """Membuat paket_fase2.zip: teks uji dan lintas domain tanpa label, beserta pilihan fase 1.

    Ditolak jika pilihan_fase1.json belum ada, karena data uji tidak boleh
    dikirim sebelum konfigurasi dipilih dari validasi.
    """
    folder_data, keluaran = Path(folder_data), Path(keluaran)
    jalur_pilihan = keluaran / "pilihan_fase1.json"
    if not jalur_pilihan.exists():
        raise FileNotFoundError(f"{jalur_pilihan} belum ada. Jalankan evaluasi_indobert.py pilih lebih dulu.")

    ringkasan = json.loads((folder_data / "ringkasan.json").read_text(encoding="utf-8"))
    sumber = {"uji": folder_data / "uji.csv"}
    for nama in ringkasan.get("lintas_domain", {}):
        sumber[f"lintas_{nama}"] = folder_data / f"lintas_{nama}.csv"

    with tempfile.TemporaryDirectory() as sementara:
        data, set_prediksi, jumlah = {"pilihan_fase1.json": jalur_pilihan}, {}, {}
        for nama, jalur in sumber.items():
            rel = f"data/{nama}_teks.csv"
            jumlah[rel] = _tulis_teks_bernomor(jalur, Path(sementara) / f"{nama}_teks.csv")
            data[rel], set_prediksi[nama] = Path(sementara) / f"{nama}_teks.csv", rel
        manifest = {
            "fase": 2,
            "dibuat": datetime.now(timezone.utc).isoformat(timespec="seconds"),
            "data": _sidik(data),
            "kode": _sidik(BERKAS_KODE),
            "set_prediksi": set_prediksi,
            "sumber": {nama: sha256_berkas(j) for nama, j in sumber.items()},
            "jumlah_baris": jumlah,
            "kamus_sha256": _kamus_sha(folder_data),
            "catatan": CATATAN_LISENSI,
        }
        return _tulis_zip(keluaran / "paket_fase2.zip", {**data, **BERKAS_KODE}, "manifest_fase2.json", manifest)


def main():
    """Membaca argumen lalu membuat paket fase 1 atau fase 2."""
    parser = argparse.ArgumentParser(description="Buat paket data dan kode untuk Google Colab.")
    parser.add_argument("fase", choices=["fase1", "fase2"])
    parser.add_argument("--data", default=DATA_BAWAAN, help="folder hasil siapkan_data.py")
    parser.add_argument("--keluaran", default=KELUARAN_BAWAAN, help="folder paket dan hasil IndoBERT")
    argumen = parser.parse_args()
    try:
        jalur = (kemas_fase1 if argumen.fase == "fase1" else kemas_fase2)(argumen.data, argumen.keluaran)
    except (FileNotFoundError, ValueError) as e:
        sys.exit(f"Dihentikan: {e}")
    print(f"Paket dibuat: {jalur} ({jalur.stat().st_size} byte)")
    print(f"SHA-256: {sha256_berkas(jalur)}")
    print(CATATAN_LISENSI)


if __name__ == "__main__":
    main()
