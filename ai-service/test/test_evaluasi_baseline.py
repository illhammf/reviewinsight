# Pengujian evaluasi baseline: data uji hanya bisa dibuka sekali, dan hasil
# uji serta lintas domain ditulis lengkap.
#
# Jalankan dari folder root project:
#   ai-service/.venv/bin/python -m unittest discover -s ai-service/test

import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from data_karangan import buat_folder_data
from evaluasi_baseline import UjiSudahDibuka, jalankan as evaluasi
from latih_baseline import jalankan as latih

GRID_KECIL = {"fitur": ["kata_1"], "min_df": [1], "C": [1]}


class UjiEvaluasi(unittest.TestCase):
    """Evaluasi memakai model hasil pelatihan dan mencatat setiap kali data uji dibuka."""

    def setUp(self):
        self.folder = Path(tempfile.mkdtemp())
        self.data = buat_folder_data(self.folder / "siap")
        self.keluaran = self.folder / "keluaran"
        latih(self.data, self.keluaran, grid=GRID_KECIL, ulangan_bootstrap=10)
        self.hasil = evaluasi(self.data, self.keluaran, ulangan_bootstrap=20)

    def penanda(self) -> dict:
        """Isi penanda bahwa data uji sudah dibuka."""
        return json.loads((self.keluaran / "uji_sudah_dibuka.json").read_text(encoding="utf-8"))

    def test_hasil_uji_dan_lintas_domain_ditulis(self):
        uji = json.loads((self.keluaran / "metrik_uji.json").read_text(encoding="utf-8"))
        self.assertIn("macro_f1", uji["model"])
        self.assertEqual(len(uji["model"]["interval_95_macro_f1"]), 2)
        self.assertIn("macro_f1", uji["pembanding_most_frequent"])
        lintas = json.loads((self.keluaran / "lintas_domain.json").read_text(encoding="utf-8"))
        contoh = lintas["contoh"]
        self.assertIn("persen_semua", contoh["model"]["netral"])
        self.assertIn("ketat", contoh["pembanding_most_frequent"])
        self.assertEqual(contoh["kebocoran_dengan_latih"], 0)

    def test_pembukaan_pertama_dicatat(self):
        catatan = self.penanda()["dibuka"]
        self.assertEqual(len(catatan), 1)
        self.assertEqual(catatan[0]["alasan"], "pembukaan pertama")

    def test_pembukaan_kedua_ditolak_tanpa_alasan(self):
        sebelum = (self.keluaran / "metrik_uji.json").read_text(encoding="utf-8")
        with self.assertRaises(UjiSudahDibuka):
            evaluasi(self.data, self.keluaran, ulangan_bootstrap=20)
        self.assertEqual((self.keluaran / "metrik_uji.json").read_text(encoding="utf-8"), sebelum)
        self.assertEqual(len(self.penanda()["dibuka"]), 1)

    def test_pembukaan_ulang_dengan_alasan_dicatat(self):
        evaluasi(self.data, self.keluaran, ulang_alasan="memperbaiki salah ketik", ulangan_bootstrap=20)
        catatan = self.penanda()["dibuka"]
        self.assertEqual(len(catatan), 2)
        self.assertEqual(catatan[1]["alasan"], "memperbaiki salah ketik")


if __name__ == "__main__":
    unittest.main()
