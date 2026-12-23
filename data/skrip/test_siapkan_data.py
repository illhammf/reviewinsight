# Menguji alur penyiapan data latih: membaca dua kolom (teks dan label),
# memetakan label, membersihkan, membagi, dan menulis hasilnya.
#
# Jalankan dari folder root project:
#   python3 -m unittest discover -s data/skrip

import csv
import tempfile
import unittest
from pathlib import Path

from siapkan_data import (
    GagalPengaturan,
    baca_pasangan,
    bagi_data,
    bersihkan,
    buat_kunci,
    jalankan,
    muat_pengaturan,
    petakan_label,
)

# Pemetaan label yang dipakai di banyak pengujian.
PETA = {"positive": "positif", "neutral": "netral", "negative": "negatif"}


def tulis(folder: Path, nama: str, isi: str) -> Path:
    """Menulis [isi] ke [folder]/[nama], lalu mengembalikan jalurnya."""
    jalur = folder / nama
    jalur.parent.mkdir(parents=True, exist_ok=True)
    jalur.write_text(isi, encoding="utf-8")
    return jalur


def pengaturan_toml(berkas: str, teks: str, label: str, tambahan: str = "") -> str:
    """Isi berkas pengaturan dengan nama kolom yang diberikan."""
    return f"""
[dataset]
berkas = "{berkas}"
kolom_teks = "{teks}"
kolom_label = "{label}"
{tambahan}

[label]
positive = "positif"
neutral = "netral"
negative = "negatif"

[pembagian]
benih = 17
latih = 0.8
validasi = 0.1
uji = 0.1
"""


class UjiMuatPengaturan(unittest.TestCase):
    """Nama kolom dan aturan lain hanya dibaca dari berkas pengaturan."""

    def setUp(self):
        self.folder = Path(tempfile.mkdtemp())

    def test_nama_kolom_dan_berkas_dibaca(self):
        jalur = tulis(self.folder, "atur.toml", pengaturan_toml("mentah/a.csv", "isi", "kelas"))
        atur = muat_pengaturan(jalur)
        self.assertEqual(atur.kolom_teks, "isi")
        self.assertEqual(atur.kolom_label, "kelas")
        self.assertEqual(atur.berkas, self.folder / "mentah/a.csv")
        self.assertEqual(atur.peta_label, PETA)
        self.assertTrue(atur.ada_judul)

    def test_bagian_yang_kurang_disebut_namanya(self):
        jalur = tulis(self.folder, "atur.toml", '[dataset]\nberkas = "a.csv"\nkolom_teks = "isi"\n')
        with self.assertRaisesRegex(GagalPengaturan, "kolom_label"):
            muat_pengaturan(jalur)

    def test_jumlah_pembagian_harus_satu(self):
        isi = pengaturan_toml("a.csv", "isi", "kelas").replace("uji = 0.1", "uji = 0.3")
        with self.assertRaisesRegex(GagalPengaturan, "pembagian"):
            muat_pengaturan(tulis(self.folder, "atur.toml", isi))


class UjiBacaPasangan(unittest.TestCase):
    """Dari berkas sumber, hanya kolom teks dan label yang dibaca."""

    def setUp(self):
        self.folder = Path(tempfile.mkdtemp())

    def atur(self, berkas, teks, label, tambahan=""):
        """Memuat pengaturan untuk [berkas] dengan nama kolom yang diberikan."""
        jalur = tulis(self.folder, "atur.toml", pengaturan_toml(berkas, teks, label, tambahan))
        return muat_pengaturan(jalur)

    def test_kolom_lain_diabaikan(self):
        tulis(self.folder, "a.csv", "nama,isi,kelas,harga\nBudi,Bagus,positive,100\n")
        pasangan = baca_pasangan(self.atur("a.csv", "isi", "kelas"))
        self.assertEqual(pasangan, [("Bagus", "positive")])

    def test_berkas_tanpa_judul_memakai_nomor_kolom(self):
        tulis(self.folder, "a.tsv", "Bagus\tpositive\nJelek\tnegative\n")
        atur = self.atur("a.tsv", "kolom 1", "kolom 2", "ada_judul = false")
        self.assertEqual(baca_pasangan(atur), [("Bagus", "positive"), ("Jelek", "negative")])

    def test_kolom_yang_tidak_ada_menyebut_kolom_yang_tersedia(self):
        tulis(self.folder, "a.csv", "ulasan,kelas\nBagus,positive\n")
        with self.assertRaisesRegex(GagalPengaturan, "ulasan"):
            baca_pasangan(self.atur("a.csv", "isi", "kelas"))


