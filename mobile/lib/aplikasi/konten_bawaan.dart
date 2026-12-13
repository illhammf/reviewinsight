// Nama, tagline, dan isi onboarding. Satu-satunya tempat menulis teks ini.

import '../fitur/pembuka/model/isi_onboarding.dart';

/// Konten aplikasi yang dipakai selama belum ada konten dari server.
///
/// Menurut PRD 7.7, admin nantinya mengubah konten ini lewat panel admin dan
/// aplikasi mengambilnya dari server. Nilai di sini tetap dibutuhkan sebagai
/// cadangan saat server tidak dapat dihubungi.
///
/// Logo juga termasuk konten tersebut. Gambarnya ada di
/// `lib/inti/logo_aplikasi.dart`. Isi halaman Tentang Aplikasi ditambahkan ke
/// sini saat halamannya dibuat.
abstract final class KontenBawaan {
  /// Nama aplikasi.
  static const nama = 'ReviewInsight';

  /// Kalimat singkat di bawah nama pada splash.
  static const tagline = 'Analisis Ulasan Aplikasi\nMobile Berbahasa Indonesia';

  /// Halaman onboarding sesuai urutan tampil.
  static const onboarding = [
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
}
