// Halaman Detail Analisis dengan empat tab, mengikuti desain 09, 10, dan 11.

import 'dart:math';

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../../../inti/bilah_judul.dart';
import '../../../inti/catatan_ai.dart';
import '../../topik/tampilan/daftar_topik.dart';
import '../../ulasan/tampilan/daftar_ulasan.dart';
import '../model/analisis.dart';
import '../model/layanan_analisis.dart';
import '../model/rincian_analisis.dart';
import '../presenter/presenter_detail_analisis.dart';
import 'keadaan_rincian.dart';
import 'kepala_analisis.dart';
import 'kontrak_detail_analisis.dart';
import 'tab_ringkasan.dart';
import 'tab_sentimen.dart';

/// Hasil satu analisis yang selesai: Ringkasan, Sentimen, Topik, dan Ulasan.
class HalamanDetailAnalisis extends StatefulWidget {
  /// Membuat halaman untuk [analisis] dengan [hasil] sentimennya.
  const HalamanDetailAnalisis({
    required this.analisis,
    required this.hasil,
    required this.layanan,
    super.key,
  });

  /// Analisis yang dibuka.
  final Analisis analisis;

  /// Jumlah setiap sentimen, diambil dari status Selesai.
  final HasilSentimen hasil;

  /// Sumber topik, tren, dan ulasan.
  final LayananAnalisis layanan;

  /// Membuat penyimpan keadaan halaman.
  @override
  State<HalamanDetailAnalisis> createState() => _HalamanDetailAnalisisState();
}