class UjiPetakanLabel(unittest.TestCase):
    """Label di berkas diubah menjadi label PRD: positif, netral, negatif."""

    def test_huruf_besar_dan_spasi_tidak_dibedakan(self):
        hasil = petakan_label([("a", "Positive"), ("b", " negative "), ("c", "NEUTRAL")], PETA)
        self.assertEqual(hasil.pasangan, [("a", "positif"), ("b", "negatif"), ("c", "netral")])

    def test_label_tidak_dikenal_dan_kosong_dibuang_dan_dihitung(self):
        hasil = petakan_label([("a", "Mixed"), ("b", ""), ("c", "positive"), ("d", "mixed")], PETA)
        self.assertEqual(hasil.pasangan, [("c", "positif")])
        self.assertEqual(hasil.dibuang, {"label tidak dikenal: mixed": 2, "label kosong": 1})


class UjiBersihkan(unittest.TestCase):
    """Teks kosong, duplikat, dan teks dengan label bertentangan dibuang."""

    def test_teks_kosong_dibuang(self):
        hasil = bersihkan([("  ", "positif"), ("Bagus", "positif")])
        self.assertEqual(hasil.pasangan, [("Bagus", "positif")])
        self.assertEqual(hasil.dibuang["teks kosong"], 1)

    def test_duplikat_berlabel_sama_disimpan_sekali(self):
        # Dibandingkan tanpa membedakan huruf besar dan spasi berlebih,
        # sama seperti aturan duplikat di aplikasi.
        hasil = bersihkan([("Bagus  sekali", "positif"), ("bagus sekali", "positif")])
        self.assertEqual(hasil.pasangan, [("Bagus  sekali", "positif")])
        self.assertEqual(hasil.dibuang["duplikat"], 1)

    def test_teks_sama_dengan_label_berbeda_dibuang_semuanya(self):
        # Tidak bisa diketahui label mana yang benar, jadi tidak ada yang dipakai.
        hasil = bersihkan([("Lumayan", "positif"), ("Jelek", "negatif"), ("lumayan", "netral")])
        self.assertEqual(hasil.pasangan, [("Jelek", "negatif")])
        self.assertEqual(hasil.dibuang["label bertentangan"], 2)


class UjiBagiData(unittest.TestCase):
    """Data dibagi menjadi latih, validasi, dan uji dengan sebaran label yang sama."""

    def pasangan(self):
        """100 positif, 50 netral, dan 30 negatif, semuanya berbeda teks."""
        jumlah = {"positif": 100, "netral": 50, "negatif": 30}
        return [(f"{label} {i}", label) for label, n in jumlah.items() for i in range(n)]

    def test_perbandingan_dijaga_untuk_setiap_label(self):
        bagian = bagi_data(self.pasangan(), {"latih": 0.8, "validasi": 0.1, "uji": 0.1}, benih=17)
        hitung = {nama: {} for nama in bagian}
        for nama, isi in bagian.items():
            for _, label in isi:
                hitung[nama][label] = hitung[nama].get(label, 0) + 1
        self.assertEqual(hitung["latih"], {"positif": 80, "netral": 40, "negatif": 24})
        self.assertEqual(hitung["validasi"], {"positif": 10, "netral": 5, "negatif": 3})
        self.assertEqual(hitung["uji"], {"positif": 10, "netral": 5, "negatif": 3})

    def test_tidak_ada_yang_hilang_atau_muncul_dua_kali(self):
        semua = self.pasangan()
        bagian = bagi_data(semua, {"latih": 0.8, "validasi": 0.1, "uji": 0.1}, benih=17)
        gabungan = [p for isi in bagian.values() for p in isi]
        self.assertEqual(sorted(gabungan), sorted(semua))

    def test_benih_yang_sama_memberi_hasil_yang_sama(self):
        perbandingan = {"latih": 0.8, "validasi": 0.1, "uji": 0.1}
        self.assertEqual(
            bagi_data(self.pasangan(), perbandingan, benih=17),
            bagi_data(self.pasangan(), perbandingan, benih=17),
        )
        self.assertNotEqual(
            bagi_data(self.pasangan(), perbandingan, benih=17)["uji"],
            bagi_data(self.pasangan(), perbandingan, benih=18)["uji"],
        )


