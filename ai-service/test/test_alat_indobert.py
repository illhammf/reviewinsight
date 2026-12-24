# Pengujian alat bersama IndoBERT (ai-service/indobert/alat_indobert.py).
#
# Semua fungsi di alat_indobert tidak membutuhkan torch, jadi bisa diuji di
# laptop. Yang diuji: aturan panjang token, urutan batch, jadwal laju
# belajar, format berkas prediksi, manifest SHA-256, ambang CPU, serta
# (laporan 023) subset berstratifikasi uji asap, peta label konfigurasi
# model, pemeriksaan folder bobot, keabsahan langkah 0, dan baris per detik.
#
# Jalankan dari folder root project:
#   ai-service/.venv/bin/python -m unittest discover -s ai-service/test

import sys
import tempfile
import types
import unittest
from pathlib import Path

FOLDER_AI = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(FOLDER_AI))
sys.path.insert(0, str(FOLDER_AI / "indobert"))

import alat_indobert as alat


class UjiPanjangMaksimum(unittest.TestCase):
    """Panjang maksimum adalah kandidat terkecil yang memuat penuh sedikitnya 95% teks latih."""

    def test_memilih_kandidat_terkecil_yang_cukup(self):
        # 95 teks sepanjang 50 token dan 5 teks sepanjang 200: 64 sudah memuat 95%.
        hasil = alat.pilih_panjang_maksimum([50] * 95 + [200] * 5)
        self.assertEqual(hasil["panjang_maks"], 64)
        self.assertTrue(hasil["cukup"])
        self.assertAlmostEqual(hasil["persen_terpotong"], 5.0)

    def test_naik_ke_kandidat_berikutnya_jika_kurang(self):
        # Hanya 94% yang muat di 64, jadi dipilih 96.
        hasil = alat.pilih_panjang_maksimum([50] * 94 + [90] * 6)
        self.assertEqual(hasil["panjang_maks"], 96)
        self.assertAlmostEqual(hasil["persen_terpotong"], 0.0)

    def test_tidak_ada_yang_cukup_memakai_kandidat_terbesar(self):
        hasil = alat.pilih_panjang_maksimum([300] * 10)
        self.assertEqual(hasil["panjang_maks"], 256)
        self.assertFalse(hasil["cukup"])
        self.assertAlmostEqual(hasil["persen_terpotong"], 100.0)

    def test_persentil_dan_maksimum_dicatat(self):
        hasil = alat.pilih_panjang_maksimum(list(range(1, 101)))
        self.assertEqual(hasil["persentil"]["p50"], 50)
        self.assertEqual(hasil["persentil"]["p95"], 95)
        self.assertEqual(hasil["maks"], 100)

    def test_daftar_kosong_ditolak(self):
        with self.assertRaises(ValueError):
            alat.pilih_panjang_maksimum([])

    def test_persen_token_unk_tidak_menghitung_token_khusus(self):
        # 101 = [CLS], 102 = [SEP], 100 = [UNK]. Token biasa: 5, 6, 100, 7 -> 1 dari 4.
        persen = alat.persen_token_unk([[101, 5, 6, 102], [101, 100, 7, 102]], id_khusus={100, 101, 102}, id_unk=100)
        self.assertAlmostEqual(persen, 25.0)


class UjiBatchDanJadwal(unittest.TestCase):
    """Urutan batch bisa diulang dari benih, dan laju belajar naik lalu turun linear."""

    def test_urutan_acak_bisa_diulang_dan_berupa_permutasi(self):
        a = alat.urutan_acak(50, benih=17, epoch=1)
        self.assertEqual(a, alat.urutan_acak(50, benih=17, epoch=1))
        self.assertEqual(sorted(a), list(range(50)))
        self.assertNotEqual(a, alat.urutan_acak(50, benih=17, epoch=2))
        self.assertNotEqual(a, alat.urutan_acak(50, benih=18, epoch=1))

    def test_potong_batch_menyisakan_batch_terakhir_yang_lebih_kecil(self):
        self.assertEqual(alat.potong_batch(list(range(7)), 3), [[0, 1, 2], [3, 4, 5], [6]])

    def test_urutan_menurut_panjang_dari_terpanjang_dan_stabil(self):
        self.assertEqual(alat.urutan_menurut_panjang([3, 5, 3, 1]), [1, 0, 2, 3])

    def test_isi_padding_dan_mask(self):
        ids, mask = alat.isi_padding([[1, 2, 3], [4]], id_pad=0)
        self.assertEqual(ids, [[1, 2, 3], [4, 0, 0]])
        self.assertEqual(mask, [[1, 1, 1], [1, 0, 0]])

    def test_hitung_langkah_dan_pemanasan(self):
        # 100 data, batch 32 -> 4 langkah per epoch; 4 epoch -> 16 langkah; 10% -> 2 langkah pemanasan.
        self.assertEqual(alat.hitung_langkah(100, 32, 4), (16, 2))

    def test_faktor_laju_naik_lalu_turun_ke_nol(self):
        total, pemanasan = 10, 2
        faktor = [alat.faktor_laju(s, total, pemanasan) for s in range(total + 1)]
        self.assertEqual(faktor[0], 0.0)
        self.assertEqual(faktor[1], 0.5)
        self.assertEqual(faktor[2], 1.0)
        self.assertAlmostEqual(faktor[6], 0.5)
        self.assertEqual(faktor[10], 0.0)

    def test_id_run_memuat_semua_pengaturan(self):
        self.assertEqual(alat.id_run("indobert-base-p1", 2e-5, 32, 17), "indobert-base-p1_lr2e-05_b32_s17")


