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
}
