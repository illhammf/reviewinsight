# Membuat profil setiap berkas di data/mentah/: jumlah baris, kolom,
# pembatas, pengodean, sebaran label, baris kosong, duplikat, panjang teks,
# dan 10 contoh acak per label.
#
# Jalankan dari folder root project:
#   python3 data/skrip/profil_dataset.py
#
# Hasilnya ditulis ke data/olahan/profil_dataset.md. Berkas itu tidak masuk
# Git, karena memuat contoh teks ulasan dari dataset.

import random
import re
import statistics
import zipfile
from collections import Counter, defaultdict
from dataclasses import dataclass, field
from pathlib import Path

from pembaca import baca_berpembatas, baca_xlsx

ROOT = Path(__file__).resolve().parents[2]
MENTAH = ROOT / "data" / "mentah"
OLAHAN = ROOT / "data" / "olahan"

# Benih acak tetap, agar contoh yang terpilih sama setiap kali dijalankan.
BENIH = 17
JUMLAH_CONTOH = 10
PANJANG_CONTOH = 200


@dataclass
class Sumber:
    """Keterangan cara membaca satu berkas, ditulis setelah isinya dilihat.

    Kolom ditulis dengan nama judulnya. Untuk berkas tanpa baris judul,
    kolom ditulis "kolom 1", "kolom 2", dan seterusnya.
    """

    berkas: str
    kolom_teks: str | None = None
    kolom_label: list = field(default_factory=list)
    kolom_rating: str | None = None
    ada_judul: bool = True
    # Nama lembar untuk XLSX.
    lembar: str | None = None
    # True untuk berkas daftar kata yang setiap barisnya satu entri.
    daftar_kata: bool = False

    @property
    def nama(self) -> str:
        """Nama tampilan: nama berkas, ditambah nama lembar untuk XLSX."""
        return f"{self.berkas} (lembar {self.lembar})" if self.lembar else self.berkas


SUMBER = [
    Sumber("Example Dataset For Review (Indo-English).csv", "Original Data (Indonesian)", ["Sentiment", "Emotion"]),
    Sumber(
        "Multilabel Sentiment and Emotion Dataset from Indonesian Mobile Application Review.csv",
        "content",
        ["Sentiment", "Emotion"],
    ),
    Sumber("PRDECT-ID Dataset.csv", "Customer Review", ["Sentiment", "Emotion"], kolom_rating="Customer Rating"),
    Sumber("train_preprocess.tsv", "kolom 1", ["kolom 2"], ada_judul=False),
    Sumber("valid_preprocess.tsv", "kolom 1", ["kolom 2"], ada_judul=False),
    Sumber("test_preprocess.tsv", "kolom 1", ["kolom 2"], ada_judul=False),
    Sumber("test_preprocess_masked_label.tsv", "kolom 1", ["kolom 2"], ada_judul=False),
    Sumber(
        "Edelweiss Hospital Google Maps Reviews .xlsx",
        "text",
        ["Sentiment Labeling"],
        kolom_rating="stars",
        lembar="RAW",
    ),
    Sumber(
        "Edelweiss Hospital Google Maps Reviews .xlsx",
        "text",
        ["sentiment_label"],
        kolom_rating="stars",
        lembar="CLEAN",
    ),
    Sumber("vocab.txt", ada_judul=False, daftar_kata=True),
    Sumber("vocab_uncased.txt", ada_judul=False, daftar_kata=True),
]


def angka(n) -> str:
    """Menulis angka dengan titik ribuan dan koma desimal, cara Indonesia."""
    if isinstance(n, float) and not n.is_integer():
        bulat, pecahan = f"{n:.1f}".split(".")
        return f"{int(bulat):,}".replace(",", ".") + "," + pecahan
    return f"{int(n):,}".replace(",", ".")


def persen(bagian: int, semua: int) -> str:
    """Persen dengan satu angka desimal, misalnya "12,3%"."""
    if not semua:
        return "-"
    return f"{bagian / semua * 100:.1f}".replace(".", ",") + "%"


def kode(teks: str) -> str:
    """Membungkus teks pendek dengan backtick. Teks kosong ditulis "(kosong)"."""
    return f"`{teks}`" if teks != "" else "(kosong)"


def potong(teks: str) -> str:
    """Contoh teks untuk Markdown: satu baris, paling panjang 200 karakter."""
    satu_baris = re.sub(r"\r\n|\r|\n", " ⏎ ", teks)
    if len(satu_baris) > PANJANG_CONTOH:
        satu_baris = satu_baris[:PANJANG_CONTOH] + "…"
    # Tanda yang bisa diartikan Markdown diberi garis miring terbalik.
    return re.sub(r"([\\`*_\[\]<>#|])", r"\\\1", satu_baris)


