# Pengujian syarat awal dan pemilihan masukan pengukuran kecepatan CPU
# (ai-service/indobert/ukur_kecepatan_cpu.py).
#
# Pengukurannya sendiri membutuhkan torch dan transformers di venv terpisah
# ai-service/.venv-indobert/, jadi TIDAK diuji di sini. Yang diuji, tanpa torch:
# - pengukuran ditolak jika IndoBERT belum atau tidak lolos aturan validasi,
#   jika pengulangan kurang dari 3, jika folder model tidak ada, atau jika
#   config.json model tidak memakai tiga label bernama (laporan 023);
# - masukan dipilih acak berstratifikasi menurut label dengan benih
#   alat.BENIH, bukan baris awal latih.csv yang berkelompok menurut label
#   (laporan 025);
# - ringkasan masukan dan statistik panjang token tidak memuat teks.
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
from ukur_kecepatan_cpu import jalankan, periksa_syarat, pilih_masukan, statistik_panjang_token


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


class UjiPilihMasukan(unittest.TestCase):
    """Masukan pengukuran mewakili sebaran label data latih, bukan baris awal berkas."""

    def setUp(self):
        # Berkelompok menurut label seperti latih.csv: 60 negatif, lalu 30 netral, lalu 10 positif.
        self.label = ["negatif"] * 60 + ["netral"] * 30 + ["positif"] * 10
        self.teks = [f"teks karangan {i}" for i in range(len(self.label))]

    def test_sebaran_label_sebanding_dengan_data_latih(self):
        _, sebaran = pilih_masukan(self.teks, self.label, 50)
        self.assertEqual(sebaran, {"negatif": 30, "netral": 15, "positif": 5})

    def test_bukan_baris_awal_berkas(self):
        terpilih, _ = pilih_masukan(self.teks, self.label, 50)
        self.assertNotEqual(terpilih, self.teks[:50])

    def test_memakai_subset_berstrata_dengan_benih_alat(self):
        terpilih, _ = pilih_masukan(self.teks, self.label, 50)
        nomor = alat.subset_berstrata(self.label, 50, alat.BENIH)
        self.assertEqual(terpilih, [self.teks[i] for i in nomor])

    def test_hasil_selalu_sama(self):
        self.assertEqual(pilih_masukan(self.teks, self.label, 50), pilih_masukan(self.teks, self.label, 50))

    def test_baris_kurang_dari_yang_diminta_ditolak(self):
        with self.assertRaisesRegex(ValueError, "500"):
            pilih_masukan(self.teks, self.label, 500)

    def test_jumlah_teks_dan_label_berbeda_ditolak(self):
        with self.assertRaises(ValueError):
            pilih_masukan(self.teks[:-1], self.label, 50)


class UjiStatistikPanjangToken(unittest.TestCase):
    """Statistik panjang token memakai aturan langkah 0: persentil peringkat terdekat, terpotong jika lebih dari panjang maksimum."""

    def test_angka_statistik(self):
        hasil = statistik_panjang_token([3, 5, 7, 9, 100], 8)
        self.assertAlmostEqual(hasil["rata_rata"], 24.8)
        self.assertEqual(hasil["persentil"], {"p50": 7, "p90": 100, "p95": 100})
        self.assertAlmostEqual(hasil["persen_terpotong"], 40.0)
        self.assertEqual((hasil["maks"], hasil["panjang_maks"], hasil["jumlah"]), (100, 8, 5))

    def test_panjang_sama_dengan_batas_tidak_terpotong(self):
        self.assertEqual(statistik_panjang_token([96, 96], 96)["persen_terpotong"], 0.0)

    def test_daftar_kosong_ditolak(self):
        with self.assertRaises(ValueError):
            statistik_panjang_token([], 96)


class UjiRingkasanMasukan(unittest.TestCase):
    """periksa_syarat mengembalikan teks terpilih dan ringkasan masukan tanpa teks, sebelum torch diimpor."""

    def setUp(self):
        self.folder = Path(tempfile.mkdtemp())
        self.data = buat_folder_data(self.folder / "siap")
        self.keluaran = self.folder / "keluaran"
        self.model = self.folder / "model"
        self.model.mkdir()
        alat.tulis_json(self.model / "config.json", {"id2label": {"0": "negatif", "1": "netral", "2": "positif"}, "label2id": alat.PETA_LABEL_ID})
        alat.tulis_json(self.keluaran / "pilihan_fase1.json", {"panjang_maks": 96})
        alat.tulis_json(self.keluaran / "keputusan_validasi.json", {"syarat": {"validasi": {"lolos": True}}})

    def test_ringkasan_masukan(self):
        # Data karangan: 20 baris per label, berkelompok menurut label.
        _, teks, masukan = periksa_syarat(self.model, self.data, self.keluaran, 3, 30)
        self.assertEqual(len(teks), 30)
        self.assertEqual(masukan["sebaran_label"], {"negatif": 10, "netral": 10, "positif": 10})
        self.assertEqual((masukan["sumber"], masukan["benih"], masukan["jumlah"]), ("latih.csv", alat.BENIH, 30))
        self.assertIn("berstratifikasi", masukan["cara"])
        self.assertEqual(len(masukan["sha256_sumber"]), 64)
        self.assertNotIn("torch", sys.modules)

    def test_ringkasan_tidak_memuat_teks(self):
        _, teks, masukan = periksa_syarat(self.model, self.data, self.keluaran, 3, 30)
        isi = json.dumps(masukan, ensure_ascii=False)
        self.assertFalse([t for t in teks if t in isi])


if __name__ == "__main__":
    unittest.main()
