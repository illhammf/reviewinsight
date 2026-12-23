# Mengevaluasi model baseline pada data uji (sekali) dan set lintas domain.
#
# Data uji hanya boleh dibuka sekali, setelah model dan lengan prapemrosesan
# dipilih dari data validasi (latih_baseline.py). Setiap pembukaan dicatat di
# keluaran/uji_sudah_dibuka.json. Pembukaan berikutnya ditolak, kecuali diberi
# --ulang "<alasan>", dan alasan itu ikut dicatat.
#
# Set lintas domain (lintas_<nama>.csv) hanya berlabel positif dan negatif.
# Metriknya dihitung dengan aturan di metrik.metrik_lintas_domain.
#
# Jalankan dari folder root project:
#   ai-service/.venv/bin/python ai-service/evaluasi_baseline.py

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

import joblib
import numpy as np

from latih_baseline import DATA_BAWAAN, KELUARAN_BAWAAN, BENIH, baca_csv, hitung_kebocoran, muat_kamus_dari_ringkasan, siapkan_teks
from metrik import LABEL, bootstrap_macro_f1, metrik_klasifikasi, metrik_lintas_domain
from prapemrosesan import sha256_berkas

NAMA_PENANDA = "uji_sudah_dibuka.json"


class UjiSudahDibuka(Exception):
    """Data uji sudah pernah dibuka, dan tidak ada alasan untuk membukanya lagi."""


