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
    headlineSmall: TextStyle(
      fontSize: 23,
      height: 30 / 23,
      letterSpacing: 0,
      fontWeight: FontWeight.w700,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      height: 28 / 22,
      letterSpacing: 0,
      fontWeight: FontWeight.w700,
    ),
    titleMedium: TextStyle(
      fontSize: 18,
      height: 24 / 18,
      letterSpacing: 0,
      fontWeight: FontWeight.w700,
    ),
    bodyLarge: TextStyle(fontSize: 17, height: 26 / 17, letterSpacing: 0),
    bodyMedium: TextStyle(fontSize: 15, height: 22 / 15, letterSpacing: 0),
    bodySmall: TextStyle(fontSize: 14, height: 20 / 14, letterSpacing: 0),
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
    labelSmall: TextStyle(fontSize: 12, height: 16 / 12, letterSpacing: 0),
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
    // Tanpa ini Material memberi dialog warna abu-abu keunguan buatannya.
    dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
    // Tab di Detail Analisis: ungu dan bergaris bawah jika aktif (desain 09).
    tabBarTheme: const TabBarThemeData(
      labelColor: Warna.utama,
      unselectedLabelColor: Warna.teksIsi,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: Warna.garisTepi,
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(color: Warna.utama, width: 3),
        borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
      ),
      labelStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 15,
        letterSpacing: 0,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 15,
        letterSpacing: 0,
        fontWeight: FontWeight.w600,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 64,
      backgroundColor: Colors.white,
      // Desain hanya membedakan menu aktif dengan warna, tanpa alas.
      indicatorColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (keadaan) => IconThemeData(size: 26, color: _warnaMenu(keadaan)),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (keadaan) => TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          letterSpacing: 0,
          color: _warnaMenu(keadaan),
          fontWeight: keadaan.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w400,
        ),
      ),
    ),
    textTheme: teks.apply(
      bodyColor: Warna.teksJudul,
      displayColor: Warna.teksJudul,
    ),
  );
}

/// Warna ikon dan tulisan menu bawah: ungu jika aktif, abu-abu jika tidak.
Color _warnaMenu(Set<WidgetState> keadaan) =>
    keadaan.contains(WidgetState.selected) ? Warna.utama : Warna.teksIsi;
