# Pembuat data karangan kecil untuk pengujian pelatihan dan evaluasi.
#
# Isinya kata-kata buatan sendiri, bukan teks dari dataset. Bentuk berkasnya
# sama dengan keluaran data/skrip/siapkan_data.py: CSV `teks,label` dan
# ringkasan.json yang mencatat kamus.

import csv
import hashlib
import json
import random
import string
from pathlib import Path

KATA = {
    "positif": ["bagus", "mantap", "suka", "keren", "cepat"],
    "negatif": ["jelek", "buruk", "lambat", "gak bisa", "error"],
    "netral": ["biasa", "cukup", "standar", "sedang", "lumayan"],
}
PENGISI = ["aplikasi", "fitur", "ini", "nya", "update", "menu"]


def _kata_unik(i: int) -> str:
    """Kata huruf saja yang berbeda untuk setiap [i], supaya tidak ada teks kembar."""
    huruf = string.ascii_lowercase
    return "x" + huruf[i // 26 % 26] + huruf[i % 26] + huruf[i // 676 % 26]


def buat_pasangan(jumlah_per_label: int, mulai: int, benih: int) -> list:
    """Daftar (teks, label) karangan, [jumlah_per_label] untuk setiap label."""
    acak = random.Random(benih)
    hasil, i = [], mulai
    for label, kata in KATA.items():
        for _ in range(jumlah_per_label):
            isi = [acak.choice(kata), acak.choice(PENGISI), acak.choice(kata), _kata_unik(i)]
            acak.shuffle(isi)
            hasil.append((" ".join(isi), label))
            i += 1
    return hasil


def tulis_csv(jalur: Path, pasangan: list):
    """Menulis pasangan ke CSV `teks,label`."""
    with open(jalur, "w", encoding="utf-8", newline="") as f:
        penulis = csv.writer(f, lineterminator="\n")
        penulis.writerow(["teks", "label"])
        penulis.writerows(pasangan)


def buat_folder_data(folder: Path, dengan_uji: bool = True) -> Path:
    """Membuat folder berisi latih, validasi, (uji), satu set lintas domain, kamus, dan ringkasan.json."""
    folder.mkdir(parents=True, exist_ok=True)
    tulis_csv(folder / "latih.csv", buat_pasangan(20, 0, 1))
    tulis_csv(folder / "validasi.csv", buat_pasangan(6, 1000, 2))
    if dengan_uji:
        tulis_csv(folder / "uji.csv", buat_pasangan(6, 2000, 3))
    lintas = [p for p in buat_pasangan(5, 3000, 4) if p[1] != "netral"]
    tulis_csv(folder / "lintas_contoh.csv", lintas)
    kamus = folder / "kamus.tsv"
    kamus.write_text("informal\tformal\ngak\ttidak\n", encoding="utf-8")
    ringkasan = {
        "kunci_ulasan": {
            "pembersihan": True,
            "kamus": str(kamus),
            "kamus_sha256": hashlib.sha256(kamus.read_bytes()).hexdigest(),
        },
        "lintas_domain": {"contoh": {}},
    }
    (folder / "ringkasan.json").write_text(json.dumps(ringkasan), encoding="utf-8")
    return folder
