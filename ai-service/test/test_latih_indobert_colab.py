# Pengujian bagian skrip Colab yang TIDAK membutuhkan torch
# (ai-service/indobert/latih_indobert_colab.py).
#
# Pelatihan, tokenisasi, dan prediksi membutuhkan torch dan transformers,
# yang tidak dipasang di laptop. Bagian itu TIDAK diuji di sini dan belum
# pernah dijalankan lokal; jalankan --uji-asap di Colab untuk memeriksanya.
# Yang diuji di sini: berkas bisa diimpor tanpa torch, urutan run, pembacaan
# paket beserta pemeriksaan manifest, dan pengemasan hasil. Sejak laporan 023
# juga: subset acak berstratifikasi untuk uji asap, jumlah baris latih penuh,
# langkah 0 yang dihitung ulang jika teksnya berbeda, isi log per epoch
# (termasuk baris per detik), pemeriksaan bobot hasil unduhan dan model
# tersimpan, serta bobot fase 2 yang selalu disimpan.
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

    def test_fase2_tidak_punya_pilihan_tanpa_model(self):
        # Bobot ketiga benih fase 2 selalu disimpan (laporan 023).
        with self.assertRaises(SystemExit), contextlib.redirect_stderr(io.StringIO()):
            colab.buat_parser().parse_args(["fase2", "--paket", "p", "--keluaran", "k", "--tanpa-model"])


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

    def test_batasi_mengambil_subset_berstratifikasi_bukan_baris_awal(self):
        # latih.csv karangan tersusun 20 positif, 20 negatif, lalu 20 netral, seperti berkas asli yang berkelompok.
        semua = colab.muat_data(self.paket, 1)
        data = colab.muat_data(self.paket, 1, batasi=6)
        for nama in ("latih", "validasi"):
            self.assertEqual(sorted(data[nama]["label"]), ["negatif"] * 2 + ["netral"] * 2 + ["positif"] * 2)
            nomor = alat.subset_berstrata(semua[nama]["label"], 6, alat.BENIH)
            self.assertNotEqual(nomor, list(range(6)))
            self.assertEqual(data[nama]["teks"], [semua[nama]["teks"][i] for i in nomor])
            self.assertEqual(data[nama]["y"], [alat.LABEL.index(lb) for lb in data[nama]["label"]])
        self.assertEqual(data["subset"], {"cara": "acak berstratifikasi", "benih": alat.BENIH, "jumlah": 6})
        self.assertIsNone(semua["subset"])

    def test_tanpa_batasi_jumlah_latih_harus_sama_dengan_manifest(self):
        manifest = alat.baca_json(self.paket / "manifest_fase1.json")
        self.assertEqual(manifest["jumlah_baris"]["data/latih.csv"], 60)
        manifest["jumlah_baris"]["data/latih.csv"] = 59
        alat.tulis_json(self.paket / "manifest_fase1.json", manifest)
        with self.assertRaisesRegex(ValueError, "jumlah"):
            colab.muat_data(self.paket, 1)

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

    def test_fase2_uji_asap_mengambil_teks_acak_berbenih(self):
        alat.tulis_json(self.keluaran / "pilihan_fase1.json", {"model": "indobert-base-p1"})
        with zipfile.ZipFile(kemas_fase2(self.data, self.keluaran)) as z:
            z.extractall(self.paket)
        semua = colab.muat_data(self.paket, 2)["set_prediksi"]["uji"]
        sebagian = colab.muat_data(self.paket, 2, batasi=5)["set_prediksi"]["uji"]
        self.assertEqual(sebagian, [semua[i] for i in alat.subset_acak(len(semua), 5, alat.BENIH)])
        self.assertNotEqual(sebagian, semua[:5])


class UjiLangkahNol(unittest.TestCase):
    """Panjang token maksimum disimpan beserta sidik teks latih, dan dihitung ulang jika teksnya berbeda."""

    def setUp(self):
        self.jalur = Path(tempfile.mkdtemp()) / "fase1" / "langkah0_indobert-base-p1.json"
        self.teks = ["satu dua", "tiga", "empat lima enam"]
        self.dipanggil = 0

    def _hitung(self):
        """Pengganti langkah_nol (yang butuh tokenizer): mencatat bahwa ia dipanggil."""
        self.dipanggil += 1
        return {"panjang_maks": 64, "jumlah": len(self.teks)}

    def test_dihitung_lalu_dibaca_dari_berkas(self):
        info, baru = colab.siapkan_langkah0(self.jalur, self.teks, self._hitung)
        self.assertTrue(baru)
        self.assertEqual(info["sidik_teks_latih"], alat.sidik_teks(self.teks))
        info2, baru2 = colab.siapkan_langkah0(self.jalur, self.teks, self._hitung)
        self.assertFalse(baru2)
        self.assertEqual((info2, self.dipanggil), (info, 1))

    def test_berkas_uji_asap_atau_versi_lama_dihitung_ulang(self):
        alat.tulis_json(self.jalur, {"panjang_maks": 96, "jumlah": 64})
        info, baru = colab.siapkan_langkah0(self.jalur, self.teks, self._hitung)
        self.assertTrue(baru)
        self.assertEqual(info["panjang_maks"], 64)
        self.assertEqual(alat.baca_json(self.jalur)["jumlah"], 3)

    def test_jumlah_hasil_harus_sama_dengan_teks(self):
        with self.assertRaisesRegex(ValueError, "jumlah"):
            colab.siapkan_langkah0(self.jalur, self.teks, lambda: {"panjang_maks": 64, "jumlah": 2})


