# Pengujian bagian skrip Colab yang TIDAK membutuhkan torch
# (ai-service/indobert/latih_indobert_colab.py).
#
# Pelatihan, tokenisasi, dan prediksi membutuhkan torch dan transformers,
# yang tidak dipasang di laptop. Bagian itu TIDAK diuji di sini dan belum
# pernah dijalankan lokal; jalankan --uji-asap di Colab untuk memeriksanya.
# Yang diuji di sini: berkas bisa diimpor tanpa torch, urutan run, pembacaan
# paket beserta pemeriksaan manifest, dan pengemasan hasil.
#
# Jalankan dari folder root project:
#   ai-service/.venv/bin/python -m unittest discover -s ai-service/test

import contextlib
import io
import shutil
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

FOLDER_AI = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(FOLDER_AI))
sys.path.insert(0, str(FOLDER_AI / "indobert"))

import alat_indobert as alat
import latih_indobert_colab as colab
from buat_paket_colab import kemas_fase1, kemas_fase2
from data_karangan import buat_folder_data


class UjiTanpaTorch(unittest.TestCase):
    """Berkas Colab bisa diimpor di laptop tanpa torch dan transformers."""

    def test_impor_tidak_memuat_torch(self):
        self.assertNotIn("torch", sys.modules)
        self.assertNotIn("transformers", sys.modules)


class UjiRencana(unittest.TestCase):
    """Urutan dan isi run fase 1 dan fase 2."""

    def test_indobert_base_p1_selalu_lebih_dulu(self):
        rencana = colab.rencana_fase1(["indolem-base-uncased", "indobert-base-p1"], [2e-5, 3e-5], 32)
        self.assertEqual([r["model"] for r in rencana], ["indobert-base-p1"] * 2 + ["indolem-base-uncased"] * 2)
        self.assertEqual(rencana[0]["id_run"], "indobert-base-p1_lr2e-05_b32_s17")
        self.assertTrue(all(r["benih"] == 17 and r["fase"] == 1 and r["epoch_maks"] == 4 for r in rencana))

    def test_bawaan_sembilan_run(self):
        argumen = colab.buat_parser().parse_args(["fase1", "--paket", "p", "--keluaran", "k"])
        self.assertEqual(len(colab.rencana_fase1(argumen.model, argumen.laju, argumen.batch)), 9)

    def test_fase2_tiga_benih_dengan_panjang_dari_pilihan(self):
        pilihan = {"model": "indobert-lite-base-p1", "laju": 3e-5, "batch": 32, "epoch_maks": 4, "panjang_maks": 96}
        argumen = colab.buat_parser().parse_args(["fase2", "--paket", "p", "--keluaran", "k"])
        rencana = colab.rencana_fase2(pilihan, argumen.benih)
        self.assertEqual([r["benih"] for r in rencana], [17, 18, 19])
        self.assertTrue(all(r["panjang_maks"] == 96 and r["fase"] == 2 for r in rencana))
        self.assertEqual(rencana[2]["id_run"], "indobert-lite-base-p1_lr3e-05_b32_s19")

    def test_model_tidak_dikenal_ditolak_argumen(self):
        with self.assertRaises(SystemExit), contextlib.redirect_stderr(io.StringIO()):
            colab.buat_parser().parse_args(["fase1", "--paket", "p", "--keluaran", "k", "--model", "bert-lain"])


class UjiMuatData(unittest.TestCase):
    """Data dibaca dari paket hanya jika SHA-256-nya cocok dengan manifest."""

    def setUp(self):
        self.folder = Path(tempfile.mkdtemp())
        self.data = buat_folder_data(self.folder / "siap")
        self.keluaran = self.folder / "keluaran"
        self.paket = self.folder / "paket"
        with zipfile.ZipFile(kemas_fase1(self.data, self.keluaran)) as z:
            z.extractall(self.paket)

    def test_fase1_membaca_latih_dan_validasi(self):
        data = colab.muat_data(self.paket, 1)
        self.assertEqual(len(data["latih"]["teks"]), 60)
        self.assertEqual(len(data["validasi"]["y"]), 18)
        self.assertEqual(data["latih"]["y"][0], alat.LABEL.index(data["latih"]["label"][0]))
        self.assertNotIn("set_prediksi", data)

    def test_batasi_untuk_uji_asap(self):
        data = colab.muat_data(self.paket, 1, batasi=5)
        self.assertEqual(len(data["latih"]["teks"]), 5)
        self.assertEqual(len(data["validasi"]["label"]), 5)

    def test_data_yang_berubah_ditolak(self):
        with open(self.paket / "data" / "latih.csv", "a", encoding="utf-8") as f:
            f.write("tambahan,positif\n")
        with self.assertRaises(ValueError):
            colab.muat_data(self.paket, 1)

    def test_kode_yang_berbeda_ditolak(self):
        manifest = alat.baca_json(self.paket / "manifest_fase1.json")
        manifest["kode"]["kode/metrik.py"] = "0" * 64
        alat.tulis_json(self.paket / "manifest_fase1.json", manifest)
        with self.assertRaises(ValueError):
            colab.muat_data(self.paket, 1)

    def test_fase2_membaca_teks_uji_dan_pilihan(self):
        alat.tulis_json(self.keluaran / "pilihan_fase1.json", {"model": "indobert-base-p1"})
        with zipfile.ZipFile(kemas_fase2(self.data, self.keluaran)) as z:
            z.extractall(self.paket)
        data = colab.muat_data(self.paket, 2)
        self.assertEqual(set(data["set_prediksi"]), {"uji", "lintas_contoh"})
        self.assertEqual(len(data["set_prediksi"]["uji"]), 18)
        self.assertEqual(data["pilihan"], {"model": "indobert-base-p1"})
        self.assertIn("uji", data["sha256_sumber"])

    def test_fase2_tanpa_paket_fase2_ditolak(self):
        with self.assertRaises(FileNotFoundError):
            colab.muat_data(self.paket, 2)


class UjiKemasHasil(unittest.TestCase):
    """Zip hasil memuat prediksi, metadata, dan log, tetapi tidak memuat bobot model."""

    def test_folder_model_tidak_ikut(self):
        akar = Path(tempfile.mkdtemp())
        run = akar / "fase2" / "indobert-base-p1_lr2e-05_b32_s17"
        (run / "model").mkdir(parents=True)
        (run / "model" / "model.safetensors").write_bytes(b"bobot")
        alat.tulis_prediksi(run / "prediksi_uji.csv", [[0.2, 0.3, 0.5]])
        alat.tulis_json(run / "metadata.json", {"id_run": run.name})
        (akar / "log.txt").write_text("log\n", encoding="utf-8")
        (akar / "lingkungan.json").write_text("{}\n", encoding="utf-8")

        with zipfile.ZipFile(colab.kemas_hasil(akar, 2)) as z:
            nama = set(z.namelist())
        self.assertEqual(
            nama,
            {
                f"fase2/{run.name}/prediksi_uji.csv",
                f"fase2/{run.name}/metadata.json",
                "log.txt",
                "lingkungan.json",
            },
        )
        shutil.rmtree(akar)


if __name__ == "__main__":
    unittest.main()
