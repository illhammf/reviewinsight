// Kontrak antara presenter onboarding dan halamannya.

/// Perintah yang boleh diberikan presenter kepada halaman onboarding.
///
/// Presenter hanya mengenal kontrak ini, sehingga bisa diuji tanpa layar.
abstract interface class TampilanOnboarding {
  /// Menggeser layar ke halaman [indeks], dihitung mulai dari 0.
  void geserKe(int indeks);

  /// Memperbarui titik indikator dan tulisan tombol.
  void perbaruiPosisi({required int indeks, required bool halamanTerakhir});

  /// Meninggalkan onboarding menuju halaman masuk.
  void bukaMasuk();
}
