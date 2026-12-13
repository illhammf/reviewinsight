// Keterangan bahwa hasil prediksi AI bisa keliru (PRD 9).

import 'package:flutter/material.dart';

import '../aplikasi/tema/warna.dart';

/// Tulisan kecil "Hasil prediksi AI dapat keliru." di bawah hasil analisis.
class CatatanAi extends StatelessWidget {
  /// Membuat catatan. [tambahan] ditulis setelah kalimat utama, jika ada.
  const CatatanAi({this.tambahan, super.key});

  /// Kalimat lanjutan, misalnya saran untuk memeriksa contoh ulasan.
  final String? tambahan;

  /// Menyusun tulisan berwarna abu-abu.
  @override
  Widget build(BuildContext context) => Text(
    ['Hasil prediksi AI dapat keliru.', ?tambahan].join(' '),
    style: Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: Warna.teksIsi),
  );
}
