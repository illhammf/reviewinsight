// Menyimpan email untuk pilihan "Ingat saya". Kata sandi tidak disimpan.

import 'package:shared_preferences/shared_preferences.dart';

/// Kemampuan yang dibutuhkan presenter dari penyimpanan email.
abstract interface class PenyimpananEmail {
  /// Membaca email tersimpan, atau `null` jika tidak ada.
  Future<String?> baca();

  /// Menyimpan [email] untuk diisikan lain kali.
  Future<void> simpan(String email);

  /// Menghapus email tersimpan.
  Future<void> hapus();
}

/// Penyimpanan sesungguhnya, memakai package `shared_preferences`.
///
/// Jangan menambahkan kata sandi di sini: isinya tidak dienkripsi.
class PenyimpananEmailLokal implements PenyimpananEmail {
  static const _kunci = 'email_diingat';

  /// Membaca email dari HP.
  @override
  Future<String?> baca() async =>
      (await SharedPreferences.getInstance()).getString(_kunci);

  /// Menulis email ke HP.
  @override
  Future<void> simpan(String email) async =>
      (await SharedPreferences.getInstance()).setString(_kunci, email);

  /// Menghapus email dari HP.
  @override
  Future<void> hapus() async =>
      (await SharedPreferences.getInstance()).remove(_kunci);
}