class UjiJalankan(unittest.TestCase):
    """Dataset diganti cukup dengan mengganti berkas pengaturan."""

    def baca_hasil(self, folder: Path) -> dict:
        """Isi latih.csv, validasi.csv, dan uji.csv sebagai daftar baris."""
        hasil = {}
        for nama in ["latih", "validasi", "uji"]:
            with open(folder / f"{nama}.csv", encoding="utf-8", newline="") as f:
                hasil[nama] = list(csv.reader(f))
        return hasil

    def test_dua_dataset_berbeda_kolom_menghasilkan_bentuk_yang_sama(self):
        folder = Path(tempfile.mkdtemp())
        baris_a = "".join(f"Ulasan A {i},Positive,Budi\n" for i in range(10))
        tulis(folder, "mentah/a.csv", "content,Sentiment,nama\n" + baris_a)
        baris_b = "".join(f"Ulasan B {i}\tnegative\n" for i in range(10))
        tulis(folder, "mentah/b.tsv", baris_b)
        atur_a = tulis(folder, "a.toml", pengaturan_toml("mentah/a.csv", "content", "Sentiment"))
        atur_b = tulis(
            folder, "b.toml", pengaturan_toml("mentah/b.tsv", "kolom 1", "kolom 2", "ada_judul = false")
        )

        for atur, label in [(atur_a, "positif"), (atur_b, "negatif")]:
            keluaran = folder / f"siap_{label}"
            ringkasan = jalankan(muat_pengaturan(atur), keluaran)
            hasil = self.baca_hasil(keluaran)
            for isi in hasil.values():
                self.assertEqual(isi[0], ["teks", "label"])
                self.assertTrue(all(b[1] == label for b in isi[1:]))
            self.assertEqual(sum(len(isi) - 1 for isi in hasil.values()), 10)
            self.assertEqual(ringkasan["baris_dipakai"], 10)

    def test_kolom_selain_teks_dan_label_tidak_ikut_ditulis(self):
        folder = Path(tempfile.mkdtemp())
        tulis(folder, "mentah/a.csv", "content,Sentiment,nama\n" + "".join(f"U {i},Positive,Budi\n" for i in range(10)))
        atur = tulis(folder, "a.toml", pengaturan_toml("mentah/a.csv", "content", "Sentiment"))
        jalankan(muat_pengaturan(atur), folder / "siap")
        for nama in ["latih", "validasi", "uji"]:
            self.assertNotIn("Budi", (folder / "siap" / f"{nama}.csv").read_text(encoding="utf-8"))


KUNCI_DENGAN_KAMUS = """
[kunci_ulasan]
pembersihan = true
kamus = "kamus.tsv"
"""

KAMUS_KARANGAN = "informal\tformal\ngak\ttidak\n"


class UjiKunciUlasan(unittest.TestCase):
    """Teks yang sama setelah pembersihan dan normalisasi kamus dihitung satu ulasan."""

    def setUp(self):
        self.folder = Path(tempfile.mkdtemp())

    def atur(self, tambahan_akhir=KUNCI_DENGAN_KAMUS, kamus=True):
        """Pengaturan dengan bagian [kunci_ulasan], dan kamus karangan jika [kamus]."""
        if kamus:
            tulis(self.folder, "kamus.tsv", KAMUS_KARANGAN)
        isi = pengaturan_toml("a.csv", "isi", "kelas") + tambahan_akhir
        return muat_pengaturan(tulis(self.folder, "atur.toml", isi))

    def test_bagian_kunci_dibaca(self):
        atur = self.atur()
        self.assertTrue(atur.pembersihan)
        self.assertEqual(atur.kamus, self.folder / "kamus.tsv")

    def test_tanpa_bagian_kunci_memakai_aturan_018(self):
        atur = self.atur(tambahan_akhir="", kamus=False)
        self.assertFalse(atur.pembersihan)
        self.assertIsNone(atur.kamus)
        kunci, _ = buat_kunci(atur)
        self.assertEqual(kunci("Bagus  SEKALI"), "bagus sekali")
        self.assertNotEqual(kunci("Bagus!"), kunci("bagus"))

    def test_kamus_yang_tidak_ada_disebut_jalurnya(self):
        atur = self.atur(kamus=False)
        with self.assertRaisesRegex(GagalPengaturan, "kamus.tsv"):
            buat_kunci(atur)

    def test_duplikat_dan_teks_kosong_memakai_kunci_terkuat(self):
        kunci, keterangan = buat_kunci(self.atur())
        hasil = bersihkan(
            [("Gak bagus!!", "negatif"), ("tidak BAGUS", "negatif"), ("123 !!", "netral"), ("oke", "positif")],
            kunci,
        )
        # Teks asli yang pertama disimpan, bukan bentuk yang sudah dibersihkan.
        self.assertEqual(hasil.pasangan, [("Gak bagus!!", "negatif"), ("oke", "positif")])
        self.assertEqual(hasil.dibuang["duplikat"], 1)
        self.assertEqual(hasil.dibuang["kosong setelah dibersihkan"], 1)
        self.assertEqual(keterangan["kamus_ringkasan"]["dipakai"], 1)

    def test_label_bertentangan_memakai_kunci_terkuat(self):
        kunci, _ = buat_kunci(self.atur())
        hasil = bersihkan([("gak suka", "negatif"), ("Tidak suka.", "positif"), ("oke", "positif")], kunci)
        self.assertEqual(hasil.pasangan, [("oke", "positif")])
        self.assertEqual(hasil.dibuang["label bertentangan"], 2)


