// Menguji pembaca CSV: pemisah, tanda kutip, akhir baris, dan BOM.

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/unggah/model/pembaca_csv.dart';

/// Mendaftarkan semua pengujian di file ini.
void main() {
  group('pemisah', () {
    test('koma memisahkan kolom', () {
      expect(bacaCsv('ulasan,rating\nbagus,5\n'), [
        ['ulasan', 'rating'],
        ['bagus', '5'],
      ]);
    });

    test('titik koma dipakai jika judul hanya berisi titik koma', () {
      expect(bacaCsv('ulasan;rating\nbagus, cepat;5\n'), [
        ['ulasan', 'rating'],
        ['bagus, cepat', '5'],
      ]);
    });

    test('koma dipakai jika judul berisi keduanya', () {
      expect(bacaCsv('ulasan,catatan;lain\na,b;c\n'), [
        ['ulasan', 'catatan;lain'],
        ['a', 'b;c'],
      ]);
    });

    test('titik koma di dalam tanda kutip judul tidak dihitung', () {
      expect(bacaCsv('"a;b"\nx;y\n'), [
        ['a;b'],
        ['x;y'],
      ]);
    });

    test('judul satu kolom memakai koma', () {
      expect(bacaCsv('ulasan\nbagus, cepat\n'), [
        ['ulasan'],
        ['bagus', ' cepat'],
      ]);
    });
  });

  group('tanda kutip', () {
    test('koma di dalam tanda kutip menjadi bagian teks', () {
      expect(bacaCsv('ulasan,rating\n"Bagus, tapi lambat",4\n'), [
        ['ulasan', 'rating'],
        ['Bagus, tapi lambat', '4'],
      ]);
    });

    test('dua tanda kutip berarti satu tanda kutip', () {
      expect(bacaCsv('ulasan\n"Dia bilang ""mantap"""\n'), [
        ['ulasan'],
        ['Dia bilang "mantap"'],
      ]);
    });

    test('baris baru di dalam tanda kutip tidak memulai baris data', () {
      expect(bacaCsv('ulasan,rating\n"Baris satu\nbaris dua",3\nlain,1\n'), [
        ['ulasan', 'rating'],
        ['Baris satu\nbaris dua', '3'],
        ['lain', '1'],
      ]);
    });

    test('tanda kutip di tengah teks biasa dibaca apa adanya', () {
      expect(bacaCsv('ulasan\nukuran 5" pas\n'), [
        ['ulasan'],
        ['ukuran 5" pas'],
      ]);
    });

    test('teks setelah tanda kutip penutup tetap disimpan', () {
      expect(bacaCsv('ulasan\n"bagus" sekali\n'), [
        ['ulasan'],
        ['bagus sekali'],
      ]);
    });

    test('sel berkutip yang kosong', () {
      expect(bacaCsv('ulasan,rating\n"",5\n'), [
        ['ulasan', 'rating'],
        ['', '5'],
      ]);
    });

    test('tanda kutip yang tidak ditutup dilaporkan dengan baris awalnya', () {
      expect(
        () => bacaCsv('ulasan\nsatu\ndua\n"tiga\nempat\n'),
        throwsA(isA<TandaKutipTerbuka>().having((e) => e.baris, 'baris', 4)),
      );
    });

    test('baris baru di dalam tanda kutip ikut dihitung', () {
      expect(
        () => bacaCsv('ulasan\n"satu\r\ndua"\n"tiga\n'),
        throwsA(isA<TandaKutipTerbuka>().having((e) => e.baris, 'baris', 4)),
      );
    });

    test('tanda kutip ganda di akhir file tidak menutup tanda kutip', () {
      expect(
        () => bacaCsv('ulasan\n"tiga""'),
        throwsA(isA<TandaKutipTerbuka>()),
      );
    });
  });

  group('akhir baris', () {
    test(r'\r\n, \n, dan \r sama-sama mengakhiri baris', () {
      expect(bacaCsv('ulasan\r\nsatu\rdua\ntiga'), [
        ['ulasan'],
        ['satu'],
        ['dua'],
        ['tiga'],
      ]);
    });

    test('baris terakhir tanpa baris baru tetap terbaca', () {
      expect(bacaCsv('ulasan\nterakhir'), [
        ['ulasan'],
        ['terakhir'],
      ]);
    });

    test('baris baru di akhir file tidak menambah baris', () {
      expect(bacaCsv('ulasan\nsatu\r\n'), [
        ['ulasan'],
        ['satu'],
      ]);
    });

    test(
      'baris kosong di tengah tetap menjadi baris berisi satu sel kosong',
      () {
        expect(bacaCsv('ulasan\nsatu\n\ndua\n'), [
          ['ulasan'],
          ['satu'],
          [''],
          ['dua'],
        ]);
      },
    );

    test('teks kosong tidak berisi baris', () {
      expect(bacaCsv(''), isEmpty);
    });
  });

  test('tanda BOM di awal dibuang', () {
    expect(bacaCsv('﻿ulasan;rating\nbagus;5'), [
      ['ulasan', 'rating'],
      ['bagus', '5'],
    ]);
  });

  test('huruf di luar ASCII dan emoji terbaca utuh', () {
    expect(bacaCsv('ulasan\n"Café 😀, mantap"\n'), [
      ['ulasan'],
      ['Café 😀, mantap'],
    ]);
  });
}
