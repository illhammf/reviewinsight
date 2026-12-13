// Empat kartu angka di Beranda: total ulasan dan ketiga sentimen.

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../../../inti/format.dart';
import '../../../inti/kartu_putih.dart';
import '../../analisis/model/analisis.dart';

/// Baris kartu yang menampilkan [hasil].
class BarisKartuAngka extends StatelessWidget {
  /// Membuat keempat kartu.
  const BarisKartuAngka({required this.hasil, super.key});

  /// Jumlah setiap sentimen.
  final HasilSentimen hasil;

  static const _jarak = 8.0;

  // Lebar "Total Ulasan", tulisan terpanjang, pada ukuran huruf biasa.
  static const _lebarTulisan = 66.0;

  /// Menyusun satu baris berisi empat, atau dua baris berisi dua.
  ///
  /// Dua baris dipakai di layar sempit atau saat huruf diperbesar, agar
  /// tulisannya tidak terpotong.
  @override
  Widget build(BuildContext context) {
    final persen = hasil.persen;
    final kartu = [
      _KartuAngka(
        judul: 'Total Ulasan',
        nilai: formatAngka(hasil.total),
        keterangan: 'diproses',
      ),
      _KartuAngka(
        judul: 'Positif',
        nilai: '${persen.positif}%',
        keterangan: '${formatAngka(hasil.positif)} ulasan',
        warna: Warna.positif,
      ),
      _KartuAngka(
        judul: 'Netral',
        nilai: '${persen.netral}%',
        keterangan: '${formatAngka(hasil.netral)} ulasan',
      ),
      _KartuAngka(
        judul: 'Negatif',
        nilai: '${persen.negatif}%',
        keterangan: '${formatAngka(hasil.negatif)} ulasan',
        warna: Warna.negatif,
      ),
    ];

    return LayoutBuilder(
      builder: (context, batas) {
        final lebarKartu = (batas.maxWidth - 3 * _jarak) / 4;
        final butuh = MediaQuery.textScalerOf(context).scale(_lebarTulisan);
        if (butuh <= lebarKartu) return _baris(kartu);
        return Column(
          spacing: _jarak,
          children: [_baris(kartu.sublist(0, 2)), _baris(kartu.sublist(2))],
        );
      },
    );
  }

  /// Menyusun [kartu] berjajar dengan lebar dan tinggi yang sama.
  Widget _baris(List<Widget> kartu) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _jarak,
      children: [for (final satu in kartu) Expanded(child: satu)],
    ),
  );
}

/// Satu kartu berisi judul, angka besar, dan keterangan.
class _KartuAngka extends StatelessWidget {
  /// Membuat kartu angka.
  const _KartuAngka({
    required this.judul,
    required this.nilai,
    required this.keterangan,
    this.warna = Warna.teksJudul,
  });

  /// Nama angka.
  final String judul;

  /// Angka yang ditonjolkan.
  final String nilai;

  /// Penjelasan kecil di bawah angka.
  final String keterangan;

  /// Warna angka.
  final Color warna;

  /// Menyusun ketiga tulisan. Pembaca layar membacanya sebagai satu kalimat.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final kecil = teks.labelSmall?.copyWith(fontSize: 11, color: Warna.teksIsi);
    return MergeSemantics(
      child: KartuPutih(
        bergaris: false,
        jarak: const EdgeInsets.symmetric(horizontal: 3, vertical: 15),
        isi: Column(
          children: [
            Text(
              judul,
              textAlign: TextAlign.center,
              style: kecil?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                nilai,
                style: teks.titleLarge?.copyWith(color: warna),
              ),
            ),
            const SizedBox(height: 4),
            Text(keterangan, textAlign: TextAlign.center, style: kecil),
          ],
        ),
      ),
    );
  }
}
