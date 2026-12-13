// Penanda untuk halaman yang belum dibuat.

import 'package:flutter/material.dart';

import 'bilah_judul.dart';
import 'pesan_keadaan.dart';

/// Halaman berisi [judul] dan keterangan bahwa isinya menyusul.
///
/// Dibuat agar alur aplikasi bisa dicoba. Hapus pemakaiannya satu per satu saat
/// halaman yang sebenarnya selesai.
class HalamanSementara extends StatelessWidget {
  /// Membuat penanda halaman.
  const HalamanSementara({
    required this.judul,
    required this.keterangan,
    this.adaTombolKembali = true,
    super.key,
  });

  /// Nama halaman yang sebenarnya.
  final String judul;

  /// Penjelasan singkat.
  final String keterangan;

  /// Apakah panah kembali ditampilkan. Tab menu bawah tidak memerlukannya.
  final bool adaTombolKembali;

  /// Menyusun panah kembali, judul, dan keterangan.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BilahJudul(judul: judul, adaTombolKembali: adaTombolKembali),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: PesanKeadaan(
              ikon: Icons.construction_outlined,
              judul: 'Halaman ini belum dibuat',
              penjelasan: keterangan,
            ),
          ),
        ),
      ),
    );
  }
}
