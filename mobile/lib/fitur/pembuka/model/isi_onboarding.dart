// Bentuk data satu halaman onboarding.
//
// Teksnya ada di lib/aplikasi/konten_bawaan.dart.

/// Pilihan ilustrasi onboarding.
///
/// Model hanya menyebut namanya. Cara menggambarnya urusan folder tampilan.
enum JenisIlustrasi {
  /// Daftar ulasan di HP dengan kaca pembesar.
  daftarUlasan,

  /// Grafik batang jumlah keluhan.
  grafikTopik,

  /// HP dengan tanda centang.
  aksesPonsel,
}

/// Data satu halaman onboarding.
class IsiOnboarding {
  /// Membuat data satu halaman.
  const IsiOnboarding({
    required this.judul,
    required this.keterangan,
    required this.ilustrasi,
  });

  /// Judul besar. Tanda `\n` mengikuti pemenggalan baris pada desain.
  final String judul;

  /// Penjelasan singkat di bawah judul.
  final String keterangan;

  /// Gambar yang tampil di atas judul.
  final JenisIlustrasi ilustrasi;
}
