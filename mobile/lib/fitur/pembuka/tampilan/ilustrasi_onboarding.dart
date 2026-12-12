// Gambar ketiga halaman onboarding, digambar dengan kode.
//
// Gambar pada desain hanya 393 x 852 piksel, sehingga buram jika dipotong.
// Semua angka koordinat di file ini diukur dari desain tersebut.

import 'dart:math';

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../model/isi_onboarding.dart';

/// Menampilkan ilustrasi sesuai [jenis], mengikuti ukuran ruang yang ada.
class IlustrasiOnboarding extends StatelessWidget {
  /// Membuat ilustrasi.
  const IlustrasiOnboarding(this.jenis, {super.key});

  /// Ilustrasi yang digambar.
  final JenisIlustrasi jenis;

  /// Mengecilkan bidang gambar 320 x 290 tanpa mengubah perbandingannya.
  @override
  Widget build(BuildContext context) {
    return FittedBox(
      child: CustomPaint(
        size: const Size(320, 290),
        painter: switch (jenis) {
          JenisIlustrasi.daftarUlasan => _PelukisDaftarUlasan(),
          JenisIlustrasi.grafikTopik => _PelukisGrafikTopik(),
          JenisIlustrasi.aksesPonsel => _PelukisAksesPonsel(),
        },
      ),
    );
  }
}

/// Bagian yang sama pada semua ilustrasi: titik awal dan latar oval.
abstract class _PelukisIlustrasi extends CustomPainter {
  /// Menyamakan koordinat dengan desain, lalu menggambar latar dan isinya.
  @override
  void paint(Canvas canvas, Size size) {
    // Pada desain, sudut kiri atas ilustrasi berada di titik (36, 140).
    canvas.translate(-36, -140);
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(195.5, 300),
        width: 300,
        height: 234,
      ),
      _isi(Warna.utamaSamar),
    );
    gambarIsi(canvas);
  }

  /// Menggambar bagian yang berbeda pada setiap ilustrasi.
  void gambarIsi(Canvas canvas);

  /// Tidak perlu digambar ulang karena bentuknya tidak pernah berubah.
  @override
  bool shouldRepaint(_PelukisIlustrasi lama) => false;
}

/// Membuat kuas untuk mengisi bidang dengan [warna].
Paint _isi(Color warna) => Paint()..color = warna;

/// Membuat kuas garis berujung bulat setebal [tebal].
Paint _garis(Color warna, double tebal) => Paint()
  ..color = warna
  ..style = PaintingStyle.stroke
  ..strokeWidth = tebal
  ..strokeCap = StrokeCap.round;

/// Menggambar kotak bersudut bulat.
void _kotak(Canvas canvas, Rect bidang, double sudut, Paint kuas) => canvas
    .drawRRect(RRect.fromRectAndRadius(bidang, Radius.circular(sudut)), kuas);

/// Menjalankan [gambar] pada bidang miring sebesar [derajat].
///
/// Titik (0, 0) di dalam [gambar] adalah [pusat], sehingga HP miring dapat
/// digambar seolah-olah tegak.
void _miringkan(
  Canvas canvas,
  Offset pusat,
  double derajat,
  void Function() gambar,
) {
  canvas
    ..save()
    ..translate(pusat.dx, pusat.dy)
    ..rotate(derajat * pi / 180);
  gambar();
  canvas.restore();
}

/// HP berisi daftar ulasan dengan kaca pembesar.
class _PelukisDaftarUlasan extends _PelukisIlustrasi {
  /// Menggambar HP, empat baris ulasan, lalu kaca pembesar di depannya.
  @override
  void gambarIsi(Canvas canvas) {
    _miringkan(canvas, const Offset(200, 279.7), -5, () {
      _kotak(
        canvas,
        const Rect.fromLTRB(-90.5, -125.5, 90.5, 125.5),
        22,
        _isi(Warna.utama),
      );
      canvas.drawLine(
        const Offset(-21, -108),
        const Offset(22, -108),
        _garis(Warna.utamaTerang, 4),
      );
      _kotak(
        canvas,
        const Rect.fromLTRB(-80, -93.5, 80, 121),
        10,
        _isi(Warna.utamaPucat),
      );
      for (var baris = 0; baris < 4; baris++) {
        _gambarUlasan(canvas, -59 + baris * 47);
      }
    });
    _gambarKacaPembesar(canvas);
  }

