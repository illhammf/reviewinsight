// Logo ReviewInsight: balon ulasan berisi grafik batang.

import 'package:flutter/material.dart';

import '../aplikasi/tema/warna.dart';

/// Logo putih dengan batang ungu, cocok di atas latar ungu.
///
/// Digambar dengan kode agar tetap tajam di semua ukuran.
class LogoAplikasi extends StatelessWidget {
  /// Membuat logo selebar [lebar]; tingginya mengikuti perbandingan desain.
  const LogoAplikasi({this.lebar = 120, super.key});

  /// Lebar logo dalam piksel logis.
  final double lebar;

  /// Menyediakan bidang gambar dengan perbandingan 120 x 115.
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(lebar, lebar * 115 / 120),
      painter: _PelukisLogo(),
    );
  }
}

/// Logo di dalam kotak ungu, untuk halaman berlatar terang.
class LogoBerkotak extends StatelessWidget {
  /// Membuat logo berkotak dengan panjang sisi [sisi].
  const LogoBerkotak({this.sisi = 82, super.key});

  /// Panjang sisi kotak dalam piksel logis.
  final double sisi;

  /// Menaruh [LogoAplikasi] di tengah kotak bergradasi.
  @override
  Widget build(BuildContext context) {
    return Container(
      width: sisi,
      height: sisi,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: Warna.gradasiLogo,
        borderRadius: BorderRadius.circular(sisi * 0.27),
      ),
      child: LogoAplikasi(lebar: sisi * 0.66),
    );
  }
}

/// Menggambar logo memakai koordinat desain berukuran 120 x 115.
class _PelukisLogo extends CustomPainter {
  /// Menggambar balon, ekornya, lalu ketiga batang.
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 120);

    final putih = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        const Rect.fromLTWH(0, 0, 120, 95),
        topLeft: const Radius.circular(30),
        topRight: const Radius.circular(30),
        bottomLeft: const Radius.circular(18),
        bottomRight: const Radius.circular(18),
      ),
      putih,
    );
    // Ekor dimulai sedikit di dalam balon agar tidak ada celah di antaranya.
    canvas.drawPath(
      Path()
        ..moveTo(18, 90)
        ..lineTo(18, 115)
        ..lineTo(46, 95)
        ..lineTo(46, 90)
        ..close(),
      putih,
    );

    final ungu = Paint()..color = Warna.utama;
    for (final (kiri, atas) in [(26.0, 43.0), (49.0, 28.0), (72.0, 13.0)]) {
      canvas.drawRRect(
        RRect.fromLTRBR(kiri, atas, kiri + 18, 77, const Radius.circular(4)),
        ungu,
      );
    }
  }

  /// Tidak perlu digambar ulang karena bentuknya tidak pernah berubah.
  @override
  bool shouldRepaint(_PelukisLogo lama) => false;
}
