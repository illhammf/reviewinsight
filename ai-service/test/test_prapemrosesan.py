# Pengujian prapemrosesan teks: pembersihan, pemuatan kamus, dan normalisasi.
#
# Semua teks di sini karangan sendiri, bukan kutipan dataset.
# Jalankan dari folder root project:
#   ai-service/.venv/bin/python -m unittest discover -s ai-service/test

import sys
import tempfile
import unittest
from pathlib import Path

# Supaya modul di ai-service/ bisa diimpor dari folder test/.
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from prapemrosesan import bersihkan_teks, hitung_kata_diubah, muat_kamus, normalisasi, proses


def tulis_kamus(isi: str) -> Path:
    """Menulis kamus karangan ke berkas sementara, lalu mengembalikan jalurnya."""
    jalur = Path(tempfile.mkdtemp()) / "kamus.tsv"
    jalur.write_text(isi, encoding="utf-8")
    return jalur


class UjiBersihkanTeks(unittest.TestCase):
    """Pembersihan menyisakan huruf a-z kecil yang dipisah satu spasi."""

    def test_huruf_kecil_dan_tanda_baca_dibuang(self):
        self.assertEqual(bersihkan_teks("Aplikasinya BAGUS, mantap!"), "aplikasinya bagus mantap")

    def test_url_dan_sebutan_dibuang(self):
        self.assertEqual(bersihkan_teks("cek https://contoh.com/a?b=1 dan www.contoh.com @admin_1 ya"), "cek dan ya")

    def test_angka_dan_emoji_dibuang(self):
        self.assertEqual(bersihkan_teks("bintang 5 \U0001F600 oke"), "bintang oke")

    def test_huruf_berulang_tiga_kali_atau_lebih_disingkat(self):
        # Dua huruf sama tetap, supaya kata seperti "maaf" tidak rusak.
        self.assertEqual(bersihkan_teks("kerennn bangettt maaf"), "keren banget maaf")

    def test_teks_tanpa_huruf_menjadi_kosong(self):
        self.assertEqual(bersihkan_teks("123 !!! \U0001F600"), "")


class UjiMuatKamus(unittest.TestCase):
    """Kamus dibaca dari TSV berjudul informal dan formal."""

    def test_entri_dibersihkan_dan_yang_tidak_terpakai_dilewati(self):
        jalur = tulis_kamus(
            "informal\tformal\n"
            "gak\ttidak\n"
            "gaada\ttidak ada\n"
            "10rb\t10 ribu\n"  # memuat angka, tidak akan pernah ditemui setelah pembersihan
            "iniii\tini\n"  # setelah disingkat sama dengan bentuk bakunya
            "mantul\tmantap sekali\n"
            "mantulll\tmantap\n"  # setelah disingkat bentrok dengan "mantul"
            "yuk\tayo\n"
            "yuuuk\tayo\n"  # setelah disingkat sama dengan baris sebelumnya, jadi digabung
        )
        kamus = muat_kamus(jalur)
        self.assertEqual(kamus.peta, {"gak": "tidak", "gaada": "tidak ada", "yuk": "ayo"})
        self.assertEqual(
            kamus.ringkasan,
            {
                "baris": 8,
                "dipakai": 3,
                "digabung: sama setelah dibersihkan": 1,
                "dilewati: memuat selain huruf a-z": 1,
                "dilewati: tidak mengubah kata": 1,
                "dilewati: bentrok setelah dibersihkan": 2,
            },
        )

    def test_judul_kolom_salah_ditolak(self):
        with self.assertRaisesRegex(ValueError, "informal"):
            muat_kamus(tulis_kamus("slang\tbaku\ngak\ttidak\n"))


class UjiNormalisasi(unittest.TestCase):
    """Setiap kata yang ada di kamus diganti bentuk bakunya."""

    PETA = {"gak": "tidak", "gaada": "tidak ada", "bgt": "sekali"}

    def test_kata_di_kamus_diganti_dan_lainnya_dibiarkan(self):
        self.assertEqual(normalisasi("gak bagus bgt", self.PETA), "tidak bagus sekali")

    def test_bentuk_baku_boleh_lebih_dari_satu_kata(self):
        self.assertEqual(normalisasi("fiturnya gaada", self.PETA), "fiturnya tidak ada")

    def test_proses_tanpa_kamus_sama_dengan_pembersihan(self):
        self.assertEqual(proses("Gak BAGUS!!", None), "gak bagus")

    def test_proses_dengan_kamus_membersihkan_lalu_menormalkan(self):
        self.assertEqual(proses("Gak BAGUS bgttt!!", self.PETA), "tidak bagus sekali")

    def test_hitung_kata_diubah(self):
        self.assertEqual(hitung_kata_diubah(["gak bagus", "oke"], self.PETA), (1, 3))


if __name__ == "__main__":
    unittest.main()
