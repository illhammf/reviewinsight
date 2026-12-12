// Widget paling luar: menyatukan tema, rute, dan semua halaman.

import 'package:flutter/material.dart';

import '../fitur/akun/model/layanan_akun.dart';
import '../fitur/akun/model/pengguna.dart';
import '../fitur/akun/model/penyimpanan_email.dart';
import '../fitur/akun/tampilan/halaman_atur_ulang_sandi.dart';
import '../fitur/akun/tampilan/halaman_daftar.dart';
import '../fitur/akun/tampilan/halaman_lupa_sandi.dart';
import '../fitur/akun/tampilan/halaman_masuk.dart';
import '../fitur/beranda/tampilan/halaman_beranda.dart';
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
    required this.penyimpananEmail,
    required this.layananAkun,
    this.durasiSplash = durasiSplashBawaan,
    super.key,
  });

  /// Tempat mencatat apakah onboarding sudah dilihat.
  final PenyimpananOnboarding penyimpanan;

  /// Tempat mencatat email untuk pilihan "Ingat saya".
  final PenyimpananEmail penyimpananEmail;

  /// Layanan yang menangani masuk, daftar, dan lupa kata sandi.
  final LayananAkun layananAkun;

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
        Rute.masuk: (_) => HalamanMasuk(
          layanan: layananAkun,
          penyimpananEmail: penyimpananEmail,
        ),
        Rute.daftar: (_) => HalamanDaftar(layanan: layananAkun),
        Rute.lupaSandi: (_) => HalamanLupaSandi(layanan: layananAkun),
        Rute.aturUlangSandi: (context) => HalamanAturUlangSandi(
          layanan: layananAkun,
          email: _argumen<String>(context),
        ),
        Rute.beranda: (context) => HalamanBeranda(
          layanan: layananAkun,
          pengguna: _argumen<Pengguna>(context),
        ),
      },
    );
  }

  /// Mengambil data yang dikirim bersama perpindahan halaman.
  static T _argumen<T>(BuildContext context) =>
      ModalRoute.of(context)!.settings.arguments! as T;
}
