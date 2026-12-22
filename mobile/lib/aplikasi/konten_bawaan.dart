// Nama, tagline, isi onboarding, dan isi halaman Tentang Aplikasi.
// Satu-satunya tempat menulis teks ini, agar mudah ditinjau.
//
// Isi Tentang hanya memuat hal yang dapat dibuktikan. Bukti setiap kalimatnya
// ada di docs/laporan/016-profil.md. Jika mengubahnya, perbarui juga daftar
// bukti itu.

import '../fitur/pembuka/model/isi_onboarding.dart';

/// Konten aplikasi yang dipakai selama belum ada konten dari server.
///
/// Menurut PRD 7.7, admin nantinya mengubah konten ini lewat panel admin dan
/// aplikasi mengambilnya dari server. Nilai di sini tetap dibutuhkan sebagai
/// cadangan saat server tidak dapat dihubungi.
///
/// Logo juga termasuk konten tersebut. Gambarnya ada di
/// `lib/inti/logo_aplikasi.dart`.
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

  /// Isi halaman Tentang Aplikasi.
  ///
  /// Bentuknya sama dengan kolom `pengaturan_aplikasi.tentang` di PRD 8:
  /// teks biasa, dan setiap paragraf dipisah satu baris kosong.
  static const tentang =
      'ReviewInsight membantu Anda memahami kumpulan ulasan aplikasi mobile '
      'berbahasa Indonesia. Anda mengunggah file CSV berisi ulasan, lalu '
      'setiap ulasan diberi label sentimen positif, netral, atau negatif. '
      'Ulasan negatif dikelompokkan menjadi topik keluhan jika jumlahnya '
      'minimal 20.'
      '\n\n'
      'File CSV wajib memiliki kolom ulasan. Kolom rating (angka 1 sampai 5) '
      'dan tanggal (YYYY-MM-DD) boleh disertakan. Ukuran file paling besar '
      '5 MB dengan paling banyak 5.000 baris data.'
      '\n\n'
      'Persentase topik dihitung dari jumlah ulasan negatif, bukan dari '
      'seluruh ulasan.'
      '\n\n'
      'Ulasan tidak diambil otomatis dari Google Play Store. Analisis hanya '
      'ditujukan untuk ulasan berbahasa Indonesia.'
      '\n\n'
      'Dari file, hanya teks ulasan, rating, dan tanggal yang dipakai. Kolom '
      'lain, termasuk nama penulis ulasan, tidak disimpan. Aplikasi ini tidak '
      'menyimpan kata sandi Anda. Email disimpan di HP hanya jika Anda memilih '
      '"Ingat saya".'
      '\n\n'
      'ReviewInsight dikembangkan oleh Ilham Firmansyah sebagai tugas akhir '
      'mata kuliah Pemrograman Mobile (CIE 511), Program Studi Teknik '
      'Informatika, Fakultas Ilmu Komputer, Universitas Esa Unggul.';
}

/// Teks tetap di halaman Tentang Aplikasi yang tidak ikut diubah admin.
///
/// Berbeda dengan [KontenBawaan], teks ini tidak akan diambil dari server.
abstract final class TeksTetapTentang {
  /// Kalimat kotak "Mode contoh" selama layanan akun contoh dipakai.
  static const modeContohAkun =
      'Akun baru, nama, dan kata sandi yang diubah hanya tersimpan selama '
      'aplikasi terbuka. Kode atur ulang kata sandi tidak dikirim ke email, '
      'tetapi ditampilkan di layar.';

  /// Kalimat kotak "Mode contoh" selama layanan analisis contoh dipakai.
  static const modeContohAnalisis =
      'Analisis yang tampil saat pertama masuk adalah data karangan. Saat '
      'aplikasi dibuka ulang, analisis baru hilang dan analisis yang dihapus '
      'muncul lagi. Sentimen dan topik dari file unggahan ditebak dari daftar '
      'kata, bukan oleh AI.';

  /// Lanjutan kalimat "Hasil prediksi AI dapat keliru." (PRD 9).
  static const catatanAi =
      'Teks asli setiap ulasan selalu dapat dibuka untuk diperiksa.';
}