/// Menyimpan isi tab dan menjalankan [PresenterDetailAnalisis].
class _HalamanDetailAnalisisState extends State<HalamanDetailAnalisis>
    with PenampilRincian
    implements TampilanDetailAnalisis {
  /// Jarak kiri dan kanan isi halaman.
  static const _tepi = 24.0;

  /// Jarak kiri dan kanan deretan tab.
  static const _tepiDeretan = 16.0;

  /// Jarak terkecil antara nama tab dan batas tabnya saat tab sama lebar.
  static const _jarakSamaLebar = 4.0;

  static const _namaTab = ['Ringkasan', 'Sentimen', 'Topik', 'Ulasan'];

  late final _presenter = PresenterDetailAnalisis(
    tampilan: this,
    layanan: widget.layanan,
    analisis: widget.analisis,
    hasil: widget.hasil,
  );

  // Diisi oleh tampilkanRincian sebelum keadaan berubah menjadi adaData,
  // jadi tidak pernah dibaca sebelum ada isinya.
  late String _intisari;
  late TopikKeluhan _topik;
  late KeadaanTren _tren;

  /// Memuat topik dan tren saat halaman dibuka.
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

  /// Menyimpan isi ketiga tab, lalu menampilkannya.
  @override
  void tampilkanRincian({
    required String intisari,
    required TopikKeluhan topik,
    required KeadaanTren tren,
  }) => tampilkanData(() {
    _intisari = intisari;
    _topik = topik;
    _tren = tren;
  });

  /// Menyusun bilah judul, kepala analisis, deretan tab, dan isi tab.
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _namaTab.length,
      child: Scaffold(
        appBar: const BilahJudul(judul: 'Detail Analisis'),
        body: SafeArea(
          top: false,
          // NestedScrollView menggulir kepala analisis bersama isi tab,
          // sementara deretan tab tetap menempel di atas.
          child: NestedScrollView(
            headerSliverBuilder: (context, _) => [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(_tepi, 8, _tepi, 18),
                  child: KepalaAnalisis(
                    analisis: widget.analisis,
                    dataContoh: _presenter.dataContoh,
                  ),
                ),
              ),
              // Mencatat tinggi deretan tab agar isi tab tidak tertutup olehnya.
              SliverOverlapAbsorber(
                handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                  context,
                ),
                sliver: SliverPersistentHeader(
                  pinned: true,
                  delegate: _PenahanTab(_deretanTab(context)),
                ),
              ),
            ],
            body: TabBarView(
              children: [
                _tab('ringkasan', _isiRingkasan),
                _tab('sentimen', _isiSentimen),
                _tab('topik', _isiTopik),
                // Tab Ulasan memuat datanya sendiri, terpisah dari ketiga
                // tab lain, jadi tidak menunggu topik dan tren.
                Builder(
                  builder: (context) => DaftarUlasan(
                    analisis: widget.analisis,
                    layanan: widget.layanan,
                    topik: _topikUntukFilter,
                    sliverAwal: [
                      SliverOverlapInjector(
                        handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                          context,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Topik untuk tombol filter di tab Ulasan.
  ///
  /// Kosong selama topik masih dimuat, gagal dimuat, atau tidak dibentuk,
  /// sehingga tombol filternya tidak tampil. Topik yang sudah dimuat untuk
  /// tab Topik dipakai ulang, jadi tidak ada permintaan tambahan.
  List<Topik> get _topikUntukFilter {
    if (keadaan != KeadaanRincian.adaData) return const [];
    return switch (_topik) {
      TopikDibentuk(:final daftar) => daftar,
      TopikTidakDibentuk() => const [],
    };
  }

  /// Deretan empat tab.
  ///
  /// Seperti desain 09, keempat tab dibuat sama lebar. Jika nama tab terpanjang
  /// tidak muat di bagiannya, misalnya di layar sempit atau huruf diperbesar,
  /// deretannya dapat digeser.
  TabBar _deretanTab(BuildContext context) {
    final skala = MediaQuery.textScalerOf(context);
    final gaya = Theme.of(context).tabBarTheme.labelStyle;
    // Mengukur nama tab terpanjang dengan huruf tebal, karena tab yang
    // dipilih ditulis tebal.
    var terpanjang = 0.0;
    for (final nama in _namaTab) {
      final ukuran = TextPainter(
        text: TextSpan(text: nama, style: gaya),
        textDirection: TextDirection.ltr,
        textScaler: skala,
      )..layout();
      terpanjang = max(terpanjang, ukuran.width);
      ukuran.dispose();
    }
    final lebarBagian =
        (MediaQuery.sizeOf(context).width - 2 * _tepiDeretan) / _namaTab.length;
    final digeser = terpanjang + 2 * _jarakSamaLebar > lebarBagian;
    // Tinggi tab ikut membesar bersama huruf agar tulisannya tidak terpotong.
    final tinggi = max(46.0, skala.scale(15) * 1.3 + 26);

    return TabBar(
      isScrollable: digeser,
      tabAlignment: digeser ? TabAlignment.start : TabAlignment.fill,
      padding: const EdgeInsets.symmetric(horizontal: _tepiDeretan),
      // Saat digeser, tulisan pertama sejajar dengan isi halaman.
      labelPadding: EdgeInsets.symmetric(
        horizontal: digeser ? _tepi - _tepiDeretan : _jarakSamaLebar,
      ),
      tabs: [for (final nama in _namaTab) Tab(height: tinggi, text: nama)],
    );
  }

  /// Satu tab yang dapat digulir.
  ///
  /// [PageStorageKey] menyimpan posisi gulir setiap tab saat berpindah tab.
  Widget _tab(String nama, Widget Function() isi) => Builder(
    builder: (context) => CustomScrollView(
      key: PageStorageKey(nama),
      slivers: [
        SliverOverlapInjector(
          handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(_tepi, 24, _tepi, 32),
          sliver: SliverToBoxAdapter(child: isi()),
        ),
      ],
    ),
  );

  /// Isi tab yang membutuhkan data dari layanan, atau keadaannya jika data
  /// belum siap.
  Widget _keadaan(Widget Function() adaData) => susunKeadaanRincian(
    saatCobaLagi: _presenter.muat,
    judulTidakDitemukan: 'Analisis tidak ditemukan',
    penjelasanTidakDitemukan: 'Analisis ini mungkin sudah dihapus.',
    adaData: adaData,
  );

  /// Isi tab Ringkasan.
  Widget _isiRingkasan() => _keadaan(
    () => TabRingkasan(
      hasil: widget.hasil,
      intisari: _intisari,
      berkas: widget.analisis.berkas,
    ),
  );

  /// Isi tab Sentimen.
  Widget _isiSentimen() =>
      _keadaan(() => TabSentimen(hasil: widget.hasil, tren: _tren));

  /// Isi tab Topik: daftar topik keluhan dan catatan AI.
  Widget _isiTopik() => _keadaan(
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DaftarTopik(
          topik: _topik,
          analisis: widget.analisis,
          judul: 'Daftar Topik',
        ),
        const SizedBox(height: 16),
        const CatatanAi(),
      ],
    ),
  );
}

/// Penahan deretan tab agar tetap menempel di atas saat isi digulir.
class _PenahanTab extends SliverPersistentHeaderDelegate {
  /// Membuat penahan untuk [deretan].
  _PenahanTab(this.deretan);

  /// Deretan tab yang ditahan.
  final TabBar deretan;

  /// Tinggi saat paling kecil, sama dengan tinggi deretan tab.
  @override
  double get minExtent => deretan.preferredSize.height;

  /// Tinggi saat paling besar. Sama, karena deretan tab tidak mengecil.
  @override
  double get maxExtent => deretan.preferredSize.height;

  /// Memberi latar agar isi yang tergulir ke bawahnya tidak tembus pandang.
  @override
  Widget build(BuildContext context, double geser, bool tertimpa) =>
      ColoredBox(color: Warna.latar, child: deretan);

  /// Menyusun ulang jika deretan tab berubah, misalnya ukuran huruf berubah.
  @override
  bool shouldRebuild(_PenahanTab lama) => lama.deretan != deretan;
}
