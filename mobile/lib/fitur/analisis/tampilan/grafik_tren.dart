// Grafik garis tren sentimen dari waktu ke waktu di tab Sentimen (desain 10).

import 'dart:math';

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../../../inti/format.dart';
import '../model/rincian_analisis.dart';
import '../model/ulasan.dart';
import 'tanda_warna.dart';

/// Tiga garis, satu per sentimen, dengan tanggal di sumbu mendatar.
///
/// Digambar sendiri dengan [CustomPainter]. Pembaca layar mendapat kalimat
/// berisi semua angkanya, karena garis tidak bisa dibacakan.
class GrafikTren extends StatelessWidget {
  /// Membuat grafik untuk [tren]. Titiknya harus minimal dua.
  const GrafikTren({required this.tren, this.tinggiGrafik = 170, super.key});

  /// Jumlah ulasan setiap sentimen per periode.
  final Tren tren;

  /// Tinggi area garis, belum termasuk tanggal di bawahnya.
  final double tinggiGrafik;

  /// Kalimat untuk pembaca layar, misalnya
  /// "Tren sentimen. 1 Jun: positif 130, netral 28, negatif 50. ...".
  String get keterangan => [
    'Tren sentimen',
    for (final titik in tren.titik)
      '${formatTanggalPendek(titik.mulai)}: '
          'positif ${formatAngka(titik.positif)}, '
          'netral ${formatAngka(titik.netral)}, '
          'negatif ${formatAngka(titik.negatif)}',
  ].join('. ');

  /// Menyiapkan ukuran huruf, lalu menyerahkan gambarnya ke penggambar.
  @override
  Widget build(BuildContext context) {
    final skala = MediaQuery.textScalerOf(context);
    final gaya = Theme.of(context).textTheme.labelSmall!
        .copyWith(color: Warna.teksIsi, fontWeight: FontWeight.w500);
    // Tinggi baris tanggal ikut membesar jika huruf diperbesar.
    final tinggiTanggal = skala.scale(gaya.fontSize!) * gaya.height! + 10;
    return Semantics(
      container: true,
      label: '$keterangan.',
      excludeSemantics: true,
      child: SizedBox(
        width: double.infinity,
        height: tinggiGrafik + tinggiTanggal,
        child: CustomPaint(painter: _PelukisTren(tren, gaya, skala)),
      ),
    );
  }
}

/// Penggambar garis bantu, label sumbu, garis, dan titik.
class _PelukisTren extends CustomPainter {
  /// Membuat penggambar untuk [tren] dengan gaya tulisan [gaya].
  _PelukisTren(this.tren, this.gaya, this.skala);

  /// Data yang digambar.
  final Tren tren;

  /// Gaya tulisan label sumbu.
  final TextStyle gaya;

  /// Pembesaran huruf dari pengaturan HP.
  final TextScaler skala;

  /// Menggambar semuanya dari belakang ke depan.
  @override
  void paint(Canvas canvas, Size size) {
    final titik = tren.titik;
    final puncak = _puncakSumbu(titik);

    // Label sumbu tegak: nol di bawah dan nilai puncak di atas.
    final labelPuncak = _tulisan(formatAngka(puncak));
    final labelNol = _tulisan('0');
    final kiri = max(labelPuncak.width, labelNol.width) + 10;
    final tanggal = [
      for (final t in titik) _tulisan(formatTanggalPendek(t.mulai)),
    ];
    final atas = labelPuncak.height / 2;
    final bawah = size.height - tanggal.first.height - 10;

    // Titik pertama dan terakhir diberi jarak dari tepi agar bulatannya utuh.
    final xAwal = kiri + 8;
    final xAkhir = size.width - 8;
    final awal = titik.first.mulai.millisecondsSinceEpoch;
    final rentang = max(1, titik.last.mulai.millisecondsSinceEpoch - awal);
    // Posisi mendatar mengikuti tanggal, bukan urutan, agar jarak antartitik
    // tetap jujur jika ada periode yang tidak berisi ulasan.
    double x(TitikTren t) =>
        xAwal +
        (xAkhir - xAwal) * (t.mulai.millisecondsSinceEpoch - awal) / rentang;
    double y(int nilai) => bawah - (bawah - atas) * nilai / puncak;

    _garisBantu(canvas, titik.map(x), xAwal, xAkhir, atas, bawah);
    labelPuncak.paint(canvas, Offset(0, y(puncak) - labelPuncak.height / 2));
    labelNol.paint(canvas, Offset(0, bawah - labelNol.height / 2));
    _tanggal(canvas, size, [for (final t in titik) x(t)], tanggal, bawah);

    // Netral digambar lebih dulu agar berada di belakang dua garis lainnya.
    for (final (sentimen, nilai) in [
      (Sentimen.netral, (TitikTren t) => t.netral),
      (Sentimen.negatif, (TitikTren t) => t.negatif),
      (Sentimen.positif, (TitikTren t) => t.positif),
    ]) {
      final posisi = [for (final t in titik) Offset(x(t), y(nilai(t)))];
      _garis(canvas, posisi, warnaSentimen(sentimen));
    }

    for (final tulisan in [labelPuncak, labelNol, ...tanggal]) {
      tulisan.dispose();
    }
  }

