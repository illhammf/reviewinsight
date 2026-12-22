// Menguji setiap file di docs/contoh_csv, agar hasilnya tetap sama dengan
// tabel di README folder itu. File yang sama nanti dipakai untuk menguji
// backend.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/analisis/model/analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/berkas_csv.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/pengolah_contoh.dart';
import 'package:reviewinsight/fitur/analisis/model/rincian_analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/unggahan_contoh.dart';
import 'package:reviewinsight/fitur/unggah/model/pemeriksa_berkas.dart';

/// Letak folder contoh, dilihat dari folder mobile tempat pengujian berjalan.
const _folder = '../docs/contoh_csv';

/// File di folder contoh yang bukan contoh unggahan, atau tidak ada di Git.
const _bukanContoh = {
  'README.md',
  '.gitignore',
  'buat_berkas_besar.py',
  // Dibuat oleh buat_berkas_besar.py. Batas 5 MB diuji dengan data di
  // memori di pemeriksa_berkas_test.dart.
  'salah_lebih_5mb.csv',
};

/// Membaca file contoh bernama [nama].
BerkasCsv baca(String nama) =>
    BerkasCsv(nama: nama, isi: File('$_folder/$nama').readAsBytesSync());

/// Hasil pemeriksaan aplikasi untuk file [nama], yang harus lolos.
BerkasLolos periksaLolos(String nama) =>
    periksaBerkas(baca(nama)) as BerkasLolos;

/// Mengunggah file [nama] ke tiruan backend, lalu memajukan waktu sampai
/// analisisnya berakhir.
({Analisis diterima, Analisis akhir, HasilOlahan? olahan}) proses(String nama) {
  const email = 'demo@contoh.com';
  var waktu = DateTime(2026, 12, 13, 10);
  final unggahan = UnggahanContoh(sekarang: () => waktu);
  final diterima = unggahan.unggah(
    email,
    nama: 'Contoh',
    namaAplikasi: 'Contoh',
    berkas: baca(nama),
  );
  waktu = waktu.add(UnggahanContoh.lamaMenunggu + UnggahanContoh.lamaDiproses);
  return (
    diterima: diterima,
    akhir: unggahan.cari(email, diterima.id)!,
    olahan: unggahan.hasilSelesai(email, diterima.id),
  );
}

/// File yang ditolak aplikasi sebelum dikirim, dengan alasannya.
const _ditolakAplikasi = {
  'salah_bukan_csv.txt': 'Pilih file berakhiran .csv.',
  'salah_bukan_utf8.csv': 'File bukan UTF-8.',
  'salah_kutip_tidak_ditutup.csv': 'Tanda kutip di baris 4 tidak ditutup.',
  'salah_tanpa_kolom_ulasan.csv': 'Kolom ulasan tidak ditemukan.',
  'salah_hanya_judul.csv': 'File tidak berisi baris ulasan.',
  'salah_lebih_5000_baris.csv':
      'File berisi 5.001 baris. Batasnya 5.000 baris.',
};

/// File yang lolos pemeriksaan aplikasi dan diuji satu per satu di bawah.
const _lolosAplikasi = {
  'benar_lengkap.csv',
  'benar_hanya_ulasan.csv',
  'benar_kosong_dan_duplikat.csv',
  'benar_rating_tanggal_tidak_sesuai.csv',
  'benar_tanda_kutip.csv',
  'benar_titik_koma.csv',
  'gagal_hanya_emoji.csv',
  'salah_semua_kosong.csv',
};

