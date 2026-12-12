// Daftar warna aplikasi. Nilainya diambil dari gambar di docs/design/.

import 'package:flutter/painting.dart';

/// Semua warna yang dipakai bersama.
///
/// Halaman memakai nama di sini, bukan kode warna langsung, agar perubahan
/// warna cukup dilakukan satu kali.
abstract final class Warna {
  /// Ungu utama untuk unsur aktif, ikon, dan ilustrasi.
  static const utama = Color(0xFF6D28D9);

  /// Ungu tua untuk tautan dan penekanan.
  static const utamaTua = Color(0xFF4B16A8);

  /// Ungu terang untuk hiasan ilustrasi.
  static const utamaTerang = Color(0xFF8B5CF6);

  /// Ungu pucat untuk alas ikon dan kartu ilustrasi.
  static const utamaPucat = Color(0xFFEEE7FF);

  /// Ungu paling pucat untuk latar di belakang ilustrasi.
  static const utamaSamar = Color(0xFFF4EFFF);

  /// Titik indikator yang tidak aktif.
  static const indikatorPasif = Color(0xFFC4B3E4);

  /// Latar semua halaman.
  static const latar = Color(0xFFF8F7FC);

  /// Teks judul.
  static const teksJudul = Color(0xFF17152D);

  /// Teks isi dan keterangan.
  static const teksIsi = Color(0xFF686779);

  /// Sentimen positif.
  static const positif = Color(0xFF25B45B);

  /// Sentimen negatif dan pesan kesalahan.
  static const negatif = Color(0xFFFF5365);

  /// Bagian terisi pada bilah progres splash.
  static const progresSplash = Color(0xFFE0C5FF);

  /// Gradasi tombol utama dari atas ke bawah.
  static const gradasiTombol = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF803ADA), Color(0xFF4D17AA)],
  );

  /// Gradasi latar splash dari atas ke bawah.
  ///
  /// Warna tengahnya sama dengan `ungu_splash` di `android/`, yaitu layar awal
  /// sistem, agar perpindahan ke splash tidak terlihat meloncat.
  static const gradasiSplash = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF813BD0), Color(0xFF5019AB), Color(0xFF30106C)],
  );
}
