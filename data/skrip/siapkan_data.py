# Menyiapkan data latih untuk model sentimen.
#
# Alurnya: baca dua kolom (teks dan label) dari dataset → petakan label ke
# positif, netral, atau negatif → buang teks kosong, duplikat, dan label yang
# bertentangan → bagi menjadi latih, validasi, dan uji → tulis tiga CSV
# berkolom `teks,label`.
#
# Nama berkas, nama kolom, pemetaan label, dan perbandingan pembagian hanya
# dibaca dari data/pengaturan_dataset.toml. Untuk mengganti dataset, cukup
# ubah berkas itu. Langkah sesudahnya, misalnya pelatihan model, hanya
# membaca `teks` dan `label`, jadi tidak ikut berubah.
#
# Jalankan dari folder root project:
#   python3 data/skrip/siapkan_data.py
#   python3 data/skrip/siapkan_data.py --pengaturan jalur/lain.toml

import argparse
import csv
import json
import random
import re
import sys
import tomllib
from dataclasses import dataclass
from pathlib import Path

from pembaca import baca_berpembatas, baca_xlsx

ROOT = Path(__file__).resolve().parents[2]
PENGATURAN_BAWAAN = ROOT / "data" / "pengaturan_dataset.toml"
KELUARAN_BAWAAN = ROOT / "data" / "olahan" / "siap"

# Nama ketiga bagian, sesuai urutan penulisan.
BAGIAN = ["latih", "validasi", "uji"]

# Spasi berlebih, termasuk tab dan baris baru.
_SPASI = re.compile(r"\s+")


class GagalPengaturan(Exception):
    """Pengaturan tidak lengkap, atau tidak cocok dengan isi dataset."""


@dataclass
class Pengaturan:
    """Isi data/pengaturan_dataset.toml yang sudah diperiksa."""

    # Jalur lengkap berkas dataset.
    berkas: Path
    kolom_teks: str
    kolom_label: str
    # Pemetaan label di berkas (huruf kecil) ke label PRD.
    peta_label: dict
    # Perbandingan latih, validasi, dan uji. Jumlahnya 1.
    pembagian: dict
    benih: int
    # False untuk berkas yang baris pertamanya sudah berisi data.
    ada_judul: bool = True
    # Nama lembar, hanya untuk XLSX.
    lembar: str | None = None


@dataclass
class HasilLangkah:
    """Hasil satu langkah: pasangan yang tersisa dan yang dibuang beserta alasannya."""

    pasangan: list
    dibuang: dict


def muat_pengaturan(jalur) -> Pengaturan:
    """Membaca dan memeriksa berkas pengaturan.

    Jalur `berkas` di dalamnya dihitung dari folder berkas pengaturan, jadi
    `berkas = "mentah/a.csv"` di data/pengaturan_dataset.toml berarti
    data/mentah/a.csv.
    """
    jalur = Path(jalur)
    with open(jalur, "rb") as f:
        isi = tomllib.load(f)

    def ambil(bagian: str, kunci: str | None = None):
        """Nilai [bagian].[kunci], atau GagalPengaturan yang menyebut namanya."""
        if bagian not in isi:
            raise GagalPengaturan(f"Bagian [{bagian}] tidak ada di {jalur.name}.")
        if kunci is None:
            return isi[bagian]
        if kunci not in isi[bagian]:
            raise GagalPengaturan(f"{kunci} tidak ada di bagian [{bagian}] {jalur.name}.")
        return isi[bagian][kunci]

    # Diperiksa sesuai urutan di berkas, supaya pesan pertama menunjuk ke
    # bagian paling atas yang kurang.
    berkas, kolom_teks, kolom_label = (ambil("dataset", k) for k in ("berkas", "kolom_teks", "kolom_label"))
    peta_label = {str(k).strip().lower(): v for k, v in ambil("label").items()}
    pembagian = {nama: float(ambil("pembagian", nama)) for nama in BAGIAN}
    # Toleransi kecil, karena 0,8 + 0,1 + 0,1 tidak tepat 1 dalam bilangan pecahan komputer.
    if abs(sum(pembagian.values()) - 1) > 1e-9 or pembagian["latih"] <= 0 or min(pembagian.values()) < 0:
        raise GagalPengaturan(f"Nilai [pembagian] harus tidak negatif, latih lebih dari 0, dan jumlahnya 1. Sekarang: {pembagian}.")

    dataset = ambil("dataset")
    return Pengaturan(
        berkas=jalur.parent / berkas,
        kolom_teks=kolom_teks,
        kolom_label=kolom_label,
        peta_label=peta_label,
        pembagian=pembagian,
        benih=int(ambil("pembagian", "benih")),
        ada_judul=bool(dataset.get("ada_judul", True)),
        lembar=dataset.get("lembar") or None,
    )