/// Mendaftarkan semua pengujian di file ini.
void main() {
  test('setiap file contoh punya pengujian', () {
    final ada = {
      for (final berkas in Directory(_folder).listSync())
        berkas.uri.pathSegments.last,
    }.difference(_bukanContoh);

    expect(ada, {..._ditolakAplikasi.keys, ..._lolosAplikasi});
  });

  group('ditolak aplikasi', () {
    for (final MapEntry(key: nama, value: alasan) in _ditolakAplikasi.entries) {
      test('$nama: $alasan', () {
        final hasil = periksaBerkas(baca(nama));

        expect(hasil, isA<BerkasDitolak>());
        expect((hasil as BerkasDitolak).alasan, alasan);
      });
    }
  });

  group('ditolak backend', () {
    test('salah_semua_kosong.csv lolos aplikasi, lalu ditolak layanan', () {
      expect(periksaLolos('salah_semua_kosong.csv').jumlahBaris, 3);

      expect(
        () => proses('salah_semua_kosong.csv'),
        throwsA(
          isA<DatasetDitolak>().having(
            (e) => e.alasan,
            'alasan',
            'Tidak ada ulasan yang dapat dianalisis.',
          ),
        ),
      );
    });
  });

  group('diterima', () {
    test('benar_lengkap.csv selesai dengan topik dan tren harian', () {
      final berkas = periksaLolos('benar_lengkap.csv');
      expect(berkas.jumlahBaris, 120);
      // Kolom nama_pengguna diabaikan.
      expect(berkas.kolom, ['ulasan', 'rating', 'tanggal']);

      final hasil = proses('benar_lengkap.csv');
      final keterangan = hasil.diterima.berkas!;
      expect(keterangan.jumlahUlasan, 120);
      expect(keterangan.barisKosong + keterangan.duplikat, 0);
      expect(hasil.akhir.status, isA<Selesai>());

      final olahan = hasil.olahan!;
      expect(
        [olahan.hasil.positif, olahan.hasil.netral, olahan.hasil.negatif],
        [40, 20, 60],
      );
      final topik = olahan.rincian.topik as TopikDibentuk;
      expect(topik.jumlahNegatif, 60);
      expect(
        [for (final t in topik.daftar) '${t.nama} ${t.jumlah}'],
        [
          'Masalah Login 30',
          'Performa Aplikasi 15',
          'Pembayaran 8',
          'Tampilan 5',
        ],
      );
      final tren = olahan.rincian.tren!;
      expect(tren.titik, hasLength(21));
      expect(tren.titik.first.mulai, DateTime(2026, 11));
      expect(tren.titik.last.mulai, DateTime(2026, 11, 21));
      expect(tren.jumlahBertanggal, 120);
    });

    test('benar_hanya_ulasan.csv selesai tanpa rating, tren, dan topik', () {
      final berkas = periksaLolos('benar_hanya_ulasan.csv');
      expect(berkas.kolom, ['ulasan']);
      expect(berkas.jumlahBaris, 40);

      final olahan = proses('benar_hanya_ulasan.csv').olahan!;
      expect(
        [olahan.hasil.positif, olahan.hasil.netral, olahan.hasil.negatif],
        [20, 10, 10],
      );
      // Negatif kurang dari 20, jadi topik tidak dibentuk.
      expect(olahan.rincian.topik, isA<TopikTidakDibentuk>());
      expect(olahan.rincian.tren, isNull);
      expect(olahan.ulasan.every((u) => u.rating == null), isTrue);
    });

    test('benar_kosong_dan_duplikat.csv melewati 3 kosong dan 5 duplikat', () {
      expect(periksaLolos('benar_kosong_dan_duplikat.csv').jumlahBaris, 15);

      final hasil = proses('benar_kosong_dan_duplikat.csv');
      final keterangan = hasil.diterima.berkas!;
      expect(keterangan.jumlahUlasan, 7);
      expect(keterangan.barisKosong, 3);
      expect(keterangan.duplikat, 5);

      // "Bagus sekali" dengan rating atau tanggal lain bukan duplikat.
      final bagus = [
        for (final u in hasil.olahan!.ulasan)
          if (u.teks == 'Bagus sekali') (u.rating, u.tanggal),
      ];
      expect(
        bagus,
        unorderedEquals([
          (5, DateTime(2026, 11)),
          (4, DateTime(2026, 11)),
          (5, DateTime(2026, 11, 2)),
        ]),
      );
    });

    test('benar_rating_tanggal_tidak_sesuai.csv menghitung isian salah', () {
      final hasil = proses('benar_rating_tanggal_tidak_sesuai.csv');
      final keterangan = hasil.diterima.berkas!;
      expect(keterangan.jumlahUlasan, 9);
      expect(keterangan.ratingTidakSesuai, 3);
      expect(keterangan.tanggalTidakSesuai, 3);

      final ulasan = {for (final u in hasil.olahan!.ulasan) u.teks: u};
      expect(ulasan['Mantap']!.rating, isNull);
      expect(ulasan['Lambat sekali']!.tanggal, isNull);
      // Spasi di sekitar angka rating tidak membuatnya salah.
      expect(ulasan['Praktis']!.rating, 4);
    });

    test('benar_tanda_kutip.csv membaca koma, kutip, dan baris baru', () {
      final teks = proses('benar_tanda_kutip.csv').olahan!.ulasan
          .map((u) => u.teks);

      expect(
        teks,
        containsAll([
          'Bagus, cepat, dan murah',
          'Kata CS-nya "sabar ya kak", tapi tidak ada kabar',
          'Baris pertama ulasan.\n'
              'Baris kedua ulasan, masih ulasan yang sama.',
          '"Mantap" kata adik saya',
        ]),
      );
      expect(teks, hasLength(5));
    });

    test('benar_titik_koma.csv dengan BOM dan judul huruf besar diterima', () {
      expect(periksaLolos('benar_titik_koma.csv').kolom, [
        'ulasan',
        'rating',
        'tanggal',
      ]);

      final teks = proses('benar_titik_koma.csv').olahan!.ulasan
          .map((u) => u.teks);
      expect(
        teks,
        containsAll([
          'Lemot; sering macet',
          'Pembayaran, transfer, semua lancar',
        ]),
      );
      expect(teks, hasLength(4));
    });

    test('gagal_hanya_emoji.csv lolos pemeriksaan, lalu berstatus Gagal', () {
      expect(periksaLolos('gagal_hanya_emoji.csv').jumlahBaris, 8);

      final status = proses('gagal_hanya_emoji.csv').akhir.status;
      expect(status, isA<Gagal>());
      expect((status as Gagal).alasan, pesanTanpaTeks);
    });
  });
}
