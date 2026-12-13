// Kartu satu ulasan: sentimen, rating, isi, dan tanggal.

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../../../inti/format.dart';
import '../../../inti/kartu_putih.dart';
import '../../../inti/label_kecil.dart';
import '../model/ulasan.dart';

/// Satu ulasan di dalam kartu putih.
///
/// Dipakai untuk contoh ulasan di Detail Topik, dan nanti di Daftar Ulasan.
class KartuUlasan extends StatelessWidget {
  /// Membuat kartu untuk [ulasan].
  const KartuUlasan(this.ulasan, {super.key});

  /// Ulasan yang ditampilkan.
  final Ulasan ulasan;

  /// Menyusun label, bintang, isi ulasan, dan tanggalnya.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return KartuPutih(
      jarak: const EdgeInsets.all(16),
      isi: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Wrap memindahkan bintang ke baris bawah jika tidak muat.
          Wrap(
            spacing: 12,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              LabelSentimen(ulasan.sentimen),
              if (ulasan.rating case final rating?) _Bintang(rating),
            ],
          ),
          const SizedBox(height: 10),
          Text('“${ulasan.teks}”', style: teks.bodyMedium),
          if (ulasan.tanggal case final tanggal?) ...[
            const SizedBox(height: 8),
            Text(
              formatTanggal(tanggal),
              style: teks.labelSmall?.copyWith(color: Warna.teksIsi),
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
  @override
  Widget build(BuildContext context) {
    final (warnaTeks, warnaLatar) = switch (sentimen) {
      Sentimen.positif => (Warna.teksSelesai, Warna.latarSelesai),
      Sentimen.netral => (Warna.teksNetral, Warna.latarNetral),
      Sentimen.negatif => (Warna.kesalahan, Warna.latarGagal),
    };
    return LabelKecil(
      teks: sentimen.label,
      warnaTeks: warnaTeks,
      warnaLatar: warnaLatar,
    );
  }
}

/// Lima bintang, terisi sebanyak [rating].
class _Bintang extends StatelessWidget {
  /// Membuat bintang untuk [rating] 1 sampai 5.
  const _Bintang(this.rating);

  /// Nilai rating dari pengulas.
  final int rating;

  /// Menyusun lima ikon bintang. Pembaca layar mendengar angkanya saja.
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Rating $rating dari 5',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            i <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
            size: 18,
            color: i <= rating ? Warna.bintang : Warna.netral,
          ),
      ],
    ),
  );
}
