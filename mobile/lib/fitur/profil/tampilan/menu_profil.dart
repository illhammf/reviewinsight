// Kartu menu bergaris seperti di desain 14: Edit Profil, Ubah Kata Sandi,
// Tentang Aplikasi, dan Keluar.

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../../../inti/kartu_putih.dart';

/// Kartu putih berisi beberapa [BarisMenu] yang dipisah garis tipis.
///
/// Dipakai di Profil dan untuk tombol lisensi di Tentang Aplikasi.
class KartuMenu extends StatelessWidget {
  /// Membuat kartu berisi [baris] dari atas ke bawah.
  const KartuMenu({required this.baris, super.key});

  /// Baris menu yang ditampilkan.
  final List<BarisMenu> baris;

  /// Menyusun baris dan garis pemisahnya.
  @override
  Widget build(BuildContext context) {
    return KartuPutih(
      bergaris: false,
      jarak: EdgeInsets.zero,
      isi: Column(
        children: [
          for (final (urutan, isi) in baris.indexed) ...[
            if (urutan > 0)
              const Divider(height: 1, thickness: 1, color: Warna.garisTepi),
            isi,
          ],
        ],
      ),
    );
  }
}

/// Satu baris menu: ikon di kiri dan tulisan, dapat ditekan.
class BarisMenu extends StatelessWidget {
  /// Membuat baris berisi [ikon] dan [teks].
  const BarisMenu({
    required this.ikon,
    required this.teks,
    required this.saatDitekan,
    this.merah = false,
    super.key,
  });

  /// Ikon di sebelah kiri.
  final IconData ikon;

  /// Tulisan menu.
  final String teks;

  /// Aksi ketika baris ditekan.
  final VoidCallback saatDitekan;

  /// Jika `true`, ikon dan tulisan berwarna merah, seperti Keluar di desain.
  final bool merah;

  /// Menyusun baris setinggi minimal 72 piksel, sama dengan desain.
  @override
  Widget build(BuildContext context) {
    final warna = merah ? Warna.kesalahan : Warna.teksJudul;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: saatDitekan,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              children: [
                Icon(ikon, color: merah ? Warna.kesalahan : Warna.teksIsi),
                const SizedBox(width: 20),
                Expanded(
                  child: Text(
                    teks,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: warna,
                      fontWeight: merah ? FontWeight.w600 : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
