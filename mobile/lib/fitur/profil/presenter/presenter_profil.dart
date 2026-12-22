// Logika halaman Profil: keluar dari akun setelah dikonfirmasi.

import 'dart:developer';

import '../../akun/model/layanan_akun.dart';
import '../tampilan/kontrak_profil.dart';

/// Mengatur tombol Keluar di Profil.
///
/// Edit Profil, Ubah Kata Sandi, dan Tentang Aplikasi hanya membuka halaman,
/// jadi tidak diatur di sini.
class PresenterProfil {
  /// Membuat presenter Profil.
  PresenterProfil({required this._tampilan, required this._layanan});

  final TampilanProfil _tampilan;
  final LayananAkun _layanan;

  bool _sedangKeluar = false;
  bool _ditutup = false;

  /// Menandai halaman sudah ditutup agar tidak diperintah lagi.
  void tutup() => _ditutup = true;

  /// Bertanya dulu, lalu mengakhiri sesi dan kembali ke halaman Masuk.
  ///
  /// Pertanyaan mencegah salah tekan, karena setelah keluar pengguna harus
  /// mengetik kata sandi lagi.
  Future<void> keluar() async {
    if (_sedangKeluar) return;
    _sedangKeluar = true;
    if (!await _tampilan.konfirmasiKeluar() || _ditutup) {
      _sedangKeluar = false;
      return;
    }
    try {
      await _layanan.keluar();
    } on Exception catch (gangguan) {
      // Pengguna yang ingin keluar tidak boleh tertahan karena gangguan.
      log('Gagal mengakhiri sesi: ${gangguan.runtimeType}');
    }
    if (!_ditutup) _tampilan.bukaMasuk();
  }
}
