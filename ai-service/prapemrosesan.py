# Prapemrosesan teks ulasan sesuai PRD bagian 9: pembersihan teks dan
# normalisasi kata tidak baku.
#
# Modul ini hanya memakai pustaka bawaan Python, supaya bisa dipakai oleh
# data/skrip/siapkan_data.py (tanpa venv) maupun skrip pelatihan di
# ai-service/. Dengan begitu, pembagian data dan model memakai aturan
# pembersihan yang persis sama.
#
# Contoh:
#   bersihkan_teks("Aplikasinya BAGUS bangettt!!")  ->  "aplikasinya bagus banget"
#   proses("gak bagus", {"gak": "tidak"})          ->  "tidak bagus"

import csv
import hashlib
import re
from dataclasses import dataclass, field
from pathlib import Path

_URL = re.compile(r"https?://\S+|www\.\S+")
_SEBUTAN = re.compile(r"@\w+")
# Selain huruf a-z dianggap pemisah kata: angka, tanda baca, emoji, dan huruf beraksen.
_BUKAN_HURUF = re.compile(r"[^a-z]+")
# Huruf yang sama tiga kali atau lebih berturut-turut, misalnya "nnn" di "kerennn".
_BERULANG = re.compile(r"(.)\1{2,}")
_HANYA_HURUF = re.compile(r"[a-z]+")


@dataclass
class Kamus:
    """Kamus normalisasi yang sudah siap dipakai, beserta catatan pemuatannya."""

    # Kata tidak baku (sudah dibersihkan) -> bentuk baku (sudah dibersihkan).
    peta: dict = field(default_factory=dict)
    # Jumlah baris kamus dan alasan baris yang tidak dipakai.
    ringkasan: dict = field(default_factory=dict)


def bersihkan_teks(teks: str) -> str:
    """Membersihkan satu teks: huruf kecil, hanya huruf a-z, satu spasi antarkata.

    Langkahnya: huruf kecil, buang URL dan sebutan @nama, ganti semua selain
    huruf a-z dengan spasi, singkat huruf yang berulang tiga kali atau lebih
    menjadi satu, lalu rapikan spasi. Dua huruf sama dibiarkan, karena banyak
    kata baku yang memakainya (misalnya "maaf").
    """
    teks = teks.lower()
    teks = _URL.sub(" ", teks)
    teks = _SEBUTAN.sub(" ", teks)
    teks = _BUKAN_HURUF.sub(" ", teks)
    teks = _BERULANG.sub(r"\1", teks)
    return " ".join(teks.split())


def muat_kamus(jalur) -> Kamus:
    """Membaca kamus TSV berjudul `informal` dan `formal`.

    Kunci dan nilainya dibersihkan dengan `bersihkan_teks`, supaya cocok
    dengan kata yang ditemui setelah pembersihan. Baris dilewati jika:
    - kata tidak bakunya memuat selain huruf a-z (misalnya angka), karena
      kata seperti itu tidak akan pernah muncul setelah pembersihan;
    - setelah dibersihkan, bentuk tidak baku sama dengan bentuk bakunya;
    - dua baris menjadi kata tidak baku yang sama dengan bentuk baku berbeda.
      Keduanya dilewati, karena tidak diketahui mana yang benar.
    Jika bentuk bakunya sama, baris-baris itu digabung menjadi satu entri.
    Jumlah setiap alasan dicatat di `ringkasan`, sehingga totalnya sama
    dengan jumlah baris kamus.
    """
    with open(jalur, encoding="utf-8", newline="") as f:
        baris = list(csv.reader(f, delimiter="\t", quoting=csv.QUOTE_NONE))
    if not baris or [k.strip() for k in baris[0][:2]] != ["informal", "formal"]:
        judul = baris[0] if baris else []
        raise ValueError(f"Judul kolom kamus harus 'informal' dan 'formal', ditemukan {judul}.")

    alasan = {
        "digabung: sama setelah dibersihkan": 0,
        "dilewati: memuat selain huruf a-z": 0,
        "dilewati: tidak mengubah kata": 0,
        "dilewati: bentrok setelah dibersihkan": 0,
    }
    # Semua bentuk baku untuk setiap kata tidak baku, satu entri per baris kamus.
    calon: dict[str, list] = {}
    for sel in baris[1:]:
        if len(sel) < 2:
            continue
        informal = sel[0].strip().lower()
        if not _HANYA_HURUF.fullmatch(informal):
            alasan["dilewati: memuat selain huruf a-z"] += 1
            continue
        kunci, nilai = bersihkan_teks(informal), bersihkan_teks(sel[1])
        if not nilai or kunci == nilai:
            alasan["dilewati: tidak mengubah kata"] += 1
            continue
        calon.setdefault(kunci, []).append(nilai)

    peta = {}
    for kunci, daftar_nilai in calon.items():
        if len(set(daftar_nilai)) > 1:
            alasan["dilewati: bentrok setelah dibersihkan"] += len(daftar_nilai)
        else:
            peta[kunci] = daftar_nilai[0]
            # Misalnya "yuk" dan "yuuuk" yang sama-sama berarti "ayo": cukup satu entri.
            alasan["digabung: sama setelah dibersihkan"] += len(daftar_nilai) - 1

    ringkasan = {"baris": len(baris) - 1, "dipakai": len(peta), **alasan}
    return Kamus(peta=peta, ringkasan=ringkasan)


def normalisasi(teks_bersih: str, peta: dict) -> str:
    """Mengganti setiap kata yang ada di [peta] dengan bentuk bakunya.

    Hanya satu kali lewat: bentuk baku tidak diganti lagi. Kata yang tidak
    ada di kamus dibiarkan apa adanya.
    """
    return " ".join(peta.get(kata, kata) for kata in teks_bersih.split())


def proses(teks: str, peta: dict | None = None) -> str:
    """Pembersihan, lalu normalisasi jika [peta] diberikan."""
    bersih = bersihkan_teks(teks)
    return normalisasi(bersih, peta) if peta else bersih


def hitung_kata_diubah(daftar_teks_bersih: list, peta: dict) -> tuple:
    """Menghitung (kata yang diganti kamus, seluruh kata) dari teks yang sudah dibersihkan."""
    diubah = total = 0
    for teks in daftar_teks_bersih:
        for kata in teks.split():
            total += 1
            diubah += kata in peta
    return diubah, total


def sha256_berkas(jalur) -> str:
    """Sidik SHA-256 sebuah berkas, untuk memastikan berkas yang dipakai tidak berubah."""
    return hashlib.sha256(Path(jalur).read_bytes()).hexdigest()
