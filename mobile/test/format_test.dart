// Menguji penulisan angka dan tanggal berbahasa Indonesia.

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/inti/format.dart';

/// Mendaftarkan semua pengujian di file ini.
void main() {
  test('angka ribuan dipisah dengan titik', () {
    expect(formatAngka(0), '0');
    expect(formatAngka(650), '650');
    expect(formatAngka(1250), '1.250');
    expect(formatAngka(1000000), '1.000.000');
  });

  test('semua nama bulan ditulis dalam bahasa Indonesia', () {
    final hasil = [
      for (var bulan = 1; bulan <= 12; bulan++)
        formatTanggal(DateTime(2025, bulan, 5)),
    ];

    expect(hasil, [
      '5 Jan 2025',
      '5 Feb 2025',
      '5 Mar 2025',
      '5 Apr 2025',
      '5 Mei 2025',
      '5 Jun 2025',
      '5 Jul 2025',
      '5 Agu 2025',
      '5 Sep 2025',
      '5 Okt 2025',
      '5 Nov 2025',
      '5 Des 2025',
    ]);
  });

  test('tanggal pendek tanpa tahun untuk sumbu grafik', () {
    expect(formatTanggalPendek(DateTime(2025, 6, 1)), '1 Jun');
    expect(formatTanggalPendek(DateTime(2025, 12, 31)), '31 Des');
  });

  test('ukuran file ditulis dalam KB atau MB, dibulatkan ke atas', () {
    expect(formatUkuran(0), '0 KB');
    expect(formatUkuran(1), '1 KB');
    expect(formatUkuran(1024), '1 KB');
    expect(formatUkuran(250 * 1024 + 1), '251 KB');
    expect(formatUkuran(1024 * 1024 - 1), '1.024 KB');
    expect(formatUkuran(1024 * 1024), '1,0 MB');
    expect(formatUkuran(5 * 1024 * 1024), '5,0 MB');
    // Satu byte di atas batas tidak boleh tertulis 5,0 MB, karena pengguna
    // akan bingung mengapa filenya ditolak.
    expect(formatUkuran(5 * 1024 * 1024 + 1), '5,1 MB');
    expect(formatUkuran(6501171), '6,2 MB');
  });
}
