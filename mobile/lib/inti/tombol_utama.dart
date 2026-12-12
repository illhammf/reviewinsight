// Tombol ungu bergradasi yang dipakai sebagai aksi utama di setiap halaman.

import 'package:flutter/material.dart';

import '../aplikasi/tema/warna.dart';

/// Tombol aksi utama selebar ruang yang tersedia.
///
/// Dibuat sendiri karena tombol bawaan Flutter tidak mendukung warna gradasi.
class TombolUtama extends StatelessWidget {
  /// Membuat tombol berisi [teks] yang menjalankan [saatDitekan].
  const TombolUtama({required this.teks, required this.saatDitekan, super.key});

  /// Tulisan di tengah tombol.
  final String teks;

  /// Aksi ketika tombol ditekan.
  final VoidCallback saatDitekan;

  /// Menyusun gradasi, efek sentuh, dan tulisan tombol.
  @override
  Widget build(BuildContext context) {
    final sudut = BorderRadius.circular(16);
    return Semantics(
      button: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: Warna.gradasiTombol,
          borderRadius: sudut,
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F4B16A8),
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        // Material transparan diperlukan agar efek sentuh terlihat di atas
        // gradasi, bukan tersembunyi di belakangnya.
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: sudut,
            onTap: saatDitekan,
            child: ConstrainedBox(
              // Tinggi minimal, bukan tetap, agar teks besar tidak terpotong.
              constraints: const BoxConstraints(
                minHeight: 60,
                minWidth: double.infinity,
              ),
              child: Center(
                heightFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    teks,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
