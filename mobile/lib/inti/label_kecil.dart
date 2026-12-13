// Label kecil berlatar warna, misalnya "Selesai" atau "Data contoh".

import 'package:flutter/material.dart';

import '../aplikasi/tema/warna.dart';

/// Tulisan singkat di dalam kapsul berwarna.
class LabelKecil extends StatelessWidget {
  /// Membuat label berisi [teks].
  const LabelKecil({
    required this.teks,
    this.warnaTeks = Warna.utamaTua,
    this.warnaLatar = Warna.utamaPucat,
    super.key,
  });

  /// Isi label.
  final String teks;

  /// Warna tulisan.
  final Color warnaTeks;

  /// Warna kapsul.
  final Color warnaLatar;

  /// Menyusun tulisan di atas kapsul.
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: warnaLatar,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      teks,
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: warnaTeks, fontWeight: FontWeight.w600),
    ),
  );
}
