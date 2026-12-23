# Mengubah dataset PRDECT-ID dan Edelweiss menjadi berkas CSV yang siap
# diunggah di aplikasi: kolom ulasan, rating, dan tanggal (PRD 7.2).
#
# Kolom lain, termasuk nama pengulas, tidak ikut ditulis (PRD 10).
#
# Jalankan dari folder root project:
#   python3 data/skrip/konversi_unggahan.py
#
# Hasil ditulis ke data/olahan/, yang tidak masuk Git.

import csv
import io
import json
import re
import sys
from dataclasses import dataclass
from pathlib import Path

from pembaca import baca_berpembatas, baca_xlsx

# Batas unggahan di PRD 7.2.
BATAS_BARIS = 5000
BATAS_BYTE = 5 * 1024 * 1024

# Urutan kolom berkas hasil, sama dengan contoh di docs/contoh_csv/.
JUDUL = ["ulasan", "rating", "tanggal"]

ROOT = Path(__file__).resolve().parents[2]
MENTAH = ROOT / "data" / "mentah"
OLAHAN = ROOT / "data" / "olahan"


def rapikan_rating(nilai) -> tuple:
    """Mengubah rating menjadi "1" sampai "5", atau "" jika tidak sesuai.

    Mengembalikan (rating, dikosongkan). `dikosongkan` bernilai True jika
    rating ada isinya tetapi tidak sesuai, agar bisa dilaporkan. Angka dari
    Excel seperti "5.0" diterima, karena Excel menyimpan semua angka sebagai
    desimal walaupun yang tampil 5.
    """
    if nilai is None:
        return "", False
    bersih = str(nilai).strip()
    if not bersih:
        return "", False
    cocok = re.fullmatch(r"([1-5])(\.0+)?", bersih)
    if cocok:
        return cocok.group(1), False
    return "", True


@dataclass
class HasilUbah:
    """Hasil mengubah satu baris dataset."""

    # Baris unggahan, atau None jika gagal.
    baris: dict | None
    # Alasan gagal, atau None jika berhasil.
    alasan_gagal: str | None = None
    # True jika rating ada isinya tetapi dikosongkan karena tidak sesuai.
    rating_dikosongkan: bool = False


def ubah_baris(teks, rating) -> HasilUbah:
    """Mengubah satu baris dataset menjadi baris unggahan.

    Hanya spasi di ujung teks yang dibuang. Isi teks lainnya, termasuk baris
    baru, dibiarkan apa adanya, karena aplikasi dan backend yang bertugas
    membersihkan ulasan. Tanggal selalu kosong, karena kedua dataset tidak
    punya kolom tanggal.
    """
    bersih = (teks or "").strip()
    if not bersih:
        return HasilUbah(baris=None, alasan_gagal="teks ulasan kosong")
    nilai_rating, dikosongkan = rapikan_rating(rating)
    return HasilUbah(
        baris={"ulasan": bersih, "rating": nilai_rating, "tanggal": ""},
        rating_dikosongkan=dikosongkan,
    )


def susun_csv(baris: list) -> bytes:
    """Menyusun isi berkas CSV: UTF-8 tanpa BOM, pemisah koma, akhir baris LF.

    Sel yang berisi koma, tanda kutip, atau baris baru dibungkus tanda kutip,
    sesuai aturan di docs/contoh_csv/README.md.
    """
    keluaran = io.StringIO(newline="")
    penulis = csv.DictWriter(keluaran, fieldnames=JUDUL, lineterminator="\n")
    penulis.writeheader()
    penulis.writerows(baris)
    return keluaran.getvalue().encode("utf-8")


def pecah_berkas(baris: list) -> list:
    """Memecah baris menjadi beberapa bagian yang masing-masing lolos batas.

    Setiap bagian paling banyak 5.000 baris data dan, setelah ditulis dengan
    susun_csv(), paling besar 5 MB.
    """
    ukuran_judul = len(susun_csv([]))
    bagian = []
    kini = []
    ukuran = ukuran_judul
    for satu in baris:
        tambahan = len(susun_csv([satu])) - ukuran_judul
        if ukuran_judul + tambahan > BATAS_BYTE:
            raise ValueError("Satu ulasan saja sudah lebih dari 5 MB.")
        if kini and (len(kini) >= BATAS_BARIS or ukuran + tambahan > BATAS_BYTE):
            bagian.append(kini)
            kini = []
            ukuran = ukuran_judul
        kini.append(satu)
        ukuran += tambahan
    if kini:
        bagian.append(kini)
    return bagian


