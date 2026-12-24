# Mengukur kecepatan inferensi IndoBERT di CPU laptop untuk keperluan backend
# (laporan 021 bagian B.4 dan laporan 022).
#
# [BELUM DIJALANKAN LOKAL]: membutuhkan torch (versi CPU) dan transformers di
# venv terpisah ai-service/.venv-indobert/ (dipasang di laporan 025), tetapi
# pengukurannya belum pernah dijalankan. Yang sudah diuji tanpa torch hanya
# pemeriksaan syarat, label config.json model, pemilihan masukan, dan
# statistik panjang token (ai-service/test/test_ukur_kecepatan_cpu.py).
#
# Pengukuran hanya dilakukan jika IndoBERT lolos aturan validasi
# (keputusan_validasi.json dari evaluasi_indobert.py putuskan).
#
# Cara mengukur:
# - masukan: 5.000 baris acak berstratifikasi menurut label dari latih.csv
#   (bukan data uji), dengan benih alat.BENIH. Baris awal latih.csv tidak
#   dipakai karena berkas itu berkelompok menurut label (laporan 025);
# - teks dijadikan huruf kecil dan dipotong ke panjang maksimum dari
#   pilihan_fase1.json, seperti saat pelatihan;
# - dicatat tanpa teks: sebaran label masukan, statistik panjang token
#   (rata-rata, persentil 50/90/95, persen terpotong), jumlah thread, dan
#   versi Python, torch, dan transformers;
# - waktu muat model diukur terpisah, diulang [ulangan] kali, diambil median;
# - untuk setiap ukuran batch: satu pemanasan kecil, lalu [ulangan] kali
#   (minimal 3) tokenisasi + inferensi seluruh 5.000 teks, diambil median;
# - jumlah thread torch dan jumlah CPU dicatat;
# - RAM puncak adalah ru_maxrss seluruh proses (termasuk Python dan pustaka).
# Ambang (keputusan pengguna, laporan 022): waktu muat + waktu proses median
# batch tercepat paling lama 600 detik, dan RAM puncak paling banyak 3.072 MB.
# PRD bagian 10 hanya menulis "Analisis berjalan di latar belakang", tanpa angka.
#
# Jalankan dari folder root project. HF_HUB_OFFLINE=1 mencegah akses ke
# Hugging Face Hub saat model dan tokenizer dimuat dari folder lokal:
#   HF_HUB_OFFLINE=1 ai-service/.venv-indobert/bin/python ai-service/indobert/ukur_kecepatan_cpu.py
# kecepatan_cpu.json ditimpa setiap kali dijalankan; ganti namanya sebelum
# mengukur lagi (misalnya dengan --thread 2).

import argparse
import gc
import os
import platform
import resource
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

FOLDER_INI = Path(__file__).resolve().parent
FOLDER_AI = FOLDER_INI.parent
ROOT = FOLDER_AI.parent
for _jalur in (FOLDER_AI, FOLDER_INI):
    if str(_jalur) not in sys.path:
        sys.path.insert(0, str(_jalur))

import alat_indobert as alat
import latih_indobert_colab as colab
from prapemrosesan import sha256_berkas

DATA_BAWAAN = ROOT / "data" / "olahan" / "siap"
KELUARAN_BAWAAN = FOLDER_AI / "keluaran" / "indobert"
MODEL_BAWAAN = KELUARAN_BAWAAN / "model"
BATCH_BAWAAN = [16, 32, 64]
ULANGAN_MINIMAL = 3


def info_cpu() -> dict:
    """Nama prosesor (dari /proc/cpuinfo jika ada) dan jumlah CPU yang terlihat sistem."""
    nama = platform.processor() or None
    jalur = Path("/proc/cpuinfo")
    if jalur.exists():
        for baris in jalur.read_text(encoding="utf-8", errors="replace").splitlines():
            if baris.startswith("model name"):
                nama = baris.split(":", 1)[1].strip()
                break
    return {"nama": nama, "os_cpu_count": os.cpu_count(), "platform": platform.platform()}


