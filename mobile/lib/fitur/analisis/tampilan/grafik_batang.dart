// Grafik batang pembagian sentimen di tab Sentimen (desain 10).

import 'dart:math';

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../../../inti/format.dart';
import '../model/analisis.dart';

/// Tiga batang: positif, netral, dan negatif.
///
/// Batang dibuat dari [Container] biasa. Tingginya sebanding dengan jumlah
/// ulasan, dan batang tertinggi setinggi [tinggiMaksimal].
class GrafikBatang extends StatelessWidget {
  /// Membuat grafik untuk [hasil].
  const GrafikBatang({
    required this.hasil,
    this.tinggiMaksimal = 140,
    super.key,
  });

  /// Jumlah setiap sentimen.
  final HasilSentimen hasil;

  /// Tinggi batang terbesar dalam piksel logis.
  final double tinggiMaksimal;

  /// Menyusun batang di baris atas dan namanya di baris bawah.
  ///
  /// Dua baris terpisah membuat alas batang tetap sejajar walaupun nama di
  /// bawahnya turun menjadi dua baris saat huruf diperbesar.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final persen = hasil.persen;
    final batang = [
      ('Positif', hasil.positif, persen.positif, Warna.gradasiPositif),
      ('Netral', hasil.netral, persen.netral, Warna.gradasiNetral),
      ('Negatif', hasil.negatif, persen.negatif, Warna.gradasiNegatif),
    ];
    // Paling kecil 1 agar tidak membagi dengan nol jika belum ada ulasan.
    final terbesar = max(1, [for (final b in batang) b.$2].reduce(max));

    return Semantics(
      label: [
        for (final (nama, jumlah, persen, _) in batang)
          '$nama ${formatAngka(jumlah)} ulasan, $persen persen',
      ].join('. '),
      excludeSemantics: true,
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (_, jumlah, persen, gradasi) in batang)
                Expanded(
                  child: Column(
                    children: [
                      Text('$persen%', style: teks.titleMedium),
                      const SizedBox(height: 8),
                      LayoutBuilder(
                        builder: (context, batas) => Container(
                          width: min(84, batas.maxWidth * 0.76),
                          // Paling pendek 4 agar batang 0% tetap terlihat.
                          height: max(4, tinggiMaksimal * jumlah / terbesar),
                          decoration: BoxDecoration(
                            gradient: gradasi,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (nama, jumlah, _, _) in batang)
                Expanded(
                  child: Column(
                    children: [
                      Text(nama, textAlign: TextAlign.center),
                      Text(
                        '${formatAngka(jumlah)} ulasan',
                        textAlign: TextAlign.center,
                        style: teks.labelSmall?.copyWith(color: Warna.teksIsi),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
