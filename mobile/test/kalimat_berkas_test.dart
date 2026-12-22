// Menguji kalimat keterangan file yang diunggah (PRD 7.2).

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/analisis/model/analisis.dart';
import 'package:reviewinsight/fitur/analisis/presenter/kalimat_berkas.dart';

/// Mendaftarkan semua pengujian di file ini.
void main() {
  test('file tanpa baris yang dilewati hanya menyebut jumlah ulasan', () {
    expect(kalimatBerkas(const KeteranganBerkas(jumlahUlasan: 1250)), [
      '1.250 ulasan diterima.',
    ]);
  });

  test('baris kosong dan duplikat disebut bersama', () {
    expect(
      kalimatBerkas(
        const KeteranganBerkas(jumlahUlasan: 40, barisKosong: 3, duplikat: 5),
      ),
      ['40 ulasan diterima.', '3 baris kosong dan 5 ulasan duplikat dilewati.'],
    );
  });

  test('hanya yang tidak nol yang disebut', () {
    expect(
      kalimatBerkas(const KeteranganBerkas(jumlahUlasan: 2, barisKosong: 1)),
      ['2 ulasan diterima.', '1 baris kosong dilewati.'],
    );
    expect(
      kalimatBerkas(const KeteranganBerkas(jumlahUlasan: 2, duplikat: 1)),
      ['2 ulasan diterima.', '1 ulasan duplikat dilewati.'],
    );
  });

  test('rating dan tanggal tidak sesuai disertai format yang benar', () {
    expect(
      kalimatBerkas(
        const KeteranganBerkas(
          jumlahUlasan: 10,
          ratingTidakSesuai: 4,
          tanggalTidakSesuai: 2,
        ),
      ),
      [
        '10 ulasan diterima.',
        '4 rating tidak sesuai dianggap kosong. Rating harus angka bulat 1 '
            'sampai 5.',
        '2 tanggal tidak sesuai dianggap kosong. Tanggal harus berbentuk '
            'YYYY-MM-DD, misalnya 2025-06-20.',
      ],
    );
  });
}