def catat_pembukaan(keluaran: Path, sidik_model: str, ulang_alasan: str | None) -> list:
    """Mencatat bahwa data uji dibuka sekarang, atau menolak jika sudah pernah.

    Dipanggil sebelum data uji dibaca, supaya pembukaan yang gagal di tengah
    jalan pun tetap tercatat.
    """
    jalur = keluaran / NAMA_PENANDA
    catatan = json.loads(jalur.read_text(encoding="utf-8"))["dibuka"] if jalur.exists() else []
    if catatan and not ulang_alasan:
        raise UjiSudahDibuka(
            f"Data uji sudah dibuka {len(catatan)} kali (lihat {jalur}). "
            'Jika memang perlu dibuka lagi, jalankan dengan --ulang "<alasan>" dan tulis alasannya di laporan.'
        )
    catatan.append(
        {
            "waktu": datetime.now(timezone.utc).isoformat(timespec="seconds"),
            "sidik_model": sidik_model,
            "alasan": ulang_alasan or "pembukaan pertama",
        }
    )
    jalur.write_text(json.dumps({"dibuka": catatan}, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return catatan


def _hitung_label(label: list) -> dict:
    """Jumlah setiap label, diurutkan menurut nama label."""
    return {lb: label.count(lb) for lb in sorted(set(label))}


def jalankan(folder_data, keluaran, ulang_alasan: str | None = None, ulangan_bootstrap: int = 1000) -> dict:
    """Menilai model akhir pada uji.csv dan setiap lintas_<nama>.csv.

    Menulis keluaran/metrik_uji.json dan keluaran/lintas_domain.json.
    """
    folder_data, keluaran = Path(folder_data), Path(keluaran)
    jalur_model = keluaran / "model_baseline.joblib"
    # joblib dapat menjalankan kode saat dibuka, jadi hanya model buatan latih_baseline.py yang dimuat.
    paket = joblib.load(jalur_model)
    pipeline, pembanding, lengan = paket["pipeline"], paket["pembanding"], paket["lengan"]

    if sha256_berkas(folder_data / "latih.csv") != paket["sidik_latih"]:
        raise ValueError("latih.csv sudah berubah sejak model dilatih. Latih ulang dulu.")
    peta, info_kamus = muat_kamus_dari_ringkasan(folder_data)
    if info_kamus["sha256"] != paket["kamus_sha256"]:
        raise ValueError("Kamus sudah berubah sejak model dilatih. Latih ulang dulu.")

    teks_latih, _ = baca_csv(folder_data / "latih.csv")
    x_latih = siapkan_teks(teks_latih, lengan, peta)

    catatan = catat_pembukaan(keluaran, sha256_berkas(jalur_model), ulang_alasan)

    teks_uji, y_uji = baca_csv(folder_data / "uji.csv")
    x_uji = siapkan_teks(teks_uji, lengan, peta)
    bocor = hitung_kebocoran(x_latih, x_uji)
    if bocor:
        raise ValueError(f"{bocor} teks uji sama dengan teks latih setelah prapemrosesan.")
    tebak = list(pipeline.predict(x_uji))
    nol = np.zeros((len(y_uji), 1))
    metrik_model = metrik_klasifikasi(y_uji, tebak)
    metrik_model["interval_95_macro_f1"] = list(bootstrap_macro_f1(y_uji, tebak, LABEL, ulangan_bootstrap, BENIH))
    hasil_uji = {
        "lengan": lengan,
        "kombinasi": paket["kombinasi"],
        "jumlah": len(y_uji),
        "label": _hitung_label(y_uji),
        "model": metrik_model,
        "pembanding_most_frequent": metrik_klasifikasi(y_uji, list(pembanding.predict(nol))),
        "pembukaan_ke": len(catatan),
        "versi": paket["versi"],
    }

    ringkasan = json.loads((folder_data / "ringkasan.json").read_text(encoding="utf-8"))
    hasil_lintas = {}
    for nama in ringkasan.get("lintas_domain", {}):
        teks, y = baca_csv(folder_data / f"lintas_{nama}.csv")
        x = siapkan_teks(teks, lengan, peta)
        bocor = hitung_kebocoran(x_latih, x)
        if bocor:
            raise ValueError(f"lintas_{nama}.csv: {bocor} teks sama dengan teks latih setelah prapemrosesan.")
        nol = np.zeros((len(y), 1))
        hasil_lintas[nama] = {
            "jumlah": len(y),
            "label": _hitung_label(y),
            "kebocoran_dengan_latih": bocor,
            "model": metrik_lintas_domain(y, list(pipeline.predict(x)), pipeline.predict_proba(x), paket["kelas"]),
            "pembanding_most_frequent": metrik_lintas_domain(
                y, list(pembanding.predict(nol)), pembanding.predict_proba(nol), [str(k) for k in pembanding.classes_]
            ),
        }

    for nama_berkas, isi in [("metrik_uji.json", hasil_uji), ("lintas_domain.json", hasil_lintas)]:
        (keluaran / nama_berkas).write_text(json.dumps(isi, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return {"uji": hasil_uji, "lintas_domain": hasil_lintas}


def main():
    """Membaca argumen, menjalankan evaluasi, lalu mencetak ringkasannya."""
    parser = argparse.ArgumentParser(description="Evaluasi baseline pada data uji (sekali) dan lintas domain.")
    parser.add_argument("--data", default=DATA_BAWAAN, help="folder uji.csv dan lintas_<nama>.csv")
    parser.add_argument("--keluaran", default=KELUARAN_BAWAAN, help="folder model dan hasil")
    parser.add_argument("--ulang", metavar="ALASAN", help="alasan membuka data uji lagi")
    parser.add_argument("--ulangan-bootstrap", type=int, default=1000)
    argumen = parser.parse_args()
    try:
        r = jalankan(argumen.data, argumen.keluaran, argumen.ulang, argumen.ulangan_bootstrap)
    except (UjiSudahDibuka, ValueError, FileNotFoundError) as e:
        sys.exit(f"Evaluasi dihentikan: {e}")
    m = r["uji"]["model"]
    print(f"Uji (lengan {r['uji']['lengan']}): akurasi {m['akurasi']:.4f}, macro-F1 {m['macro_f1']:.4f}, interval {m['interval_95_macro_f1']}")
    print(f"Pembanding most_frequent: macro-F1 {r['uji']['pembanding_most_frequent']['macro_f1']:.4f}")
    for nama, isi in r["lintas_domain"].items():
        k, n = isi["model"]["ketat"], isi["model"]["netral"]
        print(f"Lintas {nama}: macro-F1 ketat {k['macro_f1']:.4f}, netral {n['persen_semua']:.1f}%")


if __name__ == "__main__":
    main()
