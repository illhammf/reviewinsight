# Pengujian penyimpanan prediksi per sampel model baseline yang dibekukan
# (ai-service/indobert/simpan_prediksi_baseline.py).
#
# Yang dipastikan: pembukaan ulang data uji tercatat dengan alasannya, hanya
# boleh sekali, model yang berubah ditolak, dan prediksi yang disimpan
# menghasilkan matriks yang sama dengan hasil evaluasi baseline sebelumnya.
#
# Jalankan dari folder root project:
#   ai-service/.venv/bin/python -m unittest discover -s ai-service/test

import json
import sys
import tempfile
import unittest
from pathlib import Path

FOLDER_AI = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(FOLDER_AI))
sys.path.insert(0, str(FOLDER_AI / "indobert"))

import alat_indobert as alat
from data_karangan import buat_folder_data
from evaluasi_baseline import UjiSudahDibuka, jalankan as evaluasi
from latih_baseline import jalankan as latih
from simpan_prediksi_baseline import ALASAN, jalankan as simpan

GRID_KECIL = {"fitur": ["kata_1"], "min_df": [1], "C": [1]}


class UjiSimpanPrediksiBaseline(unittest.TestCase):
    """Prediksi baseline per sampel disimpan sekali, dari model yang tidak berubah."""

    def setUp(self):
        self.folder = Path(tempfile.mkdtemp())
        self.data = buat_folder_data(self.folder / "siap")
        self.keluaran = self.folder / "keluaran"
        latih(self.data, self.keluaran, grid=GRID_KECIL, ulangan_bootstrap=10)
        evaluasi(self.data, self.keluaran, ulangan_bootstrap=10)

    def test_menyimpan_semua_set_dan_mencatat_pembukaan_kedua(self):
        hasil = simpan(self.data, self.keluaran)
        tujuan = self.keluaran / "prediksi_baseline"
        for nama in ["validasi", "uji", "lintas_contoh"]:
            peluang = alat.baca_prediksi(tujuan / f"prediksi_{nama}.csv")
            self.assertEqual(len(peluang), hasil["jumlah"][nama])
        dibuka = json.loads((self.keluaran / "uji_sudah_dibuka.json").read_text(encoding="utf-8"))["dibuka"]
        self.assertEqual(len(dibuka), 2)
        self.assertEqual(dibuka[1]["alasan"], ALASAN)
        self.assertEqual(dibuka[1]["sidik_model"], dibuka[0]["sidik_model"])
        self.assertTrue(all(hasil["verifikasi"].values()))
        self.assertEqual(alat.baca_json(tujuan / "ringkasan.json")["pembukaan_ke"], 2)

    def test_tidak_ada_teks_atau_label_di_berkas_prediksi(self):
        simpan(self.data, self.keluaran)
        isi = (self.keluaran / "prediksi_baseline" / "prediksi_uji.csv").read_text(encoding="utf-8")
        self.assertNotIn("positif,", isi.split("\n", 1)[1])
        self.assertNotIn("aplikasi", isi)

    def test_hanya_sekali(self):
        simpan(self.data, self.keluaran)
        with self.assertRaises(FileExistsError):
            simpan(self.data, self.keluaran)

    def test_alasan_yang_sama_tidak_bisa_dipakai_lagi_walau_folder_hilang(self):
        simpan(self.data, self.keluaran, tujuan=self.keluaran / "pertama")
        with self.assertRaises(UjiSudahDibuka):
            simpan(self.data, self.keluaran, tujuan=self.keluaran / "kedua")

    def test_model_yang_berubah_ditolak_sebelum_uji_dibuka(self):
        with open(self.keluaran / "model_baseline.joblib", "ab") as f:
            f.write(b"0")
        with self.assertRaises(ValueError):
            simpan(self.data, self.keluaran)
        dibuka = json.loads((self.keluaran / "uji_sudah_dibuka.json").read_text(encoding="utf-8"))["dibuka"]
        self.assertEqual(len(dibuka), 1)

    def test_belum_pernah_dievaluasi_ditolak(self):
        (self.keluaran / "uji_sudah_dibuka.json").unlink()
        with self.assertRaises(FileNotFoundError):
            simpan(self.data, self.keluaran)


if __name__ == "__main__":
    unittest.main()