def pilih_masukan(teks: list, label: list, baris: int, benih: int = alat.BENIH) -> tuple:
    """Memilih [baris] teks latih secara acak berstratifikasi menurut label.

    latih.csv tersusun berkelompok menurut label, jadi baris awalnya tidak
    mewakili sebaran label maupun panjang teks (5.000 baris pertama tidak
    memuat ulasan netral sama sekali, laporan 024). Jatah tiap label sebanding
    dengan sebarannya di data latih, dan baris dalam label dipilih acak dengan
    [benih], sehingga hasilnya selalu sama. Mengembalikan teks terpilih dan
    jumlah baris per label.
    """
    if len(teks) != len(label):
        raise ValueError(f"Jumlah teks ({len(teks)}) dan label ({len(label)}) berbeda.")
    if len(teks) < baris:
        raise ValueError(f"latih.csv hanya {len(teks)} baris, kurang dari {baris} yang diminta.")
    nomor = alat.subset_berstrata(label, baris, benih)
    sebaran = {}
    for i in nomor:
        sebaran[label[i]] = sebaran.get(label[i], 0) + 1
    return [teks[i] for i in nomor], {k: sebaran[k] for k in sorted(sebaran)}


def statistik_panjang_token(panjang: list, panjang_maks: int) -> dict:
    """Ringkasan panjang token masukan (termasuk [CLS] dan [SEP]), tanpa teksnya.

    Aturannya sama dengan langkah 0 pelatihan (alat.pilih_panjang_maksimum):
    persentil cara peringkat terdekat, dan teks dihitung terpotong jika
    panjangnya melebihi [panjang_maks]. Waktu proses bergantung pada panjang
    ini, jadi angkanya perlu dicatat bersama hasil pengukuran.
    """
    if not panjang:
        raise ValueError("Daftar panjang token kosong.")
    n = len(panjang)
    return {
        "rata_rata": sum(panjang) / n,
        "persentil": {f"p{q}": alat.persentil(panjang, q) for q in (50, 90, 95)},
        "maks": max(panjang),
        "panjang_maks": panjang_maks,
        "persen_terpotong": 100 * sum(1 for p in panjang if p > panjang_maks) / n,
        "jumlah": n,
    }


def periksa_syarat(folder_model: Path, folder_data: Path, keluaran: Path, ulangan: int, baris: int) -> tuple:
    """Semua syarat sebelum torch diimpor.

    Mengembalikan pilihan fase 1, teks yang akan diukur, dan ringkasan
    masukan tanpa teks (sumber, cara memilih, benih, sebaran label).
    """
    jalur_keputusan = keluaran / "keputusan_validasi.json"
    if not jalur_keputusan.exists():
        raise FileNotFoundError(f"{jalur_keputusan} belum ada. Jalankan evaluasi_indobert.py putuskan lebih dulu.")
    if not alat.baca_json(jalur_keputusan)["syarat"]["validasi"]["lolos"]:
        raise ValueError("IndoBERT tidak lolos aturan validasi, jadi pengukuran CPU tidak dilakukan (keputusan laporan 022).")
    if ulangan < ULANGAN_MINIMAL:
        raise ValueError(f"Pengulangan minimal {ULANGAN_MINIMAL} kali.")
    if not (folder_model / "config.json").exists():
        raise FileNotFoundError(f"{folder_model}/config.json tidak ada. Unduh folder model/ benih median dari Drive ke sini.")
    masalah = alat.periksa_label_konfigurasi(alat.baca_json(folder_model / "config.json"))
    if masalah:
        raise ValueError(f"Label di {folder_model}/config.json tidak sesuai: " + "; ".join(masalah))
    kolom = alat.baca_kolom(folder_data / "latih.csv", ["teks", "label"])
    teks, sebaran = pilih_masukan(kolom["teks"], kolom["label"], baris)
    masukan = {
        "sumber": "latih.csv",
        "sha256_sumber": sha256_berkas(folder_data / "latih.csv"),
        "cara": "acak berstratifikasi menurut label (alat.subset_berstrata)",
        "benih": alat.BENIH,
        "jumlah": len(teks),
        "sebaran_label": sebaran,
    }
    return alat.baca_json(keluaran / "pilihan_fase1.json"), teks, masukan


