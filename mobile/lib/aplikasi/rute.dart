// Daftar nama rute, yaitu alamat setiap halaman di dalam aplikasi.

import 'package:flutter/widgets.dart';

/// Nama semua rute.
///
/// Dikumpulkan di satu tempat agar salah ketik langsung ketahuan saat kode
/// diperiksa, bukan saat aplikasi berjalan.
abstract final class Rute {
  /// Halaman pertama saat aplikasi dibuka.
  static const splash = '/';

  /// Perkenalan tiga halaman untuk pengguna baru.
  static const onboarding = '/onboarding';

  /// Halaman masuk ke akun.
  static const masuk = '/masuk';

  /// Pembuatan akun baru.
  static const daftar = '/daftar';

  /// Permintaan kode untuk mengatur ulang kata sandi.
  static const lupaSandi = '/lupa-sandi';

  /// Pengisian kode dan kata sandi baru. Argumennya email (`String`).
  static const aturUlangSandi = '/atur-ulang-sandi';

  /// Halaman utama dengan menu bawah. Argumennya data `Pengguna`.
  static const beranda = '/beranda';

  /// Unggah Dataset untuk analisis baru. Argumennya boleh kosong, atau
  /// `ArgumenUnggah` untuk mengisi nama dari Unggah Ulang.
  static const unggah = '/unggah';

  /// Hasil satu analisis jika sudah selesai, atau Status Proses jika belum.
  /// Argumennya data `Analisis`.
  static const detailAnalisis = '/detail-analisis';

  /// Kata kunci dan contoh ulasan satu topik. Argumennya
  /// `ArgumenDetailTopik`.
  static const detailTopik = '/detail-topik';

  /// Semua ulasan satu topik. Argumennya `ArgumenUlasanTopik`.
  static const ulasanTopik = '/ulasan-topik';

  /// Teks lengkap dan keterangan satu ulasan. Argumennya
  /// `ArgumenDetailUlasan`.
  static const detailUlasan = '/detail-ulasan';

  /// Pengubahan nama. Argumennya data `Pengguna`. Saat ditutup, halaman ini
  /// mengembalikan `Pengguna` yang baru, atau `null` jika tidak ada perubahan.
  static const editProfil = '/edit-profil';

  /// Penggantian kata sandi. Mengembalikan `true` jika berhasil.
  static const ubahSandi = '/ubah-sandi';

  /// Keterangan aplikasi, versi, dan lisensi.
  static const tentang = '/tentang';
}

/// Pengamat perpindahan halaman, dipasang di `MaterialApp`.
///
/// Halaman utama memakainya untuk mengetahui kapan pengguna kembali dari
/// halaman lain, misalnya setelah mengunggah file, lalu memuat ulang data.
/// Hanya `PageRoute` yang diamati, sehingga dialog dan lembar bawah yang
/// ditutup tidak ikut memicu muat ulang.
final pengamatRute = RouteObserver<PageRoute<void>>();
