// Halaman masuk SEMENTARA. Isinya diganti saat fitur akun dikerjakan.

import 'package:flutter/material.dart';

/// Penanda tempat agar alur pembuka punya tujuan akhir.
class HalamanMasuk extends StatelessWidget {
  /// Membuat halaman masuk sementara.
  const HalamanMasuk({super.key});

  /// Menampilkan keterangan bahwa halaman belum dibuat.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Halaman Masuk',
                  textAlign: TextAlign.center,
                  style: teks.headlineMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  'Dibuat pada tahap berikutnya.',
                  textAlign: TextAlign.center,
                  style: teks.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