def baca_pasangan(atur: Pengaturan) -> list:
    """Membaca pasangan (teks, label) apa adanya dari dataset.

    Hanya dua kolom itu yang diambil. Kolom lain, misalnya nama pengulas,
    tidak dibaca sama sekali. Untuk berkas tanpa judul, kolom bernama
    "kolom 1", "kolom 2", dan seterusnya, sama seperti di profil dataset.
    """
    if atur.berkas.suffix.lower() == ".xlsx":
        lembar = baca_xlsx(atur.berkas)
        if atur.lembar not in lembar:
            raise GagalPengaturan(f"Lembar {atur.lembar!r} tidak ada. Lembar yang tersedia: {list(lembar)}.")
        baris = lembar[atur.lembar]
    else:
        baris = baca_berpembatas(atur.berkas).baris

    if atur.ada_judul:
        judul, data = baris[0], baris[1:]
    else:
        lebar = max((len(b) for b in baris), default=0)
        judul, data = [f"kolom {i + 1}" for i in range(lebar)], baris

    letak = {}
    for i, nama in enumerate(judul):
        letak.setdefault(nama, i)
    for nama in (atur.kolom_teks, atur.kolom_label):
        if nama not in letak:
            raise GagalPengaturan(f"Kolom {nama!r} tidak ada di {atur.berkas.name}. Kolom yang tersedia: {judul}.")

    i_teks, i_label = letak[atur.kolom_teks], letak[atur.kolom_label]
    return [
        (b[i_teks] if i_teks < len(b) else "", b[i_label] if i_label < len(b) else "")
        for b in data
    ]


def petakan_label(pasangan: list, peta: dict) -> HasilLangkah:
    """Mengubah label di berkas menjadi label PRD menurut [peta].

    Label dibandingkan tanpa membedakan huruf besar dan spasi di ujung,
    sehingga `Negative` dan `negative` sama. Label yang tidak ada di peta
    dibuang dan dihitung, bukan ditebak.
    """
    hasil, dibuang = [], {}
    for teks, label in pasangan:
        kunci = label.strip().lower()
        if not kunci:
            alasan = "label kosong"
        elif kunci not in peta:
            alasan = f"label tidak dikenal: {kunci}"
        else:
            hasil.append((teks, peta[kunci]))
            continue
        dibuang[alasan] = dibuang.get(alasan, 0) + 1
    return HasilLangkah(pasangan=hasil, dibuang=dibuang)


def _kunci_teks(teks: str) -> str:
    """Bentuk teks untuk membandingkan duplikat: huruf kecil, spasi dirapikan.

    Teks dirapikan dengan cara yang sama seperti aturan duplikat di aplikasi.
    Bedanya, aplikasi juga membandingkan rating dan tanggal (PRD 7.2),
    sedangkan data latih hanya punya teks dan label.
    """
    return _SPASI.sub(" ", teks.strip()).lower()


def bersihkan(pasangan: list) -> HasilLangkah:
    """Membuang teks kosong, duplikat, dan teks yang labelnya bertentangan.

    - Teks dirapikan spasi di ujungnya saja.
    - Duplikat berlabel sama disimpan sekali, yaitu kemunculan pertama.
    - Jika teks yang sama muncul dengan label berbeda, semua kemunculannya
      dibuang, karena tidak bisa diketahui label mana yang benar.
    """
    dibuang = {"teks kosong": 0, "duplikat": 0, "label bertentangan": 0}
    label_per_teks = {}
    for teks, label in pasangan:
        if teks.strip():
            label_per_teks.setdefault(_kunci_teks(teks), set()).add(label)

    hasil, sudah = [], set()
    for teks, label in pasangan:
        if not teks.strip():
            dibuang["teks kosong"] += 1
            continue
        kunci = _kunci_teks(teks)
        if len(label_per_teks[kunci]) > 1:
            dibuang["label bertentangan"] += 1
        elif kunci in sudah:
            dibuang["duplikat"] += 1
        else:
            sudah.add(kunci)
            hasil.append((teks.strip(), label))
    return HasilLangkah(pasangan=hasil, dibuang=dibuang)


