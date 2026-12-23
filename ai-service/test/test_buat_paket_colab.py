# Pengujian pembuat paket data untuk Colab (ai-service/indobert/buat_paket_colab.py).
#
# Yang dipastikan: paket fase 1 hanya berisi latih dan validasi; paket fase 2
# hanya bisa dibuat setelah konfigurasi dipilih, dan berisi teks uji serta
# lintas domain TANPA label; manifest SHA-256 cocok dengan isi paket.
#
# Jalankan dari folder root project:
#   ai-service/.venv/bin/python -m unittest discover -s ai-service/test

import csv
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

FOLDER_AI = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(FOLDER_AI))
sys.path.insert(0, str(FOLDER_AI / "indobert"))

import alat_indobert as alat
from buat_paket_colab import kemas_fase1, kemas_fase2
from data_karangan import buat_folder_data
from prapemrosesan import sha256_berkas


def _buka(jalur_zip: Path) -> Path:
    """Mengekstrak zip ke folder sementara, seperti yang dilakukan di Colab."""
    folder = Path(tempfile.mkdtemp())
    with zipfile.ZipFile(jalur_zip) as z:
        z.extractall(folder)
    return folder


class UjiPaketFase1(unittest.TestCase):
    """Paket fase 1 berisi latih, validasi, kode, dan manifest; tidak ada data uji."""

    def setUp(self):
        self.folder = Path(tempfile.mkdtemp())
        self.data = buat_folder_data(self.folder / "siap")
        self.keluaran = self.folder / "keluaran"
        self.zip = kemas_fase1(self.data, self.keluaran)

    def test_isi_paket(self):
        with zipfile.ZipFile(self.zip) as z:
            nama = set(z.namelist())
        self.assertEqual(
            nama,
            {
                "data/latih.csv",
                "data/validasi.csv",
                "kode/latih_indobert_colab.py",
                "kode/alat_indobert.py",
                "kode/metrik.py",
                "kode/prapemrosesan.py",
                "manifest_fase1.json",
            },
        )

    def test_manifest_cocok_setelah_diekstrak(self):
        folder = _buka(self.zip)
        manifest = alat.baca_json(folder / "manifest_fase1.json")
        self.assertEqual(alat.periksa_manifest(folder, manifest["data"]), [])
        self.assertEqual(alat.periksa_manifest(folder, manifest["kode"]), [])
        self.assertEqual(manifest["jumlah_baris"], {"data/latih.csv": 60, "data/validasi.csv": 18})
        self.assertEqual(manifest["data"]["data/latih.csv"], sha256_berkas(self.data / "latih.csv"))


class UjiPaketFase2(unittest.TestCase):
    """Paket fase 2 berisi teks uji dan lintas domain tanpa label, dan butuh pilihan fase 1."""

    def setUp(self):
        self.folder = Path(tempfile.mkdtemp())
        self.data = buat_folder_data(self.folder / "siap")
        self.keluaran = self.folder / "keluaran"

    def test_ditolak_sebelum_konfigurasi_dipilih(self):
        with self.assertRaises(FileNotFoundError):
            kemas_fase2(self.data, self.keluaran)

    def test_teks_tanpa_label_dan_manifest_cocok(self):
        alat.tulis_json(self.keluaran / "pilihan_fase1.json", {"model": "indobert-base-p1"})
        folder = _buka(kemas_fase2(self.data, self.keluaran))
        manifest = alat.baca_json(folder / "manifest_fase2.json")
        self.assertEqual(alat.periksa_manifest(folder, manifest["data"]), [])
        self.assertEqual(alat.periksa_manifest(folder, manifest["kode"]), [])
        self.assertIn("pilihan_fase1.json", manifest["data"])
        self.assertEqual(manifest["set_prediksi"], {"uji": "data/uji_teks.csv", "lintas_contoh": "data/lintas_contoh_teks.csv"})
        self.assertEqual(manifest["sumber"]["uji"], sha256_berkas(self.data / "uji.csv"))

        with open(folder / "data" / "uji_teks.csv", encoding="utf-8", newline="") as f:
            baris = list(csv.reader(f))
        self.assertEqual(baris[0], ["nomor", "teks"])
        teks_asli = alat.baca_kolom(self.data / "uji.csv", ["teks"])["teks"]
        self.assertEqual([b[1] for b in baris[1:]], teks_asli)
        self.assertEqual([b[0] for b in baris[1:]], [str(i) for i in range(1, len(teks_asli) + 1)])
        self.assertFalse((folder / "data" / "uji.csv").exists())
        self.assertFalse((folder / "data" / "latih.csv").exists())


if __name__ == "__main__":
    unittest.main()
