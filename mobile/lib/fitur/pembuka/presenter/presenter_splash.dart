// Logika splash: menunggu sebentar, lalu menentukan halaman berikutnya.

import 'dart:async';
import 'dart:developer';

import '../model/penyimpanan_onboarding.dart';
import '../tampilan/kontrak_splash.dart';

/// Lama splash tampil pada pemakaian biasa.
const durasiSplashBawaan = Duration(seconds: 2);

/// Mengatur kapan splash berakhir dan ke mana pengguna diarahkan.
class PresenterSplash {
  /// Membuat presenter. [durasi] dapat dipersingkat saat pengujian.
  PresenterSplash({
    required this._tampilan,
    required this._penyimpanan,
    this.durasi = durasiSplashBawaan,
  });

  final TampilanSplash _tampilan;
  final PenyimpananOnboarding _penyimpanan;

  /// Lama menunggu sebelum pindah halaman.
  final Duration durasi;

  Timer? _timer;
  bool _ditutup = false;

  /// Mulai menghitung waktu. Dipanggil sekali saat halaman dibuka.
  void mulai() => _timer = Timer(durasi, _pilihHalaman);

  /// Membatalkan timer agar halaman yang sudah ditutup tidak diperintah lagi.
  void tutup() {
    _ditutup = true;
    _timer?.cancel();
  }

  /// Mengarahkan pengguna lama ke halaman masuk dan pengguna baru ke onboarding.
  Future<void> _pilihHalaman() async {
    var selesai = false;
    try {
      selesai = await _penyimpanan.sudahSelesai();
    } on Exception catch (kesalahan, jejak) {
      // Melihat onboarding sekali lagi lebih baik daripada tertahan di splash.
      log(
        'Gagal membaca status onboarding',
        error: kesalahan,
        stackTrace: jejak,
      );
    }

    // Halaman bisa saja ditutup selama menunggu penyimpanan di atas.
    if (_ditutup) return;
    selesai ? _tampilan.bukaMasuk() : _tampilan.bukaOnboarding();
  }
}
