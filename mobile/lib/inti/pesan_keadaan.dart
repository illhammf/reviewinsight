// Penjelasan di tengah halaman ketika tidak ada data yang bisa ditampilkan.

import 'package:flutter/material.dart';

import '../aplikasi/tema/warna.dart';
import 'tombol_utama.dart';

/// Ikon, judul, penjelasan, dan satu tombol jika diperlukan.
///
/// Dipakai untuk keadaan kosong, gagal, dan tidak ditemukan.
class PesanKeadaan extends StatelessWidget {
  /// Membuat pesan. Tombol hanya tampil jika [teksTombol] diisi.
  const PesanKeadaan({
    required this.ikon,
    required this.judul,
    required this.penjelasan,
    this.teksTombol,
    this.saatDitekan,
    super.key,
  }) : assert((teksTombol == null) == (saatDitekan == null));

  /// Ikon di bagian atas.
  final IconData ikon;

  /// Kalimat utama.
  final String judul;

  /// Penjelasan atau saran untuk pengguna.
  final String penjelasan;

  /// Tulisan tombol.
  final String? teksTombol;

  /// Aksi ketika tombol ditekan.
  final VoidCallback? saatDitekan;

  /// Menyusun semua bagian rata tengah.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: Warna.utamaPucat,
              shape: BoxShape.circle,
            ),
            child: Icon(ikon, size: 34, color: Warna.utama),
          ),
          const SizedBox(height: 18),
          Text(judul, textAlign: TextAlign.center, style: teks.titleMedium),
          const SizedBox(height: 6),
          Text(
            penjelasan,
            textAlign: TextAlign.center,
            style: teks.bodyMedium?.copyWith(color: Warna.teksIsi),
          ),
          if ((teksTombol, saatDitekan) case (
            final teksTombol?,
            final saatDitekan?,
          )) ...[
            const SizedBox(height: 24),
            TombolUtama(teks: teksTombol, saatDitekan: saatDitekan),
          ],
        ],
      ),
    );
  }
}
