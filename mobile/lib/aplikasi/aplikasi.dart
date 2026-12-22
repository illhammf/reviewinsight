// Widget paling luar: menyatukan tema, rute, dan semua halaman.

import 'package:flutter/material.dart';

import '../fitur/akun/model/layanan_akun.dart';
import '../fitur/akun/model/pengguna.dart';
import '../fitur/akun/model/penyimpanan_email.dart';
import '../fitur/akun/tampilan/halaman_atur_ulang_sandi.dart';
import '../fitur/akun/tampilan/halaman_daftar.dart';
import '../fitur/akun/tampilan/halaman_lupa_sandi.dart';
import '../fitur/akun/tampilan/halaman_masuk.dart';
import '../fitur/analisis/model/analisis.dart';
import '../fitur/analisis/model/berkas_csv.dart';
import '../fitur/analisis/model/layanan_analisis.dart';
import '../fitur/analisis/tampilan/halaman_detail_analisis.dart';
import '../fitur/pembuka/model/penyimpanan_onboarding.dart';
import '../fitur/pembuka/presenter/presenter_splash.dart';
import '../fitur/pembuka/tampilan/halaman_onboarding.dart';
import '../fitur/pembuka/tampilan/halaman_splash.dart';
import '../fitur/profil/tampilan/halaman_edit_profil.dart';
import '../fitur/profil/tampilan/halaman_tentang.dart';
import '../fitur/profil/tampilan/halaman_ubah_sandi.dart';
import '../fitur/topik/tampilan/halaman_detail_topik.dart';
import '../fitur/ulasan/tampilan/halaman_detail_ulasan.dart';
import '../fitur/ulasan/tampilan/halaman_ulasan_topik.dart';
import '../fitur/unggah/model/pemeriksa_berkas.dart';
import '../fitur/unggah/model/pemilih_berkas.dart';
import '../fitur/unggah/tampilan/halaman_status_proses.dart';
import '../fitur/unggah/tampilan/halaman_unggah.dart';
import 'kerangka_utama.dart';
import 'konten_bawaan.dart';
import 'rute.dart';
import 'tema/tema.dart';

/// Aplikasi ReviewInsight secara keseluruhan.
class AplikasiReviewInsight extends StatelessWidget {
  /// Membuat aplikasi. [durasiSplash] dapat dipersingkat saat pengujian.
  const AplikasiReviewInsight({
    required this.penyimpanan,
    required this.penyimpananEmail,
    required this.layananAkun,
    required this.layananAnalisis,
    required this.pemilihBerkas,
    this.pemeriksaBerkas = periksaDiLatar,
    this.durasiSplash = durasiSplashBawaan,
    super.key,
  });

  /// Tempat mencatat apakah onboarding sudah dilihat.
  final PenyimpananOnboarding penyimpanan;

  /// Tempat mencatat email untuk pilihan "Ingat saya".
  final PenyimpananEmail penyimpananEmail;

  /// Layanan yang menangani masuk, daftar, lupa kata sandi, dan profil.
  final LayananAkun layananAkun;

  /// Layanan yang menyediakan, menerima, dan menghapus analisis.
  final LayananAnalisis layananAnalisis;

  /// Pembuka pemilih file untuk Unggah Dataset.
  final PemilihBerkas pemilihBerkas;

  /// Pemeriksa file sebelum dikirim. Pengujian memakai versi tanpa isolate.
  final Future<HasilPemeriksaan> Function(BerkasCsv berkas) pemeriksaBerkas;

  /// Lama splash tampil sebelum pindah halaman.
  final Duration durasiSplash;

  /// Menghubungkan setiap nama rute dengan halamannya.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: KontenBawaan.nama,
      debugShowCheckedModeBanner: false,
      theme: buatTema(),
      initialRoute: Rute.splash,
      navigatorObservers: [pengamatRute],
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
        Rute.beranda: (context) => KerangkaUtama(
          pengguna: _argumen<Pengguna>(context),
          layananAkun: layananAkun,
          layananAnalisis: layananAnalisis,
        ),
        Rute.unggah: (context) => HalamanUnggah(
          layanan: layananAnalisis,
          pemilih: pemilihBerkas,
          periksa: pemeriksaBerkas,
          isianAwal:
              ModalRoute.of(context)!.settings.arguments as ArgumenUnggah?,
        ),
        // Analisis yang selesai membuka hasilnya. Yang lain membuka Status
        // Proses, termasuk yang gagal, agar alasannya terbaca.
        Rute.detailAnalisis: (context) {
          final analisis = _argumen<Analisis>(context);
          return switch (analisis.status) {
            Selesai(:final hasil) => HalamanDetailAnalisis(
              analisis: analisis,
              hasil: hasil,
              layanan: layananAnalisis,
            ),
            _ => HalamanStatusProses(
              analisis: analisis,
              layanan: layananAnalisis,
            ),
          };
        },
        Rute.detailTopik: (context) => HalamanDetailTopik(
          argumen: _argumen<ArgumenDetailTopik>(context),
          layanan: layananAnalisis,
        ),
        Rute.ulasanTopik: (context) => HalamanUlasanTopik(
          argumen: _argumen<ArgumenUlasanTopik>(context),
          layanan: layananAnalisis,
        ),
        Rute.detailUlasan: (context) => HalamanDetailUlasan(
          argumen: _argumen<ArgumenDetailUlasan>(context),
        ),
        Rute.editProfil: (context) => HalamanEditProfil(
          layanan: layananAkun,
          pengguna: _argumen<Pengguna>(context),
        ),
        Rute.ubahSandi: (_) => HalamanUbahSandi(layanan: layananAkun),
        // Kotak "Mode contoh" hilang sendiri saat layanan API dipasang,
        // karena layanan API tidak memakai kedua penanda ini.
        Rute.tentang: (_) => HalamanTentang(
          akunContoh: layananAkun is PunyaModeContoh,
          analisisContoh: layananAnalisis is PunyaDataContoh,
        ),
      },
    );
  }

  /// Mengambil data yang dikirim bersama perpindahan halaman.
  static T _argumen<T>(BuildContext context) =>
      ModalRoute.of(context)!.settings.arguments! as T;
}
