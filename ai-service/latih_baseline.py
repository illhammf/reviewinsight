# Melatih baseline sentimen TF-IDF + Logistic Regression (PRD bagian 9).
#
# Yang dibaca hanya latih.csv dan validasi.csv di data/olahan/siap/. Data uji
# TIDAK dibaca di sini; data uji dibuka sekali oleh evaluasi_baseline.py.
#
# Alurnya:
# 1. Dua lengan prapemrosesan: A (pembersihan saja) dan B (pembersihan + kamus).
# 2. Untuk setiap lengan, semua kombinasi di GRID dilatih pada latih.csv dan
#    dinilai dengan macro-F1 di validasi.csv.
# 3. Lengan dipilih dari data validasi saja, dengan bootstrap berpasangan:
#    kamus dipakai hanya jika interval 95% selisihnya seluruhnya di atas nol.
# 4. Model akhir lengan terpilih disimpan ke ai-service/keluaran/.
#
# Jalankan dari folder root project:
#   ai-service/.venv/bin/python ai-service/latih_baseline.py

import argparse
import csv
import json
import platform
import sys
import time
import warnings
from pathlib import Path

import joblib
import numpy as np
import scipy
import sklearn
from sklearn.dummy import DummyClassifier
from sklearn.exceptions import ConvergenceWarning
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import Pipeline

from metrik import LABEL, bootstrap_selisih, metrik_klasifikasi
from prapemrosesan import bersihkan_teks, hitung_kata_diubah, muat_kamus, proses, sha256_berkas

ROOT = Path(__file__).resolve().parents[1]
DATA_BAWAAN = ROOT / "data" / "olahan" / "siap"
KELUARAN_BAWAAN = ROOT / "ai-service" / "keluaran"
BENIH = 17

LENGAN = {"A": "pembersihan saja", "B": "pembersihan + normalisasi kamus"}

# Jenis fitur TF-IDF, diurutkan dari yang paling sederhana.
FITUR = {
    "kata_1": {"analyzer": "word", "ngram_range": (1, 1)},
    "kata_1_2": {"analyzer": "word", "ngram_range": (1, 2)},
    "karakter_2_5": {"analyzer": "char_wb", "ngram_range": (2, 5)},
}
GRID = {"fitur": list(FITUR), "min_df": [1, 2], "C": [0.1, 0.3, 1, 3, 10]}
# Skor yang selisihnya kurang dari ini dianggap seri.
BATAS_SERI = 0.001


def baca_csv(jalur) -> tuple:
    """Membaca CSV `teks,label` menjadi dua daftar: teks dan label."""
    with open(jalur, encoding="utf-8", newline="") as f:
        baris = list(csv.DictReader(f))
    return [b["teks"] for b in baris], [b["label"] for b in baris]


def muat_kamus_dari_ringkasan(folder_data: Path) -> tuple:
    """Memuat kamus yang dipakai siapkan_data.py untuk membagi data.

    Jalur dan SHA-256 kamus dibaca dari ringkasan.json. Jika berkas kamus
    sudah berubah, pelatihan dihentikan, karena lengan B harus memakai
    kamus yang sama dengan kunci pembagian data.
    """
    ringkasan = json.loads((folder_data / "ringkasan.json").read_text(encoding="utf-8"))
    info = ringkasan.get("kunci_ulasan", {})
    if not info.get("kamus"):
        raise ValueError("ringkasan.json tidak mencatat kamus. Isi [kunci_ulasan] di pengaturan, lalu jalankan siapkan_data.py.")
    jalur = Path(info["kamus"])
    if not jalur.is_absolute():
        jalur = ROOT / jalur
    sidik = sha256_berkas(jalur)
    if sidik != info["kamus_sha256"]:
        raise ValueError(f"SHA-256 kamus {jalur} ({sidik}) berbeda dengan yang dipakai untuk membagi data ({info['kamus_sha256']}).")
    kamus = muat_kamus(jalur)
    return kamus.peta, {"berkas": str(info["kamus"]), "sha256": sidik, "ringkasan": kamus.ringkasan}


def siapkan_teks(daftar_teks: list, lengan: str, peta: dict) -> list:
    """Prapemrosesan sesuai lengan: A tanpa kamus, B dengan kamus."""
    return [proses(t, peta if lengan == "B" else None) for t in daftar_teks]


def buat_vektorisasi(fitur: str, min_df: int) -> TfidfVectorizer:
    """TF-IDF dengan pengaturan tetap dan dua hyperparameter: jenis fitur dan min_df.

    - lowercase=False: teks sudah huruf kecil dari prapemrosesan.
    - sublinear_tf=True: frekuensi kata memakai 1 + log(tf), supaya ulasan
      panjang tidak didominasi kata yang diulang-ulang.
    - token_pattern untuk fitur kata: kata satu huruf ikut dihitung, karena
      pola bawaan scikit-learn membuangnya.
    """
    pengaturan = dict(FITUR[fitur])
    if pengaturan["analyzer"] == "word":
        pengaturan["token_pattern"] = r"(?u)\b\w+\b"
    return TfidfVectorizer(lowercase=False, sublinear_tf=True, min_df=min_df, **pengaturan)


