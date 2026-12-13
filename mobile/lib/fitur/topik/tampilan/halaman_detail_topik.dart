// Halaman Detail Topik: kata kunci dan contoh ulasan satu topik keluhan.

import 'package:flutter/material.dart';

import '../../../aplikasi/rute.dart';
import '../../../aplikasi/tema/warna.dart';
import '../../../inti/bilah_judul.dart';
import '../../../inti/catatan_ai.dart';
import '../../../inti/format.dart';
import '../../../inti/label_kecil.dart';
import '../../analisis/model/analisis.dart';
import '../../analisis/model/detail_topik.dart';
import '../../analisis/model/layanan_analisis.dart';
import '../../analisis/model/rincian_analisis.dart';
import '../../analisis/model/ulasan.dart';
import '../../analisis/tampilan/keadaan_rincian.dart';
import '../../ulasan/tampilan/halaman_detail_ulasan.dart';
import '../../ulasan/tampilan/halaman_ulasan_topik.dart';
import '../../ulasan/tampilan/kartu_ulasan.dart';
import '../presenter/presenter_detail_topik.dart';
import 'kontrak_topik.dart';

/// Data yang dikirim saat membuka Detail Topik.
///
/// Nama, jumlah, dan persentase sudah ada di daftar topik, jadi langsung
/// dikirim dan tidak perlu dimuat ulang.
class ArgumenDetailTopik {
  /// Membuat argumen untuk [topik] milik [analisis].
  const ArgumenDetailTopik({
    required this.topik,
    required this.persen,
    required this.analisis,
  });

  /// Topik yang dibuka.
  final Topik topik;

  /// Persentase topik dari ulasan negatif.
  final int persen;

  /// Analisis pemilik topik.
  ///
  /// Nomornya dipakai untuk mengambil semua ulasan topik, dan nama
  /// aplikasinya untuk baris Aplikasi di Detail Ulasan.
  final Analisis analisis;
}

/// Kata kunci dan paling banyak lima contoh ulasan negatif dari satu topik.
///
/// Semua ulasan topiknya dapat dibuka lewat tombol "Lihat semua ulasan topik
/// ini".
class HalamanDetailTopik extends StatefulWidget {
  /// Membuat halaman untuk [argumen].
  const HalamanDetailTopik({
    required this.argumen,
    required this.layanan,
    super.key,
  });

  /// Topik yang dibuka beserta keterangannya.
  final ArgumenDetailTopik argumen;

  /// Sumber kata kunci dan contoh ulasan.
  final LayananAnalisis layanan;

  /// Membuat penyimpan keadaan halaman.
  @override
  State<HalamanDetailTopik> createState() => _HalamanDetailTopikState();
}

/// Menyimpan isi halaman dan menjalankan [PresenterDetailTopik].
class _HalamanDetailTopikState extends State<HalamanDetailTopik>
    with PenampilRincian
    implements TampilanDetailTopik {
  late final _presenter = PresenterDetailTopik(
    tampilan: this,
    layanan: widget.layanan,
    idTopik: widget.argumen.topik.id,
  );

  // Diisi oleh tampilkanDetail sebelum keadaan menjadi adaData.
  late DetailTopik _detail;

  /// Memuat kata kunci dan contoh ulasan saat halaman dibuka.
  @override
  void initState() {
    super.initState();
    _presenter.muat();
  }

  /// Memberi tahu presenter bahwa halaman sudah ditutup.
  @override
  void dispose() {
    _presenter.tutup();
    super.dispose();
  }

  /// Menyimpan isi halaman, lalu menampilkannya.
  @override
  void tampilkanDetail(DetailTopik detail) =>
      tampilkanData(() => _detail = detail);

  /// Menyusun kepala topik dan isinya.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final argumen = widget.argumen;
    return Scaffold(
      appBar: const BilahJudul(judul: 'Detail Topik'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Text(argumen.topik.nama, style: teks.titleLarge),
            const SizedBox(height: 6),
            Text(
              '${argumen.analisis.nama} • '
              '${formatAngka(argumen.topik.jumlah)} ulasan negatif • '
              '${argumen.persen}% dari ulasan negatif',
              style: teks.bodyMedium?.copyWith(color: Warna.teksIsi),
            ),
            if (_presenter.dataContoh) ...[
              const SizedBox(height: 8),
              const Align(
                alignment: Alignment.centerLeft,
                child: LabelKecil(teks: 'Data contoh'),
              ),
            ],
            const SizedBox(height: 26),
            susunKeadaanRincian(
              saatCobaLagi: _presenter.muat,
              judulTidakDitemukan: 'Topik tidak ditemukan',
              penjelasanTidakDitemukan:
                  'Analisis pemilik topik ini mungkin sudah dihapus.',
              adaData: _isi,
            ),
          ],
        ),
      ),
    );
  }

  /// Kata kunci, contoh ulasan, dan catatan AI.
  Widget _isi() {
    final teks = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_detail.kataKunci.isNotEmpty) ...[
          Text('Kata kunci', style: teks.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final kata in _detail.kataKunci) LabelKecil(teks: kata),
            ],
          ),
          const SizedBox(height: 28),
        ],
        Text('Contoh ulasan', style: teks.titleMedium),
        const SizedBox(height: 12),
        if (_detail.contohUlasan.isEmpty)
          Text(
            'Belum ada contoh ulasan untuk topik ini.',
            style: teks.bodyMedium?.copyWith(color: Warna.teksIsi),
          ),
        for (final ulasan in _detail.contohUlasan)
          Padding(
            key: ValueKey(ulasan.id),
            padding: const EdgeInsets.only(bottom: 12),
            child: KartuUlasan(ulasan, saatDitekan: () => _bukaUlasan(ulasan)),
          ),
        const SizedBox(height: 4),
        OutlinedButton(
          onPressed: () => Navigator.pushNamed(
            context,
            Rute.ulasanTopik,
            arguments: ArgumenUlasanTopik(
              analisis: widget.argumen.analisis,
              topik: widget.argumen.topik,
            ),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: Warna.utama,
            minimumSize: const Size.fromHeight(52),
            side: const BorderSide(color: Warna.utama, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: teks.labelMedium,
          ),
          child: const Text(
            'Lihat semua ulasan topik ini',
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 20),
        // Pengelompokan topik oleh AI bisa keliru, jadi pengguna diajak
        // membaca contohnya sendiri (PRD 9).
        const CatatanAi(tambahan: 'Periksa contoh ulasan untuk memastikan.'),
      ],
    );
  }

  /// Membuka Detail Ulasan untuk [ulasan].
  void _bukaUlasan(Ulasan ulasan) => Navigator.pushNamed(
    context,
    Rute.detailUlasan,
    arguments: ArgumenDetailUlasan(
      ulasan: ulasan,
      namaAplikasi: widget.argumen.analisis.namaAplikasi,
      dataContoh: _presenter.dataContoh,
    ),
  );
}
