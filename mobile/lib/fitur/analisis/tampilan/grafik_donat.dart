// Diagram donat pembagian sentimen di tab Ringkasan (desain 09).

import 'dart:math';

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../../../inti/format.dart';
import '../model/analisis.dart';

/// Lingkaran berlubang yang dibagi menurut jumlah setiap sentimen.
///
/// Digambar sendiri dengan [CustomPainter], jadi tidak perlu package grafik.
/// Jumlah ulasan ditulis di tengah lubangnya.
class GrafikDonat extends StatelessWidget {
  /// Membuat donat untuk [hasil] dengan garis tengah [diameter].
  const GrafikDonat({required this.hasil, this.diameter = 180, super.key});

  /// Jumlah setiap sentimen.
  final HasilSentimen hasil;

  /// Garis tengah donat dalam piksel logis.
  final double diameter;

  /// Menyusun donat dan tulisan di tengahnya.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    // Pembaca layar cukup mendengar jumlahnya. Persentase dibacakan dari
    // keterangan di sebelah donat.
    return Semantics(
      label: 'Diagram sentimen dari ${formatAngka(hasil.total)} ulasan',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: diameter,
        child: CustomPaint(
          painter: _PelukisDonat(hasil),
          child: Padding(
            padding: EdgeInsets.all(diameter * 0.2),
            // Angka dikecilkan jika tidak muat di lubang, misalnya saat huruf
            // diperbesar.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: formatAngka(hasil.total),
                      style: teks.headlineSmall?.copyWith(fontSize: 27),
                    ),
                    TextSpan(
                      text: '\nUlasan',
                      style: teks.bodyMedium?.copyWith(color: Warna.teksIsi),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Penggambar lingkaran donat.
class _PelukisDonat extends CustomPainter {
  /// Membuat penggambar untuk [hasil].
  _PelukisDonat(this.hasil);

  /// Jumlah setiap sentimen.
  final HasilSentimen hasil;

  /// Menggambar busur setiap sentimen, searah jarum jam dari arah jam 12.
  @override
  void paint(Canvas canvas, Size size) {
    final tebal = size.shortestSide * 0.13;
    // Busur digambar di tengah garisnya, jadi kotaknya dikecilkan setengah
    // tebal agar garis tidak terpotong di tepi.
    final kotak = (Offset.zero & size).deflate(tebal / 2);
    final kuas = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = tebal;

    if (hasil.total == 0) {
      canvas.drawCircle(
        kotak.center,
        kotak.width / 2,
        kuas..color = Warna.garisTepi,
      );
      return;
    }
    var mulai = -pi / 2;
    for (final (jumlah, warna) in [
      (hasil.positif, Warna.positif),
      (hasil.negatif, Warna.negatif),
      (hasil.netral, Warna.netral),
    ]) {
      final sudut = 2 * pi * jumlah / hasil.total;
      canvas.drawArc(kotak, mulai, sudut, false, kuas..color = warna);
      mulai += sudut;
    }
  }

  /// Menggambar ulang hanya jika jumlahnya berubah.
  @override
  bool shouldRepaint(_PelukisDonat lama) =>
      lama.hasil.positif != hasil.positif ||
      lama.hasil.netral != hasil.netral ||
      lama.hasil.negatif != hasil.negatif;
}
