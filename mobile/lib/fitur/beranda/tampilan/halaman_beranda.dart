// Halaman Beranda, mengikuti gambar 07 di docs/design/.

import 'package:flutter/material.dart';

import '../../../aplikasi/konten_bawaan.dart';
import '../../../aplikasi/rute.dart';
import '../../../aplikasi/tema/warna.dart';
import '../../../inti/catatan_ai.dart';
import '../../../inti/kartu_putih.dart';
import '../../../inti/kotak_keterangan.dart';
import '../../../inti/label_kecil.dart';
import '../../../inti/logo_aplikasi.dart';
import '../../../inti/pesan_keadaan.dart';
import '../../../inti/tombol_utama.dart';
import '../../akun/model/pengguna.dart';
import '../../analisis/model/analisis.dart';
import '../../analisis/model/layanan_analisis.dart';
import '../../analisis/tampilan/kartu_analisis.dart';
import '../../analisis/tampilan/keadaan_muat.dart';
import '../presenter/presenter_beranda.dart';
import 'kartu_angka.dart';
import 'kontrak_beranda.dart';

/// Sapaan dan ringkasan analisis terbaru.
class HalamanBeranda extends StatefulWidget {
  /// Membuat Beranda untuk [pengguna].
  const HalamanBeranda({
    required this.pengguna,
    required this.layanan,
    required this.aktif,
    required this.bukaDaftarAnalisis,
    this.versiData = 0,
    super.key,
  });

  /// Pengguna yang sedang masuk.
  final Pengguna pengguna;

  /// Sumber data analisis.
  final LayananAnalisis layanan;

  /// Apakah tab ini yang sedang dibuka.
  final bool aktif;

  /// Bertambah setiap kali pengguna kembali dari halaman lain. Jika berubah
  /// saat tab ini dibuka, datanya dimuat ulang.
  final int versiData;

  /// Berpindah ke tab Analisis.
  final VoidCallback bukaDaftarAnalisis;

  /// Membuat penyimpan keadaan halaman.
  @override
  State<HalamanBeranda> createState() => _HalamanBerandaState();
}