def _baris_prdect():
    """Baris PRDECT-ID: (nomor, teks, rating).

    Nomor adalah urutan baris data, dimulai dari 1 tanpa menghitung judul.
    """
    hasil = baca_berpembatas(MENTAH / "PRDECT-ID Dataset.csv")
    judul, *data = hasil.baris
    i_teks = judul.index("Customer Review")
    i_rating = judul.index("Customer Rating")
    for nomor, b in enumerate(data, start=1):
        teks = b[i_teks] if len(b) > i_teks else ""
        rating = b[i_rating] if len(b) > i_rating else ""
        yield nomor, teks, rating


def _baris_edelweiss():
    """Baris lembar RAW Edelweiss: (nomor, teks, rating).

    Nomor adalah nomor baris di Excel, jadi baris data pertama bernomor 2.
    Lembar RAW dipakai karena berisi semua ulasan sebelum diolah. Kolom
    name dan reviewUrl tidak dibaca sama sekali.
    """
    judul, *data = baca_xlsx(MENTAH / "Edelweiss Hospital Google Maps Reviews .xlsx")["RAW"]
    i_teks = judul.index("text")
    i_rating = judul.index("stars")
    for nomor, b in enumerate(data, start=2):
        teks = b[i_teks] if len(b) > i_teks else ""
        rating = b[i_rating] if len(b) > i_rating else ""
        yield nomor, teks, rating


# Dataset yang dikonversi: (nama berkas hasil, pembaca baris, satuan nomor).
SUMBER = [
    ("prdect_id", _baris_prdect, "baris data ke-"),
    ("edelweiss", _baris_edelweiss, "baris Excel "),
]


def main():
    """Mengonversi semua sumber dan menulis ringkasannya."""
    OLAHAN.mkdir(parents=True, exist_ok=True)
    ringkasan = {}
    semua_gagal = []
    for nama, pembaca, satuan in SUMBER:
        baris = []
        gagal = []
        rating_dikosongkan = []
        jumlah = 0
        for nomor, teks, rating in pembaca():
            jumlah += 1
            hasil = ubah_baris(teks, rating)
            if hasil.baris is None:
                gagal.append({"sumber": nama, "baris": f"{satuan}{nomor}", "alasan": hasil.alasan_gagal, "rating_asli": rating})
                continue
            if hasil.rating_dikosongkan:
                rating_dikosongkan.append({"baris": f"{satuan}{nomor}", "rating_asli": rating})
            baris.append(hasil.baris)

        bagian = pecah_berkas(baris)
        berkas = []
        for i, isi in enumerate(bagian, start=1):
            nama_berkas = f"{nama}.csv" if len(bagian) == 1 else f"{nama}_{i}.csv"
            data = susun_csv(isi)
            (OLAHAN / nama_berkas).write_bytes(data)
            berkas.append({"nama": nama_berkas, "baris_data": len(isi), "byte": len(data)})

        ringkasan[nama] = {
            "baris_sumber": jumlah,
            "baris_ditulis": len(baris),
            "gagal": len(gagal),
            "gagal_menurut_alasan": _hitung(g["alasan"] for g in gagal),
            "rating_asli_baris_gagal": dict(sorted(_hitung(g["rating_asli"] for g in gagal).items())),
            "rating_dikosongkan": rating_dikosongkan,
            "rating_kosong_di_hasil": sum(1 for b in baris if not b["rating"]),
            "berkas": berkas,
        }
        semua_gagal += gagal

    # Daftar lengkap baris yang gagal, untuk diperiksa satu per satu.
    with open(OLAHAN / "gagal_konversi.csv", "w", encoding="utf-8", newline="") as f:
        penulis = csv.DictWriter(f, fieldnames=["sumber", "baris", "alasan", "rating_asli"], lineterminator="\n")
        penulis.writeheader()
        penulis.writerows(semua_gagal)
    (OLAHAN / "ringkasan_konversi.json").write_text(json.dumps(ringkasan, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    json.dump(ringkasan, sys.stdout, indent=2, ensure_ascii=False)
    print()


def _hitung(nilai) -> dict:
    """Menghitung kemunculan setiap nilai."""
    hasil = {}
    for n in nilai:
        hasil[n] = hasil.get(n, 0) + 1
    return hasil


if __name__ == "__main__":
    main()
