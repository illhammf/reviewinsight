// Logika onboarding: perpindahan halaman dan pencatatan selesai.

import 'dart:developer';

import '../model/penyimpanan_onboarding.dart';
import '../tampilan/kontrak_onboarding.dart';

/// Mengatur tombol Lanjut, Lewati, dan Mulai pada onboarding.
class PresenterOnboarding {
  /// Membuat presenter untuk onboarding sebanyak [jumlahHalaman].
  PresenterOnboarding({
    required this._tampilan,
    required this._penyimpanan,
    required this.jumlahHalaman,
  });

  final TampilanOnboarding _tampilan;
  final PenyimpananOnboarding _penyimpanan;

  /// Banyaknya halaman onboarding.
  final int jumlahHalaman;

  int _indeks = 0;
  bool _sedangMenyelesaikan = false;
  bool _ditutup = false;

  /// Menentukan apakah tombol utama harus menyelesaikan onboarding.
  bool get _halamanTerakhir => _indeks == jumlahHalaman - 1;

  /// Mencatat halaman yang sedang tampil, baik karena tombol maupun geseran.
  void halamanBerubah(int indeks) {
    _indeks = indeks;
    _tampilan.perbaruiPosisi(indeks: indeks, halamanTerakhir: _halamanTerakhir);
  }

  /// Menangani tombol utama: maju satu halaman, atau selesai di halaman akhir.
  Future<void> lanjut() async {
    if (_halamanTerakhir) return _selesaikan();
    _tampilan.geserKe(_indeks + 1);
  }

  /// Menangani tombol Lewati.
  Future<void> lewati() => _selesaikan();

  /// Menandai halaman sudah ditutup agar tidak diperintah lagi.
  void tutup() => _ditutup = true;

  /// Mencatat onboarding selesai, lalu membuka halaman masuk.
  Future<void> _selesaikan() async {
    // Mencegah ketukan ganda membuka halaman masuk dua kali.
    if (_sedangMenyelesaikan) return;
    _sedangMenyelesaikan = true;

    try {
      await _penyimpanan.tandaiSelesai();
    } on Exception catch (kesalahan, jejak) {
      // Akibatnya hanya onboarding muncul lagi nanti, jadi tetap lanjutkan.
      log(
        'Gagal menyimpan status onboarding',
        error: kesalahan,
        stackTrace: jejak,
      );
    }

    if (!_ditutup) _tampilan.bukaMasuk();
  }
}
