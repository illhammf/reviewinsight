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

  /// Sentimen negatif.
  static const negatif = Color(0xFFFF5365);

  /// Sentimen netral pada grafik.
  static const netral = Color(0xFFB2B5C4);

  /// Latar label sentimen netral.
  static const latarNetral = Color(0xFFF0F0F5);

  /// Tulisan label sentimen netral.
  static const teksNetral = Color(0xFF55566A);

  /// Bintang rating ulasan.
  static const bintang = Color(0xFFF5B301);

  /// Tulisan dan garis kesalahan isian. Lebih tua dari [negatif] agar tulisan
  /// kecil tetap mudah dibaca.
  static const kesalahan = Color(0xFFC62841);

  /// Garis tepi kolom isian dan tombol putih.
  static const garisTepi = Color(0xFFE7E4F0);

  /// Latar lingkaran foto di Profil, karena pengguna belum bisa memasang foto.
  static const latarFoto = Color(0xFFE3E5ED);

  /// Gambar orang di dalam lingkaran foto Profil.
  static const gambarFoto = Color(0xFF9DA1AF);

  /// Latar label status selesai.
  static const latarSelesai = Color(0xFFEAF7ED);

  /// Tulisan label status selesai.
  static const teksSelesai = Color(0xFF13733B);

  /// Latar label status diproses.
  static const latarDiproses = Color(0xFFFEF3D5);

  /// Tulisan label status diproses.
  static const teksDiproses = Color(0xFF8C5910);

  /// Latar label status gagal.
  static const latarGagal = Color(0xFFFFF0F2);

  /// Bagian terisi pada bilah progres splash.
  static const progresSplash = Color(0xFFE0C5FF);

  /// Gradasi tombol utama dari atas ke bawah.
  static const gradasiTombol = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF803ADA), Color(0xFF4D17AA)],
  );

  /// Gradasi batang positif di tab Sentimen, dari atas ke bawah.
  static const gradasiPositif = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF80DA95), positif],
  );

  /// Gradasi batang netral di tab Sentimen.
  static const gradasiNetral = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFD6D8E1), Color(0xFFAEB1C0)],
  );

  /// Gradasi batang negatif di tab Sentimen.
  static const gradasiNegatif = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFF97A2), negatif],
  );

  /// Gradasi alas logo di halaman Masuk.
  static const gradasiLogo = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFA96BFB), Color(0xFF4B16A8)],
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
