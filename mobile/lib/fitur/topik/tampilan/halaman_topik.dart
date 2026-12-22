// Menu Topik: topik keluhan dari analisis selesai yang terbaru (PRD 6.1).

import 'package:flutter/material.dart';

import '../../../inti/catatan_ai.dart';
import '../../../inti/label_kecil.dart';
import '../../../inti/pesan_keadaan.dart';
import '../../analisis/model/analisis.dart';
import '../../analisis/model/layanan_analisis.dart';
import '../../analisis/model/rincian_analisis.dart';
import '../../analisis/tampilan/keadaan_muat.dart';
import '../presenter/presenter_topik_terbaru.dart';
import 'daftar_topik.dart';
import 'kontrak_topik.dart';

/// Isi tab Topik di menu bawah.
///
/// Tampilan topiknya sama dengan tab Topik di Detail Analisis, karena
/// keduanya memakai [DaftarTopik].
class HalamanTopik extends StatefulWidget {
  /// Membuat halaman menu Topik.
  const HalamanTopik({
    required this.layanan,
    required this.aktif,
    this.versiData = 0,
    super.key,
  });

  /// Sumber data analisis dan topik.
  final LayananAnalisis layanan;

  /// Apakah tab ini yang sedang dibuka.
  final bool aktif;

  /// Bertambah setiap kali pengguna kembali dari halaman lain. Jika berubah
  /// saat tab ini dibuka, datanya dimuat ulang.
  final int versiData;

  /// Membuat penyimpan keadaan halaman.
  @override
  State<HalamanTopik> createState() => _HalamanTopikState();
}

/// Menyimpan topik yang tampil dan menjalankan [PresenterTopikTerbaru].
class _HalamanTopikState extends State<HalamanTopik>
    with PenampilKeadaan
    implements TampilanTopikTerbaru {
  late final _presenter = PresenterTopikTerbaru(
    tampilan: this,
    layanan: widget.layanan,
  );

  /// Analisis pemilik topik. `null` jika belum ada analisis yang selesai.
  Analisis? _analisis;
  TopikKeluhan? _topik;
  bool _dataContoh = false;

  /// Memuat data saat tab pertama kali dibuka.
  @override
  void initState() {
    super.initState();
    _presenter.muat();
  }

  /// Memuat ulang setiap kali pengguna kembali ke tab ini, atau kembali dari
  /// halaman lain saat tab ini dibuka, karena analisis mungkin baru dibuat,
  /// selesai, atau dihapus.
  @override
  void didUpdateWidget(HalamanTopik lama) {
    super.didUpdateWidget(lama);
    final kembali = widget.versiData != lama.versiData;
    if (widget.aktif && (!lama.aktif || kembali)) _presenter.muat();
  }

  /// Memberi tahu presenter bahwa halaman sudah ditutup.
  @override
  void dispose() {
    _presenter.tutup();
    super.dispose();
  }

  /// Menampilkan keterangan bahwa belum ada analisis yang selesai.
  @override
  void tampilkanBelumAdaHasil() => tampilkanData(() {
    _analisis = null;
    _topik = null;
  });

  /// Menampilkan [topik] milik [analisis].
  @override
  void tampilkanTopik(
    Analisis analisis,
    TopikKeluhan topik, {
    required bool dataContoh,
  }) => tampilkanData(() {
    _analisis = analisis;
    _topik = topik;
    _dataContoh = dataContoh;
  });

  /// Menyusun judul dan isi yang dapat ditarik untuk memuat ulang.
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _presenter.muat,
        child: ListView(
          // Dapat ditarik walaupun isinya lebih pendek dari layar.
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(23, 19, 23, 24),
          children: [
            Text(
              'Topik Keluhan',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 28),
            susunKeadaan(saatCobaLagi: _presenter.muat, adaData: _isi),
          ],
        ),
      ),
    );
  }

  /// Nama analisis, daftar topiknya, dan catatan AI.
  Widget _isi() {
    final (analisis, topik) = (_analisis, _topik);
    if (analisis == null || topik == null) {
      return const PesanKeadaan(
        ikon: Icons.hourglass_empty,
        judul: 'Belum ada analisis yang selesai',
        penjelasan: 'Topik keluhan muncul setelah analisis selesai diproses.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Dari ${analisis.nama}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (_dataContoh) const LabelKecil(teks: 'Data contoh'),
          ],
        ),
        const SizedBox(height: 8),
        DaftarTopik(topik: topik, analisis: analisis),
        const SizedBox(height: 16),
        const CatatanAi(),
      ],
    );
  }
}