  /// Menggambar satu kartu ulasan dengan titik tengah tinggi [y].
  void _gambarUlasan(Canvas canvas, double y) {
    _kotak(
      canvas,
      Rect.fromLTRB(-67, y - 18, 69, y + 18),
      6,
      _isi(Warna.utamaSamar),
    );
    final foto = Offset(-51.4, y);
    canvas
      ..drawCircle(foto, 8.5, _isi(const Color(0xFFCBB5F7)))
      ..drawCircle(foto, 8.5, _garis(Warna.utamaTerang, 4))
      ..drawLine(
        Offset(-29.5, y - 5),
        Offset(44, y - 5),
        _garis(const Color(0xFFBDA3EA), 4.7),
      )
      ..drawLine(
        Offset(-29.5, y + 4.7),
        Offset(28.5, y + 4.7),
        _garis(const Color(0xFFDDD0F5), 3.7),
      );
  }

  /// Menggambar gagang lebih dulu agar ujungnya terlihat di balik kaca.
  void _gambarKacaPembesar(Canvas canvas) {
    const pusat = Offset(263, 310.3);
    canvas
      ..drawLine(
        const Offset(270, 334.5),
        const Offset(321.7, 402.5),
        _garis(Warna.utamaTua, 13.3),
      )
      ..drawCircle(pusat, 39.5, _isi(const Color(0xB3EEE7FF)))
      ..drawCircle(pusat, 39.5, _garis(Warna.utamaTua, 8));
  }
}

/// Kartu berisi grafik batang.
class _PelukisGrafikTopik extends _PelukisIlustrasi {
  /// Menggambar kartu, batang, garis bantu, lalu garis keterangan di bawah.
  @override
  void gambarIsi(Canvas canvas) {
    _kotak(
      canvas,
      const Rect.fromLTRB(63.3, 171.7, 328.7, 412),
      46,
      _isi(Warna.utamaPucat),
    );
    _kotak(
      canvas,
      const Rect.fromLTRB(86.7, 200.7, 304.7, 358),
      8,
      _isi(Warna.utamaSamar),
    );

    const puncakBatang = [274.0, 239.0, 286.0, 240.0, 214.0];
    for (final (i, puncak) in puncakBatang.indexed) {
      final bidang = Rect.fromLTRB(95.3 + i * 39, puncak, 123.7 + i * 39, 349);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          bidang,
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        ),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFC49AFF), Warna.utamaTerang],
          ).createShader(bidang),
      );
    }

    for (final y in [238.3, 275.3, 312.3, 349.3]) {
      canvas.drawLine(
        Offset(86.7, y),
        Offset(304.7, y),
        Paint()..color = const Color(0x99FFFFFF),
      );
    }
    _kotak(
      canvas,
      const Rect.fromLTRB(111, 383, 272.7, 392),
      4.5,
      _isi(const Color(0xFFC9ACF6)),
    );
  }
}

/// HP dengan tanda centang di tengah layar.
class _PelukisAksesPonsel extends _PelukisIlustrasi {
  /// Menggambar HP miring, lalu tanda centang yang tetap tegak.
  @override
  void gambarIsi(Canvas canvas) {
    _miringkan(canvas, const Offset(197.7, 298.8), 6, () {
      _kotak(
        canvas,
        const Rect.fromLTRB(-74.3, -124, 74.3, 124),
        25,
        _isi(Warna.utama),
      );
      _kotak(
        canvas,
        const Rect.fromLTRB(-66.3, -116, 66.3, 111),
        17,
        _isi(Warna.utamaSamar),
      );
      _kotak(
        canvas,
        const Rect.fromLTRB(-34, -119, 34, -105),
        6,
        _isi(Warna.utama),
      );
      canvas.drawLine(
        const Offset(-16.5, 118.8),
        const Offset(16.5, 118.8),
        _garis(Warna.utamaTerang, 3),
      );
    });
    canvas
      ..drawCircle(const Offset(199.3, 296), 33, _isi(const Color(0xFFB17AF5)))
      ..drawPath(
        Path()
          ..moveTo(184.3, 291.7)
          ..lineTo(195.3, 305.3)
          ..lineTo(218, 284.7),
        _garis(Colors.white, 4.7),
      );
  }
}
