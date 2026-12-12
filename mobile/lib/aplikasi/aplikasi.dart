// Widget paling luar: menyatukan tema, rute, dan semua halaman.

import 'package:flutter/material.dart';

import '../fitur/akun/tampilan/halaman_masuk.dart';
import '../fitur/pembuka/model/penyimpanan_onboarding.dart';
import '../fitur/pembuka/presenter/presenter_splash.dart';
import '../fitur/pembuka/tampilan/halaman_onboarding.dart';
import '../fitur/pembuka/tampilan/halaman_splash.dart';
import 'rute.dart';
import 'tema/tema.dart';

/// Aplikasi ReviewInsight secara keseluruhan.
class AplikasiReviewInsight extends StatelessWidget {
  /// Membuat aplikasi. [durasiSplash] dapat dipersingkat saat pengujian.
  const AplikasiReviewInsight({
    required this.penyimpanan,
    this.durasiSplash = durasiSplashBawaan,
    super.key,
  });

  /// Tempat mencatat apakah onboarding sudah dilihat.
  final PenyimpananOnboarding penyimpanan;

  /// Lama splash tampil sebelum pindah halaman.
  final Duration durasiSplash;

  /// Menghubungkan setiap nama rute dengan halamannya.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ReviewInsight',
      debugShowCheckedModeBanner: false,
      theme: buatTema(),
      initialRoute: Rute.splash,
      routes: {
        Rute.splash: (_) =>
            HalamanSplash(penyimpanan: penyimpanan, durasi: durasiSplash),
        Rute.onboarding: (_) => HalamanOnboarding(penyimpanan: penyimpanan),
        Rute.masuk: (_) => const HalamanMasuk(),
      },
    );
  }
}