class UjiPesanLog(unittest.TestCase):
    """Log hanya berisi angka dan nama, termasuk kecepatan dalam baris per detik."""

    def test_pesan_epoch_memuat_baris_per_detik(self):
        catatan = {
            "epoch": 2, "loss_rata": 0.51234, "macro_f1_validasi": 0.7812,
            "detik_latih": 400.4, "baris_per_detik_latih": 41.59, "detik_validasi": 10.0, "baris_per_detik_validasi": 208.1,
        }
        pesan = colab.pesan_epoch("indobert-base-p1_lr2e-05_b32_s17", catatan, 4)
        self.assertEqual(
            pesan,
            "indobert-base-p1_lr2e-05_b32_s17 epoch 2/4: loss 0.5123, macro-F1 validasi 0.7812, "
            "latih 400 detik (41.6 baris/detik), validasi 10 detik (208.1 baris/detik)",
        )

    def test_pesan_data_memuat_sebaran_label_tanpa_teks(self):
        data = {
            "latih": {"label": ["negatif", "positif", "negatif"], "teks": ["RAHASIA"] * 3},
            "validasi": {"label": ["netral"], "teks": ["RAHASIA"]},
            "subset": {"cara": "acak berstratifikasi", "benih": 17, "jumlah": 3},
        }
        pesan = colab.pesan_data(data)
        self.assertEqual(
            pesan,
            "latih 3 baris (negatif 2, netral 0, positif 1), validasi 1 baris (negatif 0, netral 1, positif 0), "
            "subset acak berstratifikasi benih 17",
        )
        self.assertNotIn("RAHASIA", pesan)
        self.assertNotIn("subset", colab.pesan_data({**data, "subset": None}))


class UjiBerkasModel(unittest.TestCase):
    """Bobot awal harus pytorch_model.bin dari revisi terkunci; model tersimpan harus berlabel tiga kelas."""

    def setUp(self):
        self.folder = Path(tempfile.mkdtemp())

    def test_unduhan_yang_cocok_dicatat_dengan_sha256(self):
        (self.folder / "pytorch_model.bin").write_bytes(b"bobot")
        spek = {"repo": "contoh/model", "revisi": "a" * 40, "byte_bobot": 5, "sha256_bobot": alat.sha256_berkas(self.folder / "pytorch_model.bin")}
        info = colab.periksa_unduhan(self.folder, spek)
        self.assertEqual(info, {"repo": "contoh/model", "revisi": "a" * 40, "berkas": "pytorch_model.bin", "byte": 5, "sha256": spek["sha256_bobot"]})

    def test_unduhan_berbeda_atau_berisi_safetensors_ditolak(self):
        (self.folder / "pytorch_model.bin").write_bytes(b"bobot")
        spek = {"repo": "contoh/model", "revisi": "a" * 40, "byte_bobot": 5, "sha256_bobot": "0" * 64}
        with self.assertRaisesRegex(ValueError, "SHA-256"):
            colab.periksa_unduhan(self.folder, spek)
        (self.folder / "pytorch_model.bin").unlink()
        (self.folder / "model.safetensors").write_bytes(b"lain")
        with self.assertRaisesRegex(ValueError, "safetensors"):
            colab.periksa_unduhan(self.folder, spek)

    def test_model_tersimpan_diperiksa_labelnya_dan_dicatat_sha256(self):
        isi = {"id2label": {"0": "negatif", "1": "netral", "2": "positif"}, "label2id": {"negatif": 0, "netral": 1, "positif": 2}}
        alat.tulis_json(self.folder / "config.json", isi)
        (self.folder / "model.safetensors").write_bytes(b"bobot baru")
        catatan = colab.periksa_model_tersimpan(self.folder)
        self.assertEqual(set(catatan["sha256"]), {"config.json", "model.safetensors"})
        self.assertEqual(catatan["folder"], "model/")

        alat.tulis_json(self.folder / "config.json", {**isi, "_num_labels": 5})
        with self.assertRaisesRegex(ValueError, "_num_labels"):
            colab.periksa_model_tersimpan(self.folder)


class UjiRunSelesai(unittest.TestCase):
    """Run yang sudah selesai dilewati hanya jika dikerjakan dengan kode yang sama dengan kode sekarang."""

    def setUp(self):
        self.run = Path(tempfile.mkdtemp()) / "indobert-base-p1_lr2e-05_b32_s17"
        self.run.mkdir()

    def _selesai(self, sidik):
        """Menulis metadata.json dan selesai.json palsu dengan sidik kode [sidik]."""
        alat.tulis_json(self.run / "metadata.json", {"id_run": self.run.name, "sha256_kode": sidik})
        alat.tulis_json(self.run / "selesai.json", {"id_run": self.run.name})

    def test_belum_selesai(self):
        self.assertFalse(colab.run_sudah_selesai(self.run, colab.sidik_kode()))
        alat.tulis_json(self.run / "metadata.json", {"id_run": self.run.name, "sha256_kode": colab.sidik_kode()})
        self.assertFalse(colab.run_sudah_selesai(self.run, colab.sidik_kode()))

    def test_selesai_dengan_kode_sama_dilewati(self):
        self._selesai(colab.sidik_kode())
        self.assertTrue(colab.run_sudah_selesai(self.run, colab.sidik_kode()))

    def test_selesai_dengan_kode_lama_menghentikan_proses(self):
        # Misalnya run uji asap dari paket laporan 022 yang masih ada di Drive.
        self._selesai({"kode/alat_indobert.py": "0" * 64})
        with self.assertRaisesRegex(ValueError, "kode yang berbeda"):
            colab.run_sudah_selesai(self.run, colab.sidik_kode())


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