def baca(sumber: Sumber) -> dict:
    """Membaca berkas dan keterangan teknisnya.

    Mengembalikan judul, baris data (tanpa judul), dan keterangan berkas.
    """
    jalur = MENTAH / sumber.berkas
    ket = {"Ukuran berkas": f"{angka(jalur.stat().st_size)} byte"}

    if sumber.lembar:
        lembar = baca_xlsx(jalur)
        with zipfile.ZipFile(jalur) as z:
            awal = z.read("xl/sharedStrings.xml")[:200].decode("ascii", errors="replace")
        cocok = re.search(r'encoding="([^"]+)"', awal)
        semua = lembar[sumber.lembar]
        ket["Format"] = f"XLSX, lembar: {', '.join(kode(n) for n in lembar)}"
        ket["Pengodean"] = f"XML di dalam XLSX, dinyatakan {cocok.group(1) if cocok else 'tanpa keterangan'}"
        ket["Pembatas"] = "Tidak berlaku (lembar kerja)"
        ket["Baris di lembar"] = angka(len(semua))
    else:
        hasil = baca_berpembatas(jalur)
        semua = hasil.baris
        nama_pembatas = {",": "koma", "\t": "tab", ";": "titik koma"}[hasil.pembatas]
        if sumber.daftar_kata:
            ket["Format"] = "Teks, satu entri per baris"
            ket["Pembatas"] = "Tidak ada (satu kolom)"
        else:
            ket["Format"] = "Teks berpembatas"
            kutip = "pembungkus sel (CSV biasa)" if hasil.kutip_dipakai else "bagian dari teks, bukan pembungkus sel"
            ket["Pembatas"] = f"{nama_pembatas}; tanda kutip dibaca sebagai {kutip}"
        ket["Pengodean"] = ("UTF-8 sah" if hasil.utf8_sah else "**bukan UTF-8 yang sah**") + (
            ", diawali BOM" if hasil.ada_bom else ", tanpa BOM"
        )
        ket["Akhir baris"] = ", ".join(f"{k} {angka(v)}" for k, v in hasil.akhir_baris.items() if v) or "-"
        ket["Baris fisik"] = angka(hasil.baris_fisik)

    if sumber.daftar_kata:
        # Setiap baris adalah satu entri; baris kosong tetap dihitung.
        semua = [[b[0] if b else ""] for b in semua]

    if sumber.ada_judul:
        judul, data = semua[0], semua[1:]
    else:
        lebar = max((len(b) for b in semua), default=0)
        judul, data = [f"kolom {i + 1}" for i in range(lebar)], semua
    ket["Baris judul"] = "ada" if sumber.ada_judul else "tidak ada, baris pertama sudah berisi data"
    return {"judul": judul, "data": data, "ket": ket}


