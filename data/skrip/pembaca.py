# Membaca berkas dataset mentah: teks berpembatas (CSV, TSV) dan XLSX.
#
# Hanya memakai modul bawaan Python, agar skrip bisa dijalankan tanpa
# memasang package apa pun.

import csv
import io
import re
import xml.etree.ElementTree as ET
import zipfile
from collections import Counter
from dataclasses import dataclass
from pathlib import Path, PurePosixPath

# Sel CSV bisa lebih panjang dari batas bawaan modul csv (128 KB).
csv.field_size_limit(2**31 - 1)

# Pembatas yang dicoba, sesuai urutan jika hasilnya sama baik.
CALON_PEMBATAS = [",", "\t", ";"]

# Ruang nama XML yang dipakai berkas XLSX.
_NS = "{http://schemas.openxmlformats.org/spreadsheetml/2006/main}"
_NS_REL = "{http://schemas.openxmlformats.org/officeDocument/2006/relationships}"
_NS_PAKET = "{http://schemas.openxmlformats.org/package/2006/relationships}"


@dataclass
class HasilBaca:
    """Isi berkas berpembatas beserta keterangan cara membacanya."""

    # Semua baris, termasuk baris judul jika ada. Baris kosong menjadi [].
    baris: list
    # Pembatas kolom yang dipilih.
    pembatas: str
    # True jika tanda kutip dianggap pembungkus sel (cara CSV biasa).
    kutip_dipakai: bool
    # True jika seluruh berkas adalah UTF-8 yang sah.
    utf8_sah: bool
    # True jika berkas diawali BOM UTF-8 (EF BB BF).
    ada_bom: bool
    # Jumlah setiap jenis akhir baris: CRLF, LF, dan CR.
    akhir_baris: dict
    # Jumlah baris seperti yang terlihat di editor teks.
    baris_fisik: int


def baca_berpembatas(jalur) -> HasilBaca:
    """Membaca CSV atau TSV, lalu memilih pembatas dan cara membaca kutip.

    Pembatas tidak ditebak dari akhiran nama berkas, karena berkas berakhiran
    .csv di data mentah ada yang dipisah tab. Setiap pembatas dicoba, lalu
    dipilih yang paling banyak barisnya memiliki jumlah kolom yang sama.

    Tanda kutip dianggap pembungkus sel hanya jika seluruh berkas sah menurut
    aturan CSV yang ketat. Contohnya `"Mantap min" update lancar`: tanda kutip
    itu bagian dari teks. Jika dibaca sebagai pembungkus, tanda kutipnya
    hilang, dan kutip yang tidak berpasangan bisa menggabungkan beberapa
    baris menjadi satu.
    """
    mentah = Path(jalur).read_bytes()
    ada_bom = mentah.startswith(b"\xef\xbb\xbf")
    try:
        teks = mentah.decode("utf-8")
        utf8_sah = True
    except UnicodeDecodeError:
        # Tetap dibaca agar profil lain bisa dihitung. Byte yang rusak
        # diganti tanda tanya berlian (U+FFFD).
        teks = mentah.decode("utf-8", errors="replace")
        utf8_sah = False
    if ada_bom:
        teks = teks[1:]

    crlf = teks.count("\r\n")
    akhir_baris = {
        "CRLF": crlf,
        "LF": teks.count("\n") - crlf,
        "CR": teks.count("\r") - crlf,
    }
    jumlah_akhir = sum(akhir_baris.values())
    berakhir_baru = teks.endswith(("\n", "\r"))
    baris_fisik = jumlah_akhir + (0 if berakhir_baru or not teks else 1)

    terbaik = None
    for pembatas in CALON_PEMBATAS:
        try:
            baris = _urai(teks, pembatas, kutip_dipakai=True)
            kutip_dipakai = True
        except csv.Error:
            baris = _urai(teks, pembatas, kutip_dipakai=False)
            kutip_dipakai = False
        kolom, seragam = _keseragaman(baris)
        # Yang lebih dari satu kolom didahulukan, lalu yang paling seragam.
        # Jika sama, pembatas yang lebih awal di CALON_PEMBATAS yang dipilih.
        nilai = (kolom > 1, seragam)
        if terbaik is None or nilai > terbaik[0]:
            terbaik = (nilai, pembatas, kutip_dipakai, baris)

    _, pembatas, kutip_dipakai, baris = terbaik
    return HasilBaca(
        baris=baris,
        pembatas=pembatas,
        kutip_dipakai=kutip_dipakai,
        utf8_sah=utf8_sah,
        ada_bom=ada_bom,
        akhir_baris=akhir_baris,
        baris_fisik=baris_fisik,
    )


