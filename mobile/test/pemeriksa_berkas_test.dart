// Menguji pemeriksaan file CSV di aplikasi sebelum dikirim (PRD 7.2).

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/analisis/model/berkas_csv.dart';
import 'package:reviewinsight/fitur/unggah/model/pemeriksa_berkas.dart';

/// Membuat berkas bernama [nama] dari [teks] yang ditulis sebagai UTF-8.
BerkasCsv berkas(String teks, {String nama = 'ulasan.csv'}) =>
    BerkasCsv(nama: nama, isi: Uint8List.fromList(utf8.encode(teks)));

/// Membuat CSV berisi tepat [jumlahBaris] baris data dengan ukuran tepat
/// [ukuran] byte.
///
/// Dibuat di memori, karena file sebesar ini tidak disimpan di Git.
BerkasCsv berkasBerukuran(int ukuran, {int jumlahBaris = 5000}) {
  const judul = 'ulasan\n';
  final panjangBaris = (ukuran - judul.length) ~/ jumlahBaris;
  final isi = StringBuffer(judul);
  for (var i = 1; i < jumlahBaris; i++) {
    isi.writeln('x' * (panjangBaris - 1));
  }
  // Baris terakhir mengisi sisa ukuran, tanpa baris baru.
  isi.write('y' * (ukuran - isi.length));
  final hasil = berkas(isi.toString());
  expect(hasil.isi.length, ukuran);
  return hasil;
}

/// Memastikan [hasil] lolos, lalu mengembalikannya.
BerkasLolos lolos(HasilPemeriksaan hasil) {
  expect(hasil, isA<BerkasLolos>());
  return hasil as BerkasLolos;
}

/// Memastikan [hasil] ditolak dengan [alasan].
void ditolak(HasilPemeriksaan hasil, String alasan) {
  expect(hasil, isA<BerkasDitolak>().having((h) => h.alasan, 'alasan', alasan));
  expect((hasil as BerkasDitolak).petunjuk, isNotEmpty);
}

/// Mendaftarkan semua pengujian di file ini.
void main() {
  group('file yang lolos', () {
    test('kolom dikenali dan isi setiap baris diambil', () {
      final hasil = lolos(
        periksaBerkas(
          berkas(
            'ulasan,rating,tanggal\n'
            '"Bagus, cepat",5,2025-06-20\n'
            'Lambat,,\n',
          ),
        ),
      );

      expect(hasil.kolom, ['ulasan', 'rating', 'tanggal']);
      expect(hasil.jumlahBaris, 2);
      expect(hasil.ukuran, 59);
      expect(hasil.baris[0].ulasan, 'Bagus, cepat');
      expect(hasil.baris[0].rating, '5');
      expect(hasil.baris[0].tanggal, '2025-06-20');
      expect(hasil.baris[1].rating, '');
    });

    test('judul kolom tidak membedakan huruf besar dan spasi di ujung', () {
      final hasil = lolos(
        periksaBerkas(berkas('﻿ Ulasan ; RATING\nbagus;5\n')),
      );

      expect(hasil.kolom, ['ulasan', 'rating']);
      expect(hasil.baris.single.rating, '5');
    });

    test('kolom lain diabaikan dan tidak ikut disimpan', () {
      final hasil = lolos(
        periksaBerkas(berkas('nama_penulis,ulasan\nBudi,bagus\n')),
      );

      expect(hasil.kolom, ['ulasan']);
      expect(hasil.baris.single.ulasan, 'bagus');
      expect(hasil.baris.single.rating, '');
      expect(hasil.baris.single.tanggal, '');
    });

    test(
      'sel yang kurang dianggap kosong, kolom kembar memakai yang pertama',
      () {
        final hasil = lolos(
          periksaBerkas(berkas('ulasan,rating,ulasan\npertama\n')),
        );

        expect(hasil.baris.single.ulasan, 'pertama');
        expect(hasil.baris.single.rating, '');
      },
    );

    test('akhiran .CSV dengan huruf besar diterima', () {
      lolos(periksaBerkas(berkas('ulasan\nbagus', nama: 'DATA.CSV')));
    });

    test('baris kosong ikut dihitung karena dilewati oleh backend', () {
      final hasil = lolos(periksaBerkas(berkas('ulasan\nbagus\n\n\n')));

      expect(hasil.jumlahBaris, 3);
    });
  });

  group('batas ukuran 5 MB', () {
    test('tepat 5.242.880 byte diterima', () {
      lolos(periksaBerkas(berkasBerukuran(batasUkuranBerkas)));
    });

    test('satu byte lebih ditolak', () {
      ditolak(
        periksaBerkas(berkasBerukuran(batasUkuranBerkas + 1)),
        'Ukuran file 5,1 MB. Batasnya 5 MB.',
      );
    });
  });

  group('batas 5.000 baris data', () {
    test('tepat 5.000 baris diterima', () {
      final hasil = lolos(periksaBerkas(berkas('ulasan\n${'bagus\n' * 5000}')));

      expect(hasil.jumlahBaris, 5000);
    });

    test('5.001 baris ditolak', () {
      ditolak(
        periksaBerkas(berkas('ulasan\n${'bagus\n' * 5001}')),
        'File berisi 5.001 baris. Batasnya 5.000 baris.',
      );
    });

    test('baris kosong dihitung sebelum dilewati', () {
      ditolak(
        periksaBerkas(berkas('ulasan\n${'bagus\n' * 4999}\n\n')),
        'File berisi 5.001 baris. Batasnya 5.000 baris.',
      );
    });
  });

  group('file yang ditolak', () {
    test('akhiran bukan .csv', () {
      ditolak(
        periksaBerkas(berkas('ulasan\nbagus', nama: 'ulasan.txt')),
        'Pilih file berakhiran .csv.',
      );
    });

    test('bukan UTF-8', () {
      // "Café" dalam pengodean Windows-1252: é ditulis sebagai satu byte E9.
      final isi = Uint8List.fromList([
        ...utf8.encode('ulasan\nCaf'),
        0xE9,
        ...utf8.encode('\n'),
      ]);

      ditolak(
        periksaBerkas(BerkasCsv(nama: 'ulasan.csv', isi: isi)),
        'File bukan UTF-8.',
      );
    });

    test('tanda kutip tidak ditutup', () {
      ditolak(
        periksaBerkas(berkas('ulasan\nbagus\n"lambat\nsekali\n')),
        'Tanda kutip di baris 3 tidak ditutup.',
      );
    });

    test('tanpa kolom ulasan', () {
      ditolak(
        periksaBerkas(berkas('komentar,rating\nbagus,5\n')),
        'Kolom ulasan tidak ditemukan.',
      );
    });

    test('hanya baris judul', () {
      ditolak(
        periksaBerkas(berkas('ulasan,rating\n')),
        'File tidak berisi baris ulasan.',
      );
    });

    test('file kosong', () {
      ditolak(periksaBerkas(berkas('')), 'File kosong.');
      ditolak(periksaBerkas(berkas('﻿')), 'File kosong.');
    });
  });

  test('pemeriksaan di isolate memberi hasil yang sama', () async {
    final hasil = await periksaDiLatar(berkas('ulasan\nbagus\n'));

    expect(lolos(hasil).jumlahBaris, 1);
  });
}