def profil(sumber: Sumber) -> tuple:
    """Menyusun bagian Markdown untuk satu sumber.

    Mengembalikan (Markdown angka, Markdown contoh, himpunan teks) agar
    tumpang tindih antarberkas bisa dihitung.
    """
    isi = baca(sumber)
    judul, data, ket = isi["judul"], isi["data"], isi["ket"]
    letak = {nama: i for i, nama in reversed(list(enumerate(judul)))}

    def sel(baris, nama):
        """Isi sel kolom bernama [nama], atau "" jika tidak ada."""
        i = letak[nama]
        return baris[i] if i < len(baris) else ""

    # Untuk daftar kata, satu-satunya kolom diperlakukan sebagai teks.
    kolom_teks = sumber.kolom_teks or judul[0]
    for nama in [kolom_teks, *sumber.kolom_label, *([sumber.kolom_rating] if sumber.kolom_rating else [])]:
        if nama not in letak:
            raise SystemExit(f"Kolom {nama!r} tidak ada di {sumber.nama}. Judulnya: {judul}")

    md = [f"### {sumber.nama}", "", "| Hal | Hasil |", "|---|---|"]
    for k, v in ket.items():
        md.append(f"| {k} | {v} |")

    md.append(f"| Baris data | {angka(len(data))} |")
    md.append(f"| Jumlah kolom | {angka(len(judul))}: {', '.join(kode(j) for j in judul)} |")
    # Nomor baris: untuk XLSX nomor baris Excel, untuk berkas teks urutan
    # baris data (judul tidak dihitung).
    awal = 2 if sumber.lembar else 1
    lebih = [i for i, b in enumerate(data, start=awal) if len(b) > len(judul)]
    md.append(f"| Baris yang selnya lebih banyak dari jumlah kolom judul | {angka(len(lebih))}{_nomor(lebih, sumber)} |")
    if not sumber.lembar:
        # Di XLSX, sel kosong di ujung kanan memang tidak disimpan, jadi
        # baris yang lebih pendek dari judul tidak berarti apa-apa.
        kurang = [i for i, b in enumerate(data, start=awal) if b and len(b) < len(judul)]
        md.append(f"| Baris yang selnya lebih sedikit dari jumlah kolom judul | {angka(len(kurang))}{_nomor(kurang, sumber)} |")
    md.append(f"| Kolom teks | {kode(kolom_teks)} |")

    teks_semua = [sel(b, kolom_teks).strip() if b else "" for b in data]
    kosong = sum(1 for t in teks_semua if not t)
    terisi = [t for t in teks_semua if t]
    md.append(f"| Baris kosong (teks kosong atau hanya spasi) | {angka(kosong)} |")
    md.append(f"| Duplikat teks (sama persis dengan baris sebelumnya, setelah spasi di ujung dibuang) | {angka(len(terisi) - len(set(terisi)))} |")
    if not sumber.daftar_kata:
        baris_isi = [tuple(b) for b in data if b]
        md.append(f"| Duplikat seluruh baris (semua kolom sama) | {angka(len(baris_isi) - len(set(baris_isi)))} |")
    if sumber.kolom_label:
        label_per_teks = defaultdict(set)
        for b in data:
            if b and sel(b, kolom_teks).strip():
                label_per_teks[sel(b, kolom_teks).strip()].add(sel(b, sumber.kolom_label[0]))
        bentrok = sum(1 for v in label_per_teks.values() if len(v) > 1)
        md.append(f"| Teks sama dengan label {kode(sumber.kolom_label[0])} berbeda | {angka(bentrok)} teks |")
    if terisi:
        karakter = [len(t) for t in terisi]
        kata = [len(t.split()) for t in terisi]
        md.append(
            f"| Panjang teks, karakter (min / median / maks) | {angka(min(karakter))} / "
            f"{angka(float(statistics.median(karakter)))} / {angka(max(karakter))} |"
        )
        md.append(
            f"| Panjang teks, kata (min / median / maks) | {angka(min(kata))} / "
            f"{angka(float(statistics.median(kata)))} / {angka(max(kata))} |"
        )
    md.append("")

    if not sumber.daftar_kata:
        md += ["Kolom yang terisi:", "", "| Kolom | Terisi | Kosong |", "|---|---|---|"]
        for nama in judul:
            n = sum(1 for b in data if b and sel(b, nama).strip())
            md.append(f"| {kode(nama)} | {angka(n)} | {angka(len(data) - n)} |")
        md.append("")

    if not sumber.kolom_label:
        md += ["Tidak ada kolom label.", ""]
    for nama in sumber.kolom_label:
        hitung = Counter(sel(b, nama).strip() if b else "" for b in data)
        md += [f"Sebaran label {kode(nama)}:", "", "| Nilai | Jumlah | Persen |", "|---|---|---|"]
        for nilai, n in sorted(hitung.items(), key=lambda x: (-x[1], x[0])):
            md.append(f"| {kode(nilai)} | {angka(n)} | {persen(n, len(data))} |")
        md.append("")

    if sumber.kolom_rating:
        rating = Counter(sel(b, sumber.kolom_rating).strip() if b else "" for b in data)
        md += [f"Sebaran rating {kode(sumber.kolom_rating)}:", "", "| Nilai | Jumlah | Persen |", "|---|---|---|"]
        for nilai, n in sorted(rating.items()):
            md.append(f"| {kode(nilai)} | {angka(n)} | {persen(n, len(data))} |")
        md.append("")
        label = sumber.kolom_label[0]
        silang = Counter((sel(b, label).strip(), sel(b, sumber.kolom_rating).strip()) for b in data if b)
        nilai_label = sorted({l for l, _ in silang})
        nilai_rating = sorted({r for _, r in silang})
        md += [
            f"Label {kode(label)} dibandingkan rating:",
            "",
            "| Label | " + " | ".join(kode(r) for r in nilai_rating) + " |",
            "|---|" + "---|" * len(nilai_rating),
        ]
        for l in nilai_label:
            md.append(f"| {kode(l)} | " + " | ".join(angka(silang[(l, r)]) for r in nilai_rating) + " |")
        md.append("")

    contoh = [f"### {sumber.nama}", ""]
    if sumber.kolom_label:
        label = sumber.kolom_label[0]
        kelompok = defaultdict(list)
        for b in data:
            if b and sel(b, kolom_teks).strip():
                kelompok[sel(b, label).strip()].append(sel(b, kolom_teks).strip())
        for nilai in sorted(kelompok):
            pilihan = _acak(kelompok[nilai], f"{sumber.nama}|{nilai}")
            contoh += [f"Label {kode(label)} = {kode(nilai)} ({angka(len(pilihan))} dari {angka(len(kelompok[nilai]))}):", ""]
            contoh += [f"{i}. {potong(t)}" for i, t in enumerate(pilihan, start=1)] + [""]
    else:
        pilihan = _acak(terisi, sumber.nama)
        contoh += [f"Tanpa label ({angka(len(pilihan))} dari {angka(len(terisi))}):", ""]
        contoh += [f"{i}. {potong(t)}" for i, t in enumerate(pilihan, start=1)] + [""]

    return "\n".join(md), "\n".join(contoh), set(terisi)