LINTAS = """
[[lintas_domain]]
nama = "produk"
berkas = "mentah/produk.csv"
kolom_teks = "review"
kolom_label = "sentimen"

[[lintas_domain]]
nama = "rs"
berkas = "mentah/rs.xlsx"
lembar = "CLEAN"
kolom_teks = "text"
kolom_label = "label"
"""


class UjiLintasDomain(unittest.TestCase):
    """Set lintas domain ditulis dengan bentuk yang sama, tanpa teks yang sudah ada di data latih."""

    def setUp(self):
        self.folder = Path(tempfile.mkdtemp())

    def test_entri_lintas_domain_dibaca(self):
        atur = muat_pengaturan(tulis(self.folder, "atur.toml", pengaturan_toml("a.csv", "isi", "kelas") + LINTAS))
        self.assertEqual([s.nama for s in atur.lintas_domain], ["produk", "rs"])
        self.assertEqual(atur.lintas_domain[0].berkas, self.folder / "mentah/produk.csv")
        self.assertEqual(atur.lintas_domain[0].kolom_teks, "review")
        self.assertIsNone(atur.lintas_domain[0].lembar)
        self.assertEqual(atur.lintas_domain[1].lembar, "CLEAN")

    def test_entri_yang_tidak_lengkap_ditolak(self):
        kurang = '\n[[lintas_domain]]\nnama = "produk"\nberkas = "p.csv"\nkolom_teks = "review"\n'
        with self.assertRaisesRegex(GagalPengaturan, "lintas_domain.*kolom_label|kolom_label.*lintas_domain"):
            muat_pengaturan(tulis(self.folder, "atur.toml", pengaturan_toml("a.csv", "isi", "kelas") + kurang))

    def test_teks_yang_kuncinya_ada_di_data_latih_dikeluarkan(self):
        kata = ["satu", "dua", "tiga", "empat", "lima", "enam", "tujuh", "delapan", "sembilan", "sepuluh"]
        tulis(self.folder, "mentah/a.csv", "isi,kelas\n" + "".join(f"ulasan {k},Positive\n" for k in kata))
        # Setiap teks utama muncul lagi dengan huruf besar dan tanda baca, ditambah satu teks baru.
        tulis(
            self.folder,
            "mentah/produk.csv",
            "review,sentimen\n" + "".join(f"ULASAN {k}!!,Positive\n" for k in kata) + "gak cocok,Negative\n",
        )
        tulis(self.folder, "kamus.tsv", KAMUS_KARANGAN)
        lintas = '\n[[lintas_domain]]\nnama = "produk"\nberkas = "mentah/produk.csv"\nkolom_teks = "review"\nkolom_label = "sentimen"\n'
        isi = pengaturan_toml("mentah/a.csv", "isi", "kelas") + KUNCI_DENGAN_KAMUS + lintas
        ringkasan = jalankan(muat_pengaturan(tulis(self.folder, "atur.toml", isi)), self.folder / "siap")

        with open(self.folder / "siap" / "lintas_produk.csv", encoding="utf-8", newline="") as f:
            baris = list(csv.reader(f))
        self.assertEqual(baris[0], ["teks", "label"])
        # 8 teks utama ada di latih, jadi keluar. Sisanya 2 teks (di validasi dan uji) dan 1 teks baru.
        self.assertEqual(len(baris) - 1, 3)
        self.assertIn(["gak cocok", "negatif"], baris)
        hasil = ringkasan["lintas_domain"]["produk"]
        self.assertEqual(hasil["dibuang"]["kunci sama dengan data latih"], 8)
        self.assertEqual(hasil["baris_sumber"], 11)
        self.assertEqual(hasil["baris_dipakai"], 3)
        self.assertEqual(ringkasan["kunci_ulasan"]["pembersihan"], True)


if __name__ == "__main__":
    unittest.main()
