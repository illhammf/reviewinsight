# Pengujian metrik evaluasi: metrik tiga kelas, bootstrap, dan metrik lintas domain.
#
# Angka harapan dihitung tangan dari contoh kecil di setiap tes.
# Jalankan dari folder root project:
#   ai-service/.venv/bin/python -m unittest discover -s ai-service/test

import random
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from sklearn.metrics import f1_score

from metrik import (
    LABEL,
    bootstrap_macro_f1,
    bootstrap_selisih,
    macro_f1,
    metrik_klasifikasi,
    metrik_lintas_domain,
)


class UjiMetrikKlasifikasi(unittest.TestCase):
    """Akurasi, precision, recall, F1 per kelas, macro-F1, dan confusion matrix."""

    def test_contoh_kecil(self):
        benar = ["negatif", "negatif", "netral", "positif"]
        tebak = ["negatif", "netral", "netral", "positif"]
        m = metrik_klasifikasi(benar, tebak)
        self.assertAlmostEqual(m["akurasi"], 0.75)
        self.assertEqual(m["matriks"]["baris"], LABEL)
        self.assertEqual(m["matriks"]["isi"], [[1, 1, 0], [0, 1, 0], [0, 0, 1]])
        self.assertAlmostEqual(m["per_kelas"]["negatif"]["precision"], 1.0)
        self.assertAlmostEqual(m["per_kelas"]["negatif"]["recall"], 0.5)
        self.assertAlmostEqual(m["per_kelas"]["netral"]["precision"], 0.5)
        self.assertEqual(m["per_kelas"]["negatif"]["jumlah"], 2)
        self.assertAlmostEqual(m["macro_f1"], (2 / 3 + 2 / 3 + 1) / 3)

    def test_macro_f1_sama_dengan_scikit_learn(self):
        acak = random.Random(17)
        benar = [acak.choice(LABEL) for _ in range(300)]
        tebak = [acak.choice(LABEL) for _ in range(300)]
        self.assertAlmostEqual(macro_f1(benar, tebak, LABEL), f1_score(benar, tebak, labels=LABEL, average="macro"))


class UjiBootstrap(unittest.TestCase):
    """Interval bootstrap selalu sama untuk benih yang sama."""

    def setUp(self):
        acak = random.Random(3)
        self.benar = [acak.choice(LABEL) for _ in range(200)]
        # Tebakan yang 70% benar.
        self.tebak = [b if acak.random() < 0.7 else acak.choice(LABEL) for b in self.benar]

    def test_interval_memuat_nilai_titik_dan_bisa_diulang(self):
        bawah, atas = bootstrap_macro_f1(self.benar, self.tebak, LABEL, ulangan=200, benih=17)
        titik = macro_f1(self.benar, self.tebak, LABEL)
        self.assertLess(bawah, titik)
        self.assertGreater(atas, titik)
        self.assertEqual((bawah, atas), bootstrap_macro_f1(self.benar, self.tebak, LABEL, ulangan=200, benih=17))

    def test_selisih_model_yang_sama_adalah_nol(self):
        hasil = bootstrap_selisih(self.benar, self.tebak, self.tebak, LABEL, ulangan=100, benih=17)
        self.assertEqual((hasil["selisih"], hasil["bawah"], hasil["atas"]), (0.0, 0.0, 0.0))


class UjiLintasDomain(unittest.TestCase):
    """Set dua kelas: tebakan netral dihitung salah, dilaporkan persentasenya, dan ada versi paksa dua kelas."""

    def setUp(self):
        self.benar = ["positif", "positif", "negatif", "negatif"]
        self.tebak = ["positif", "netral", "negatif", "positif"]
        # Kolom peluang mengikuti urutan kelas model: negatif, netral, positif.
        self.peluang = [[0.1, 0.2, 0.7], [0.3, 0.5, 0.2], [0.8, 0.1, 0.1], [0.4, 0.1, 0.5]]
        self.m = metrik_lintas_domain(self.benar, self.tebak, self.peluang, ["negatif", "netral", "positif"])

    def test_metrik_ketat_menghitung_netral_sebagai_salah(self):
        ketat = self.m["ketat"]
        self.assertAlmostEqual(ketat["akurasi"], 0.5)
        self.assertAlmostEqual(ketat["per_kelas"]["negatif"]["recall"], 0.5)
        self.assertAlmostEqual(ketat["per_kelas"]["positif"]["precision"], 0.5)
        self.assertAlmostEqual(ketat["macro_f1"], (2 / 3 + 0.5) / 2)
        self.assertEqual(ketat["matriks"]["baris"], ["negatif", "positif"])
        self.assertEqual(ketat["matriks"]["kolom"], ["negatif", "netral", "positif"])
        self.assertEqual(ketat["matriks"]["isi"], [[1, 0, 1], [0, 1, 1]])

    def test_persentase_netral(self):
        netral = self.m["netral"]
        self.assertEqual(netral["jumlah"], 1)
        self.assertAlmostEqual(netral["persen_semua"], 25.0)
        self.assertEqual(netral["persen_per_label"], {"negatif": 0.0, "positif": 50.0})

    def test_paksa_dua_kelas_membandingkan_peluang_positif_dan_negatif(self):
        paksa = self.m["paksa_dua_kelas"]
        # Tebakan paksa: positif, negatif (0,3 > 0,2), negatif, positif.
        self.assertAlmostEqual(paksa["akurasi"], 0.5)
        self.assertEqual(paksa["matriks"]["isi"], [[1, 1], [1, 1]])


if __name__ == "__main__":
    unittest.main()