def _nomor(nomor: list, sumber: Sumber) -> str:
    """Keterangan nomor baris, paling banyak 5, misalnya " (baris Excel 839)"."""
    if not nomor:
        return ""
    satuan = "baris Excel" if sumber.lembar else "baris data ke-"
    tampil = ", ".join(angka(n) for n in nomor[:5]) + (", dan seterusnya" if len(nomor) > 5 else "")
    return f" ({satuan} {tampil})" if sumber.lembar else f" ({satuan}{tampil})"


def _acak(daftar: list, kunci: str) -> list:
    """Memilih paling banyak 10 isi secara acak, selalu sama untuk kunci yang sama."""
    pengacak = random.Random(f"{BENIH}|{kunci}")
    return pengacak.sample(daftar, min(JUMLAH_CONTOH, len(daftar)))


def main():
    """Membuat profil semua sumber dan menulisnya ke data/olahan/."""
    OLAHAN.mkdir(parents=True, exist_ok=True)
    bagian_angka, bagian_contoh, himpunan = [], [], {}
    for sumber in SUMBER:
        teks_angka, teks_contoh, teks = profil(sumber)
        bagian_angka.append(teks_angka)
        bagian_contoh.append(teks_contoh)
        if not sumber.daftar_kata:
            himpunan[sumber.nama] = teks

    tumpang = ["### Teks yang sama di dua berkas", "", "| Berkas A | Berkas B | Teks unik yang sama |", "|---|---|---|"]
    nama = list(himpunan)
    for i, a in enumerate(nama):
        for b in nama[i + 1 :]:
            sama = len(himpunan[a] & himpunan[b])
            if sama:
                tumpang.append(f"| {a} | {b} | {angka(sama)} dari {angka(len(himpunan[a]))} dan {angka(len(himpunan[b]))} |")
    vocab = [set((MENTAH / f).read_text(encoding="utf-8").splitlines()) for f in ("vocab.txt", "vocab_uncased.txt")]
    tumpang += [
        "",
        f"`vocab.txt` dan `vocab_uncased.txt`: {angka(len(vocab[0] & vocab[1]))} entri sama, "
        f"{angka(len(vocab[0] - vocab[1]))} hanya di `vocab.txt`, {angka(len(vocab[1] - vocab[0]))} hanya di `vocab_uncased.txt`.",
    ]

    isi = (
        "# Profil dataset mentah\n\n"
        "Dibuat oleh `data/skrip/profil_dataset.py`. Jangan diubah dengan tangan.\n\n"
        "## Angka per berkas\n\n"
        + "\n\n".join(bagian_angka)
        + "\n\n## Tumpang tindih\n\n"
        + "\n".join(tumpang)
        + f"\n\n## Contoh acak\n\nPaling banyak {JUMLAH_CONTOH} contoh per label, benih acak {BENIH}, "
        f"dipotong {PANJANG_CONTOH} karakter. Tanda ⏎ adalah baris baru di dalam teks.\n\n"
        + "\n".join(bagian_contoh)
    )
    (OLAHAN / "profil_dataset.md").write_text(isi, encoding="utf-8")
    print(f"Profil ditulis ke {OLAHAN / 'profil_dataset.md'}")


if __name__ == "__main__":
    main()
