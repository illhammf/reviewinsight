// Daftar nama rute, yaitu alamat setiap halaman di dalam aplikasi.

/// Nama semua rute.
///
/// Dikumpulkan di satu tempat agar salah ketik langsung ketahuan saat kode
/// diperiksa, bukan saat aplikasi berjalan.
abstract final class Rute {
  /// Halaman pertama saat aplikasi dibuka.
  static const splash = '/';

  /// Perkenalan tiga halaman untuk pengguna baru.
  static const onboarding = '/onboarding';

  /// Halaman masuk ke akun.
  static const masuk = '/masuk';

  /// Pembuatan akun baru.
  static const daftar = '/daftar';

  /// Permintaan kode untuk mengatur ulang kata sandi.
  static const lupaSandi = '/lupa-sandi';

  /// Pengisian kode dan kata sandi baru. Argumennya email (`String`).
  static const aturUlangSandi = '/atur-ulang-sandi';

  /// Halaman setelah masuk. Argumennya data `Pengguna`.
  static const beranda = '/beranda';
}
