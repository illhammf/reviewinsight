// Halaman Ulasan Topik: semua ulasan dari satu topik keluhan.

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../../../inti/bilah_judul.dart';
import '../../../inti/format.dart';
import '../../analisis/model/analisis.dart';
import '../../analisis/model/layanan_analisis.dart';
import '../../analisis/model/rincian_analisis.dart';
import 'daftar_ulasan.dart';

/// Data yang dikirim saat membuka Ulasan Topik.
class ArgumenUlasanTopik {
  /// Membuat argumen untuk [topik] milik [analisis].
  const ArgumenUlasanTopik({required this.analisis, required this.topik});

  /// Analisis pemilik topik.
  final Analisis analisis;

  /// Topik yang ulasannya ditampilkan.
  final Topik topik;
}

/// Semua ulasan satu topik, dibuka dari "Lihat semua ulasan topik ini".
///
/// Halaman ini tidak ada di desain. Isinya sama dengan tab Ulasan, tetapi
/// tanpa chip sentimen karena semua ulasan topik bernada negatif. Dibuat
/// sebagai halaman sendiri karena Detail Topik juga bisa dibuka dari menu
/// Topik, yang tidak punya tab Ulasan.
class HalamanUlasanTopik extends StatelessWidget {
  /// Membuat halaman untuk [argumen].
  const HalamanUlasanTopik({
    required this.argumen,
    required this.layanan,
    super.key,
  });

  /// Topik yang dibuka beserta analisisnya.
  final ArgumenUlasanTopik argumen;

  /// Sumber ulasan.
  final LayananAnalisis layanan;

  /// Menyusun bilah judul dan daftar ulasan dengan nama topik di atasnya.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final ArgumenUlasanTopik(:analisis, :topik) = argumen;
    return Scaffold(
      appBar: const BilahJudul(judul: 'Ulasan Topik'),
      body: SafeArea(
        top: false,
        child: DaftarUlasan(
          analisis: analisis,
          layanan: layanan,
          idTopik: topik.id,
          kepala: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(topik.nama, style: teks.titleLarge),
              const SizedBox(height: 6),
              Text(
                '${analisis.nama} • '
                '${formatAngka(topik.jumlah)} ulasan negatif',
                style: teks.bodyMedium?.copyWith(color: Warna.teksIsi),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