def bagi_data(pasangan: list, perbandingan: dict, benih: int) -> dict:
    """Membagi pasangan menjadi latih, validasi, dan uji.

    Setiap label dibagi sendiri-sendiri, agar sebaran label di ketiga bagian
    sama dengan sebaran keseluruhan. Pengacakan memakai [benih], jadi hasilnya
    selalu sama. Di dalam setiap bagian, urutan mengikuti urutan di dataset.
    """
    per_label = {}
    for i, (_, label) in enumerate(pasangan):
        per_label.setdefault(label, []).append(i)

    nomor = {nama: [] for nama in BAGIAN}
    for label in sorted(per_label):
        urutan = per_label[label][:]
        random.Random(f"{benih}|{label}").shuffle(urutan)
        n_uji = round(len(urutan) * perbandingan["uji"])
        n_validasi = round(len(urutan) * perbandingan["validasi"])
        nomor["uji"] += urutan[:n_uji]
        nomor["validasi"] += urutan[n_uji : n_uji + n_validasi]
        nomor["latih"] += urutan[n_uji + n_validasi :]
    return {nama: [pasangan[i] for i in sorted(nomor[nama])] for nama in BAGIAN}


def _hitung_label(pasangan: list) -> dict:
    """Jumlah setiap label, diurutkan menurut nama label."""
    hitung = {}
    for _, label in pasangan:
        hitung[label] = hitung.get(label, 0) + 1
    return dict(sorted(hitung.items()))


def jalankan(atur: Pengaturan, keluaran) -> dict:
    """Menjalankan seluruh alur dan menulis hasilnya ke folder [keluaran].

    Menulis latih.csv, validasi.csv, uji.csv (kolom `teks,label`) dan
    ringkasan.json, lalu mengembalikan ringkasan itu.
    """
    keluaran = Path(keluaran)
    keluaran.mkdir(parents=True, exist_ok=True)

    mentah = baca_pasangan(atur)
    terpetakan = petakan_label(mentah, atur.peta_label)
    bersih = bersihkan(terpetakan.pasangan)
    bagian = bagi_data(bersih.pasangan, atur.pembagian, atur.benih)

    for nama, isi in bagian.items():
        with open(keluaran / f"{nama}.csv", "w", encoding="utf-8", newline="") as f:
            penulis = csv.writer(f, lineterminator="\n")
            penulis.writerow(["teks", "label"])
            penulis.writerows(isi)

    dibuang = {**terpetakan.dibuang, **{k: v for k, v in bersih.dibuang.items() if v}}
    ringkasan = {
        "berkas": atur.berkas.name,
        "lembar": atur.lembar,
        "kolom_teks": atur.kolom_teks,
        "kolom_label": atur.kolom_label,
        "baris_sumber": len(mentah),
        "dibuang": dibuang,
        "baris_dipakai": len(bersih.pasangan),
        "label": _hitung_label(bersih.pasangan),
        "bagian": {nama: {"jumlah": len(isi), "label": _hitung_label(isi)} for nama, isi in bagian.items()},
        "benih": atur.benih,
    }
    (keluaran / "ringkasan.json").write_text(json.dumps(ringkasan, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return ringkasan


def main():
    """Membaca argumen, menjalankan alur, lalu mencetak ringkasan."""
    parser = argparse.ArgumentParser(description="Menyiapkan data latih, validasi, dan uji.")
    parser.add_argument("--pengaturan", default=PENGATURAN_BAWAAN, help="berkas pengaturan TOML")
    parser.add_argument("--keluaran", default=KELUARAN_BAWAAN, help="folder hasil")
    argumen = parser.parse_args()
    try:
        ringkasan = jalankan(muat_pengaturan(argumen.pengaturan), argumen.keluaran)
    except GagalPengaturan as e:
        sys.exit(f"Pengaturan tidak sesuai: {e}")
    json.dump(ringkasan, sys.stdout, indent=2, ensure_ascii=False)
    print()


if __name__ == "__main__":
    main()