def buat_model(c: float) -> LogisticRegression:
    """Logistic Regression multinomial (lbfgs) dengan kekuatan regularisasi [c].

    Grid ditulis dalam C seperti di laporan 019. scikit-learn 1.10 menganggap
    parameter C usang dan memakai alpha = 1/C, yang hasilnya sama.
    """
    return LogisticRegression(alpha=1 / c, solver="lbfgs", max_iter=2000, random_state=BENIH)


def _kesederhanaan(kombinasi: dict) -> tuple:
    """Urutan kesederhanaan: fitur lebih sederhana, min_df lebih besar, lalu C lebih kecil."""
    return (list(FITUR).index(kombinasi["fitur"]), -kombinasi["min_df"], kombinasi["C"])


def pilih_terbaik(hasil: list) -> dict:
    """Kombinasi dengan macro-F1 validasi tertinggi.

    Kombinasi yang skornya kurang dari BATAS_SERI di bawah skor tertinggi
    dianggap seri; dari situ dipilih yang paling sederhana.
    """
    tertinggi = max(h["macro_f1"] for h in hasil)
    seri = [h for h in hasil if tertinggi - h["macro_f1"] < BATAS_SERI]
    return min(seri, key=_kesederhanaan)


def putuskan_lengan(selisih: dict) -> tuple:
    """Memilih lengan dari bootstrap selisih macro-F1 (B dikurangi A) di validasi.

    Aturan ini ditetapkan sebelum ada hasil (laporan 019): kamus dipakai
    hanya jika interval 95% seluruhnya di atas nol. Jika tidak, dipilih A
    karena lebih sederhana.
    """
    if selisih["bawah"] > 0:
        return "B", "interval 95% selisih macro-F1 (B - A) seluruhnya di atas nol"
    if selisih["atas"] < 0:
        return "A", "interval 95% selisih macro-F1 (B - A) seluruhnya di bawah nol"
    return "A", "interval 95% selisih macro-F1 (B - A) memuat nol, jadi dipilih yang lebih sederhana"


def cari_kombinasi(x_latih: list, y_latih: list, x_validasi: list, y_validasi: list, grid: dict) -> list:
    """Melatih semua kombinasi di [grid] dan menilainya di validasi.

    TF-IDF dibuat sekali untuk setiap (fitur, min_df), lalu dipakai untuk
    semua nilai C, supaya lebih cepat.
    """
    hasil = []
    for fitur in grid["fitur"]:
        for min_df in grid["min_df"]:
            vektor = buat_vektorisasi(fitur, min_df)
            m_latih = vektor.fit_transform(x_latih)
            m_validasi = vektor.transform(x_validasi)
            for c in grid["C"]:
                mulai = time.perf_counter()
                with warnings.catch_warnings(record=True) as tangkapan:
                    warnings.simplefilter("always", ConvergenceWarning)
                    tebak = buat_model(c).fit(m_latih, y_latih).predict(m_validasi)
                m = metrik_klasifikasi(y_validasi, list(tebak))
                hasil.append(
                    {
                        "fitur": fitur,
                        "min_df": min_df,
                        "C": c,
                        "macro_f1": m["macro_f1"],
                        "akurasi": m["akurasi"],
                        "jumlah_fitur": m_latih.shape[1],
                        "konvergen": not any(issubclass(w.category, ConvergenceWarning) for w in tangkapan),
                        "detik": round(time.perf_counter() - mulai, 2),
                    }
                )
    return hasil


def buat_pipeline(kombinasi: dict) -> Pipeline:
    """Pipeline TF-IDF + Logistic Regression untuk satu kombinasi hyperparameter."""
    return Pipeline([("tfidf", buat_vektorisasi(kombinasi["fitur"], kombinasi["min_df"])), ("lr", buat_model(kombinasi["C"]))])


def hitung_kebocoran(x_latih: list, x_lain: list) -> int:
    """Banyaknya teks [x_lain] yang setelah prapemrosesan sama dengan salah satu teks latih."""
    latih = set(x_latih)
    return sum(1 for x in x_lain if x in latih)


