// Mencatat di HP apakah pengguna sudah menyelesaikan onboarding.

import 'package:shared_preferences/shared_preferences.dart';

/// Kemampuan yang dibutuhkan presenter dari sebuah penyimpanan.
///
/// Dipisahkan dari [PenyimpananOnboardingLokal] agar pengujian dapat memakai
/// penyimpanan tiruan.
abstract interface class PenyimpananOnboarding {
  /// Memeriksa apakah onboarding pernah diselesaikan atau dilewati.
  Future<bool> sudahSelesai();

  /// Mencatat onboarding selesai agar tidak muncul lagi.
  Future<void> tandaiSelesai();
}

/// Penyimpanan sesungguhnya, memakai package `shared_preferences`.
///
/// Datanya tetap ada setelah aplikasi ditutup, dan hilang jika data aplikasi
/// dibersihkan dari pengaturan HP.
class PenyimpananOnboardingLokal implements PenyimpananOnboarding {
  static const _kunci = 'onboarding_selesai';

  /// Membaca catatan. Jika belum ada, berarti pengguna baru.
  @override
  Future<bool> sudahSelesai() async {
    final data = await SharedPreferences.getInstance();
    return data.getBool(_kunci) ?? false;
  }

  /// Menyimpan catatan selesai secara permanen.
  @override
  Future<void> tandaiSelesai() async {
    final data = await SharedPreferences.getInstance();
    await data.setBool(_kunci, true);
  }
}