def jalankan(
    folder_model=MODEL_BAWAAN,
    folder_data=DATA_BAWAAN,
    keluaran=KELUARAN_BAWAAN,
    daftar_batch=BATCH_BAWAAN,
    jumlah_thread: int | None = None,
    ulangan: int = ULANGAN_MINIMAL,
    baris: int = alat.AMBANG_CPU["baris"],
) -> dict:
    """[BELUM DIJALANKAN LOKAL] Mengukur waktu muat, waktu proses 5.000 baris, dan RAM puncak; menulis kecepatan_cpu.json."""
    folder_model, folder_data, keluaran = Path(folder_model), Path(folder_data), Path(keluaran)
    pilihan, teks, masukan = periksa_syarat(folder_model, folder_data, keluaran, ulangan, baris)
    panjang = pilihan["panjang_maks"]

    torch = colab._impor_torch()
    import transformers
    from transformers import AutoModelForSequenceClassification, AutoTokenizer

    jumlah_thread = jumlah_thread or os.cpu_count()
    torch.set_num_threads(jumlah_thread)

    waktu_muat, tokenizer, model = [], None, None
    for _ in range(ulangan):
        # Model sebelumnya dilepas dulu, supaya RAM puncak tidak berisi beberapa salinan model.
        del tokenizer, model
        gc.collect()
        t0 = time.perf_counter()
        tokenizer = AutoTokenizer.from_pretrained(folder_model)
        model = AutoModelForSequenceClassification.from_pretrained(folder_model)
        model.eval()
        waktu_muat.append(time.perf_counter() - t0)

    # Panjang token tanpa pemotongan, dengan tokenisasi yang sama seperti langkah 0
    # pelatihan. Dihitung di luar bagian yang diukur waktunya.
    masukan["panjang_token"] = statistik_panjang_token([len(x) for x in colab.tokenisasi(tokenizer, teks)], panjang)

    per_batch = {}
    for b in daftar_batch:
        # Pemanasan kecil: panggilan pertama torch lebih lambat karena menyiapkan memori dan kernel.
        colab.ramalkan(torch, model, colab.tokenisasi(tokenizer, teks[: b * 2], panjang), tokenizer.pad_token_id, "cpu", b)
        ulang = []
        for _ in range(ulangan):
            t0 = time.perf_counter()
            ids = colab.tokenisasi(tokenizer, teks, panjang)
            t1 = time.perf_counter()
            colab.ramalkan(torch, model, ids, tokenizer.pad_token_id, "cpu", b)
            t2 = time.perf_counter()
            ulang.append({"detik_tokenisasi": t1 - t0, "detik_inferensi": t2 - t1, "detik_proses": t2 - t0})
        median_proses = alat.median([u["detik_proses"] for u in ulang])
        per_batch[str(b)] = {
            "ulangan": ulang,
            "median_detik_tokenisasi": alat.median([u["detik_tokenisasi"] for u in ulang]),
            "median_detik_inferensi": alat.median([u["detik_inferensi"] for u in ulang]),
            "median_detik_proses": median_proses,
            "baris_per_detik": baris / median_proses,
        }

    # ru_maxrss di Linux dalam kilobyte.
    ram_mb = resource.getrusage(resource.RUSAGE_SELF).ru_maxrss / 1024
    tercepat = min(per_batch, key=lambda k: per_batch[k]["median_detik_proses"])
    hasil = {
        "dibuat": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "model": pilihan["model"],
        "folder_model": str(folder_model),
        "baris": baris,
        "panjang_maks": panjang,
        "ulangan": ulangan,
        "masukan": masukan,
        "thread": {
            "diminta": jumlah_thread,
            "torch_get_num_threads": torch.get_num_threads(),
            "torch_get_num_interop_threads": torch.get_num_interop_threads(),
        },
        "cpu": info_cpu(),
        "versi": {"python": platform.python_version(), "torch": torch.__version__, "transformers": transformers.__version__},
        "detik_muat_per_ulangan": waktu_muat,
        "median_detik_muat": alat.median(waktu_muat),
        "per_batch": per_batch,
        "batch_tercepat": int(tercepat),
        "ram_puncak_mb": ram_mb,
        "penilaian": alat.lolos_ambang_cpu(alat.median(waktu_muat), per_batch[tercepat]["median_detik_proses"], ram_mb),
        "catatan": f"Masukan {baris} baris acak berstratifikasi dari latih.csv (benih {alat.BENIH}). RAM puncak adalah ru_maxrss seluruh proses.",
    }
    alat.tulis_json(keluaran / "kecepatan_cpu.json", hasil)
    return hasil


