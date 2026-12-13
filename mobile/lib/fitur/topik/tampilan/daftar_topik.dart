// Daftar topik keluhan, dipakai tab Topik dan menu Topik (desain 11).

import 'package:flutter/material.dart';

import '../../../aplikasi/rute.dart';
import '../../../aplikasi/tema/warna.dart';
import '../../../inti/format.dart';
import '../../../inti/kartu_putih.dart';
import '../../../inti/pesan_keadaan.dart';
import '../../analisis/model/analisis.dart';
import '../../analisis/model/rincian_analisis.dart';
import 'halaman_detail_topik.dart';

/// Kalimat di tab Topik jika topik keluhan tidak dibentuk (PRD 7.4).
String alasanTopikTidakDibentuk(int jumlahNegatif) => jumlahNegatif == 0
    ? 'Analisis ini tidak memiliki ulasan negatif, jadi tidak ada topik '
          'keluhan.'
    : 'Ulasan negatif pada analisis ini hanya $jumlahNegatif. Topik keluhan '
          'dibentuk jika ada minimal ${TopikKeluhan.batasMinimal} ulasan '
          'negatif.';

/// Kartu setiap topik, atau penjelasan jika topik tidak dibentuk.
///
/// Persentase dihitung dari jumlah ulasan negatif, bukan dari semua ulasan.
/// Karena itu kalimat "dari ulasan negatif" selalu ditulis.
class DaftarTopik extends StatelessWidget {
  /// Membuat daftar untuk [topik] milik [analisis].
  const DaftarTopik({
    required this.topik,
    required this.analisis,
    this.judul,
    super.key,
  });

  /// Topik keluhan dari presenter.
  final TopikKeluhan topik;

  /// Analisis pemilik topik, diteruskan ke Detail Topik.
  final Analisis analisis;

  /// Judul di atas kartu. Menu Topik tidak memakainya karena sudah berjudul.
  final String? judul;

  /// Memilih isi sesuai jenis [topik].
  @override
  Widget build(BuildContext context) => switch (topik) {
    TopikTidakDibentuk(:final jumlahNegatif) => PesanKeadaan(
      ikon: Icons.category_outlined,
      judul: 'Topik belum dibentuk',
      penjelasan: alasanTopikTidakDibentuk(jumlahNegatif),
    ),
    TopikDibentuk(daftar: []) => const PesanKeadaan(
      ikon: Icons.category_outlined,
      judul: 'Belum ada topik keluhan',
      penjelasan: 'Ulasan negatifnya belum membentuk topik yang sama.',
    ),
    final TopikDibentuk dibentuk => _daftar(context, dibentuk),
  };

  /// Judul, keterangan persentase, kartu topik, dan sisa ulasan negatif.
  Widget _daftar(BuildContext context, TopikDibentuk dibentuk) {
    final teks = Theme.of(context).textTheme;
    final persen = dibentuk.persen;
    final daftar = dibentuk.daftar;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (judul case final judul?) ...[
          Text(judul, style: teks.titleMedium),
          const SizedBox(height: 6),
        ],
        Text(
          'Persentase dihitung dari ulasan negatif, yaitu '
          '${formatAngka(dibentuk.jumlahNegatif)} ulasan.',
          style: teks.bodyMedium?.copyWith(color: Warna.teksIsi),
        ),
        const SizedBox(height: 20),
        for (var i = 0; i < daftar.length; i++)
          Padding(
            key: ValueKey(daftar[i].id),
            padding: const EdgeInsets.only(bottom: 14),
            child: _KartuTopik(
              nomor: i + 1,
              topik: daftar[i],
              persen: persen[i],
              saatDitekan: () => Navigator.pushNamed(
                context,
                Rute.detailTopik,
                arguments: ArgumenDetailTopik(
                  topik: daftar[i],
                  persen: persen[i],
                  analisis: analisis,
                ),
              ),
            ),
          ),
        // Topik tidak selalu mencakup semua ulasan negatif, jadi sisanya
        // disebut agar jumlah persentasenya yang kurang dari 100% tidak
        // membingungkan.
        if (dibentuk.tanpaTopik > 0)
          Text(
            '${formatAngka(dibentuk.tanpaTopik)} ulasan negatif tidak masuk '
            'topik mana pun.',
            style: teks.bodySmall?.copyWith(color: Warna.teksIsi),
          ),
      ],
    );
  }
}

/// Kartu satu topik: nomor urut, nama, jumlah, dan panah.
///
/// Desain 11 memakai ikon per topik. Topik dibuat oleh AI sehingga namanya
/// tidak bisa ditebak, jadi ikonnya diganti nomor urut.
class _KartuTopik extends StatelessWidget {
  /// Membuat kartu untuk [topik] di urutan [nomor].
  const _KartuTopik({
    required this.nomor,
    required this.topik,
    required this.persen,
    required this.saatDitekan,
  });

  /// Urutan topik, dimulai dari 1 untuk yang paling banyak.
  final int nomor;

  /// Topik yang ditampilkan.
  final Topik topik;

  /// Persentase dari ulasan negatif.
  final int persen;

  /// Membuka Detail Topik.
  final VoidCallback saatDitekan;

  /// Menyusun nomor, tulisan, dan panah dalam satu baris.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return KartuPutih(
      bergaris: false,
      jarak: const EdgeInsets.fromLTRB(16, 16, 10, 16),
      saatDitekan: saatDitekan,
      isi: Row(
        children: [
          Semantics(
            label: 'Peringkat $nomor',
            excludeSemantics: true,
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Warna.utamaPucat,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$nomor',
                style: teks.titleMedium?.copyWith(color: Warna.utama),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  topik.nama,
                  style: teks.titleMedium?.copyWith(fontSize: 17),
                ),
                const SizedBox(height: 4),
                Text(
                  '${formatAngka(topik.jumlah)} ulasan negatif ($persen%)',
                  style: teks.bodyMedium?.copyWith(color: Warna.teksIsi),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Warna.teksJudul),
        ],
      ),
    );
  }
}
