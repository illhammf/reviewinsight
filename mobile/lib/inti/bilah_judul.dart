// Bilah judul halaman: panah kembali dan judul di tengah.

import 'package:flutter/material.dart';

import '../aplikasi/tema/warna.dart';

/// Bilah judul yang sama untuk semua halaman yang dibuka di atas halaman lain,
/// misalnya Detail Analisis dan Detail Topik.
class BilahJudul extends StatelessWidget implements PreferredSizeWidget {
  /// Membuat bilah berisi [judul].
  const BilahJudul({
    required this.judul,
    this.adaTombolKembali = true,
    super.key,
  });

  /// Tulisan di tengah bilah.
  final String judul;

  /// Apakah panah kembali ditampilkan.
  final bool adaTombolKembali;

  /// Tinggi bilah, diminta Scaffold untuk menyiapkan tempatnya.
  @override
  Size get preferredSize => const Size.fromHeight(68);

  /// Menyusun panah kembali dan judul.
  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Warna.latar,
      // Mencegah bilah berubah warna saat isi halaman digulir ke bawahnya.
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      toolbarHeight: preferredSize.height,
      leading: adaTombolKembali
          ? IconButton(
              onPressed: () => Navigator.maybePop(context),
              tooltip: 'Kembali',
              color: Warna.teksJudul,
              icon: const Icon(Icons.arrow_back),
            )
          : null,
      // Judul dikecilkan, bukan dipenggal, jika huruf diperbesar.
      title: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(judul, style: Theme.of(context).textTheme.headlineSmall),
      ),
    );
  }
}
