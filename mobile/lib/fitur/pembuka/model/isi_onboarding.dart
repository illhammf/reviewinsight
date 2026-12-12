// Isi ketiga halaman onboarding. Teksnya sama dengan docs/design/02 sampai 04.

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

/// Halaman onboarding sesuai urutan tampil.
const daftarIsiOnboarding = [
  IsiOnboarding(
    judul: 'Analisis Ulasan\ndengan AI',
    keterangan:
        'Ubah ribuan ulasan menjadi ringkasan sentimen dan topik yang mudah '
        'dipahami.',
    ilustrasi: JenisIlustrasi.daftarUlasan,
  ),
  IsiOnboarding(
    judul: 'Temukan\nTopik Keluhan',
    keterangan:
        'Ketahui tema yang sering muncul dari ulasan pengguna, seperti '
        'masalah login, performa, dan lainnya.',
    ilustrasi: JenisIlustrasi.grafikTopik,
  ),
  IsiOnboarding(
    judul: 'Akses di Mana Saja',
    keterangan:
        'Lihat hasil analisis, daftar ulasan, dan riwayat analisis kapan pun '
        'melalui aplikasi mobile.',
    ilustrasi: JenisIlustrasi.aksesPonsel,
  ),
];
