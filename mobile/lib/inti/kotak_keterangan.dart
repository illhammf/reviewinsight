// Kotak ungu pucat untuk keterangan penting di dalam halaman.

import 'package:flutter/material.dart';

import '../aplikasi/tema/warna.dart';

/// Keterangan singkat dengan ikon di sebelah kirinya.
class KotakKeterangan extends StatelessWidget {
  /// Membuat kotak berisi [teks].
  const KotakKeterangan({
    required this.teks,
    this.ikon = Icons.info_outline,
    this.saatDitekan,
    super.key,
  });

  /// Isi keterangan.
  final String teks;

  /// Ikon di sebelah kiri.
  final IconData ikon;

  /// Aksi ketika kotak ditekan. Jika `null`, kotak hanya untuk dibaca.
  final VoidCallback? saatDitekan;

  /// Menyusun ikon dan tulisan di atas latar ungu pucat.
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Warna.utamaPucat,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: saatDitekan,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(ikon, size: 22, color: Warna.utamaTua),
              const SizedBox(width: 12),
              Expanded(child: Text(teks)),
              // Panah menandakan bahwa kotak dapat ditekan.
              if (saatDitekan != null)
                const Icon(Icons.chevron_right, color: Warna.utamaTua),
            ],
          ),
        ),
      ),
    );
  }
}
