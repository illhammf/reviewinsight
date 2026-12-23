# Menguji pembaca berkas dataset: teks berpembatas dan XLSX.
#
# Jalankan dari folder root project:
#   python3 -m unittest discover -s data/skrip

import tempfile
import unittest
import zipfile
from pathlib import Path

from pembaca import baca_berpembatas, baca_xlsx


class UjiBacaBerpembatas(unittest.TestCase):
    """Pembatas dan cara membaca tanda kutip dipilih dari isi berkas."""

    def tulis(self, isi: bytes) -> Path:
        """Menulis [isi] ke berkas sementara, lalu mengembalikan jalurnya."""
        berkas = Path(tempfile.mkdtemp()) / "contoh.csv"
        berkas.write_bytes(isi)
        return berkas

    def test_koma_dengan_tanda_kutip(self):
        hasil = baca_berpembatas(self.tulis(b'ulasan,label\n"Bagus, cepat",positif\n'))
        self.assertEqual(hasil.pembatas, ",")
        self.assertEqual(hasil.baris, [["ulasan", "label"], ["Bagus, cepat", "positif"]])

    def test_tab_tanpa_tanda_kutip_pembungkus(self):
        # Tanda kutip di awal sel adalah bagian teks. Jika dibaca sebagai
        # pembungkus sel, dua baris fisik akan tergabung menjadi satu.
        isi = b'teks\tlabel\n"Good" bagus "x\tpositif\nlain\tnegatif\n'
        hasil = baca_berpembatas(self.tulis(isi))
        self.assertEqual(hasil.pembatas, "\t")
        self.assertFalse(hasil.kutip_dipakai)
        self.assertEqual(hasil.baris[1], ['"Good" bagus "x', "positif"])
        self.assertEqual(len(hasil.baris), 3)

    def test_contoh_di_readme_tidak_menggabungkan_baris(self):
        # Contoh karangan di data/README.md. Dengan cara CSV biasa, `""` di
        # baris kedua membuat sel tidak tertutup, sehingga baris kedua dan
        # ketiga tergabung dan tanda kutipnya hilang.
        isi = (
            'content\tSentiment\n'
            '"Mantap min" update lancar\tPositive\n'
            '"Mantap"" min update lancar\tPositive\n'
            'Masih sering keluar sendiri\tNegative\n'
        ).encode()
        hasil = baca_berpembatas(self.tulis(isi))
        self.assertEqual(
            hasil.baris[1:],
            [
                ['"Mantap min" update lancar', "Positive"],
                ['"Mantap"" min update lancar', "Positive"],
                ["Masih sering keluar sendiri", "Negative"],
            ],
        )

    def test_pengodean_bom_dan_akhir_baris_dilaporkan(self):
        hasil = baca_berpembatas(self.tulis(b"\xef\xbb\xbfa;b\r\n1;2\r\n"))
        self.assertTrue(hasil.utf8_sah)
        self.assertTrue(hasil.ada_bom)
        self.assertEqual(hasil.akhir_baris, {"CRLF": 2, "LF": 0, "CR": 0})
        self.assertEqual(hasil.baris, [["a", "b"], ["1", "2"]])

    def test_bukan_utf8_dilaporkan(self):
        hasil = baca_berpembatas(self.tulis("café,1\n".encode("cp1252")))
        self.assertFalse(hasil.utf8_sah)


class UjiBacaXlsx(unittest.TestCase):
    """XLSX dibaca tanpa package tambahan, hanya modul bawaan Python."""

    def buat_xlsx(self) -> Path:
        """Membuat XLSX kecil berisi satu lembar RAW, ditulis langsung sebagai XML."""
        ns = 'xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"'
        rel = 'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"'
        berkas = Path(tempfile.mkdtemp()) / "contoh.xlsx"
        with zipfile.ZipFile(berkas, "w") as z:
            z.writestr(
                "xl/workbook.xml",
                f'<workbook {ns} {rel}><sheets>'
                '<sheet name="RAW" sheetId="1" r:id="rId1"/>'
                "</sheets></workbook>",
            )
            z.writestr(
                "xl/_rels/workbook.xml.rels",
                '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
                '<Relationship Id="rId1" Target="worksheets/sheet1.xml"/></Relationships>',
            )
            z.writestr(
                "xl/sharedStrings.xml",
                f"<sst {ns}><si><t>text</t></si><si><t>stars</t></si>"
                "<si><r><t>Ba</t></r><r><t>gus</t></r></si></sst>",
            )
            z.writestr(
                "xl/worksheets/sheet1.xml",
                f"<worksheet {ns}><sheetData>"
                '<row r="1"><c r="A1" t="s"><v>0</v></c><c r="B1" t="s"><v>1</v></c></row>'
                '<row r="2"><c r="A2" t="s"><v>2</v></c><c r="B2"><v>5.0</v></c></row>'
                # Sel A3 tidak ada sama sekali, seperti sel kosong di Excel.
                '<row r="3"><c r="B3"><v>3.0</v></c></row>'
                "</sheetData></worksheet>",
            )
        return berkas

    def test_lembar_dibaca_menurut_nama_dan_sel_kosong_diisi_kosong(self):
        lembar = baca_xlsx(self.buat_xlsx())
        self.assertEqual(list(lembar), ["RAW"])
        self.assertEqual(lembar["RAW"], [["text", "stars"], ["Bagus", "5.0"], ["", "3.0"]])


if __name__ == "__main__":
    unittest.main()
