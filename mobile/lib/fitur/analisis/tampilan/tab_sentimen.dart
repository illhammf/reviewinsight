// Isi tab Sentimen di Detail Analisis (desain 10).

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../../../inti/catatan_ai.dart';
import '../../../inti/kotak_keterangan.dart';
import '../model/analisis.dart';
import '../model/ulasan.dart';
import 'grafik_batang.dart';
import 'grafik_tren.dart';
import 'kontrak_detail_analisis.dart';
import 'tanda_warna.dart';

/// Grafik batang sentimen, tren waktu, dan catatan AI.
class TabSentimen extends StatelessWidget {
  /// Membuat tab untuk [hasil] dengan keadaan [tren].
  const TabSentimen({required this.hasil, required this.tren, super.key});

  /// Jumlah setiap sentimen.
  final HasilSentimen hasil;

  /// Keputusan presenter: grafik tren tampil atau diganti penjelasan.
  final KeadaanTren tren;

  /// Menyusun bagian-bagian tab dari atas ke bawah.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Distribusi Sentimen', style: teks.titleMedium),
        const SizedBox(height: 24),
        GrafikBatang(hasil: hasil),
        const SizedBox(height: 26),
        const Divider(height: 1, color: Warna.garisTepi),
        const SizedBox(height: 26),
        Text('Tren Sentimen', style: teks.titleMedium),
        const SizedBox(height: 14),
        ...switch (tren) {
          TrenTampil(:final tren, :final catatan) => [
            // Desain 10 tidak punya keterangan warna. Keterangan ditambahkan
            // karena garisnya kini tiga.
            Wrap(
              spacing: 18,
              runSpacing: 8,
              children: [
                for (final sentimen in Sentimen.values)
                  TandaWarna(
                    warna: warnaSentimen(sentimen),
                    teks: sentimen.label,
                  ),
              ],
            ),
            const SizedBox(height: 18),
            GrafikTren(tren: tren),
            if (catatan != null) ...[
              const SizedBox(height: 12),
              Text(
                catatan,
                style: teks.bodySmall?.copyWith(color: Warna.teksIsi),
              ),
            ],
          ],
          TrenTidakTampil(:final alasan) => [KotakKeterangan(teks: alasan)],
        },
        const SizedBox(height: 20),
        const CatatanAi(),
      ],
    );
  }
}
