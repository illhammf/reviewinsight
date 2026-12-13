// Kartu putih bersudut bulat yang menjadi wadah isi halaman.

import 'package:flutter/material.dart';

import '../aplikasi/tema/warna.dart';

/// Wadah putih dengan bayangan tipis.
class KartuPutih extends StatelessWidget {
  /// Membuat kartu berisi [isi].
  const KartuPutih({
    required this.isi,
    this.jarak = const EdgeInsets.all(18),
    this.bergaris = true,
    this.saatDitekan,
    super.key,
  });

  /// Isi kartu.
  final Widget isi;

  /// Jarak antara tepi kartu dan isinya.
  final EdgeInsets jarak;

  /// Apakah kartu diberi garis tepi.
  final bool bergaris;

  /// Aksi ketika kartu ditekan. Jika `null`, kartu tidak bisa ditekan.
  final VoidCallback? saatDitekan;

  /// Menyusun bayangan, garis tepi, dan efek sentuh.
  @override
  Widget build(BuildContext context) {
    final sudut = BorderRadius.circular(20);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: sudut,
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F4B16A8),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: sudut,
          side: bergaris
              ? const BorderSide(color: Warna.garisTepi)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: saatDitekan,
          child: Padding(padding: jarak, child: isi),
        ),
      ),
    );
  }
}
