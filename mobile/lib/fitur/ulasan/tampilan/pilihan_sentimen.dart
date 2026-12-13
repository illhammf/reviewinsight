// Chip Semua, Positif, Netral, dan Negatif di atas daftar ulasan (desain 12).

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../../analisis/model/ulasan.dart';

/// Deretan chip untuk menyaring ulasan menurut sentimen (PRD 7.5).
///
/// Hanya satu chip yang bisa dipilih. Chip yang dipilih berwarna ungu, dan
/// yang lain abu-abu. Desain 12 memberi warna hijau pada chip Positif yang
/// tidak dipilih, tetapi di sini semua disamakan agar yang terpilih jelas.
class PilihanSentimen extends StatelessWidget {
  /// Membuat deretan chip dengan [terpilih] sebagai pilihan sekarang.
  const PilihanSentimen({
    required this.terpilih,
    required this.saatDipilih,
    super.key,
  });

  /// Sentimen yang sedang dipilih, atau `null` untuk Semua.
  final Sentimen? terpilih;

  /// Dijalankan saat chip lain dipilih.
  final ValueChanged<Sentimen?> saatDipilih;

  /// Menyusun chip Semua diikuti chip setiap sentimen.
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      _chip(context, 'Semua', null),
      for (final sentimen in Sentimen.values)
        _chip(context, sentimen.label, sentimen),
    ],
  );

  /// Satu chip bertuliskan [nama] untuk [sentimen].
  ///
  /// [ChoiceChip] sudah memberi tahu pembaca layar chip mana yang terpilih.
  Widget _chip(BuildContext context, String nama, Sentimen? sentimen) {
    final dipilih = sentimen == terpilih;
    return ChoiceChip(
      label: Text(nama),
      selected: dipilih,
      onSelected: (_) => saatDipilih(sentimen),
      showCheckmark: false,
      selectedColor: Warna.utama,
      backgroundColor: Warna.latarNetral,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
        fontSize: 14,
        color: dipilih ? Colors.white : Warna.teksNetral,
        fontWeight: dipilih ? FontWeight.w700 : FontWeight.w600,
      ),
    );
  }
}
