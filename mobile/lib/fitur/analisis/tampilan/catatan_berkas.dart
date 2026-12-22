// Catatan kecil tentang file yang diunggah: ulasan yang diterima dan baris
// yang dilewati (PRD 7.2).

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../model/analisis.dart';
import '../presenter/kalimat_berkas.dart';

/// Kalimat-kalimat [kalimatBerkas] dengan ikon file di depannya.
///
/// Dipakai di tab Ringkasan, agar keterangan file tetap terlihat setelah
/// analisis selesai.
class CatatanBerkas extends StatelessWidget {
  /// Membuat catatan untuk [berkas].
  const CatatanBerkas(this.berkas, {super.key});

  /// Keterangan file yang diunggah.
  final KeteranganBerkas berkas;

  /// Menyusun ikon dan kalimat, satu kalimat per baris.
  @override
  Widget build(BuildContext context) {
    final gaya = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Warna.teksIsi);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.description_outlined, size: 18, color: Warna.teksIsi),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final kalimat in kalimatBerkas(berkas))
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(kalimat, style: gaya),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
