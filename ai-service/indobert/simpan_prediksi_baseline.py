# Menyimpan prediksi per sampel model baseline yang DIBEKUKAN, untuk
# perbandingan berpasangan dengan IndoBERT (laporan 021 bagian B.6 dan 022).
#
# Laporan 020 hanya menyimpan ringkasan metrik uji, bukan prediksi per baris.
# Bootstrap berpasangan butuh prediksi kedua model pada baris yang sama, jadi
# data uji baseline dibuka SATU kali lagi. Pembukaan ini dicatat di
# ai-service/keluaran/uji_sudah_dibuka.json dengan alasan tetap (ALASAN), dan
# hanya boleh terjadi sekali.
#
# Model tidak dilatih ulang dan parameternya tidak diubah: berkas
# model_baseline.joblib harus memiliki SHA-256 yang sama dengan saat data uji
# pertama kali dibuka. Sebagai bukti, matriks dari prediksi yang disimpan
# dibandingkan dengan hasil evaluasi sebelumnya (pencarian_validasi.json,
# metrik_uji.json, lintas_domain.json) dan harus sama persis.
#
# Keluarannya ada di ai-service/keluaran/prediksi_baseline/ (diabaikan Git):
# prediksi_validasi.csv, prediksi_uji.csv, prediksi_lintas_<nama>.csv, dan
# ringkasan.json. Bentuk berkasnya sama dengan prediksi IndoBERT.
#
# Jalankan dari folder root project:
#   ai-service/.venv/bin/python ai-service/indobert/simpan_prediksi_baseline.py

import argparse
import json
import os
import sys
import tempfile
from datetime import datetime, timezone
from pathlib import Path

FOLDER_INI = Path(__file__).resolve().parent
FOLDER_AI = FOLDER_INI.parent
for _jalur in (FOLDER_AI, FOLDER_INI):
    if str(_jalur) not in sys.path:
        sys.path.insert(0, str(_jalur))

import joblib

import alat_indobert as alat
from evaluasi_baseline import NAMA_PENANDA, UjiSudahDibuka, catat_pembukaan
from latih_baseline import DATA_BAWAAN, KELUARAN_BAWAAN, baca_csv, muat_kamus_dari_ringkasan, siapkan_teks
from metrik import LABEL, metrik_klasifikasi, metrik_lintas_domain
from prapemrosesan import sha256_berkas

# Alasan tetap untuk pembukaan ulang ini. Dipakai juga untuk menolak pembukaan kedua dengan alasan sama.
ALASAN = (
    "menyimpan prediksi per sampel model baseline yang dibekukan (tanpa mengubah parameter) "
    "untuk perbandingan berpasangan dengan IndoBERT, laporan 021 dan 022"
)


def _peluang_urut_label(pipeline, kelas: list, x: list) -> list:
    """Peluang per kelas dengan urutan kolom seperti metrik.LABEL, apa pun urutan kelas di model."""
    proba = pipeline.predict_proba(x)
    kolom = [kelas.index(lb) for lb in LABEL]
    return proba[:, kolom].tolist()


def _prediksi_set(pipeline, kelas: list, x: list) -> tuple:
    """Peluang dan tebakan satu set, serta apakah tebakan dari peluang sama dengan predict() model."""
    peluang = _peluang_urut_label(pipeline, kelas, x)
    tebak = alat.tebakan(peluang)
    return peluang, tebak, tebak == [str(t) for t in pipeline.predict(x)]