  /// Nilai di puncak sumbu tegak, dibulatkan ke atas agar mudah dibaca.
  ///
  /// Contoh: 180 menjadi 200, 115 menjadi 150, dan 42 menjadi 45.
  static int _puncakSumbu(List<TitikTren> titik) {
    final tertinggi = titik
        .expand((t) => [t.positif, t.netral, t.negatif])
        .reduce(max);
    if (tertinggi == 0) return 1;
    // Langkahnya setengah dari angka terdepan, misalnya 50 untuk ratusan.
    final digit = tertinggi.toString().length;
    final langkah = max(1, pow(10, digit - 1) ~/ 2);
    return (tertinggi + langkah - 1) ~/ langkah * langkah;
  }

  /// Menyiapkan [isi] sebagai tulisan yang siap digambar.
  TextPainter _tulisan(String isi) => TextPainter(
    text: TextSpan(text: isi, style: gaya),
    textDirection: TextDirection.ltr,
    textScaler: skala,
  )..layout();

  /// Garis bantu mendatar di setiap seperempat tinggi, dan garis tegak di
  /// setiap tanggal.
  void _garisBantu(
    Canvas canvas,
    Iterable<double> posisiX,
    double kiri,
    double kanan,
    double atas,
    double bawah,
  ) {
    final kuas = Paint()
      ..color = Warna.garisTepi
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = atas + (bawah - atas) * i / 4;
      canvas.drawLine(Offset(kiri, y), Offset(kanan, y), kuas);
    }
    for (final x in posisiX) {
      canvas.drawLine(Offset(x, atas), Offset(x, bawah), kuas);
    }
  }

  /// Menulis tanggal di bawah setiap titik.
  ///
  /// Tanggal yang akan menimpa tanggal sebelumnya dilewati, misalnya jika
  /// layar sempit atau huruf diperbesar.
  void _tanggal(
    Canvas canvas,
    Size size,
    List<double> posisiX,
    List<TextPainter> tanggal,
    double bawah,
  ) {
    var batasKiri = double.negativeInfinity;
    for (var i = 0; i < tanggal.length; i++) {
      final lebar = tanggal[i].width;
      // Tulisan di tengah titiknya, tetapi tidak keluar dari tepi grafik.
      // Batas kanan tidak boleh di bawah nol, karena clamp() menolak batas
      // yang terbalik.
      final kiri = (posisiX[i] - lebar / 2).clamp(
        0.0,
        max<double>(0, size.width - lebar),
      );
      if (kiri < batasKiri) continue;
      tanggal[i].paint(canvas, Offset(kiri, bawah + 10));
      batasKiri = kiri + lebar + 8;
    }
  }

  /// Menggambar garis yang menghubungkan [posisi], lalu bulatan di tiap titik.
  void _garis(Canvas canvas, List<Offset> posisi, Color warna) {
    final jalur = Path()..addPolygon(posisi, false);
    canvas.drawPath(
      jalur,
      Paint()
        ..color = warna
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
    final isi = Paint()..color = warna;
    final cincin = Paint()..color = Colors.white;
    for (final p in posisi) {
      canvas
        ..drawCircle(p, 5, cincin)
        ..drawCircle(p, 3.5, isi);
    }
  }

  /// Menggambar ulang jika data, gaya, atau ukuran huruf berubah.
  @override
  bool shouldRepaint(_PelukisTren lama) =>
      lama.tren != tren || lama.gaya != gaya || lama.skala != skala;
}
