// Isi tab Ringkasan di Detail Analisis (desain 09).

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../../../inti/catatan_ai.dart';
import '../model/analisis.dart';
import '../model/ulasan.dart';
import 'catatan_berkas.dart';
import 'grafik_donat.dart';
import 'tanda_warna.dart';

/// Diagram donat, keterangannya, intisari, keterangan file, dan catatan AI.
class TabRingkasan extends StatelessWidget {
  /// Membuat tab untuk [hasil] dengan kalimat [intisari].
  ///
  /// [berkas] kosong untuk analisis contoh lama, dan catatannya tidak tampil.
  const TabRingkasan({
    required this.hasil,
    required this.intisari,
    this.berkas,
    super.key,
  });

  /// Jumlah setiap sentimen.
  final HasilSentimen hasil;

  /// Kalimat ringkasan buatan presenter.
  final String intisari;

  /// Keterangan file yang diunggah, jika ada.
  final KeteranganBerkas? berkas;

  /// Garis tengah donat, sama dengan desain 09.
  static const _diameterDonat = 180.0;

  /// Menyusun bagian-bagian tab dari atas ke bawah.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Distribusi Sentimen', style: teks.titleMedium),
        const SizedBox(height: 24),
        _donatDanKeterangan(context),
        const SizedBox(height: 30),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Warna.utamaPucat,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Intisari Analisis', style: teks.titleMedium),
              const SizedBox(height: 8),
              Text(intisari, style: teks.bodyMedium?.copyWith(fontSize: 16)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (berkas case final berkas?) ...[
          CatatanBerkas(berkas),
          const SizedBox(height: 10),
        ],
        const CatatanAi(),
      ],
    );
  }

  /// Donat dengan keterangan di kanannya, atau di bawahnya jika tidak muat.
  Widget _donatDanKeterangan(BuildContext context) {
    final persen = hasil.persen;
    final keterangan = [
      for (final (sentimen, nilai) in [
        (Sentimen.positif, persen.positif),
        (Sentimen.netral, persen.netral),
        (Sentimen.negatif, persen.negatif),
      ])
        TandaWarna(
          warna: warnaSentimen(sentimen),
          teks: '${sentimen.label} ($nilai%)',
        ),
    ];
    // Perkiraan lebar keterangan terpanjang, ikut membesar bersama huruf.
    final lebarKeterangan = MediaQuery.textScalerOf(context).scale(130);

    return LayoutBuilder(
      builder: (context, batas) {
        if (batas.maxWidth >= _diameterDonat + 24 + lebarKeterangan) {
          return Row(
            children: [
              GrafikDonat(hasil: hasil, diameter: _diameterDonat),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final tanda in keterangan)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: tanda,
                      ),
                  ],
                ),
              ),
            ],
          );
        }
        return Column(
          children: [
            GrafikDonat(hasil: hasil, diameter: _diameterDonat),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 20,
              runSpacing: 10,
              children: keterangan,
            ),
          ],
        );
      },
    );
  }
}
