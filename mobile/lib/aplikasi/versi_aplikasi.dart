// Versi aplikasi yang ditampilkan di halaman Tentang Aplikasi.
//
// Flutter tidak menyediakan cara membaca pubspec.yaml saat aplikasi berjalan
// tanpa package tambahan. Karena itu versinya ditulis ulang di sini, dan
// test/versi_aplikasi_test.dart gagal jika keduanya berbeda.

/// Versi persis seperti baris `version:` di `pubspec.yaml`.
///
/// Bagian sebelum `+` adalah versi yang dibaca manusia. Angka sesudahnya
/// adalah nomor build, yang dipakai Android untuk membandingkan APK.
const versiAplikasi = '0.1.0+1';

/// Versi untuk dibaca pengguna, misalnya "0.1.0 (1)".
String versiTerbaca() {
  final [versi, build] = versiAplikasi.split('+');
  return '$versi ($build)';
}
