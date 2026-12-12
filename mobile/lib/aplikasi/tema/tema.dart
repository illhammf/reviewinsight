// Tema aplikasi: font, ukuran teks, dan warna bawaan setiap komponen.

import 'package:flutter/material.dart';

import 'warna.dart';

/// Menyusun tema terang aplikasi.
///
/// Ukuran teks dihitung dari lebar teks pada desain. Nilai `height` adalah
/// jarak antarbaris dibagi ukuran huruf. `letterSpacing` dinolkan karena
/// bawaan Material merenggangkan huruf, sedangkan desain tidak.
ThemeData buatTema() {
  const teks = TextTheme(
    displaySmall: TextStyle(
      fontSize: 35,
      letterSpacing: 0,
      fontWeight: FontWeight.w700,
    ),
    headlineLarge: TextStyle(
      fontSize: 29,
      height: 35 / 29,
      letterSpacing: 0,
      fontWeight: FontWeight.w700,
    ),
    headlineMedium: TextStyle(
      fontSize: 27,
      height: 32 / 27,
      letterSpacing: 0,
      fontWeight: FontWeight.w700,
    ),
    bodyLarge: TextStyle(fontSize: 17, height: 26 / 17, letterSpacing: 0),
    bodyMedium: TextStyle(fontSize: 15, height: 22 / 15, letterSpacing: 0),
    labelLarge: TextStyle(
      fontSize: 17,
      letterSpacing: 0,
      fontWeight: FontWeight.w600,
    ),
    labelMedium: TextStyle(
      fontSize: 15,
      letterSpacing: 0,
      fontWeight: FontWeight.w600,
    ),
  );

  return ThemeData(
    fontFamily: 'Inter',
    colorScheme: ColorScheme.fromSeed(
      seedColor: Warna.utama,
      primary: Warna.utama,
      surface: Warna.latar,
      onSurface: Warna.teksJudul,
      onSurfaceVariant: Warna.teksIsi,
      error: Warna.kesalahan,
    ),
    scaffoldBackgroundColor: Warna.latar,
    textTheme: teks.apply(
      bodyColor: Warna.teksJudul,
      displayColor: Warna.teksJudul,
    ),
  );
}
