// Halaman Tentang Aplikasi: identitas, versi, isi Tentang, dan lisensi.

import 'package:flutter/material.dart';

import '../../../aplikasi/konten_bawaan.dart';
import '../../../aplikasi/tema/warna.dart';
import '../../../aplikasi/versi_aplikasi.dart';
import '../../../inti/bilah_judul.dart';
import '../../../inti/catatan_ai.dart';
import '../../../inti/kotak_keterangan.dart';
import '../../../inti/logo_aplikasi.dart';
import 'menu_profil.dart';

/// Keterangan tentang aplikasi. Isinya tetap, jadi tidak memerlukan presenter.
///
/// Nama, tagline, dan isi Tentang diambil dari [KontenBawaan]. Menurut PRD 7.7
/// nantinya diambil dari server, dengan [KontenBawaan] sebagai cadangan.
class HalamanTentang extends StatelessWidget {
  /// Membuat halaman Tentang.
  ///
  /// [akunContoh] dan [analisisContoh] menentukan kalimat di kotak "Mode
  /// contoh". Jika keduanya `false`, kotak itu tidak ditampilkan.
  const HalamanTentang({
    required this.akunContoh,
    required this.analisisContoh,
    super.key,
  });

  /// Apakah layanan akun masih layanan contoh.
  final bool akunContoh;

  /// Apakah layanan analisis masih layanan contoh.
  final bool analisisContoh;

  /// Membuka daftar lisensi bawaan Flutter.
  ///
  /// Isinya terkumpul otomatis: Flutter, setiap package, dan font Inter yang
  /// didaftarkan di `lisensi_font.dart`.
  void _bukaLisensi(BuildContext context) => showLicensePage(
    context: context,
    applicationName: KontenBawaan.nama,
    applicationVersion: versiTerbaca(),
  );

  /// Menyusun logo, nama, versi, kotak Mode contoh, isi, dan tombol lisensi.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final catatanContoh = [
      if (akunContoh) TeksTetapTentang.modeContohAkun,
      if (analisisContoh) TeksTetapTentang.modeContohAnalisis,
    ];
    return Scaffold(
      appBar: const BilahJudul(judul: 'Tentang Aplikasi'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            const Center(child: LogoBerkotak()),
            const SizedBox(height: 15),
            Text(
              KontenBawaan.nama,
              textAlign: TextAlign.center,
              style: teks.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              KontenBawaan.tagline,
              textAlign: TextAlign.center,
              style: teks.bodyMedium?.copyWith(color: Warna.teksIsi),
            ),
            const SizedBox(height: 4),
            Text(
              'Versi ${versiTerbaca()}',
              textAlign: TextAlign.center,
              style: teks.bodySmall?.copyWith(color: Warna.teksIsi),
            ),
            if (catatanContoh.isNotEmpty) ...[
              const SizedBox(height: 24),
              KotakKeterangan(
                teks: ['Mode contoh.', ...catatanContoh].join(' '),
                ikon: Icons.science_outlined,
              ),
            ],
            const SizedBox(height: 24),
            for (final paragraf in KontenBawaan.tentang.split('\n\n')) ...[
              Text(paragraf, style: teks.bodyMedium),
              const SizedBox(height: 14),
            ],
            const SizedBox(height: 6),
            const CatatanAi(tambahan: TeksTetapTentang.catatanAi),
            const SizedBox(height: 24),
            KartuMenu(
              baris: [
                BarisMenu(
                  ikon: Icons.description_outlined,
                  teks: 'Lisensi open source',
                  saatDitekan: () => _bukaLisensi(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
