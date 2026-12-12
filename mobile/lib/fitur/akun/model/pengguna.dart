// Data pengguna yang sedang masuk.

/// Pengguna aplikasi mobile.
///
/// Sengaja tidak punya kolom kata sandi, agar kata sandi tidak terbawa ke
/// halaman lain.
class Pengguna {
  /// Membuat data pengguna.
  const Pengguna({required this.nama, required this.email});

  /// Nama lengkap.
  final String nama;

  /// Alamat email yang dipakai untuk masuk.
  final String email;
}