def _urai(teks: str, pembatas: str, kutip_dipakai: bool) -> list:
    """Memecah teks menjadi baris dan sel dengan aturan yang diberikan.

    Jika tanda kutip dipakai, pembacaan memakai mode ketat dan melempar
    csv.Error saat ada tanda kutip yang tidak sesuai aturan CSV.
    """
    if kutip_dipakai:
        pembaca = csv.reader(io.StringIO(teks, newline=""), delimiter=pembatas, strict=True)
    else:
        pembaca = csv.reader(io.StringIO(teks, newline=""), delimiter=pembatas, quoting=csv.QUOTE_NONE)
    return list(pembaca)


def _keseragaman(baris: list) -> tuple:
    """Jumlah kolom yang paling sering muncul dan bagian baris yang memilikinya.

    Baris kosong tidak ikut dihitung.
    """
    jumlah = Counter(len(b) for b in baris if b)
    if not jumlah:
        return 0, 0.0
    kolom, banyak = jumlah.most_common(1)[0]
    return kolom, banyak / sum(jumlah.values())


def baca_xlsx(jalur) -> dict:
    """Membaca semua lembar XLSX menjadi {nama lembar: daftar baris}.

    XLSX adalah berkas ZIP berisi XML. Teks sel disimpan sekali di
    sharedStrings.xml, lalu sel hanya menyimpan nomor urutnya. Semua nilai
    dikembalikan sebagai teks apa adanya, misalnya angka 5 menjadi "5.0".
    Sel yang tidak ada diisi "", dan sel kosong di ujung kanan dibuang.
    """
    with zipfile.ZipFile(jalur) as z:
        teks_bersama = _teks_bersama(z)
        buku = ET.fromstring(z.read("xl/workbook.xml"))
        relasi = ET.fromstring(z.read("xl/_rels/workbook.xml.rels"))
        tujuan = {r.get("Id"): r.get("Target") for r in relasi.iter(_NS_PAKET + "Relationship")}
        # Beberapa pembuat XLSX tidak memakai ruang nama pada relasi.
        tujuan.update({r.get("Id"): r.get("Target") for r in relasi.iter("Relationship")})

        lembar = {}
        for elemen in buku.iter(_NS + "sheet"):
            target = tujuan[elemen.get(_NS_REL + "id")]
            jalur_lembar = target.lstrip("/") if target.startswith("/") else str(PurePosixPath("xl") / target)
            lembar[elemen.get("name")] = _baca_lembar(z.read(jalur_lembar), teks_bersama)
        return lembar


def _teks_bersama(z: zipfile.ZipFile) -> list:
    """Daftar teks di sharedStrings.xml. Teks berformat disambung utuh."""
    if "xl/sharedStrings.xml" not in z.namelist():
        return []
    hasil = []
    for si in ET.fromstring(z.read("xl/sharedStrings.xml")).iter(_NS + "si"):
        # Ambil <t> langsung dan <t> di dalam <r>. Bacaan fonetik (<rPh>)
        # tidak ikut, karena bukan bagian teks yang terlihat.
        potongan = [t.text or "" for t in si.findall(_NS + "t")]
        potongan += [t.text or "" for t in si.findall(f"{_NS}r/{_NS}t")]
        hasil.append("".join(potongan))
    return hasil


def _baca_lembar(xml: bytes, teks_bersama: list) -> list:
    """Mengubah XML satu lembar menjadi daftar baris berisi teks."""
    hasil = []
    for row in ET.fromstring(xml).iter(_NS + "row"):
        nomor = int(row.get("r"))
        # Baris yang tidak ada di XML adalah baris kosong di Excel.
        while len(hasil) < nomor - 1:
            hasil.append([])
        sel = {}
        for c in row.iter(_NS + "c"):
            sel[_indeks_kolom(c.get("r"))] = _nilai_sel(c, teks_bersama)
        isi = [sel.get(i, "") for i in range(max(sel) + 1)] if sel else []
        while isi and isi[-1] == "":
            isi.pop()
        hasil.append(isi)
    return hasil


def _indeks_kolom(alamat: str) -> int:
    """Mengubah huruf kolom menjadi indeks mulai 0: A → 0, Z → 25, AA → 26."""
    huruf = re.match(r"[A-Z]+", alamat).group()
    indeks = 0
    for h in huruf:
        indeks = indeks * 26 + (ord(h) - ord("A") + 1)
    return indeks - 1


def _nilai_sel(c, teks_bersama: list) -> str:
    """Nilai satu sel sebagai teks, sesuai jenisnya."""
    jenis = c.get("t")
    if jenis == "inlineStr":
        return "".join(t.text or "" for t in c.iter(_NS + "t"))
    v = c.find(_NS + "v")
    if v is None or v.text is None:
        return ""
    if jenis == "s":
        return teks_bersama[int(v.text)]
    return v.text
