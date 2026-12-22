// Daftar ulasan yang dapat dicari, disaring, dan dimuat bertahap (desain 12).

import 'package:flutter/material.dart';

import '../../../aplikasi/rute.dart';
import '../../../aplikasi/tema/warna.dart';
import '../../../inti/catatan_ai.dart';
import '../../../inti/format.dart';
import '../../../inti/kolom_cari.dart';
import '../../../inti/label_kecil.dart';
import '../../../inti/pesan_keadaan.dart';
import '../../analisis/model/analisis.dart';
import '../../analisis/model/layanan_analisis.dart';
import '../../analisis/model/rincian_analisis.dart';
import '../../analisis/model/ulasan.dart';
import '../../analisis/tampilan/keadaan_rincian.dart';
import '../presenter/presenter_daftar_ulasan.dart';
import 'halaman_detail_ulasan.dart';
import 'kartu_ulasan.dart';
import 'kontrak_ulasan.dart';
import 'pilihan_sentimen.dart';
import 'pilihan_topik.dart';

/// Alasan daftar kosong.
enum _Kosong {
  /// Analisis atau topik memang tidak punya ulasan.
  belumAda,

  /// Pencarian atau sentimen yang dipilih tidak menemukan apa pun.
  tidakCocok,
}

/// Kolom cari, chip sentimen, dan kartu ulasan dalam satu daftar gulir.
///
/// Dipakai tab Ulasan di Detail Analisis dan halaman Ulasan Topik. Ulasan
/// diambil 20 per halaman. Halaman berikutnya diminta sendiri saat daftar
/// digulir mendekati bawah, jadi tidak ada tombol "Muat lagi".
class DaftarUlasan extends StatefulWidget {
  /// Membuat daftar ulasan milik [analisis].
  ///
  /// Jika [idTopik] diisi, hanya ulasan topik itu yang tampil dan chip
  /// sentimen tidak ditampilkan, karena semua ulasan topik bernada negatif.
  const DaftarUlasan({
    required this.analisis,
    required this.layanan,
    this.idTopik,
    this.topik = const [],
    this.sliverAwal = const [],
    this.kepala,
    super.key,
  });

  /// Analisis pemilik ulasan.
  final Analisis analisis;

  /// Sumber ulasan.
  final LayananAnalisis layanan;

  /// Nomor topik yang tetap, atau `null` untuk semua ulasan analisis.
  final int? idTopik;

  /// Topik yang bisa dipilih lewat tombol filter.
  ///
  /// Tombol filter hanya tampil jika daftar ini tidak kosong dan [idTopik]
  /// kosong. Detail Analisis mengisinya setelah topik selesai dimuat, jadi
  /// selama topik masih dimuat atau gagal dimuat, tombolnya belum ada.
  final List<Topik> topik;

  /// Sliver yang diletakkan paling atas.
  ///
  /// Tab Ulasan memakainya untuk `SliverOverlapInjector`, agar ulasan pertama
  /// tidak tertutup deretan tab.
  final List<Widget> sliverAwal;

  /// Keterangan di atas kolom cari, misalnya nama topik.
  ///
  /// Jika diisi, label "Data contoh" ditampilkan di bawahnya. Tab Ulasan tidak
  /// memakainya karena label itu sudah ada di kepala analisis.
  final Widget? kepala;

  /// Membuat penyimpan keadaan daftar.
  @override
  State<DaftarUlasan> createState() => _DaftarUlasanState();
}

