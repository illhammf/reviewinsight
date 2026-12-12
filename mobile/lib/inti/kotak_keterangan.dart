// Kotak ungu pucat untuk keterangan penting di dalam halaman.

import 'package:flutter/material.dart';

import '../aplikasi/tema/warna.dart';

/// Keterangan singkat dengan ikon di sebelah kirinya.
class KotakKeterangan extends StatelessWidget {
  /// Membuat kotak berisi [teks].
  const KotakKeterangan({
    required this.teks,
    this.ikon = Icons.info_outline,
    super.key,
  });

  /// Isi keterangan.
  final String teks;

  /// Ikon di sebelah kiri.
  final IconData ikon;

  /// Menyusun ikon dan tulisan di atas latar ungu pucat.
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Warna.utamaPucat,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, size: 22, color: Warna.utamaTua),
          const SizedBox(width: 12),
          Expanded(child: Text(teks)),
        ],
      ),
    );
  }
}
