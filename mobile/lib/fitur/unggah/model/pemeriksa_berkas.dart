// Pemeriksaan file CSV di aplikasi sebelum dikirim (PRD 7.2).

import 'dart:convert';
import 'dart:isolate';

import '../../../inti/format.dart';
import '../../analisis/model/berkas_csv.dart';
import 'pembaca_csv.dart';

/// Ukuran file paling besar: 5 MB = 5 × 1.024 × 1.024 byte (PRD 7.2).
const batasUkuranBerkas = 5 * 1024 * 1024;

/// Banyaknya baris data paling banyak, tanpa baris judul, dihitung sebelum
/// baris kosong dan duplikat dilewati (PRD 7.2).
const batasBarisBerkas = 5000;

/// Kolom yang dikenali, sesuai urutan tampilnya. Kolom lain diabaikan dan
/// tidak disimpan (PRD 10).
const _kolomDikenal = ['ulasan', 'rating', 'tanggal'];

/// Petunjuk yang sama untuk kesalahan yang berkaitan dengan baris judul.
const _petunjukJudul =
    'Baris pertama harus berisi judul kolom, misalnya ulasan,rating,tanggal.';

/// Petunjuk untuk file yang terlalu besar atau terlalu banyak barisnya.
const _petunjukBagi = 'Bagi ulasannya menjadi beberapa file.';

/// Isi kolom yang dikenali dari satu baris data, belum dibersihkan.
///
/// Sel yang tidak ada di baris itu, atau kolom yang tidak ada di file, berisi
/// teks kosong.
class BarisMentah {
  /// Membuat satu baris data.
  const BarisMentah({
    required this.ulasan,
    this.rating = '',
    this.tanggal = '',
  });

  /// Isi kolom `ulasan`.
  final String ulasan;

  /// Isi kolom `rating`, apa adanya.
  final String rating;

  /// Isi kolom `tanggal`, apa adanya.
  final String tanggal;
}

/// Hasil pemeriksaan sebuah file.
///
/// Hanya ada dua kemungkinan, lolos atau ditolak, dan tampilan wajib
/// menangani keduanya.
sealed class HasilPemeriksaan {
  /// Dasar untuk kedua kemungkinan.
  const HasilPemeriksaan();
}

/// File lolos pemeriksaan di aplikasi dan boleh dikirim.
final class BerkasLolos extends HasilPemeriksaan {
  /// Membuat hasil lolos.
  const BerkasLolos({
    required this.ukuran,
    required this.kolom,
    required this.baris,
  });

  /// Ukuran file dalam byte.
  final int ukuran;

  /// Kolom yang dikenali, misalnya `['ulasan', 'rating']`.
  final List<String> kolom;

  /// Semua baris data, termasuk yang kosong.
  final List<BarisMentah> baris;

  /// Banyaknya baris data, tanpa baris judul.
  int get jumlahBaris => baris.length;
}

/// File ditolak, beserta alasannya.
final class BerkasDitolak extends HasilPemeriksaan {
  /// Membuat hasil ditolak.
  const BerkasDitolak(this.alasan, {required this.petunjuk});

  /// Kesalahan yang ditemukan, misalnya "Kolom ulasan tidak ditemukan."
  final String alasan;

  /// Cara memperbaikinya.
  final String petunjuk;
}

/// Memeriksa [berkas] dengan urutan dari yang paling murah.
///
/// Akhiran dan ukuran diperiksa sebelum isi dibaca, karena keduanya tidak
/// memerlukan pembacaan file. Aturan yang sama dipakai lagi oleh backend
/// (lihat `docs/contoh_csv/README.md`).
HasilPemeriksaan periksaBerkas(BerkasCsv berkas) {
  if (!berkas.nama.toLowerCase().endsWith('.csv')) {
    return const BerkasDitolak(
      'Pilih file berakhiran .csv.',
      petunjuk:
          'File Excel dapat disimpan ulang lewat Simpan Sebagai, lalu pilih '
          'CSV UTF-8.',
    );
  }
  final ukuran = berkas.isi.length;
  if (ukuran > batasUkuranBerkas) {
    return BerkasDitolak(
      'Ukuran file ${formatUkuran(ukuran)}. Batasnya 5 MB.',
      petunjuk: _petunjukBagi,
    );
  }

  final String teks;
  try {
    teks = utf8.decode(berkas.isi);
  } on FormatException {
    return const BerkasDitolak(
      'File bukan UTF-8.',
      petunjuk: 'Simpan ulang file dengan pilihan CSV UTF-8.',
    );
  }

  final List<List<String>> semua;
  try {
    semua = bacaCsv(teks);
  } on TandaKutipTerbuka catch (kesalahan) {
    return BerkasDitolak(
      'Tanda kutip di baris ${formatAngka(kesalahan.baris)} tidak ditutup.',
      petunjuk: 'Setiap tanda kutip pembuka harus punya tanda kutip penutup.',
    );
  }
  if (semua.isEmpty) {
    return const BerkasDitolak('File kosong.', petunjuk: _petunjukJudul);
  }

  // Letak setiap kolom yang dikenali. Jika ada dua kolom bernama sama, yang
  // pertama dipakai.
  final letak = <String, int>{};
  final judul = semua.first;
  for (var i = 0; i < judul.length; i++) {
    letak.putIfAbsent(judul[i].trim().toLowerCase(), () => i);
  }
  final letakUlasan = letak['ulasan'];
  if (letakUlasan == null) {
    return const BerkasDitolak(
      'Kolom ulasan tidak ditemukan.',
      petunjuk: _petunjukJudul,
    );
  }

  final jumlahBaris = semua.length - 1;
  if (jumlahBaris == 0) {
    return const BerkasDitolak(
      'File tidak berisi baris ulasan.',
      petunjuk: 'Tulis ulasan mulai baris kedua, di bawah judul kolom.',
    );
  }
  if (jumlahBaris > batasBarisBerkas) {
    return BerkasDitolak(
      'File berisi ${formatAngka(jumlahBaris)} baris. Batasnya 5.000 baris.',
      petunjuk: _petunjukBagi,
    );
  }

  /// Isi sel di [letakSel] pada [baris], atau kosong jika tidak ada.
  String ambil(List<String> baris, int? letakSel) =>
      letakSel != null && letakSel < baris.length ? baris[letakSel] : '';

  return BerkasLolos(
    ukuran: ukuran,
    kolom: [
      for (final nama in _kolomDikenal)
        if (letak.containsKey(nama)) nama,
    ],
    baris: [
      for (final baris in semua.skip(1))
        BarisMentah(
          ulasan: ambil(baris, letakUlasan),
          rating: ambil(baris, letak['rating']),
          tanggal: ambil(baris, letak['tanggal']),
        ),
    ],
  );
}

/// Menjalankan [periksaBerkas] di isolate terpisah.
///
/// Isolate adalah tempat kerja Dart yang berjalan bersamaan dengan tampilan
/// dan tidak berbagi memori dengannya. Membaca file 5 MB huruf demi huruf
/// memakan waktu, dan jika dilakukan di isolate utama, layar tersendat.
Future<HasilPemeriksaan> periksaDiLatar(BerkasCsv berkas) =>
    Isolate.run(() => periksaBerkas(berkas));
