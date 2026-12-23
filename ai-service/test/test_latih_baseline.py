# Pengujian pelatihan baseline: aturan pemilihan model, aturan memilih lengan
# prapemrosesan, dan jalannya pelatihan pada data karangan kecil.
#
# Jalankan dari folder root project:
#   ai-service/.venv/bin/python -m unittest discover -s ai-service/test

import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import joblib

from data_karangan import buat_folder_data
from latih_baseline import jalankan, pilih_terbaik, putuskan_lengan
from metrik import LABEL

GRID_KECIL = {"fitur": ["kata_1"], "min_df": [1], "C": [0.3, 3]}


class UjiPilihTerbaik(unittest.TestCase):
    """Skor tertinggi dipilih; jika selisihnya kurang dari 0,001, yang lebih sederhana."""

    def test_seri_dipilih_yang_lebih_sederhana(self):
        hasil = [
            {"fitur": "karakter_2_5", "min_df": 1, "C": 1, "macro_f1": 0.8000},
            {"fitur": "kata_1", "min_df": 2, "C": 3, "macro_f1": 0.7995},
            {"fitur": "kata_1", "min_df": 2, "C": 0.3, "macro_f1": 0.7992},
            {"fitur": "kata_1", "min_df": 1, "C": 0.1, "macro_f1": 0.7000},
        ]
        terpilih = pilih_terbaik(hasil)
        self.assertEqual((terpilih["fitur"], terpilih["min_df"], terpilih["C"]), ("kata_1", 2, 0.3))

    def test_selisih_besar_dipilih_yang_tertinggi(self):
        hasil = [
            {"fitur": "kata_1", "min_df": 2, "C": 0.1, "macro_f1": 0.70},
            {"fitur": "karakter_2_5", "min_df": 1, "C": 10, "macro_f1": 0.75},
        ]
        self.assertEqual(pilih_terbaik(hasil)["fitur"], "karakter_2_5")


class UjiPutuskanLengan(unittest.TestCase):
    """Kamus dipakai hanya jika interval selisihnya seluruhnya di atas nol."""

    def test_interval_melewati_nol_memilih_tanpa_kamus(self):
        self.assertEqual(putuskan_lengan({"selisih": 0.005, "bawah": -0.01, "atas": 0.02})[0], "A")

    def test_interval_di_atas_nol_memilih_dengan_kamus(self):
        self.assertEqual(putuskan_lengan({"selisih": 0.01, "bawah": 0.001, "atas": 0.02})[0], "B")

    def test_interval_di_bawah_nol_memilih_tanpa_kamus(self):
        self.assertEqual(putuskan_lengan({"selisih": -0.01, "bawah": -0.02, "atas": -0.001})[0], "A")


class UjiJalankanPelatihan(unittest.TestCase):
    """Pelatihan hanya memakai latih dan validasi, lalu menyimpan model dan hasil pencarian."""

    def setUp(self):
        self.folder = Path(tempfile.mkdtemp())
        # Tanpa uji.csv: pelatihan tidak boleh membutuhkannya.
        self.data = buat_folder_data(self.folder / "siap", dengan_uji=False)
        self.keluaran = self.folder / "keluaran"
        self.ringkasan = jalankan(self.data, self.keluaran, grid=GRID_KECIL, ulangan_bootstrap=50)

    def test_kedua_lengan_dicoba_dengan_grid_yang_sama(self):
        pencarian = json.loads((self.keluaran / "pencarian_validasi.json").read_text(encoding="utf-8"))
        self.assertEqual(set(pencarian["lengan"]), {"A", "B"})
        for lengan in pencarian["lengan"].values():
            self.assertEqual(len(lengan["hasil"]), 2)
        self.assertIn(pencarian["keputusan"]["lengan"], {"A", "B"})
        self.assertIn("macro_f1", pencarian["pembanding_most_frequent"])
        self.assertEqual(pencarian["kebocoran"], {"A": {"validasi": 0}, "B": {"validasi": 0}})

    def test_model_tersimpan_dan_bisa_menebak(self):
        paket = joblib.load(self.keluaran / "model_baseline.joblib")
        self.assertIn(paket["lengan"], {"A", "B"})
        self.assertEqual(sorted(paket["kelas"]), sorted(LABEL))
        tebakan = paket["pipeline"].predict(["fitur bagus mantap"])
        self.assertIn(tebakan[0], LABEL)

    def test_kamus_yang_berubah_ditolak(self):
        (self.data / "kamus.tsv").write_text("informal\tformal\ngk\ttidak\n", encoding="utf-8")
        with self.assertRaisesRegex(ValueError, "SHA-256"):
            jalankan(self.data, self.folder / "lain", grid=GRID_KECIL, ulangan_bootstrap=10)


if __name__ == "__main__":
    unittest.main()
