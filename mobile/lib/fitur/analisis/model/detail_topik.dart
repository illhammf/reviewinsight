// Isi halaman Detail Topik: kata kunci dan contoh ulasan.

import 'ulasan.dart';

/// Penjelasan satu topik agar pengguna paham dasar pengelompokannya.
class DetailTopik {
  /// Membuat detail topik.
  const DetailTopik({required this.kataKunci, required this.contohUlasan});

  /// Kata yang paling sering muncul di topik ini, dari kolom `kata_kunci`.
  final List<String> kataKunci;

  /// Beberapa ulasan dari topik ini, paling banyak lima.
  final List<Ulasan> contohUlasan;
}