/// Menyimpan data yang tampil dan menjalankan [PresenterBeranda].
class _HalamanBerandaState extends State<HalamanBeranda>
    with PenampilKeadaan
    implements TampilanBeranda {
  /// Analisis yang diringkas, atau `null` jika belum ada yang selesai.
  ({Analisis analisis, HasilSentimen hasil})? _terbaru;
  int _belumSelesai = 0;
  bool _dataContoh = false;

  late final _presenter = PresenterBeranda(
    tampilan: this,
    layanan: widget.layanan,
  );

  /// Memuat data saat Beranda pertama kali dibuka.
  @override
  void initState() {
    super.initState();
    _presenter.muat();
  }

  /// Memuat ulang setiap kali pengguna kembali ke tab ini, atau kembali dari
  /// halaman lain saat tab ini dibuka, karena analisis mungkin baru dibuat,
  /// selesai, atau dihapus.
  @override
  void didUpdateWidget(HalamanBeranda lama) {
    super.didUpdateWidget(lama);
    final kembali = widget.versiData != lama.versiData;
    if (widget.aktif && (!lama.aktif || kembali)) _presenter.muat();
  }

  /// Melepas presenter ketika halaman ditutup.
  @override
  void dispose() {
    _presenter.tutup();
    super.dispose();
  }

  /// Menampilkan angka dari analisis selesai yang terbaru.
  @override
  void tampilkanRingkasan(
    Analisis terbaru,
    HasilSentimen hasil, {
    required int belumSelesai,
    required bool dataContoh,
  }) => tampilkanData(() {
    _terbaru = (analisis: terbaru, hasil: hasil);
    _belumSelesai = belumSelesai;
    _dataContoh = dataContoh;
  });

  /// Menampilkan keterangan sebagai ganti angka.
  @override
  void tampilkanBelumAdaHasil({required int belumSelesai}) => tampilkanData(() {
    _terbaru = null;
    _belumSelesai = belumSelesai;
    _dataContoh = false;
  });

  /// Menyusun kepala halaman, sapaan, dan isi sesuai keadaan.
  @override
  Widget build(BuildContext context) {
    final adaData = keadaan == KeadaanMuat.adaData;
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _presenter.muat,
        child: ListView(
          // Dapat ditarik walaupun isinya lebih pendek dari layar.
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            23,
            MediaQuery.sizeOf(context).height < 700 ? 16 : 38,
            23,
            24,
          ),
          children: [
            _KepalaBeranda(dataContoh: adaData && _dataContoh),
            const SizedBox(height: 30),
            Text(
              'Halo, ${widget.pengguna.nama}!',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            susunKeadaan(saatCobaLagi: _presenter.muat, adaData: _susunIsi),
          ],
        ),
      ),
    );
  }

  /// Menyusun ringkasan, pemberitahuan, dan tombol Analisis Baru.
  Widget _susunIsi() {
    final terbaru = _terbaru;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (terbaru == null)
          const PesanKeadaan(
            ikon: Icons.hourglass_empty,
            judul: 'Belum ada analisis yang selesai',
            penjelasan: 'Angka sentimen muncul setelah prosesnya selesai.',
          )
        else
          ..._susunRingkasan(terbaru.analisis, terbaru.hasil),
        if (_belumSelesai > 0) ...[
          KotakKeterangan(
            teks: '$_belumSelesai analisis belum selesai',
            ikon: Icons.hourglass_empty,
            saatDitekan: widget.bukaDaftarAnalisis,
          ),
          const SizedBox(height: 20),
        ],
        TombolUtama(teks: 'Analisis Baru', saatDitekan: bukaAnalisisBaru),
      ],
    );
  }

  /// Menyusun angka milik [analisis] dan kartu Analisis Terbaru.
  List<Widget> _susunRingkasan(Analisis analisis, HasilSentimen hasil) {
    final teks = Theme.of(context).textTheme;
    return [
      const SizedBox(height: 4),
      Text(
        'Ringkasan dari ${analisis.nama}',
        style: teks.bodyLarge?.copyWith(fontSize: 16, color: Warna.teksIsi),
      ),
      const SizedBox(height: 26),
      BarisKartuAngka(hasil: hasil),
      const SizedBox(height: 10),
      const CatatanAi(),
      const SizedBox(height: 18),
      _KartuTerbaru(
        analisis: analisis,
        saatDitekan: () => Navigator.pushNamed(
          context,
          Rute.detailAnalisis,
          arguments: analisis,
        ),
      ),
      const SizedBox(height: 20),
    ];
  }
}

/// Logo, nama aplikasi, dan label data contoh.
class _KepalaBeranda extends StatelessWidget {
  /// Membuat kepala halaman.
  const _KepalaBeranda({required this.dataContoh});

  /// Apakah label "Data contoh" ditampilkan.
  final bool dataContoh;

  /// Menyusun ketiganya dalam satu baris. Pada huruf besar, label pindah ke
  /// bawah nama supaya nama aplikasi tidak menyusut.
  @override
  Widget build(BuildContext context) => Row(
    children: [
      const LogoBerkotak(sisi: 43),
      const SizedBox(width: 12),
      Expanded(
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 6,
          children: [
            // Nama dikecilkan, bukan dipenggal, jika tidak muat.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                KontenBawaan.nama,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            if (dataContoh) const LabelKecil(teks: 'Data contoh'),
          ],
        ),
      ),
    ],
  );
}

/// Kartu "Analisis Terbaru" yang membuka detail ketika ditekan.
class _KartuTerbaru extends StatelessWidget {
  /// Membuat kartu untuk [analisis].
  const _KartuTerbaru({required this.analisis, required this.saatDitekan});

  /// Analisis yang ditampilkan.
  final Analisis analisis;

  /// Aksi ketika kartu ditekan.
  final VoidCallback saatDitekan;

  /// Menyusun judul, logo, nama, dan keterangan analisis.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return KartuPutih(
      saatDitekan: saatDitekan,
      isi: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Analisis Terbaru', style: teks.titleMedium),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                width: 62,
                height: 62,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Warna.utamaPucat,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: const LogoBerkotak(sisi: 38),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      analisis.nama,
                      style: teks.titleMedium?.copyWith(fontSize: 17),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      keteranganAnalisis(analisis),
                      style: teks.labelSmall?.copyWith(color: Warna.teksIsi),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
