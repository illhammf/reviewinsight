# Pengujian evaluasi IndoBERT di laptop (ai-service/indobert/evaluasi_indobert.py).
#
# Hasil Colab di sini adalah berkas PALSU buatan pengujian: prediksi yang
# sengaja dibuat benar atau salah pada baris tertentu. Yang diuji:
# - pilih: konfigurasi dipilih dari validasi saja, aturan seri, dan semua
#   pemeriksaan (run lengkap, skor Colab cocok, data sama, panjang token
#   dihitung dari seluruh data latih);
# - putuskan: benih median dan aturan keputusan (selisih >= 0,02 DAN batas
#   bawah bootstrap > 0) yang ditulis sebelum ada hasil, memakai skor
#   validasi tiga run fase 2 (bukan fase 1), dan bobot ketiga benih tersimpan;
# - uji: hanya setelah keputusan validasi ada, hanya sekali, juga jika
#   IndoBERT tidak lolos.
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
import evaluasi_indobert as ev
from data_karangan import buat_folder_data, buat_pasangan, tulis_csv
from evaluasi_baseline import UjiSudahDibuka
from metrik import LABEL, macro_f1
from prapemrosesan import sha256_berkas


def _tebakan_dengan_salah(benar: list, nomor_salah) -> list:
    """Tebakan yang sama dengan [benar], kecuali di [nomor_salah] diganti label lain."""
    salah = set(nomor_salah)
    return [LABEL[(LABEL.index(b) + 1) % len(LABEL)] if i in salah else b for i, b in enumerate(benar)]


def _peluang(tebak: list) -> list:
    """Peluang palsu: 0,8 untuk label tebakan, 0,1 untuk dua lainnya."""
    return [[0.8 if lb == t else 0.1 for lb in LABEL] for t in tebak]


class Hasil:
    """Pembuat folder hasil Colab palsu dengan bentuk yang sama dengan keluaran latih_indobert_colab.py."""

    def __init__(self, folder: Path, data: Path):
        """Membaca label validasi dan SHA-256 data latih/validasi dari folder data karangan."""
        self.folder, self.data = folder, data
        self.label_validasi = alat.baca_kolom(data / "validasi.csv", ["label"])["label"]
        self.sha = {"data/latih.csv": sha256_berkas(data / "latih.csv"), "data/validasi.csv": sha256_berkas(data / "validasi.csv")}
        teks_latih = alat.baca_kolom(data / "latih.csv", ["teks"])["teks"]
        # Langkah 0 di Colab dihitung dari seluruh teks latih; catatannya ikut di metadata setiap run fase 1.
        self.langkah0 = {"jumlah": len(teks_latih), "sidik_teks_latih": alat.sidik_teks(teks_latih)}

    def run_fase1(self, model, laju, salah_per_epoch, batch=32, ubah_skor_colab=0.0, sha=None, ubah=None):
        """Satu run fase 1: [salah_per_epoch] = daftar nomor baris yang salah untuk setiap epoch."""
        r = alat.id_run(model, laju, batch, 17)
        folder = self.folder / "fase1" / r
        epoch = []
        for e, salah in enumerate(salah_per_epoch, start=1):
            tebak = _tebakan_dengan_salah(self.label_validasi, salah)
            alat.tulis_prediksi(folder / f"validasi_epoch_{e}.csv", _peluang(tebak))
            epoch.append({"epoch": e, "macro_f1_validasi": macro_f1(self.label_validasi, tebak) + ubah_skor_colab, "detik_latih": 60.0})
        meta = {
            "fase": 1, "id_run": r, "model": model, "repo": alat.MODEL[model]["repo"], "revisi": alat.MODEL[model]["revisi"],
            "laju": laju, "batch": batch, "benih": 17, "epoch_maks": len(salah_per_epoch), "panjang_maks": 96,
            "sha256_data": sha or self.sha, "langkah0": dict(self.langkah0), "epoch": epoch, "detik_total": 300.0,
        }
        meta.update(ubah or {})
        alat.tulis_json(folder / "metadata.json", meta)
        alat.tulis_json(folder / "selesai.json", {"id_run": r})
        return folder

    def run_fase2(self, pilihan, benih, salah_validasi, salah_uji=(), salah_lintas=(), ubah=None):
        """Satu run fase 2 dengan prediksi validasi, uji, dan lintas domain."""
        r = alat.id_run(pilihan["model"], pilihan["laju"], pilihan["batch"], benih)
        folder = self.folder / "fase2" / r
        tebak = _tebakan_dengan_salah(self.label_validasi, salah_validasi)
        alat.tulis_prediksi(folder / "prediksi_validasi.csv", _peluang(tebak))
        label_uji = alat.baca_kolom(self.data / "uji.csv", ["label"])["label"]
        alat.tulis_prediksi(folder / "prediksi_uji.csv", _peluang(_tebakan_dengan_salah(label_uji, salah_uji)))
        label_lintas = alat.baca_kolom(self.data / "lintas_contoh.csv", ["label"])["label"]
        alat.tulis_prediksi(folder / "prediksi_lintas_contoh.csv", _peluang(_tebakan_dengan_salah(label_lintas, salah_lintas)))
        meta = {
            "fase": 2, "id_run": r, "model": pilihan["model"], "revisi": pilihan["revisi"], "laju": pilihan["laju"],
            "batch": pilihan["batch"], "benih": benih, "epoch_maks": 4, "panjang_maks": pilihan["panjang_maks"],
            "sha256_data": self.sha,
            "sha256_sumber": {"uji": sha256_berkas(self.data / "uji.csv"), "lintas_contoh": sha256_berkas(self.data / "lintas_contoh.csv")},
            "macro_f1_validasi_terbaik": macro_f1(self.label_validasi, tebak),
            "epoch_terbaik": 2, "detik_total": 400.0,
            "model_disimpan": {"folder": "model/", "sha256": {"model.safetensors": "1" * 64, "config.json": "2" * 64}},
        }
        meta.update(ubah or {})
        alat.tulis_json(folder / "metadata.json", meta)
        alat.tulis_json(folder / "selesai.json", {"id_run": r})
        return folder


