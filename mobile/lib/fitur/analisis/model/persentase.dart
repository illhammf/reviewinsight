// Pembagian persentase yang adil, dipakai oleh sentimen dan topik.

/// Mengubah setiap angka di [bagian] menjadi persen bulat dari [total].
///
/// Pembulatan biasa bisa menghasilkan jumlah 99 atau 101. Karena itu semua
/// nilai dibulatkan ke bawah dulu, lalu sisanya diberikan satu per satu kepada
/// nilai dengan angka di belakang koma terbesar. Jika pecahannya sama besar,
/// yang lebih dulu di daftar didahulukan.
///
/// Jika jumlah [bagian] kurang dari [total], selisihnya ikut dihitung sebagai
/// bagian tersembunyi. Contohnya topik yang tidak mencakup semua ulasan
/// negatif: persen topiknya berjumlah kurang dari 100, dan kekurangannya adalah
/// persen ulasan yang tidak masuk topik.
List<int> bagiPersen(List<int> bagian, int total) {
  if (total == 0) return List.filled(bagian.length, 0);

  final semua = [...bagian, total - bagian.fold(0, (a, b) => a + b)];
  assert(semua.every((nilai) => nilai >= 0), 'Bagian melebihi total.');

  final hasil = [for (final nilai in semua) nilai * 100 ~/ total];
  final pecahan = [for (final nilai in semua) nilai * 100 % total];

  for (var sisa = 100 - hasil.fold(0, (a, b) => a + b); sisa > 0; sisa--) {
    var terbesar = 0;
    for (var i = 1; i < pecahan.length; i++) {
      if (pecahan[i] > pecahan[terbesar]) terbesar = i;
    }
    hasil[terbesar]++;
    // Setiap nilai paling banyak mendapat satu tambahan.
    pecahan[terbesar] = -1;
  }
  // Bagian tersembunyi di ujung tidak dikembalikan.
  return hasil.sublist(0, bagian.length);
}