def main():
    """Membaca argumen, mengukur, lalu mencetak ringkasan dan apakah ambang terpenuhi."""
    parser = argparse.ArgumentParser(description="Ukur kecepatan inferensi IndoBERT di CPU (5.000 baris).")
    parser.add_argument("--model", default=MODEL_BAWAAN, help="folder model/ benih median yang diunduh dari Drive")
    parser.add_argument("--data", default=DATA_BAWAAN)
    parser.add_argument("--keluaran", default=KELUARAN_BAWAAN)
    parser.add_argument("--batch", nargs="+", type=int, default=BATCH_BAWAAN)
    parser.add_argument("--thread", type=int, default=None, help="bawaan: jumlah CPU yang terlihat (os.cpu_count)")
    parser.add_argument("--ulangan", type=int, default=ULANGAN_MINIMAL)
    a = parser.parse_args()
    try:
        r = jalankan(a.model, a.data, a.keluaran, a.batch, a.thread, a.ulangan)
    except (ValueError, FileNotFoundError) as e:
        sys.exit(f"Dihentikan: {e}")
    n = r["penilaian"]
    m, pt = r["masukan"], r["masukan"]["panjang_token"]
    print(f"Masukan: {m['jumlah']} baris acak berstratifikasi dari {m['sumber']} (benih {m['benih']}), label {m['sebaran_label']}")
    print(
        f"Panjang token: rata-rata {pt['rata_rata']:.1f}, p50 {pt['persentil']['p50']}, p90 {pt['persentil']['p90']}, "
        f"p95 {pt['persentil']['p95']}, terpotong pada {pt['panjang_maks']}: {pt['persen_terpotong']:.2f}%"
    )
    print(f"Thread torch: {r['thread']['torch_get_num_threads']}, CPU: {r['cpu']['nama']}")
    print(f"Versi: Python {r['versi']['python']}, torch {r['versi']['torch']}, transformers {r['versi']['transformers']}")
    print(f"Muat model (median): {r['median_detik_muat']:.1f} detik")
    for b, isi in r["per_batch"].items():
        print(f"Batch {b}: proses {r['baris']} baris median {isi['median_detik_proses']:.1f} detik ({isi['baris_per_detik']:.1f} baris/detik)")
    print(f"RAM puncak: {r['ram_puncak_mb']:.0f} MB")
    print(f"Total {n['detik_total']:.1f} detik dari ambang {n['ambang']['detik']}; RAM {n['ram_mb']:.0f} dari {n['ambang']['ram_mb']} MB: {'LOLOS' if n['lolos'] else 'TIDAK LOLOS'}")


if __name__ == "__main__":
    main()