class UjiBerkasPrediksi(unittest.TestCase):
    """Berkas prediksi berisi nomor baris dan peluang per kelas, tanpa teks dan label."""

    def setUp(self):
        self.folder = Path(tempfile.mkdtemp())

    def test_tulis_lalu_baca_sama_persis(self):
        peluang = [[0.1, 0.2, 0.7], [0.6, 0.3, 0.1]]
        jalur = self.folder / "p.csv"
        alat.tulis_prediksi(jalur, peluang)
        self.assertEqual(jalur.read_text(encoding="utf-8").splitlines()[0], "nomor,p_negatif,p_netral,p_positif")
        self.assertEqual(alat.baca_prediksi(jalur), peluang)

    def test_tebakan_memilih_peluang_terbesar(self):
        self.assertEqual(alat.tebakan([[0.1, 0.2, 0.7], [0.5, 0.4, 0.1], [0.2, 0.6, 0.2]]), ["positif", "negatif", "netral"])

    def test_tebakan_paksa_mengabaikan_netral(self):
        self.assertEqual(alat.tebakan_paksa([[0.1, 0.8, 0.1 + 1e-9], [0.3, 0.6, 0.1]]), ["positif", "negatif"])

    def _tulis(self, isi: str) -> Path:
        """Menulis berkas CSV berisi [isi] untuk menguji pembacaan berkas yang rusak."""
        jalur = self.folder / "rusak.csv"
        jalur.write_text(isi, encoding="utf-8")
        return jalur

    def test_kepala_kolom_salah_ditolak(self):
        with self.assertRaises(ValueError):
            alat.baca_prediksi(self._tulis("nomor,p_positif,p_netral,p_negatif\n1,0.1,0.2,0.7\n"))

    def test_nomor_tidak_berurutan_ditolak(self):
        with self.assertRaises(ValueError):
            alat.baca_prediksi(self._tulis("nomor,p_negatif,p_netral,p_positif\n1,0.1,0.2,0.7\n3,0.1,0.2,0.7\n"))

    def test_peluang_yang_jumlahnya_bukan_satu_ditolak(self):
        with self.assertRaises(ValueError):
            alat.baca_prediksi(self._tulis("nomor,p_negatif,p_netral,p_positif\n1,0.5,0.5,0.5\n"))

    def test_baca_kolom_menolak_kolom_yang_tidak_ada(self):
        jalur = self._tulis("teks,label\na,positif\n")
        self.assertEqual(alat.baca_kolom(jalur, ["teks"]), {"teks": ["a"]})
        with self.assertRaises(ValueError):
            alat.baca_kolom(jalur, ["nomor"])


class UjiManifest(unittest.TestCase):
    """Manifest mencatat SHA-256 setiap berkas, dan perubahan isi berkas ketahuan."""

    def test_berkas_berubah_atau_hilang_dilaporkan(self):
        folder = Path(tempfile.mkdtemp())
        (folder / "data").mkdir()
        (folder / "data" / "a.csv").write_text("isi\n", encoding="utf-8")
        (folder / "b.txt").write_text("b\n", encoding="utf-8")
        manifest = alat.buat_manifest(folder, ["data/a.csv", "b.txt"])
        self.assertEqual(alat.periksa_manifest(folder, manifest), [])

        (folder / "data" / "a.csv").write_text("isi lain\n", encoding="utf-8")
        (folder / "b.txt").unlink()
        masalah = alat.periksa_manifest(folder, manifest)
        self.assertEqual(len(masalah), 2)
        self.assertIn("data/a.csv", masalah[0])
        self.assertIn("b.txt", masalah[1])

    def test_tulis_json_lalu_baca(self):
        jalur = Path(tempfile.mkdtemp()) / "sub" / "x.json"
        alat.tulis_json(jalur, {"a": 1, "teks": "ulasan"})
        self.assertEqual(alat.baca_json(jalur), {"a": 1, "teks": "ulasan"})