def jalankan(folder_data, keluaran, grid: dict | None = None, ulangan_bootstrap: int = 1000) -> dict:
    """Menjalankan pencarian di validasi, memilih lengan, lalu menyimpan model akhir.

    Menulis keluaran/pencarian_validasi.json dan keluaran/model_baseline.joblib.
    """
    folder_data, keluaran = Path(folder_data), Path(keluaran)
    grid = grid or GRID
    keluaran.mkdir(parents=True, exist_ok=True)
    mulai = time.perf_counter()

    teks_latih, y_latih = baca_csv(folder_data / "latih.csv")
    teks_validasi, y_validasi = baca_csv(folder_data / "validasi.csv")
    peta, info_kamus = muat_kamus_dari_ringkasan(folder_data)

    lengan_hasil, kebocoran, tebakan_terbaik, x_per_lengan = {}, {}, {}, {}
    for lengan, keterangan in LENGAN.items():
        x_latih = siapkan_teks(teks_latih, lengan, peta)
        x_validasi = siapkan_teks(teks_validasi, lengan, peta)
        kebocoran[lengan] = {"validasi": hitung_kebocoran(x_latih, x_validasi)}
        if kebocoran[lengan]["validasi"]:
            # Pembagian data seharusnya sudah mencegah ini (kunci terkuat di siapkan_data.py).
            raise ValueError(f"Lengan {lengan}: {kebocoran[lengan]['validasi']} teks validasi sama dengan teks latih.")
        hasil = cari_kombinasi(x_latih, y_latih, x_validasi, y_validasi, grid)
        terbaik = pilih_terbaik(hasil)
        tebak = list(buat_pipeline(terbaik).fit(x_latih, y_latih).predict(x_validasi))
        tebakan_terbaik[lengan] = tebak
        x_per_lengan[lengan] = x_latih
        lengan_hasil[lengan] = {
            "keterangan": keterangan,
            "hasil": hasil,
            "terbaik": terbaik,
            "metrik_validasi": metrik_klasifikasi(y_validasi, tebak),
        }

    selisih = bootstrap_selisih(y_validasi, tebakan_terbaik["A"], tebakan_terbaik["B"], LABEL, ulangan_bootstrap, BENIH)
    lengan, alasan = putuskan_lengan(selisih)
    kombinasi = lengan_hasil[lengan]["terbaik"]

    # Pembanding paling bawah: selalu menebak kelas terbanyak di data latih.
    pembanding = DummyClassifier(strategy="most_frequent").fit(np.zeros((len(y_latih), 1)), y_latih)
    tebak_pembanding = list(pembanding.predict(np.zeros((len(y_validasi), 1))))

    pipeline = buat_pipeline(kombinasi).fit(x_per_lengan[lengan], y_latih)
    diubah, total_kata = hitung_kata_diubah([bersihkan_teks(t) for t in teks_validasi], peta)
    versi = {
        "python": platform.python_version(),
        "scikit-learn": sklearn.__version__,
        "numpy": np.__version__,
        "scipy": scipy.__version__,
        "joblib": joblib.__version__,
    }
    paket = {
        "pipeline": pipeline,
        "pembanding": pembanding,
        "lengan": lengan,
        "kombinasi": {k: kombinasi[k] for k in ("fitur", "min_df", "C")},
        "kelas": [str(k) for k in pipeline.classes_],
        "kamus_sha256": info_kamus["sha256"],
        "sidik_latih": sha256_berkas(folder_data / "latih.csv"),
        "versi": versi,
    }
    joblib.dump(paket, keluaran / "model_baseline.joblib")

    ringkasan = {
        "data": {
            "latih": len(y_latih),
            "validasi": len(y_validasi),
            "sidik_latih": paket["sidik_latih"],
            "sidik_validasi": sha256_berkas(folder_data / "validasi.csv"),
        },
        "kamus": {**info_kamus, "kata_validasi_diubah": diubah, "kata_validasi_total": total_kata},
        "grid": grid,
        "lengan": lengan_hasil,
        "bootstrap_selisih_b_kurang_a": selisih,
        "keputusan": {"lengan": lengan, "alasan": alasan, "kombinasi": paket["kombinasi"]},
        "pembanding_most_frequent": metrik_klasifikasi(y_validasi, tebak_pembanding),
        "kebocoran": kebocoran,
        "versi": versi,
        "detik_total": round(time.perf_counter() - mulai, 1),
    }
    (keluaran / "pencarian_validasi.json").write_text(json.dumps(ringkasan, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return ringkasan


def main():
    """Membaca argumen, menjalankan pelatihan, lalu mencetak keputusan dan skor validasi."""
    parser = argparse.ArgumentParser(description="Melatih baseline TF-IDF + Logistic Regression.")
    parser.add_argument("--data", default=DATA_BAWAAN, help="folder latih.csv dan validasi.csv")
    parser.add_argument("--keluaran", default=KELUARAN_BAWAAN, help="folder model dan hasil")
    parser.add_argument("--ulangan-bootstrap", type=int, default=1000)
    argumen = parser.parse_args()
    try:
        r = jalankan(argumen.data, argumen.keluaran, ulangan_bootstrap=argumen.ulangan_bootstrap)
    except (ValueError, FileNotFoundError) as e:
        sys.exit(f"Pelatihan dihentikan: {e}")
    for nama, isi in r["lengan"].items():
        print(f"Lengan {nama} ({isi['keterangan']}): macro-F1 validasi {isi['metrik_validasi']['macro_f1']:.4f}, {isi['terbaik']}")
    print(f"Selisih B - A: {r['bootstrap_selisih_b_kurang_a']}")
    print(f"Keputusan: lengan {r['keputusan']['lengan']} ({r['keputusan']['alasan']})")
    print(f"Pembanding most_frequent: macro-F1 validasi {r['pembanding_most_frequent']['macro_f1']:.4f}")
    print(f"Selesai dalam {r['detik_total']} detik.")


if __name__ == "__main__":
    main()
