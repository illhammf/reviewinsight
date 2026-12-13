// Kartu satu ulasan: sentimen, rating, isi, dan tanggal (desain 12).

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../../../inti/format.dart';
import '../../../inti/kartu_putih.dart';
import '../../analisis/model/ulasan.dart';

/// Satu ulasan di dalam kartu putih.
///
/// Dipakai di Daftar Ulasan, Ulasan Topik, dan contoh ulasan di Detail Topik.
/// Nama penulis tidak pernah ditampilkan karena tidak disimpan (PRD 10).
class KartuUlasan extends StatelessWidget {
  /// Membuat kartu untuk [ulasan].
  ///
  /// [batasBaris] membatasi panjang teks. Teks lengkapnya ada di Detail
  /// Ulasan, yang dibuka dengan [saatDitekan].
  const KartuUlasan(
    this.ulasan, {
    this.batasBaris = 4,
    this.saatDitekan,
    super.key,
  });

  /// Ulasan yang ditampilkan.
  final Ulasan ulasan;

  /// Banyaknya baris teks paling banyak sebelum dipotong dengan "…".
  final int batasBaris;

  /// Aksi ketika kartu ditekan. Jika `null`, kartu tidak bisa ditekan.
  final VoidCallback? saatDitekan;

  /// Menyusun label, bintang, isi ulasan, dan tanggalnya.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return KartuPutih(
      jarak: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      saatDitekan: saatDitekan,
      isi: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Label di kiri dan bintang di kanan. Jika tidak muat dalam satu
          // baris, bintang turun ke baris berikutnya.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              LabelSentimen(ulasan.sentimen),
              if (ulasan.rating case final rating?) Bintang(rating),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '“${ulasan.teks}”',
            maxLines: batasBaris,
            overflow: TextOverflow.ellipsis,
            style: teks.bodyLarge?.copyWith(color: Warna.teksJudul),
          ),
          if (ulasan.tanggal case final tanggal?) ...[
            const SizedBox(height: 10),
            Text(
              formatTanggal(tanggal),
              style: teks.bodySmall?.copyWith(color: Warna.teksIsi),
            ),
          ],
        ],
      ),
    );
  }
}

/// Label "Positif", "Netral", atau "Negatif" dengan warnanya.
class LabelSentimen extends StatelessWidget {
  /// Membuat label untuk [sentimen].
  const LabelSentimen(this.sentimen, {super.key});

  /// Sentimen yang ditampilkan.
  final Sentimen sentimen;

  /// Memilih warna tulisan dan latar sesuai sentimen.
  ///
  /// Sedikit lebih besar daripada label kecil lain, mengikuti desain 12 dan
  /// 13, karena sentimen adalah keterangan utama setiap ulasan.
  @override
  Widget build(BuildContext context) {
    final (warnaTeks, warnaLatar) = switch (sentimen) {
      Sentimen.positif => (Warna.teksSelesai, Warna.latarSelesai),
      Sentimen.netral => (Warna.teksNetral, Warna.latarNetral),
      Sentimen.negatif => (Warna.kesalahan, Warna.latarGagal),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: warnaLatar,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        sentimen.label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(fontSize: 14, color: warnaTeks),
      ),
    );
  }
}

/// Satu bintang dan angka rating, misalnya "★ 5", seperti desain 12 dan 13.
class Bintang extends StatelessWidget {
  /// Membuat tanda untuk [rating] 1 sampai 5.
  const Bintang(this.rating, {super.key});

  /// Nilai rating dari pengulas.
  final int rating;

  /// Menyusun ikon dan angka. Pembaca layar mendengar kalimat lengkapnya.
  ///
  /// Ikon tidak ikut membesar bersama huruf, jadi ukurannya dihitung dari
  /// pembesaran huruf agar tetap seimbang dengan angkanya.
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Rating $rating dari 5',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.star_rounded,
          size: MediaQuery.textScalerOf(context).scale(24),
          color: Warna.bintang,
        ),
        const SizedBox(width: 4),
        Text('$rating', style: Theme.of(context).textTheme.titleMedium),
      ],
    ),
  );
}