class UjiAmbangCpu(unittest.TestCase):
    """Ambang CPU: waktu muat + waktu proses 5.000 baris paling lama 600 detik, RAM paling banyak 3.072 MB."""

    def test_lolos_jika_waktu_dan_ram_di_bawah_ambang(self):
        hasil = alat.lolos_ambang_cpu(detik_muat=5, detik_proses=500, ram_mb=2000)
        self.assertTrue(hasil["lolos"])
        self.assertEqual(hasil["detik_total"], 505)

    def test_waktu_muat_ikut_dihitung(self):
        self.assertFalse(alat.lolos_ambang_cpu(detik_muat=120, detik_proses=500, ram_mb=2000)["lolos"])

    def test_ram_berlebih_tidak_lolos(self):
        self.assertFalse(alat.lolos_ambang_cpu(detik_muat=5, detik_proses=100, ram_mb=3073)["lolos"])

    def test_median(self):
        self.assertEqual(alat.median([7.05, 14.63, 5.28]), 7.05)


class UjiPengaturan(unittest.TestCase):
    """Pengaturan sesuai keputusan di laporan 021 dan 022."""

    def test_indobert_base_p1_dijalankan_pertama(self):
        self.assertEqual(alat.URUTAN_MODEL[0], "indobert-base-p1")
        self.assertEqual(set(alat.URUTAN_MODEL), set(alat.MODEL))

    def test_setiap_model_punya_revisi_tetap(self):
        for spek in alat.MODEL.values():
            self.assertEqual(len(spek["revisi"]), 40)

    def test_aturan_keputusan_dan_ambang(self):
        self.assertEqual(alat.SELISIH_MINIMAL, 0.02)
        self.assertEqual(alat.AMBANG_CPU, {"baris": 5000, "detik": 600, "ram_mb": 3072})
        self.assertEqual(alat.BENIH_FASE2, [17, 18, 19])

    def test_setiap_model_punya_sha256_bobot_dari_revisi_tetap(self):
        for spek in alat.MODEL.values():
            self.assertRegex(spek["sha256_bobot"], "^[0-9a-f]{64}$")


def _hitung(label: list, nomor: list) -> dict:
    """Jumlah setiap label di antara baris [nomor]."""
    return {lb: sum(1 for i in nomor if label[i] == lb) for lb in alat.LABEL}


class UjiSubset(unittest.TestCase):
    """Uji asap memakai subset acak berstratifikasi dengan benih tetap, bukan baris awal berkas (laporan 023)."""

    # Label berkelompok seperti latih.csv asli: semua negatif dulu, lalu netral, lalu positif.
    LABEL_BERKELOMPOK = ["negatif"] * 60 + ["netral"] * 30 + ["positif"] * 10

    def test_berstrata_sebanding_dengan_sebaran_kelas(self):
        nomor = alat.subset_berstrata(self.LABEL_BERKELOMPOK, 20, 17)
        self.assertEqual(_hitung(self.LABEL_BERKELOMPOK, nomor), {"negatif": 12, "netral": 6, "positif": 2})

    def test_berstrata_bukan_baris_awal_dan_terurut_tanpa_kembar(self):
        nomor = alat.subset_berstrata(self.LABEL_BERKELOMPOK, 20, 17)
        self.assertNotEqual(nomor, list(range(20)))
        self.assertEqual(nomor, sorted(set(nomor)))

    def test_berstrata_sama_untuk_benih_sama(self):
        self.assertEqual(alat.subset_berstrata(self.LABEL_BERKELOMPOK, 20, 17), alat.subset_berstrata(self.LABEL_BERKELOMPOK, 20, 17))
        self.assertNotEqual(alat.subset_berstrata(self.LABEL_BERKELOMPOK, 20, 17), alat.subset_berstrata(self.LABEL_BERKELOMPOK, 20, 18))

    def test_sebaran_latih_asli_menjadi_23_22_19(self):
        # Sebaran latih.csv (laporan 020): 6.092 negatif, 5.676 netral, 4.884 positif.
        # Kuota 23,41 / 21,82 / 18,77; sisa dua baris diberikan ke pecahan terbesar (netral, positif).
        label = ["negatif"] * 6092 + ["netral"] * 5676 + ["positif"] * 4884
        self.assertEqual(_hitung(label, alat.subset_berstrata(label, 64, 17)), {"negatif": 23, "netral": 22, "positif": 19})

    def test_kelas_sangat_kecil_tetap_mendapat_satu_baris(self):
        label = ["negatif"] * 98 + ["netral"] + ["positif"]
        self.assertEqual(_hitung(label, alat.subset_berstrata(label, 10, 17)), {"negatif": 8, "netral": 1, "positif": 1})

    def test_jumlah_tidak_kurang_dari_banyaknya_data(self):
        self.assertEqual(alat.subset_berstrata(["positif", "negatif"], 5, 17), [0, 1])

    def test_acak_untuk_teks_tanpa_label(self):
        nomor = alat.subset_acak(100, 10, 17)
        self.assertEqual(len(nomor), 10)
        self.assertEqual(nomor, sorted(set(nomor)))
        self.assertNotEqual(nomor, list(range(10)))
        self.assertEqual(nomor, alat.subset_acak(100, 10, 17))
        self.assertEqual(alat.subset_acak(5, 10, 17), [0, 1, 2, 3, 4])


