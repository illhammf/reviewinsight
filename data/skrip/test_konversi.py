# Menguji aturan konversi dataset ke format unggahan aplikasi.
#
# Jalankan dari folder root project:
#   python3 -m unittest discover -s data/skrip

import csv
import io
import unittest

from konversi_unggahan import (
    BATAS_BARIS,
    BATAS_BYTE,
    pecah_berkas,
    rapikan_rating,
    susun_csv,
    ubah_baris,
)


class UjiRapikanRating(unittest.TestCase):
    """Rating harus menjadi satu angka bulat 1 sampai 5, sesuai PRD 7.2."""

    def test_angka_bulat_diterima(self):
        self.assertEqual(rapikan_rating("4"), ("4", False))

    def test_angka_desimal_bernilai_bulat_dari_excel_diterima(self):
        # Excel menyimpan angka sebagai "5.0" walaupun tampil sebagai 5.
        self.assertEqual(rapikan_rating("5.0"), ("5", False))

    def test_spasi_di_ujung_dibuang(self):
        self.assertEqual(rapikan_rating(" 3 "), ("3", False))

    def test_kosong_tetap_kosong_tanpa_dianggap_salah(self):
        self.assertEqual(rapikan_rating(""), ("", False))
        self.assertEqual(rapikan_rating(None), ("", False))

    def test_di_luar_1_sampai_5_dikosongkan(self):
        self.assertEqual(rapikan_rating("0"), ("", True))
        self.assertEqual(rapikan_rating("6"), ("", True))

    def test_pecahan_dan_huruf_dikosongkan(self):
        self.assertEqual(rapikan_rating("4.5"), ("", True))
        self.assertEqual(rapikan_rating("lima"), ("", True))


class UjiUbahBaris(unittest.TestCase):
    """Satu baris dataset diubah menjadi satu baris unggahan."""

    def test_hanya_ulasan_rating_dan_tanggal_yang_diambil(self):
        hasil = ubah_baris(teks=" Bagus sekali ", rating="5")
        self.assertEqual(hasil.baris, {"ulasan": "Bagus sekali", "rating": "5", "tanggal": ""})
        self.assertIsNone(hasil.alasan_gagal)

    def test_teks_kosong_gagal_dikonversi(self):
        for teks in ["", "   ", None]:
            hasil = ubah_baris(teks=teks, rating="5")
            self.assertIsNone(hasil.baris)
            self.assertEqual(hasil.alasan_gagal, "teks ulasan kosong")

    def test_rating_tidak_sesuai_dicatat_tetapi_baris_tetap_ditulis(self):
        hasil = ubah_baris(teks="Lumayan", rating="4.5")
        self.assertEqual(hasil.baris["rating"], "")
        self.assertTrue(hasil.rating_dikosongkan)

    def test_baris_baru_di_dalam_teks_dipertahankan(self):
        hasil = ubah_baris(teks="Baris satu\nBaris dua", rating="")
        self.assertEqual(hasil.baris["ulasan"], "Baris satu\nBaris dua")


class UjiSusunCsv(unittest.TestCase):
    """Berkas hasil harus bisa dibaca dengan aturan docs/contoh_csv/README.md."""

    def test_judul_dan_isi_terbaca_kembali_dengan_utuh(self):
        baris = [
            {"ulasan": 'Kata CS-nya "sabar ya", oke', "rating": "3", "tanggal": ""},
            {"ulasan": "Baris satu\nBaris dua", "rating": "", "tanggal": ""},
        ]
        isi = susun_csv(baris)
        terbaca = list(csv.DictReader(io.StringIO(isi.decode("utf-8"), newline="")))
        self.assertEqual(terbaca, baris)

    def test_utf8_tanpa_bom_dan_akhir_baris_lf(self):
        isi = susun_csv([{"ulasan": "Mantap 👍", "rating": "5", "tanggal": ""}])
        self.assertFalse(isi.startswith(b"\xef\xbb\xbf"))
        self.assertTrue(isi.startswith(b"ulasan,rating,tanggal\n"))
        self.assertNotIn(b"\r\n", isi)


class UjiPecahBerkas(unittest.TestCase):
    """Berkas dipecah agar setiap bagian lolos batas 5.000 baris dan 5 MB."""

    def baris(self, jumlah, teks="ulasan"):
        """Membuat [jumlah] baris unggahan yang teksnya sama."""
        return [{"ulasan": teks, "rating": "", "tanggal": ""} for _ in range(jumlah)]

    def test_tepat_batas_baris_tidak_dipecah(self):
        self.assertEqual([len(b) for b in pecah_berkas(self.baris(BATAS_BARIS))], [BATAS_BARIS])

    def test_lebih_satu_baris_menjadi_dua_bagian(self):
        self.assertEqual(
            [len(b) for b in pecah_berkas(self.baris(BATAS_BARIS + 1))],
            [BATAS_BARIS, 1],
        )

    def test_setiap_bagian_tidak_lebih_dari_5_mb(self):
        # 3.000 ulasan berukuran 2.000 byte kira-kira 6 MB, masih di bawah 5.000 baris.
        bagian = pecah_berkas(self.baris(3000, teks="a" * 2000))
        self.assertGreater(len(bagian), 1)
        for isi in bagian:
            self.assertLessEqual(len(susun_csv(isi)), BATAS_BYTE)
        self.assertEqual(sum(len(b) for b in bagian), 3000)

    def test_tanpa_baris_tidak_ada_berkas(self):
        self.assertEqual(pecah_berkas([]), [])


if __name__ == "__main__":
    unittest.main()
