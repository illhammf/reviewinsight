// Kontrak antara presenter splash dan halamannya.

/// Perintah yang boleh diberikan presenter kepada halaman splash.
///
/// Presenter hanya mengenal kontrak ini, sehingga bisa diuji tanpa layar.
abstract interface class TampilanSplash {
  /// Pindah ke perkenalan untuk pengguna baru.
  void bukaOnboarding();

  /// Pindah ke halaman masuk untuk pengguna lama.
  void bukaMasuk();
}