class KonfigurasiSepertiTransformers5:
    """Tiruan kecil perilaku num_labels pada PreTrainedConfig transformers 5.24.1.

    Di versi itu num_labels dihitung dari panjang id2label, dan pengaturnya
    mengganti id2label dengan LABEL_0, LABEL_1, ... jika panjangnya berbeda.
    """

    def __init__(self, id2label: dict):
        """Konfigurasi dengan [id2label] bawaan model praltih."""
        self.id2label = id2label
        self.label2id = {v: k for k, v in id2label.items()}
        self._num_labels = len(id2label)

    @property
    def num_labels(self):
        """Banyaknya label, dari panjang id2label."""
        return len(self.id2label)

    @num_labels.setter
    def num_labels(self, n):
        """Mengganti label dengan LABEL_i hanya jika jumlahnya berbeda."""
        if self.num_labels != n:
            self.id2label = {i: f"LABEL_{i}" for i in range(n)}
            self.label2id = {v: k for k, v in self.id2label.items()}


class UjiLabelKonfigurasi(unittest.TestCase):
    """Konfigurasi model memakai tiga label bernama, bukan lima LABEL_i bawaan indobert-base-p1."""

    LIMA = {i: f"LABEL_{i}" for i in range(5)}

    def test_peta_label_tiga_kelas(self):
        self.assertEqual(alat.PETA_ID_LABEL, {0: "negatif", 1: "netral", 2: "positif"})
        self.assertEqual(alat.PETA_LABEL_ID, {"negatif": 0, "netral": 1, "positif": 2})

    def test_atur_label_pada_konfigurasi_transformers_5(self):
        k = alat.atur_label_konfigurasi(KonfigurasiSepertiTransformers5(dict(self.LIMA)))
        self.assertEqual(k.id2label, alat.PETA_ID_LABEL)
        self.assertEqual(k.label2id, alat.PETA_LABEL_ID)
        self.assertEqual(k.num_labels, 3)
        # "_num_labels": 5 dari config.json asli ikut tersimpan jika tidak disamakan.
        self.assertEqual(k._num_labels, 3)

    def test_atur_label_pada_konfigurasi_biasa(self):
        k = alat.atur_label_konfigurasi(types.SimpleNamespace(id2label=dict(self.LIMA), label2id={}, num_labels=5))
        self.assertEqual((k.id2label, k.label2id, k.num_labels), (alat.PETA_ID_LABEL, alat.PETA_LABEL_ID, 3))
        self.assertFalse(hasattr(k, "_num_labels"))

    def test_periksa_menerima_kunci_teks_dari_json(self):
        isi = {"id2label": {"0": "negatif", "1": "netral", "2": "positif"}, "label2id": {"negatif": 0, "netral": 1, "positif": 2}}
        self.assertEqual(alat.periksa_label_konfigurasi(isi), [])

    def test_periksa_menolak_label_bawaan_urutan_lain_dan_sisa_lima_label(self):
        benar = {"id2label": dict(alat.PETA_ID_LABEL), "label2id": dict(alat.PETA_LABEL_ID)}
        self.assertTrue(alat.periksa_label_konfigurasi({"id2label": {str(i): v for i, v in self.LIMA.items()}, "label2id": {}}))
        self.assertTrue(alat.periksa_label_konfigurasi({**benar, "id2label": {0: "positif", 1: "netral", 2: "negatif"}}))
        self.assertTrue(alat.periksa_label_konfigurasi({**benar, "label2id": {"negatif": 0, "netral": 1, "positif": 3}}))
        self.assertTrue(alat.periksa_label_konfigurasi({**benar, "_num_labels": 5}))
        self.assertTrue(alat.periksa_label_konfigurasi({}))


