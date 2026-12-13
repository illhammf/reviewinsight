// Satu halaman hasil pencarian ulasan.

import 'ulasan.dart';

/// Jawaban layanan untuk satu permintaan daftar ulasan.
///
/// Ulasan tidak dikirim sekaligus, tetapi per halaman. Selain isi halamannya,
/// layanan juga memberi tahu jumlah semua ulasan yang cocok dan apakah masih
/// ada halaman berikutnya.
class HasilUlasan {
  /// Membuat satu halaman hasil.
  const HasilUlasan({
    required this.daftar,
    required this.total,
    required this.adaLagi,
  });

  /// Ulasan di halaman yang diminta, sudah urut.
  final List<Ulasan> daftar;

  /// Jumlah semua ulasan yang cocok, dari semua halaman.
  final int total;

  /// Apakah masih ada halaman sesudah halaman ini.
  ///
  /// Aplikasi hanya membaca nilai ini, sehingga ukuran halaman bisa diubah di
  /// server tanpa mengubah aplikasi.
  final bool adaLagi;
}