def buat_baseline(folder: Path, data: Path, salah_validasi, salah_uji=(), salah_lintas=()) -> Path:
    """Folder prediksi baseline palsu, berbentuk sama dengan keluaran simpan_prediksi_baseline.py."""
    sha = {}
    for nama, salah in [("validasi", salah_validasi), ("uji", salah_uji), ("lintas_contoh", salah_lintas)]:
        label = alat.baca_kolom(data / f"{nama}.csv", ["label"])["label"]
        alat.tulis_prediksi(folder / f"prediksi_{nama}.csv", _peluang(_tebakan_dengan_salah(label, salah)))
        sha[f"{nama}.csv"] = sha256_berkas(data / f"{nama}.csv")
    alat.tulis_json(folder / "ringkasan.json", {"sha256_data": sha, "sidik_model": "0" * 64})
    return folder


class UjiPilihKonfigurasi(unittest.TestCase):
    """Fase 1: konfigurasi terpilih dari validasi saja."""

    def setUp(self):
        self.folder = Path(tempfile.mkdtemp())
        self.data = buat_folder_data(self.folder / "siap")
        self.keluaran = self.folder / "keluaran"
        self.hasil = Hasil(self.folder / "hasil", self.data)

    def _tiga_laju(self, model, salah):
        """Tiga run untuk satu model; [salah] berisi daftar baris salah per epoch untuk tiap laju."""
        for laju, s in zip(alat.LAJU_BELAJAR, salah):
            self.hasil.run_fase1(model, laju, s)

    def test_memilih_skor_validasi_tertinggi_dan_epoch_terbaiknya(self):
        self._tiga_laju("indobert-base-p1", [[range(6), range(3), range(4)], [range(8), range(2), range(5)], [range(9), range(7), range(6)]])
        p = ev.pilih(self.hasil.folder, self.data, self.keluaran, ["indobert-base-p1"])
        self.assertEqual((p["model"], p["laju"], p["epoch_terbaik"]), ("indobert-base-p1", 3e-5, 2))
        self.assertEqual(p["panjang_maks"], 96)
        self.assertEqual(p["benih_fase2"], [17, 18, 19])
        self.assertEqual(p["revisi"], alat.MODEL["indobert-base-p1"]["revisi"])
        self.assertEqual(alat.baca_json(self.keluaran / "pilihan_fase1.json")["laju"], 3e-5)

    def test_seri_memilih_model_lebih_kecil_lalu_laju_lebih_kecil(self):
        self._tiga_laju("indobert-base-p1", [[range(2)], [range(5)], [range(5)]])
        self._tiga_laju("indobert-lite-base-p1", [[range(5)], [range(2)], [range(2)]])
        p = ev.pilih(self.hasil.folder, self.data, self.keluaran, ["indobert-base-p1", "indobert-lite-base-p1"])
        self.assertEqual((p["model"], p["laju"]), ("indobert-lite-base-p1", 3e-5))

    def test_aturan_seri_memakai_batas_0_001(self):
        kandidat = [
            {"model": "indobert-base-p1", "laju": 2e-5, "skor": 0.8005},
            {"model": "indobert-lite-base-p1", "laju": 5e-5, "skor": 0.7999},
            {"model": "indolem-base-uncased", "laju": 2e-5, "skor": 0.7900},
        ]
        self.assertEqual(ev.pilih_konfigurasi(kandidat)["model"], "indobert-lite-base-p1")
        kandidat[1]["skor"] = 0.7990
        self.assertEqual(ev.pilih_konfigurasi(kandidat)["model"], "indobert-base-p1")

    def test_run_yang_kurang_ditolak(self):
        self.hasil.run_fase1("indobert-base-p1", 2e-5, [range(3)])
        with self.assertRaisesRegex(ValueError, "lr3e-05"):
            ev.pilih(self.hasil.folder, self.data, self.keluaran, ["indobert-base-p1"])

    def test_skor_colab_yang_tidak_cocok_ditolak(self):
        self._tiga_laju("indobert-base-p1", [[range(3)], [range(3)], [range(3)]])
        self.hasil.run_fase1("indobert-base-p1", 2e-5, [range(3)], ubah_skor_colab=0.01)
        with self.assertRaisesRegex(ValueError, "tidak cocok"):
            ev.pilih(self.hasil.folder, self.data, self.keluaran, ["indobert-base-p1"])

    def test_data_yang_berbeda_ditolak(self):
        self._tiga_laju("indobert-base-p1", [[range(3)], [range(3)], [range(3)]])
        self.hasil.run_fase1("indobert-base-p1", 5e-5, [range(3)], sha={"data/latih.csv": "0" * 64, "data/validasi.csv": "0" * 64})
        with self.assertRaisesRegex(ValueError, "SHA-256"):
            ev.pilih(self.hasil.folder, self.data, self.keluaran, ["indobert-base-p1"])

    def test_panjang_token_yang_bukan_dari_seluruh_latih_ditolak(self):
        # Misalnya langkah 0 terbawa dari uji asap (64 baris).
        self._tiga_laju("indobert-base-p1", [[range(3)], [range(3)], [range(3)]])
        self.hasil.run_fase1("indobert-base-p1", 3e-5, [range(3)], ubah={"langkah0": {"jumlah": 64, "sidik_teks_latih": "0" * 64}})
        with self.assertRaisesRegex(ValueError, "seluruh data latih"):
            ev.pilih(self.hasil.folder, self.data, self.keluaran, ["indobert-base-p1"])

    def test_run_tanpa_catatan_langkah0_ditolak(self):
        self._tiga_laju("indobert-base-p1", [[range(3)], [range(3)], [range(3)]])
        self.hasil.run_fase1("indobert-base-p1", 3e-5, [range(3)], ubah={"langkah0": None})
        with self.assertRaisesRegex(ValueError, "seluruh data latih"):
            ev.pilih(self.hasil.folder, self.data, self.keluaran, ["indobert-base-p1"])

    def test_pilihan_tidak_bisa_ditimpa(self):
        self._tiga_laju("indobert-base-p1", [[range(3)], [range(3)], [range(3)]])
        ev.pilih(self.hasil.folder, self.data, self.keluaran, ["indobert-base-p1"])
        with self.assertRaises(FileExistsError):
            ev.pilih(self.hasil.folder, self.data, self.keluaran, ["indobert-base-p1"])


