// Menguji tiruan backend untuk unggahan: pembersihan baris, hasil contoh,
// dan perubahan status.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/analisis/model/analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/berkas_csv.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/pengolah_contoh.dart';
import 'package:reviewinsight/fitur/analisis/model/rincian_analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/ulasan.dart';
import 'package:reviewinsight/fitur/analisis/model/unggahan_contoh.dart';
import 'package:reviewinsight/fitur/unggah/model/pemeriksa_berkas.dart';

/// Membuat baris data dari [ulasan], [rating], dan [tanggal].
BarisMentah baris(String ulasan, [String rating = '', String tanggal = '']) =>
    BarisMentah(ulasan: ulasan, rating: rating, tanggal: tanggal);

/// Membuat file CSV bernama `ulasan.csv` dari [teks].
BerkasCsv berkas(String teks) =>
    BerkasCsv(nama: 'ulasan.csv', isi: Uint8List.fromList(utf8.encode(teks)));

/// Membuat ulasan bersih tanpa rating dan tanggal.
UlasanBersih bersih(String teks, {DateTime? tanggal}) =>
    UlasanBersih(teks: teks, tanggal: tanggal);

/// Mendaftarkan semua pengujian di file ini.
void main() {
  group('pembersihan baris', () {
    test('baris tanpa teks ulasan dilewati dan dihitung', () {
      final hasil = bersihkanBaris([
        baris(''),
        baris('   ', '5'),
        baris('bagus'),
      ]);

      expect(hasil.ulasan.map((u) => u.teks), ['bagus']);
      expect(hasil.keterangan.barisKosong, 2);
      expect(hasil.keterangan.jumlahUlasan, 1);
    });

    test('duplikat tidak membedakan huruf besar dan spasi berlebih', () {
      final hasil = bersihkanBaris([
        baris(' Bagus  sekali ', '5', '2025-06-01'),
        baris('bagus sekali', '5', '2025-06-01'),
        baris('BAGUS\tSEKALI', ' 5 ', ' 2025-06-01 '),
      ]);

      // Yang pertama disimpan, dengan teks tanpa spasi di ujung.
      expect(hasil.ulasan.map((u) => u.teks), ['Bagus  sekali']);
      expect(hasil.keterangan.duplikat, 2);
    });

    test('"bagus" dengan rating atau tanggal berbeda tidak dibuang', () {
      final hasil = bersihkanBaris([
        baris('bagus', '5', '2025-06-01'),
        baris('bagus', '4', '2025-06-01'),
        baris('bagus', '5', '2025-06-02'),
        baris('bagus', '', '2025-06-01'),
        baris('bagus', '5', ''),
        baris('Bagus', '5', '2025-06-01'),
      ]);

      expect(hasil.ulasan, hasLength(5));
      expect(hasil.keterangan.duplikat, 1);
      expect(
        [for (final u in hasil.ulasan) (u.rating, u.tanggal?.day)],
        [(5, 1), (4, 1), (5, 2), (null, 1), (5, null)],
      );
    });

    test('rating selain angka 1 sampai 5 dianggap kosong dan dihitung', () {
      final hasil = bersihkanBaris([
        baris('a', '6'),
        baris('b', '0'),
        baris('c', 'lima'),
        baris('d', '4.5'),
        baris('e', ' 3 '),
        baris('f', ''),
      ]);

      expect(
        [for (final u in hasil.ulasan) u.rating],
        [null, null, null, null, 3, null],
      );
      // Rating kosong tidak dihitung sebagai tidak sesuai.
      expect(hasil.keterangan.ratingTidakSesuai, 4);
    });

    test('tanggal selain YYYY-MM-DD yang ada di kalender dianggap kosong', () {
      final hasil = bersihkanBaris([
        baris('a', '', '20-06-2025'),
        baris('b', '', '2025-02-30'),
        baris('c', '', '2025/06/20'),
        baris('d', '', '2025-6-1'),
        baris('e', '', '2024-02-29'),
        baris('f', '', ''),
      ]);

      expect(hasil.ulasan[4].tanggal, DateTime(2024, 2, 29));
      expect(hasil.ulasan.where((u) => u.tanggal == null), hasLength(5));
      expect(hasil.keterangan.tanggalTidakSesuai, 4);
    });

    test(
      'nilai yang tidak sesuai hanya dihitung pada ulasan yang diterima',
      () {
        final hasil = bersihkanBaris([
          baris('bagus', 'x', 'kemarin'),
          baris('bagus', 'x', 'kemarin'),
          baris('', 'x', 'kemarin'),
        ]);

        expect(hasil.keterangan.duplikat, 1);
        expect(hasil.keterangan.barisKosong, 1);
        expect(hasil.keterangan.ratingTidakSesuai, 1);
        expect(hasil.keterangan.tanggalTidakSesuai, 1);
      },
    );

    test(
      'duplikat dibandingkan setelah nilai yang tidak sesuai dikosongkan',
      () {
        final hasil = bersihkanBaris([baris('bagus', 'x'), baris('bagus', '')]);

        expect(hasil.keterangan.duplikat, 1);
      },
    );
  });

  group('sentimen contoh', () {
    test('kata positif dan negatif dihitung', () {
      expect(tebakSentimen('Aplikasinya bagus dan cepat'), Sentimen.positif);
      expect(tebakSentimen('Sering error, lambat sekali'), Sentimen.negatif);
      expect(tebakSentimen('Biasa saja'), Sentimen.netral);
      expect(tebakSentimen('Bagus tapi lambat'), Sentimen.netral);
    });

    test('kata penyangkal membalik arti kata berikutnya', () {
      expect(tebakSentimen('Tidak bagus'), Sentimen.negatif);
      expect(tebakSentimen('Gak lemot lagi'), Sentimen.positif);
      expect(
        tebakSentimen('OTP tidak masuk, gak bisa login'),
        Sentimen.negatif,
      );
    });

    test('rating tidak dipakai (PRD 7.3)', () {
      final hasil = olahUlasan(100, [
        const UlasanBersih(teks: 'Mantap', rating: 1),
      ])!;

      expect(hasil.ulasan.single.sentimen, Sentimen.positif);
      expect(hasil.ulasan.single.rating, 1);
    });
  });

  group('hasil contoh', () {
    /// [jumlah] ulasan negatif tentang login.
    List<UlasanBersih> keluhanLogin(int jumlah) => [
      for (var i = 0; i < jumlah; i++) bersih('Gagal login terus $i'),
    ];

    test('jumlah setiap sentimen sama dengan jumlah ulasan (PRD 11 no. 4)', () {
      final hasil = olahUlasan(100, [
        bersih('bagus'),
        bersih('lambat'),
        bersih('biasa'),
        bersih('😀😀'),
      ])!;

      expect(hasil.hasil.total, 4);
      expect(
        (hasil.hasil.positif, hasil.hasil.netral, hasil.hasil.negatif),
        (1, 2, 1),
      );
      expect(hasil.ulasan, hasLength(4));
    });

    test('topik tidak dibentuk jika ulasan negatif kurang dari 20', () {
      final hasil = olahUlasan(100, keluhanLogin(19))!;

      expect(
        hasil.rincian.topik,
        isA<TopikTidakDibentuk>().having(
          (t) => t.jumlahNegatif,
          'jumlahNegatif',
          19,
        ),
      );
      expect(hasil.ulasan.every((u) => u.idTopik == null), isTrue);
    });

    test('topik dari kamus, urut dari terbanyak, tanpa topik kosong', () {
      final hasil = olahUlasan(123, [
        ...keluhanLogin(12),
        for (var i = 0; i < 6; i++) bersih('Aplikasi lemot dan crash $i'),
        bersih('Saldo hilang, kecewa'),
        bersih('Kecewa sekali'),
        bersih('Mantap'),
      ])!;
      final topik = hasil.rincian.topik as TopikDibentuk;

      expect(topik.jumlahNegatif, 20);
      expect(
        [for (final t in topik.daftar) (t.id, t.nama, t.jumlah)],
        [
          (12301, 'Masalah Login', 12),
          (12302, 'Performa Aplikasi', 6),
          (12303, 'Pembayaran', 1),
        ],
      );
      // Jumlah semua topik tidak melebihi ulasan negatif (PRD 11 no. 5).
      expect(topik.tanpaTopik, 1);
      expect(hasil.kataKunci[12301], ['login']);
      expect(hasil.kataKunci[12302], ['lemot', 'crash']);
      final login = hasil.ulasan.where((u) => u.idTopik == 12301);
      expect(login, hasLength(12));
      expect(login.every((u) => u.namaTopik == 'Masalah Login'), isTrue);
      expect(hasil.ulasan.where((u) => u.idTopik != null).length, 19);
    });

    test(
      'topik yang lebih banyak didahulukan walau letaknya di kamus belakang',
      () {
        final hasil = olahUlasan(123, [
          ...keluhanLogin(5),
          for (var i = 0; i < 15; i++) bersih('Pembayaran gagal $i'),
        ])!;
        final topik = hasil.rincian.topik as TopikDibentuk;

        expect(
          [for (final t in topik.daftar) (t.nama, t.jumlah)],
          [('Pembayaran', 15), ('Masalah Login', 5)],
        );
      },
    );

    test('nomor ulasan unik dan urut dari tanggal terbaru', () {
      final hasil = olahUlasan(100, [
        bersih('a', tanggal: DateTime(2025, 6, 1)),
        bersih('b'),
        bersih('c', tanggal: DateTime(2025, 6, 3)),
        bersih('d', tanggal: DateTime(2025, 6, 1)),
      ])!;

      expect([for (final u in hasil.ulasan) u.teks], ['c', 'a', 'd', 'b']);
      expect(
        [for (final u in hasil.ulasan) u.id],
        [1000003, 1000001, 1000004, 1000002],
      );
    });

    test('ulasan yang semuanya hanya emoji atau tanda baca gagal diolah', () {
      expect(
        olahUlasan(100, [bersih('😀😀'), bersih('!!!'), bersih('👍')]),
        isNull,
      );
    });
  });

  group('tren contoh', () {
    /// Tanggal mulai setiap periode tren untuk ulasan bertanggal [tanggal].
    List<DateTime> periode(List<DateTime> tanggal) => [
      for (final titik in olahUlasan(100, [
        for (final t in tanggal) bersih('ulasan $t', tanggal: t),
        bersih('tanpa tanggal'),
      ])!.rincian.tren!.titik)
        titik.mulai,
    ];

    test('per hari jika rentangnya paling lama 31 hari', () {
      expect(periode([DateTime(2025, 6, 3), DateTime(2025, 6, 1)]), [
        DateTime(2025, 6, 1),
        DateTime(2025, 6, 2),
        DateTime(2025, 6, 3),
      ]);
      expect(
        periode([DateTime(2025, 6, 1), DateTime(2025, 7, 2)]),
        hasLength(32),
      );
    });

    test('per minggu mulai Senin jika paling lama 26 minggu', () {
      // 1 Juni 2025 hari Minggu, jadi minggunya dimulai Senin 26 Mei.
      final hasil = periode([DateTime(2025, 6, 1), DateTime(2025, 7, 15)]);

      expect(hasil.first, DateTime(2025, 5, 26));
      expect(hasil.last, DateTime(2025, 7, 14));
      expect(hasil, hasLength(8));
    });

    test(
      'tepat 26 minggu masih per minggu, sehari lebih menjadi per bulan',
      () {
        // 6 Januari 2025 hari Senin. 182 hari kemudian adalah 7 Juli 2025.
        expect(
          periode([DateTime(2025, 1, 6), DateTime(2025, 7, 7)]),
          hasLength(27),
        );
        expect(periode([DateTime(2025, 1, 6), DateTime(2025, 7, 8)]), [
          for (var bulan = 1; bulan <= 7; bulan++) DateTime(2025, bulan),
        ]);
      },
    );

    test('per bulan jika lebih lama', () {
      final hasil = periode([DateTime(2025, 1, 10), DateTime(2025, 12, 5)]);

      expect(hasil.first, DateTime(2025, 1));
      expect(hasil.last, DateTime(2025, 12));
      expect(hasil, hasLength(12));
    });

    test('jumlah setiap periode dan jumlah ulasan bertanggal', () {
      final tren = olahUlasan(100, [
        bersih('bagus', tanggal: DateTime(2025, 6, 1)),
        bersih('lambat', tanggal: DateTime(2025, 6, 1)),
        bersih('biasa', tanggal: DateTime(2025, 6, 2)),
        bersih('tanpa tanggal'),
      ])!.rincian.tren!;

      expect(tren.jumlahBertanggal, 3);
      expect(
        [for (final t in tren.titik) (t.positif, t.netral, t.negatif)],
        [(1, 0, 1), (0, 1, 0)],
      );
    });

    test('tanpa ulasan bertanggal, tren kosong', () {
      expect(olahUlasan(100, [bersih('bagus')])!.rincian.tren, isNull);
    });
  });

  group('penyimpanan unggahan', () {
    late DateTime waktu;
    late UnggahanContoh unggahan;

    setUp(() {
      waktu = DateTime(2026, 12, 13, 10);
      unggahan = UnggahanContoh(sekarang: () => waktu);
    });

    /// Mengunggah [teks] sebagai milik [email].
    Analisis unggah(String teks, {String email = 'demo@contoh.com'}) =>
        unggahan.unggah(
          email,
          nama: ' Ulasan Gojek Juli ',
          namaAplikasi: 'Gojek',
          berkas: berkas(teks),
        );

    test('status Menunggu 2 detik, Diproses 4 detik, lalu Selesai', () {
      final baru = unggah('ulasan,rating\nbagus,5\nbagus,5\n\nlambat,9\n');

      expect(baru.id, 100);
      expect(baru.nama, 'Ulasan Gojek Juli');
      expect(baru.dibuatPada, waktu);
      expect(baru.status, isA<Menunggu>());
      expect(baru.berkas!.jumlahUlasan, 2);
      expect(baru.berkas!.duplikat, 1);
      expect(baru.berkas!.barisKosong, 1);
      expect(baru.berkas!.ratingTidakSesuai, 1);

      waktu = waktu.add(const Duration(milliseconds: 1999));
      expect(unggahan.cari('demo@contoh.com', 100)!.status, isA<Menunggu>());
      waktu = waktu.add(const Duration(milliseconds: 1));
      expect(unggahan.cari('demo@contoh.com', 100)!.status, isA<Diproses>());
      waktu = waktu.add(const Duration(milliseconds: 3999));
      expect(unggahan.cari('demo@contoh.com', 100)!.status, isA<Diproses>());
      expect(unggahan.hasilSelesai('demo@contoh.com', 100), isNull);
      waktu = waktu.add(const Duration(milliseconds: 1));
      final selesai = unggahan.cari('demo@contoh.com', 100)!;
      expect(selesai.status, isA<Selesai>());
      expect((selesai.status as Selesai).hasil.total, 2);
      expect(unggahan.hasilSelesai('demo@contoh.com', 100), isNotNull);
    });

    test('ulasan yang semuanya emoji berakhir Gagal', () {
      unggah('ulasan\n😀😀\n🙏\n');

      waktu = waktu.add(const Duration(seconds: 6));

      expect(
        unggahan.cari('demo@contoh.com', 100)!.status,
        isA<Gagal>().having((g) => g.alasan, 'alasan', pesanTanpaTeks),
      );
      expect(unggahan.hasilSelesai('demo@contoh.com', 100), isNull);
    });

    test('isian dan file diperiksa ulang seperti backend', () {
      expect(
        () => unggahan.unggah(
          'demo@contoh.com',
          nama: ' ',
          namaAplikasi: 'Gojek',
          berkas: berkas('ulasan\nbagus'),
        ),
        throwsA(
          isA<DatasetDitolak>().having(
            (d) => d.alasan,
            'alasan',
            'Isi nama analisis.',
          ),
        ),
      );
      expect(
        () => unggah('komentar\nbagus'),
        throwsA(
          isA<DatasetDitolak>()
              .having(
                (d) => d.alasan,
                'alasan',
                'Kolom ulasan tidak ditemukan.',
              )
              .having((d) => d.petunjuk, 'petunjuk', isNotNull),
        ),
      );
    });

    test('file yang semua barisnya kosong atau duplikat ditolak', () {
      expect(
        () => unggah('ulasan\n\n  \n'),
        throwsA(
          isA<DatasetDitolak>().having(
            (d) => d.alasan,
            'alasan',
            'Tidak ada ulasan yang dapat dianalisis.',
          ),
        ),
      );
      expect(unggahan.daftar('demo@contoh.com'), isEmpty);
    });

    test('unggahan hanya terlihat oleh pemiliknya', () {
      unggah('ulasan\nbagus');
      unggah('ulasan\nlambat', email: 'lain@contoh.com');
      waktu = waktu.add(const Duration(seconds: 6));

      expect([for (final a in unggahan.daftar('demo@contoh.com')) a.id], [100]);
      expect(unggahan.cari('demo@contoh.com', 101), isNull);
      expect(unggahan.hasilSelesai('demo@contoh.com', 101), isNull);
      expect(unggahan.hapus('demo@contoh.com', 101), isFalse);
      expect(unggahan.hapus('demo@contoh.com', 100), isTrue);
      expect(unggahan.daftar('demo@contoh.com'), isEmpty);
    });

    test('nomor topik unggahan menunjuk analisis pemiliknya', () {
      expect(UnggahanContoh.analisisPemilikTopik(12301), 123);
      expect(UnggahanContoh.analisisPemilikTopik(41), isNull);
      expect(UnggahanContoh.termasuk(100), isTrue);
      expect(UnggahanContoh.termasuk(8), isFalse);
    });
  });
}