class UjiFolderBobot(unittest.TestCase):
    """Folder unduhan model hanya boleh berisi pytorch_model.bin dari revisi yang dikunci."""

    def setUp(self):
        self.folder = Path(tempfile.mkdtemp())
        (self.folder / "pytorch_model.bin").write_bytes(b"bobot")
        (self.folder / "config.json").write_text("{}", encoding="utf-8")
        self.spek = {"byte_bobot": 5, "sha256_bobot": alat.sha256_berkas(self.folder / "pytorch_model.bin")}

    def test_bobot_yang_cocok_lolos(self):
        self.assertEqual(alat.periksa_folder_bobot(self.folder, self.spek), [])
        self.assertEqual(alat.periksa_folder_bobot(self.folder, self.spek, sha256=self.spek["sha256_bobot"]), [])

    def test_ukuran_atau_sha256_berbeda_ditolak(self):
        self.assertTrue(alat.periksa_folder_bobot(self.folder, {**self.spek, "byte_bobot": 6}))
        self.assertTrue(alat.periksa_folder_bobot(self.folder, self.spek, sha256="0" * 64))

    def test_bobot_hilang_ditolak(self):
        (self.folder / "pytorch_model.bin").unlink()
        self.assertTrue(alat.periksa_folder_bobot(self.folder, self.spek))

    def test_safetensors_di_folder_ditolak(self):
        # transformers memilih model.safetensors lebih dulu jika ada di folder yang sama.
        (self.folder / "model.safetensors").write_bytes(b"lain")
        masalah = alat.periksa_folder_bobot(self.folder, self.spek)
        self.assertEqual(len(masalah), 1)
        self.assertIn("model.safetensors", masalah[0])

    def test_pola_unduhan_tanpa_safetensors_dan_bobot_lain(self):
        self.assertIn("pytorch_model.bin", alat.POLA_UNDUHAN)
        self.assertIn("vocab.txt", alat.POLA_UNDUHAN)
        self.assertFalse([p for p in alat.POLA_UNDUHAN if "safetensors" in p or p.endswith((".h5", ".msgpack"))])


class UjiLangkahNolDanKecepatan(unittest.TestCase):
    """Langkah 0 dihitung ulang jika teks latihnya berbeda; kecepatan dicatat dalam baris per detik."""

    def test_sidik_teks_bergantung_pada_isi_dan_urutan(self):
        self.assertEqual(alat.sidik_teks(["a", "b"]), alat.sidik_teks(["a", "b"]))
        self.assertNotEqual(alat.sidik_teks(["a", "b"]), alat.sidik_teks(["b", "a"]))
        self.assertNotEqual(alat.sidik_teks(["a b"]), alat.sidik_teks(["a", "b"]))
        self.assertRegex(alat.sidik_teks([]), "^[0-9a-f]{64}$")

    def test_langkah0_berlaku_hanya_untuk_teks_yang_sama(self):
        teks = ["satu", "dua", "tiga"]
        info = {"jumlah": 3, "sidik_teks_latih": alat.sidik_teks(teks)}
        self.assertTrue(alat.langkah0_masih_berlaku(info, teks))
        self.assertFalse(alat.langkah0_masih_berlaku(info, teks[:2]))
        self.assertFalse(alat.langkah0_masih_berlaku(info, ["satu", "dua", "empat"]))
        # Berkas langkah 0 lama (sebelum laporan 023) tidak punya sidik, jadi dihitung ulang.
        self.assertFalse(alat.langkah0_masih_berlaku({"jumlah": 3}, teks))
        self.assertFalse(alat.langkah0_masih_berlaku(None, teks))

    def test_baris_per_detik(self):
        self.assertEqual(alat.baris_per_detik(16652, 400.0), 41.63)
        self.assertIsNone(alat.baris_per_detik(10, 0.0))


if __name__ == "__main__":
    unittest.main()