class UjiAturanKeputusan(unittest.TestCase):
    """Aturan validasi: selisih minimal +0,02 DAN batas bawah interval bootstrap berpasangan di atas nol."""

    def test_aturan(self):
        self.assertTrue(ev.lolos_aturan_validasi({"selisih": 0.03, "bawah": 0.001}))
        self.assertTrue(ev.lolos_aturan_validasi({"selisih": 0.02, "bawah": 0.0001}))
        self.assertFalse(ev.lolos_aturan_validasi({"selisih": 0.019, "bawah": 0.01}))
        self.assertFalse(ev.lolos_aturan_validasi({"selisih": 0.03, "bawah": -0.001}))
        self.assertFalse(ev.lolos_aturan_validasi({"selisih": 0.03, "bawah": 0.0}))

    def test_benih_median(self):
        self.assertEqual(ev.benih_median([{"benih": 17, "skor": 0.80}, {"benih": 18, "skor": 0.82}, {"benih": 19, "skor": 0.81}])["benih"], 19)
        self.assertEqual(ev.benih_median([{"benih": 17, "skor": 0.80}, {"benih": 18, "skor": 0.80}, {"benih": 19, "skor": 0.90}])["benih"], 18)


class UjiPutuskanDanUji(unittest.TestCase):
    """Fase 2: keputusan dari validasi, lalu data uji dibuka sekali."""

    def setUp(self):
        self.folder = Path(tempfile.mkdtemp())
        self.data = buat_folder_data(self.folder / "siap")
        self.keluaran = self.folder / "keluaran"
        self.hasil = Hasil(self.folder / "hasil", self.data)
        self.baseline = buat_baseline(self.folder / "baseline", self.data, range(9), range(6), range(3))
        self.pilihan = {
            "model": "indobert-base-p1", "revisi": alat.MODEL["indobert-base-p1"]["revisi"], "laju": 3e-5,
            "batch": 32, "epoch_maks": 4, "panjang_maks": 96, "benih_fase2": [17, 18, 19],
        }
        alat.tulis_json(self.keluaran / "pilihan_fase1.json", self.pilihan)

    def _tiga_benih(self, salah=((), range(2), range(1)), **kw):
        """Run fase 2 palsu untuk benih 17, 18, dan 19; [salah] berisi baris validasi yang salah per benih."""
        for benih, s in zip([17, 18, 19], salah):
            self.hasil.run_fase2(self.pilihan, benih, s, **kw)

    def _putuskan(self):
        """Menjalankan putuskan dengan 200 ulangan bootstrap supaya pengujian cepat."""
        return ev.putuskan(self.hasil.folder, self.data, self.keluaran, self.baseline, ulangan=200)

    def test_lolos_jika_jauh_lebih_baik(self):
        self._tiga_benih()
        k = self._putuskan()
        self.assertEqual(k["benih_median"], 19)
        self.assertTrue(all(p["skor_sama_dengan_colab"] for p in k["per_benih"]))
        self.assertGreaterEqual(k["selisih_validasi"]["selisih"], 0.02)
        self.assertGreater(k["selisih_validasi"]["bawah"], 0)
        self.assertTrue(k["syarat"]["validasi"]["lolos"])
        self.assertEqual(k["syarat"]["cpu"]["status"], "belum diukur")
        self.assertEqual(k["syarat"]["lisensi"]["status"], "belum dipastikan")
        self.assertIn("pilihan pengguna", k["syarat"]["validasi"]["catatan"])
        self.assertEqual(alat.baca_json(self.keluaran / "keputusan_validasi.json")["benih_median"], 19)

    def test_tidak_lolos_jika_selisih_kurang_dari_0_02_walau_pasti_lebih_baik(self):
        # Validasi besar: baseline salah 30 baris, IndoBERT salah 20 di antaranya. Selisih positif tetapi kecil.
        tulis_csv(self.data / "validasi.csv", buat_pasangan(400, 5000, 9))
        self.hasil = Hasil(self.folder / "hasil", self.data)
        self.baseline = buat_baseline(self.folder / "baseline_besar", self.data, range(30), range(6), range(3))
        self._tiga_benih(salah=(range(20), range(20), range(20)))
        k = self._putuskan()
        self.assertLess(k["selisih_validasi"]["selisih"], 0.02)
        self.assertGreater(k["selisih_validasi"]["bawah"], 0)
        self.assertFalse(k["syarat"]["validasi"]["lolos"])

    def test_keputusan_memakai_validasi_fase2_bukan_fase1(self):
        # Run fase 1 dengan id yang sama (benih 17) dan skor sempurna tidak boleh ikut dihitung.
        self.hasil.run_fase1("indobert-base-p1", 3e-5, [()])
        self.pilihan["skor_validasi"] = 1.0
        alat.tulis_json(self.keluaran / "pilihan_fase1.json", self.pilihan)
        self._tiga_benih(salah=(range(4), range(5), range(6)))
        k = self._putuskan()
        harap = {b: macro_f1(self.hasil.label_validasi, _tebakan_dengan_salah(self.hasil.label_validasi, range(n))) for b, n in [(17, 4), (18, 5), (19, 6)]}
        self.assertEqual({p["benih"]: p["skor"] for p in k["per_benih"]}, harap)
        self.assertEqual(k["benih_median"], 18)
        self.assertLess(max(harap.values()), 1.0)

    def test_run_fase2_tanpa_bobot_tersimpan_ditolak(self):
        self._tiga_benih()
        self.hasil.run_fase2(self.pilihan, 19, range(1), ubah={"model_disimpan": None})
        with self.assertRaisesRegex(ValueError, "bobot"):
            self._putuskan()
        self.assertFalse((self.keluaran / "keputusan_validasi.json").exists())

    def test_konfigurasi_fase2_yang_berbeda_dengan_pilihan_ditolak(self):
        self._tiga_benih()
        self.hasil.run_fase2(self.pilihan, 18, range(2), ubah={"panjang_maks": 128})
        with self.assertRaisesRegex(ValueError, "panjang_maks"):
            self._putuskan()

    def test_benih_yang_kurang_ditolak(self):
        self.hasil.run_fase2(self.pilihan, 17, ())
        with self.assertRaisesRegex(ValueError, "s18"):
            self._putuskan()

    def test_keputusan_tidak_bisa_ditimpa(self):
        self._tiga_benih()
        self._putuskan()
        with self.assertRaises(FileExistsError):
            self._putuskan()

    def test_uji_ditolak_sebelum_keputusan_validasi(self):
        self._tiga_benih()
        with self.assertRaises(FileNotFoundError):
            ev.nilai_uji(self.hasil.folder, self.data, self.keluaran, self.baseline, ulangan=50)
        self.assertFalse((self.keluaran / "uji_sudah_dibuka.json").exists())

    def test_uji_sekali_dan_isi_perbandingan(self):
        self._tiga_benih(salah_uji=range(2), salah_lintas=range(1))
        self._putuskan()
        r = ev.nilai_uji(self.hasil.folder, self.data, self.keluaran, self.baseline, ulangan=50)
        self.assertEqual(r["pembukaan_ke"], 1)
        self.assertEqual(r["uji"]["indobert"]["benih_median"], 19)
        self.assertEqual(set(r["uji"]["indobert"]["per_benih"]), {"17", "18", "19"})
        self.assertIn("interval_95_macro_f1", r["uji"]["baseline"])
        self.assertIn("bawah", r["uji"]["selisih_indobert_kurang_baseline"])
        lintas = r["lintas_domain"]["contoh"]
        for model in ("indobert", "baseline"):
            self.assertIn("interval_95_macro_f1", lintas[model]["ketat"])
            self.assertIn("interval_95_macro_f1", lintas[model]["paksa_dua_kelas"])
        self.assertIn("selisih_ketat", lintas)
        self.assertIn("selisih_paksa_dua_kelas", lintas)
        self.assertTrue((self.keluaran / "perbandingan_akhir.json").exists())

        with self.assertRaises(UjiSudahDibuka):
            ev.nilai_uji(self.hasil.folder, self.data, self.keluaran, self.baseline, ulangan=50)
        r2 = ev.nilai_uji(self.hasil.folder, self.data, self.keluaran, self.baseline, ulangan=50, ulang_alasan="uji pengujian")
        self.assertEqual(r2["pembukaan_ke"], 2)

    def test_uji_dibuka_sekali_juga_jika_tidak_lolos(self):
        # IndoBERT jauh lebih buruk dari baseline di validasi, jadi tidak lolos.
        self._tiga_benih(salah=(range(15), range(14), range(16)))
        self.assertFalse(self._putuskan()["syarat"]["validasi"]["lolos"])
        self.assertFalse((self.keluaran / "uji_sudah_dibuka.json").exists())
        r = ev.nilai_uji(self.hasil.folder, self.data, self.keluaran, self.baseline, ulangan=50)
        self.assertEqual(r["pembukaan_ke"], 1)
        self.assertFalse(r["keputusan_validasi"]["syarat"]["validasi"]["lolos"])
        self.assertIn("Baseline tetap dipakai", r["keputusan_validasi"]["kesimpulan"])
        self.assertEqual(len(alat.baca_json(self.keluaran / "uji_sudah_dibuka.json")["dibuka"]), 1)
        with self.assertRaises(UjiSudahDibuka):
            ev.nilai_uji(self.hasil.folder, self.data, self.keluaran, self.baseline, ulangan=50)

    def test_uji_dengan_data_berbeda_ditolak_sebelum_dibuka(self):
        self._tiga_benih()
        self._putuskan()
        with open(self.data / "uji.csv", "a", encoding="utf-8") as f:
            f.write("tambahan,positif\n")
        with self.assertRaisesRegex(ValueError, "uji"):
            ev.nilai_uji(self.hasil.folder, self.data, self.keluaran, self.baseline, ulangan=50)
        self.assertFalse((self.keluaran / "uji_sudah_dibuka.json").exists())


if __name__ == "__main__":
    unittest.main()
