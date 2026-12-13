// Logika Profil sementara: keluar dari akun.

import 'dart:developer';

import '../../akun/model/layanan_akun.dart';
import '../tampilan/kontrak_profil.dart';

/// Mengatur tombol Keluar di Profil.
class PresenterProfil {
  /// Membuat presenter Profil.
  PresenterProfil({required this._tampilan, required this._layanan});

  final TampilanProfil _tampilan;
  final LayananAkun _layanan;

  bool _sedangKeluar = false;
  bool _ditutup = false;

  /// Menandai halaman sudah ditutup agar tidak diperintah lagi.
  void tutup() => _ditutup = true;

  /// Mengakhiri sesi, lalu kembali ke halaman Masuk.
  Future<void> keluar() async {
    if (_sedangKeluar) return;
    _sedangKeluar = true;
    try {
      await _layanan.keluar();
    } on Exception catch (gangguan) {
      // Pengguna yang ingin keluar tidak boleh tertahan karena gangguan.
      log('Gagal mengakhiri sesi: ${gangguan.runtimeType}');
    }
    if (!_ditutup) _tampilan.bukaMasuk();
  }
}