/// Menyimpan isi daftar dan menjalankan [PresenterDaftarUlasan].
///
/// [AutomaticKeepAliveClientMixin] membuat daftar tidak dibuang saat pengguna
/// pindah ke tab lain, sehingga kata kunci, ulasan yang sudah dimuat, dan
/// posisi gulirnya tetap ada saat kembali.
class _DaftarUlasanState extends State<DaftarUlasan>
    with AutomaticKeepAliveClientMixin, PenampilRincian
    implements TampilanDaftarUlasan {
  /// Jarak kiri dan kanan isi.
  static const _tepi = 24.0;

  /// Halaman berikutnya diminta jika sisa daftar di bawah layar kurang dari
  /// ini, dalam piksel. Dengan begitu ulasan baru sudah datang sebelum
  /// pengguna sampai di ujung.
  static const _sisaSebelumMuat = 300.0;

  late final _presenter = PresenterDaftarUlasan(
    tampilan: this,
    layanan: widget.layanan,
    idAnalisis: widget.analisis.id,
    idTopik: widget.idTopik,
  );

  final _kataCari = TextEditingController();

  // Diisi sebelum keadaan menjadi adaData.
  _Kosong? _kosong;
  List<Ulasan> _daftar = const [];
  int _total = 0;
  bool _disaring = false;
  KeadaanBerikutnya _berikutnya = KeadaanBerikutnya.habis;

  // Menandai bagian atas daftar, untuk menemukan posisi gulir daftar ini.
  final _kunciAtas = GlobalKey();

  /// Meminta daftar tetap disimpan walaupun tabnya tidak terlihat.
  @override
  bool get wantKeepAlive => true;

  /// Memuat halaman pertama saat daftar dibuka.
  @override
  void initState() {
    super.initState();
    _presenter.muat();
  }

  /// Memberi tahu presenter bahwa daftar sudah ditutup.
  @override
  void dispose() {
    _presenter.tutup();
    _kataCari.dispose();
    super.dispose();
  }

  /// Menampilkan keterangan bahwa memang belum ada ulasan.
  @override
  void tampilkanBelumAdaUlasan() =>
      tampilkanData(() => _kosong = _Kosong.belumAda);

  /// Menampilkan keterangan bahwa pencarian tidak menemukan apa pun.
  @override
  void tampilkanTidakCocok() =>
      tampilkanData(() => _kosong = _Kosong.tidakCocok);

  /// Menyimpan ulasan dan keadaan bagian bawah, lalu menampilkannya.
  @override
  void tampilkanUlasan(
    List<Ulasan> daftar, {
    required int total,
    required bool disaring,
    required KeadaanBerikutnya berikutnya,
  }) {
    tampilkanData(() {
      _kosong = null;
      _daftar = daftar;
      _total = total;
      _disaring = disaring;
      _berikutnya = berikutnya;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _periksaSetelahTata());
  }

  /// Memeriksa sisa daftar setelah isi baru selesai ditata.
  ///
  /// Jika halaman pertama belum memenuhi layar, misalnya di tablet, pengguna
  /// tidak bisa menggulir. Tanpa pemeriksaan ini halaman berikutnya tidak
  /// akan pernah diminta. Pemeriksaannya menunggu sampai layar selesai
  /// ditata, karena sebelum itu ukuran daftar masih ukuran isi lama.
  void _periksaSetelahTata() {
    final konteks = _kunciAtas.currentContext;
    if (!mounted || konteks == null) return;
    final posisi = Scrollable.maybeOf(konteks)?.position;
    if (posisi != null && posisi.hasContentDimensions) _periksaSisa(posisi);
  }

  /// Memeriksa sisa daftar setiap kali daftar digulir.
  ///
  /// `depth` 0 berarti pemberitahuan berasal dari daftar ini, bukan dari
  /// kolom cari yang juga bisa digulir mendatar.
  bool _saatDigulir(ScrollNotification pemberitahuan) {
    if (pemberitahuan.depth == 0) _periksaSisa(pemberitahuan.metrics);
    return false;
  }

  /// Meminta halaman berikutnya jika sisa daftar di bawah layar tinggal
  /// sedikit.
  ///
  /// Presenter sendiri menolak permintaan yang tidak perlu, misalnya saat
  /// halaman berikutnya sedang dimuat, gagal, atau sudah habis.
  void _periksaSisa(ScrollMetrics ukuran) {
    if (ukuran.extentAfter < _sisaSebelumMuat) _presenter.muatBerikutnya();
  }

  /// Nama topik yang sedang dipilih, atau `null` jika belum ada.
  String? get _namaTopik {
    final id = _presenter.topik;
    if (id == null) return null;
    for (final topik in widget.topik) {
      if (topik.id == id) return topik.nama;
    }
    return null;
  }

  /// Membuka lembar pilihan topik, lalu memakai topik yang dipilih.
  Future<void> _bukaFilterTopik() async {
    final dipilih = await bukaPilihanTopik(
      context,
      daftar: widget.topik,
      terpilih: _presenter.topik,
    );
    // null berarti lembar ditutup tanpa memilih, jadi tidak ada yang berubah.
    if (dipilih == null || !mounted) return;
    await _presenter.pilihTopik(dipilih == semuaTopik ? null : dipilih);
  }

  /// Membuka Detail Ulasan untuk [ulasan].
  void _buka(Ulasan ulasan) => Navigator.pushNamed(
    context,
    Rute.detailUlasan,
    arguments: ArgumenDetailUlasan(
      ulasan: ulasan,
      namaAplikasi: widget.analisis.namaAplikasi,
      dataContoh: _presenter.dataContoh,
    ),
  );

  /// Menyusun kepala, kolom cari, chip, dan isi sesuai keadaan.
  @override
  Widget build(BuildContext context) {
    super.build(context);
    final adaUlasan = keadaan == KeadaanRincian.adaData && _kosong == null;
    return NotificationListener<ScrollNotification>(
      onNotification: _saatDigulir,
      child: CustomScrollView(
        key: PageStorageKey('ulasan-${widget.idTopik ?? 'semua'}'),
        // Menggeser daftar menutup keyboard agar ulasan terlihat lebih banyak.
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          ...widget.sliverAwal,
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              _tepi,
              widget.kepala == null ? 24 : 8,
              _tepi,
              32,
            ),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: KeyedSubtree(key: _kunciAtas, child: _bagianAtas()),
                ),
                if (adaUlasan) ...[
                  SliverList.builder(
                    itemCount: _daftar.length,
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: KartuUlasan(
                        _daftar[i],
                        saatDitekan: () => _buka(_daftar[i]),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(child: _bagianBawah()),
                ] else
                  SliverToBoxAdapter(
                    child: susunKeadaanRincian(
                      saatCobaLagi: _presenter.muat,
                      judulTidakDitemukan: widget.idTopik == null
                          ? 'Analisis tidak ditemukan'
                          : 'Topik tidak ditemukan',
                      penjelasanTidakDitemukan: widget.idTopik == null
                          ? 'Analisis ini mungkin sudah dihapus.'
                          : 'Analisis pemilik topik ini mungkin sudah dihapus.',
                      adaData: _pesanKosong,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Kepala, kolom cari, chip sentimen, dan jumlah ulasan.
  ///
  /// Kolom cari dan chip tetap tampil saat memuat, gagal, dan tidak cocok,
  /// agar pencarian bisa diubah dan keyboard tidak tertutup saat mengetik.
  /// Keduanya disembunyikan jika analisisnya sudah tidak ada.
  Widget _bagianAtas() {
    final teks = Theme.of(context).textTheme;
    final bisaDicari = keadaan != KeadaanRincian.tidakDitemukan;
    final bisaPilihTopik = widget.idTopik == null && widget.topik.isNotEmpty;
    final namaTopik = _namaTopik;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.kepala case final kepala?) ...[
          kepala,
          if (_presenter.dataContoh) ...[
            const SizedBox(height: 8),
            const Align(
              alignment: Alignment.centerLeft,
              child: LabelKecil(teks: 'Data contoh'),
            ),
          ],
          const SizedBox(height: 22),
        ],
        if (bisaDicari) ...[
          Row(
            children: [
              Expanded(
                child: KolomCari(
                  pengendali: _kataCari,
                  petunjuk: 'Cari ulasan...',
                  saatBerubah: _presenter.cari,
                  saatSelesai: _presenter.cariSekarang,
                ),
              ),
              if (bisaPilihTopik) ...[
                const SizedBox(width: 12),
                TombolFilterTopik(
                  namaTerpilih: namaTopik,
                  saatDitekan: _bukaFilterTopik,
                ),
              ],
            ],
          ),
          if (widget.idTopik == null) ...[
            const SizedBox(height: 16),
            PilihanSentimen(
              terpilih: _presenter.sentimen,
              saatDipilih: _presenter.pilihSentimen,
            ),
          ],
          if (bisaPilihTopik && namaTopik != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                label: Text('Topik: $namaTopik'),
                onDeleted: () => _presenter.pilihTopik(null),
                deleteButtonTooltipMessage: 'Hapus filter topik',
                backgroundColor: Warna.utamaPucat,
                side: BorderSide.none,
                shape: const StadiumBorder(),
                labelStyle: teks.labelMedium?.copyWith(
                  fontSize: 14,
                  color: Warna.utamaTua,
                  fontWeight: FontWeight.w600,
                ),
                deleteIconColor: Warna.utamaTua,
              ),
            ),
          ],
          const SizedBox(height: 18),
        ],
        if (keadaan == KeadaanRincian.adaData && _kosong == null) ...[
          Text(
            '${formatAngka(_total)} ulasan${_disaring ? ' ditemukan' : ''}',
            style: teks.bodySmall?.copyWith(color: Warna.teksIsi),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  /// Keterangan jika daftarnya kosong.
  ///
  /// "Belum ada ulasan" dan "tidak cocok" dibedakan, karena yang kedua bisa
  /// diatasi pengguna dengan mengubah pencarian.
  Widget _pesanKosong() => switch (_kosong) {
    _Kosong.tidakCocok => PesanKeadaan(
      ikon: Icons.search_off,
      judul: 'Tidak ada ulasan yang cocok',
      penjelasan: widget.idTopik == null
          ? 'Coba kata lain atau pilih sentimen lain.'
          : 'Coba kata lain.',
    ),
    _ => PesanKeadaan(
      ikon: Icons.rate_review_outlined,
      judul: 'Belum ada ulasan',
      penjelasan: widget.idTopik == null
          ? 'Analisis ini tidak memiliki ulasan.'
          : 'Topik ini tidak memiliki ulasan.',
    ),
  };

  /// Bagian paling bawah: putaran, pesan gagal, atau tanda sudah habis,
  /// lalu catatan AI.
  Widget _bagianBawah() {
    final teks = Theme.of(context).textTheme;
    final keterangan = teks.bodySmall?.copyWith(color: Warna.teksIsi);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        switch (_berikutnya) {
          // Bagian bawah ikut disusun walaupun belum terlihat. Putaran yang
          // tersembunyi tetap berputar dan menghabiskan baterai, jadi saat
          // siap hanya diberi ruang kosong setinggi putaran.
          KeadaanBerikutnya.siap => const SizedBox(height: 52),
          KeadaanBerikutnya.memuat => const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: SizedBox.square(
                dimension: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  semanticsLabel: 'Memuat ulasan berikutnya',
                ),
              ),
            ),
          ),
          KeadaanBerikutnya.gagal => Column(
            children: [
              Text(
                'Ulasan berikutnya gagal dimuat',
                textAlign: TextAlign.center,
                style: keterangan,
              ),
              TextButton.icon(
                onPressed: _presenter.cobaLagiBerikutnya,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
          KeadaanBerikutnya.habis => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Semua ulasan sudah ditampilkan.',
              textAlign: TextAlign.center,
              style: keterangan,
            ),
          ),
        },
        const SizedBox(height: 16),
        const CatatanAi(),
      ],
    );
  }
}
