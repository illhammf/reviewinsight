# Pengujian syarat awal pengukuran kecepatan CPU (ai-service/indobert/ukur_kecepatan_cpu.py).
#
# Pengukurannya sendiri membutuhkan torch dan transformers, yang tidak
# dipasang di laptop, jadi TIDAK diuji di sini dan belum pernah dijalankan.
# Yang diuji: pengukuran ditolak jika IndoBERT belum atau tidak lolos aturan
# validasi, jika pengulangan kurang dari 3, jika folder model tidak ada, atau
# jika config.json model tidak memakai tiga label bernama (laporan 023).
# Semua penolakan itu terjadi sebelum torch diimpor.
#
# Jalankan dari folder root project:
#   ai-service/.venv/bin/python -m unittest discover -s ai-service/test

import sys
import tempfile
import unittest
from pathlib import Path

FOLDER_AI = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(FOLDER_AI))
sys.path.insert(0, str(FOLDER_AI / "indobert"))

import alat_indobert as alat
from data_karangan import buat_folder_data
from ukur_kecepatan_cpu import jalankan


class UjiSyaratPengukuran(unittest.TestCase):
    """Pengukuran CPU hanya dilakukan setelah IndoBERT lolos aturan validasi."""

    def setUp(self):
        self.folder = Path(tempfile.mkdtemp())
        self.data = buat_folder_data(self.folder / "siap")
        self.keluaran = self.folder / "keluaran"
        self.model = self.folder / "model"
        self.model.mkdir()
        alat.tulis_json(self.model / "config.json", {"id2label": {"0": "negatif", "1": "netral", "2": "positif"}, "label2id": alat.PETA_LABEL_ID})
        alat.tulis_json(self.keluaran / "pilihan_fase1.json", {"panjang_maks": 96})

    def _keputusan(self, lolos: bool):
        """Menulis keputusan_validasi.json palsu dengan status lolos tertentu."""
        alat.tulis_json(self.keluaran / "keputusan_validasi.json", {"syarat": {"validasi": {"lolos": lolos}}})

    def test_tanpa_keputusan_ditolak(self):
        with self.assertRaises(FileNotFoundError):
            jalankan(self.model, self.data, self.keluaran)

    def test_tidak_lolos_validasi_ditolak(self):
        self._keputusan(False)
        with self.assertRaisesRegex(ValueError, "tidak lolos"):
            jalankan(self.model, self.data, self.keluaran)

    def test_pengulangan_kurang_dari_tiga_ditolak(self):
        self._keputusan(True)
        with self.assertRaisesRegex(ValueError, "3"):
            jalankan(self.model, self.data, self.keluaran, ulangan=2)

    def test_folder_model_tanpa_config_ditolak(self):
        self._keputusan(True)
        (self.model / "config.json").unlink()
        with self.assertRaises(FileNotFoundError):
            jalankan(self.model, self.data, self.keluaran)

    def test_model_dengan_label_bawaan_ditolak(self):
        self._keputusan(True)
        alat.tulis_json(self.model / "config.json", {"id2label": {str(i): f"LABEL_{i}" for i in range(5)}, "label2id": {}})
        with self.assertRaisesRegex(ValueError, "label"):
            jalankan(self.model, self.data, self.keluaran)
        self.assertNotIn("torch", sys.modules)

    def test_baris_latih_kurang_dari_yang_diminta_ditolak(self):
        # Data karangan hanya 60 baris latih, kurang dari 5.000.
        self._keputusan(True)
        with self.assertRaisesRegex(ValueError, "5000"):
            jalankan(self.model, self.data, self.keluaran)
        self.assertNotIn("torch", sys.modules)


if __name__ == "__main__":
    unittest.main()