def jalankan(folder_data=DATA_BAWAAN, keluaran=KELUARAN_BAWAAN, tujuan=None) -> dict:
    """Membuka data uji sekali lagi (tercatat) dan menyimpan prediksi baseline per sampel.

    Urutannya: semua pemeriksaan dulu (penanda, alasan, SHA-256 model, data
    latih, kamus), lalu prediksi validasi, lalu pencatatan pembukaan, baru
    data uji dan lintas domain dibaca. Hasil ditulis ke folder sementara dan
    baru diberi nama akhir jika semua verifikasi cocok.
    """
    folder_data, keluaran = Path(folder_data), Path(keluaran)
    tujuan = Path(tujuan) if tujuan else keluaran / "prediksi_baseline"
    if tujuan.exists():
        raise FileExistsError(f"{tujuan} sudah ada. Prediksi baseline hanya disimpan sekali.")

    jalur_penanda = keluaran / NAMA_PENANDA
    if not jalur_penanda.exists():
        raise FileNotFoundError(f"{jalur_penanda} tidak ada. Jalankan evaluasi_baseline.py lebih dulu.")
    dibuka = json.loads(jalur_penanda.read_text(encoding="utf-8"))["dibuka"]
    if any(c["alasan"] == ALASAN for c in dibuka):
        raise UjiSudahDibuka(f"Pembukaan ulang untuk menyimpan prediksi baseline sudah pernah dipakai (lihat {jalur_penanda}).")

    jalur_model = keluaran / "model_baseline.joblib"
    sidik_model = sha256_berkas(jalur_model)
    if sidik_model != dibuka[0]["sidik_model"]:
        raise ValueError("model_baseline.joblib berbeda dengan model saat data uji pertama kali dibuka. Model tidak lagi beku.")

    # joblib dapat menjalankan kode saat dibuka, jadi hanya model buatan latih_baseline.py yang dimuat.
    paket = joblib.load(jalur_model)
    pipeline, lengan, kelas = paket["pipeline"], paket["lengan"], list(paket["kelas"])
    if sha256_berkas(folder_data / "latih.csv") != paket["sidik_latih"]:
        raise ValueError("latih.csv sudah berubah sejak model dilatih.")
    peta, info_kamus = muat_kamus_dari_ringkasan(folder_data)
    if info_kamus["sha256"] != paket["kamus_sha256"]:
        raise ValueError("Kamus sudah berubah sejak model dilatih.")

    tujuan.parent.mkdir(parents=True, exist_ok=True)
    sementara = Path(tempfile.mkdtemp(dir=tujuan.parent, prefix=tujuan.name + ".sementara-"))
    verifikasi, jumlah, sidik_data = {}, {}, {}

    # Validasi: bukan data uji, jadi dibaca sebelum pembukaan dicatat.
    teks, y = baca_csv(folder_data / "validasi.csv")
    peluang, tebak, sama = _prediksi_set(pipeline, kelas, siapkan_teks(teks, lengan, peta))
    alat.tulis_prediksi(sementara / "prediksi_validasi.csv", peluang)
    pencarian = json.loads((keluaran / "pencarian_validasi.json").read_text(encoding="utf-8"))
    harapan = pencarian["lengan"][lengan]["metrik_validasi"]["matriks"]["isi"]
    verifikasi["validasi_predict_sama_dengan_peluang"] = sama
    verifikasi["validasi_matriks_sama_dengan_pencarian_validasi"] = metrik_klasifikasi(y, tebak)["matriks"]["isi"] == harapan
    jumlah["validasi"], sidik_data["validasi.csv"] = len(y), sha256_berkas(folder_data / "validasi.csv")

    catatan = catat_pembukaan(keluaran, sidik_model, ALASAN)

    teks, y = baca_csv(folder_data / "uji.csv")
    peluang, tebak, sama = _prediksi_set(pipeline, kelas, siapkan_teks(teks, lengan, peta))
    alat.tulis_prediksi(sementara / "prediksi_uji.csv", peluang)
    harapan = json.loads((keluaran / "metrik_uji.json").read_text(encoding="utf-8"))["model"]["matriks"]["isi"]
    verifikasi["uji_predict_sama_dengan_peluang"] = sama
    verifikasi["uji_matriks_sama_dengan_metrik_uji"] = metrik_klasifikasi(y, tebak)["matriks"]["isi"] == harapan
    jumlah["uji"], sidik_data["uji.csv"] = len(y), sha256_berkas(folder_data / "uji.csv")

    ringkasan_data = json.loads((folder_data / "ringkasan.json").read_text(encoding="utf-8"))
    lintas_lama = json.loads((keluaran / "lintas_domain.json").read_text(encoding="utf-8"))
    for nama in ringkasan_data.get("lintas_domain", {}):
        berkas = f"lintas_{nama}.csv"
        teks, y = baca_csv(folder_data / berkas)
        peluang, tebak, sama = _prediksi_set(pipeline, kelas, siapkan_teks(teks, lengan, peta))
        alat.tulis_prediksi(sementara / f"prediksi_lintas_{nama}.csv", peluang)
        baru = metrik_lintas_domain(y, tebak, peluang, LABEL)["ketat"]["matriks"]["isi"]
        verifikasi[f"lintas_{nama}_predict_sama_dengan_peluang"] = sama
        verifikasi[f"lintas_{nama}_matriks_sama_dengan_lintas_domain"] = baru == lintas_lama[nama]["model"]["ketat"]["matriks"]["isi"]
        jumlah[f"lintas_{nama}"], sidik_data[berkas] = len(y), sha256_berkas(folder_data / berkas)

    ringkasan = {
        "keterangan": "Prediksi per sampel model baseline yang dibekukan. Model tidak dilatih ulang.",
        "dibuat": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "sidik_model": sidik_model,
        "lengan": lengan,
        "kombinasi": paket["kombinasi"],
        "pembukaan_ke": len(catatan),
        "alasan": ALASAN,
        "jumlah": jumlah,
        "sha256_data": sidik_data,
        "sha256_prediksi": {p.name: sha256_berkas(p) for p in sorted(sementara.glob("prediksi_*.csv"))},
        "verifikasi": verifikasi,
    }
    alat.tulis_json(sementara / "ringkasan.json", ringkasan)
    if not all(verifikasi.values()):
        gagal = [k for k, v in verifikasi.items() if not v]
        raise ValueError(f"Verifikasi gagal: {gagal}. Hasil sementara ditinggalkan di {sementara} untuk diperiksa.")
    # mkdtemp membuat folder yang hanya bisa dibaca pemiliknya; disamakan dengan folder keluaran lain.
    os.chmod(sementara, 0o755)
    os.rename(sementara, tujuan)
    return ringkasan


def main():
    """Membaca argumen, menyimpan prediksi baseline, lalu mencetak hasil verifikasinya."""
    parser = argparse.ArgumentParser(description="Simpan prediksi per sampel model baseline yang dibekukan (membuka uji sekali lagi).")
    parser.add_argument("--data", default=DATA_BAWAAN, help="folder validasi.csv, uji.csv, dan lintas_<nama>.csv")
    parser.add_argument("--keluaran", default=KELUARAN_BAWAAN, help="folder model baseline dan hasil evaluasinya")
    argumen = parser.parse_args()
    try:
        r = jalankan(argumen.data, argumen.keluaran)
    except (UjiSudahDibuka, ValueError, FileNotFoundError, FileExistsError) as e:
        sys.exit(f"Dihentikan: {e}")
    print(f"Prediksi baseline disimpan. Data uji dibuka untuk ke-{r['pembukaan_ke']} kalinya.")
    for nama, n in r["jumlah"].items():
        print(f"  {nama}: {n} baris")
    for k, v in r["verifikasi"].items():
        print(f"  {k}: {'cocok' if v else 'TIDAK COCOK'}")


if __name__ == "__main__":
    main()
