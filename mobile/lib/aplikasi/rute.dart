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

  /// Halaman utama dengan menu bawah. Argumennya data `Pengguna`.
  static const beranda = '/beranda';

  /// Pengisian data analisis baru.
  static const unggah = '/unggah';

  /// Hasil atau status satu analisis. Argumennya data `Analisis`.
  static const detailAnalisis = '/detail-analisis';

  /// Kata kunci dan contoh ulasan satu topik. Argumennya
  /// `ArgumenDetailTopik`.
  static const detailTopik = '/detail-topik';

  /// Semua ulasan satu topik. Argumennya `ArgumenUlasanTopik`.
  static const ulasanTopik = '/ulasan-topik';

  /// Teks lengkap dan keterangan satu ulasan. Argumennya
  /// `ArgumenDetailUlasan`.
  static const detailUlasan = '/detail-ulasan';
}
