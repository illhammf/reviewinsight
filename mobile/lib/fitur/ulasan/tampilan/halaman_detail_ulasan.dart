// Halaman Detail Ulasan: teks lengkap dan keterangan satu ulasan (desain 13).

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../../../inti/bilah_judul.dart';
import '../../../inti/catatan_ai.dart';
import '../../../inti/format.dart';
import '../../../inti/kartu_putih.dart';
import '../../../inti/label_kecil.dart';
import '../../analisis/model/ulasan.dart';
import 'kartu_ulasan.dart';

/// Data yang dikirim saat membuka Detail Ulasan.
///
/// Ulasannya sudah ada di daftar, jadi langsung dikirim dan tidak perlu
/// dimuat ulang dari server.
class ArgumenDetailUlasan {
  /// Membuat argumen untuk [ulasan] dari aplikasi [namaAplikasi].
  const ArgumenDetailUlasan({
    required this.ulasan,
    required this.namaAplikasi,
    required this.dataContoh,
  });

  /// Ulasan yang dibuka.
  final Ulasan ulasan;

  /// Nama aplikasi yang diulas, untuk baris Aplikasi.
  final String namaAplikasi;

  /// Apakah label "Data contoh" perlu ditampilkan.
  final bool dataContoh;
}

/// Teks lengkap satu ulasan beserta tanggal, topik, aplikasi, dan keyakinan
/// model.
///
/// Baris yang datanya kosong tidak ditampilkan. Desain 13 menulis "Kategori",
/// tetapi di sini ditulis "Topik" sesuai istilah PRD 7.4.
class HalamanDetailUlasan extends StatelessWidget {
  /// Membuat halaman untuk [argumen].
  const HalamanDetailUlasan({required this.argumen, super.key});

  /// Ulasan yang dibuka beserta keterangannya.
  final ArgumenDetailUlasan argumen;

  /// Menyusun kartu ulasan, baris keterangan, dan catatan AI.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final ulasan = argumen.ulasan;
    return Scaffold(
      appBar: const BilahJudul(judul: 'Detail Ulasan'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            if (argumen.dataContoh) ...[
              const Align(
                alignment: Alignment.centerLeft,
                child: LabelKecil(teks: 'Data contoh'),
              ),
              const SizedBox(height: 14),
            ],
            KartuPutih(
              bergaris: false,
              jarak: const EdgeInsets.fromLTRB(22, 22, 22, 24),
              isi: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 18,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      LabelSentimen(ulasan.sentimen),
                      if (ulasan.rating case final rating?) Bintang(rating),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '“${ulasan.teks}”',
                    style: teks.bodyLarge?.copyWith(
                      fontSize: 19,
                      height: 1.6,
                      color: Warna.teksJudul,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            if (ulasan.tanggal case final tanggal?)
              _Baris(
                ikon: Icons.calendar_month_outlined,
                judul: 'Tanggal',
                isi: formatTanggal(tanggal),
              ),
            if (ulasan.namaTopik case final topik?)
              _Baris(
                ikon: Icons.folder_open_outlined,
                judul: 'Topik',
                isi: topik,
              ),
            _Baris(
              ikon: Icons.web_asset_outlined,
              judul: 'Aplikasi',
              isi: argumen.namaAplikasi,
            ),
            if (ulasan.skor case final skor?)
              _Baris(
                ikon: Icons.insights_outlined,
                judul: 'Keyakinan model',
                isi: '${(skor * 100).round()}%',
              ),
            const SizedBox(height: 4),
            CatatanAi(
              tambahan: ulasan.skor == null
                  ? null
                  : 'Keyakinan model adalah peluang yang diberikan model '
                        'untuk label ini, bukan jaminan labelnya benar.',
            ),
          ],
        ),
      ),
    );
  }
}

/// Satu baris keterangan: ikon, judul kecil, dan isinya.
class _Baris extends StatelessWidget {
  /// Membuat baris [judul] berisi [isi].
  const _Baris({required this.ikon, required this.judul, required this.isi});

  /// Ikon di kiri.
  final IconData ikon;

  /// Nama keterangan, misalnya "Tanggal".
  final String judul;

  /// Isi keterangan, misalnya "19 Jun 2025".
  final String isi;

  /// Menyusun ikon dan dua baris tulisan.
  ///
  /// [MergeSemantics] membuat pembaca layar membacanya sekaligus, misalnya
  /// "Tanggal, 19 Jun 2025".
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Icon(ikon, size: 28, color: Warna.teksNetral),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: teks.bodySmall?.copyWith(color: Warna.teksIsi),
                  ),
                  const SizedBox(height: 2),
                  Text(isi, style: teks.titleMedium?.copyWith(fontSize: 17)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
