// Bagian atas Detail Analisis: logo, nama, dan keterangan analisis.

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../../../inti/label_kecil.dart';
import '../../../inti/logo_aplikasi.dart';
import '../model/analisis.dart';
import 'kartu_analisis.dart';

/// Logo, nama analisis, keterangannya, dan label "Data contoh" jika perlu.
///
/// Desain 09 memakai logo aplikasi yang diulas. Logo seperti itu tidak ada di
/// data, jadi logo ReviewInsight yang dipakai.
class KepalaAnalisis extends StatelessWidget {
  /// Membuat kepala untuk [analisis].
  const KepalaAnalisis({
    required this.analisis,
    required this.dataContoh,
    super.key,
  });

  /// Analisis yang dibuka.
  final Analisis analisis;

  /// Apakah label "Data contoh" ditampilkan.
  final bool dataContoh;

  /// Menyusun logo di kiri dan tulisan di kanan.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 62,
          height: 62,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Warna.utamaPucat,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const LogoBerkotak(sisi: 38),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(analisis.nama, style: teks.titleMedium),
              const SizedBox(height: 4),
              Text(
                keteranganAnalisis(analisis),
                style: teks.bodyMedium?.copyWith(color: Warna.teksIsi),
              ),
              if (dataContoh) ...[
                const SizedBox(height: 6),
                const LabelKecil(teks: 'Data contoh'),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
