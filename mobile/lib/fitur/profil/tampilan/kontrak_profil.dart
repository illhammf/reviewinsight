// Kontrak antara presenter Profil dan halaman-halamannya.

import '../../akun/model/pengguna.dart';
import '../../akun/tampilan/kontrak_akun.dart';

/// Perintah yang boleh diberikan presenter kepada halaman Profil.
abstract interface class TampilanProfil {
  /// Menanyakan apakah pengguna benar-benar ingin keluar.
  ///
  /// Mengembalikan `true` jika pengguna memilih Keluar.
  Future<bool> konfirmasiKeluar();

  /// Kembali ke halaman Masuk setelah keluar dari akun.
  void bukaMasuk();
}

/// Perintah untuk halaman Edit Profil.
///
/// Perintah formulir (kesalahan, putaran, dan pesan) sama dengan halaman akun.
abstract interface class TampilanEditProfil implements TampilanFormulir {
  /// Kembali ke Profil membawa [pengguna] yang terbaru.
  ///
  /// [pengguna] bernilai `null` jika nama tidak berubah, sehingga Profil tidak
  /// perlu menampilkan pesan apa pun.
  void selesai(Pengguna? pengguna);
}

/// Perintah untuk halaman Ubah Kata Sandi.
abstract interface class TampilanUbahSandi implements TampilanFormulir {
  /// Kembali ke Profil setelah kata sandi berhasil diubah.
  void selesai();
}
