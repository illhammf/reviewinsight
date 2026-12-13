// Warna setiap sentimen dan tanda warnanya di keterangan grafik.

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../model/ulasan.dart';

/// Warna [sentimen] di semua grafik, agar hijau selalu berarti positif.
Color warnaSentimen(Sentimen sentimen) => switch (sentimen) {
  Sentimen.positif => Warna.positif,
  Sentimen.netral => Warna.netral,
  Sentimen.negatif => Warna.negatif,
};

/// Bulatan kecil berwarna diikuti tulisan, misalnya "● Positif (62%)".
///
/// Tulisannya selalu ada karena warna saja tidak cukup bagi orang yang sulit
/// membedakan warna.
class TandaWarna extends StatelessWidget {
  /// Membuat tanda berwarna [warna] dengan tulisan [teks].
  const TandaWarna({required this.warna, required this.teks, super.key});

  /// Warna bulatan.
  final Color warna;

  /// Tulisan di sebelah bulatan.
  final String teks;

  /// Menyusun bulatan dan tulisan dalam satu baris.
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
      ),
      const SizedBox(width: 9),
      Flexible(
        child: Text(
          teks,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontWeight: FontWeight.w500),
        ),
      ),
    ],
  );
}
