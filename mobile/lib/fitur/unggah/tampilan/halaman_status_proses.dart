// Halaman Status Proses: langkah analisis yang sedang berjalan (PRD 6.3).
// Desainnya tidak ada, jadi mengikuti gaya halaman lain.

import 'package:flutter/material.dart';

import '../../../aplikasi/rute.dart';
import '../../../aplikasi/tema/warna.dart';
import '../../../inti/bilah_judul.dart';
import '../../../inti/format.dart';
import '../../../inti/kartu_putih.dart';
import '../../../inti/label_kecil.dart';
import '../../../inti/pesan_keadaan.dart';
import '../../../inti/tombol_utama.dart';
import '../../analisis/model/analisis.dart';
import '../../analisis/model/layanan_analisis.dart';
import '../../analisis/presenter/kalimat_berkas.dart';
import '../../analisis/tampilan/label_status.dart';
import '../presenter/presenter_status_proses.dart';
import 'halaman_unggah.dart';
import 'kontrak_unggah.dart';

/// Keadaan satu langkah proses.
enum _Langkah {
  /// Sudah lewat.
  selesai,

  /// Sedang berjalan.
  berjalan,

  /// Belum dimulai.
  menunggu,

  /// Berhenti karena kesalahan.
  gagal,
}

/// Halaman yang menampilkan status analisis yang belum selesai, atau yang
/// baru saja selesai atau gagal.
class HalamanStatusProses extends StatefulWidget {
  /// Membuat halaman untuk [analisis].
  const HalamanStatusProses({
    required this.analisis,
    required this.layanan,
    super.key,
  });

  /// Analisis yang ditampilkan, dengan status saat halaman dibuka.
  final Analisis analisis;

  /// Sumber status terbaru.
  final LayananAnalisis layanan;

  /// Membuat penyimpan keadaan halaman.
  @override
  State<HalamanStatusProses> createState() => _HalamanStatusProsesState();
}

/// Menyimpan status terakhir dan menjalankan [PresenterStatusProses].
class _HalamanStatusProsesState extends State<HalamanStatusProses>
    implements TampilanStatusProses {
  /// Jarak kiri dan kanan isi.
  static const _tepi = 24.0;

  late final _presenter = PresenterStatusProses(
    tampilan: this,
    layanan: widget.layanan,
    analisis: widget.analisis,
  );

  /// Memberi tahu presenter saat aplikasi masuk ke latar belakang dan saat
  /// kembali, agar pertanyaan status berhenti selama tidak dilihat.
  late final AppLifecycleListener _pendengar;

  late Analisis _analisis = widget.analisis;
  bool _gangguan = false;
  bool _tidakDitemukan = false;

  /// Mulai menanyakan status saat halaman dibuka.
  @override
  void initState() {
    super.initState();
    _pendengar = AppLifecycleListener(
      onHide: _presenter.jeda,
      onShow: _presenter.lanjut,
    );
    _presenter.mulai();
  }

  /// Berhenti menanyakan status saat halaman ditutup.
  @override
  void dispose() {
    _pendengar.dispose();
    _presenter.tutup();
    super.dispose();
  }

  /// Menyimpan status terbaru, lalu menampilkannya.
  @override
  void tampilkanStatus(Analisis analisis, {required bool gangguan}) =>
      setState(() {
        _analisis = analisis;
        _gangguan = gangguan;
      });

  /// Menampilkan keterangan bahwa analisis sudah tidak ada.
  @override
  void tampilkanTidakDitemukan() => setState(() => _tidakDitemukan = true);

  /// Mengganti halaman ini dengan Detail Analisis.
  void _lihatHasil() => Navigator.pushReplacementNamed(
    context,
    Rute.detailAnalisis,
    arguments: _presenter.analisis,
  );

  /// Mengganti halaman ini dengan Unggah Dataset yang namanya sudah terisi.
  void _unggahUlang() => Navigator.pushReplacementNamed(
    context,
    Rute.unggah,
    arguments: ArgumenUnggah(
      nama: _analisis.nama,
      namaAplikasi: _analisis.namaAplikasi,
    ),
  );

  /// Menyusun kartu analisis, langkah-langkah, dan bagian bawah.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BilahJudul(judul: 'Status Proses'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(_tepi, 8, _tepi, 32),
          children: _tidakDitemukan
              ? [
                  PesanKeadaan(
                    ikon: Icons.search_off,
                    judul: 'Analisis tidak ditemukan',
                    penjelasan: 'Analisis ini mungkin sudah dihapus.',
                    teksTombol: 'Kembali',
                    saatDitekan: () => Navigator.maybePop(context),
                  ),
                ]
              : _isi(context),
        ),
      ),
    );
  }

  /// Isi halaman jika analisisnya ada.
  List<Widget> _isi(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final status = _analisis.status;
    final (langkahKedua, judulKedua, keteranganKedua) = switch (status) {
      // Menunggu juga ditandai berjalan, karena antrean adalah bagian dari
      // proses, dan putarannya menunjukkan halaman ini masih hidup.
      Menunggu() => (_Langkah.berjalan, 'Menunggu giliran', null),
      Diproses() => (
        _Langkah.berjalan,
        'Menganalisis sentimen dan topik',
        null,
      ),
      Selesai() => (_Langkah.selesai, 'Menganalisis sentimen dan topik', null),
      Gagal(:final alasan) => (_Langkah.gagal, 'Analisis gagal', alasan),
    };

    return [
      KartuPutih(
        isi: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_analisis.nama, style: teks.titleMedium),
            const SizedBox(height: 4),
            Text(
              '${_analisis.namaAplikasi} • '
              '${formatTanggal(_analisis.dibuatPada)}',
              style: teks.bodySmall?.copyWith(color: Warna.teksIsi),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                LabelStatus(status),
                if (widget.layanan is PunyaDataContoh)
                  const LabelKecil(teks: 'Data contoh'),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 28),
      _BarisLangkah(
        keadaan: _Langkah.selesai,
        judul: 'File diterima',
        keterangan: switch (_analisis.berkas) {
          final berkas? => kalimatBerkas(berkas).join(' '),
          null => null,
        },
      ),
      _BarisLangkah(
        keadaan: langkahKedua,
        judul: judulKedua,
        keterangan: keteranganKedua,
      ),
      _BarisLangkah(
        keadaan: status is Selesai ? _Langkah.selesai : _Langkah.menunggu,
        judul: 'Selesai',
        terakhir: true,
      ),
      if (_gangguan) ...[
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.cloud_off_outlined, color: Warna.teksIsi),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Status belum dapat diperbarui.',
                style: teks.bodySmall?.copyWith(color: Warna.teksIsi),
              ),
            ),
          ],
        ),
      ],
      const SizedBox(height: 28),
      switch (status) {
        Selesai() => TombolUtama(teks: 'Lihat Hasil', saatDitekan: _lihatHasil),
        Gagal() => TombolUtama(teks: 'Unggah Ulang', saatDitekan: _unggahUlang),
        Menunggu() || Diproses() => Text(
          'Anda boleh menutup halaman ini. Analisis tetap berjalan.',
          textAlign: TextAlign.center,
          style: teks.bodyMedium?.copyWith(color: Warna.teksIsi),
        ),
      },
    ];
  }
}

/// Satu langkah: tanda di kiri, judul dan keterangan di kanan, dan garis
/// penghubung ke langkah berikutnya.
class _BarisLangkah extends StatelessWidget {
  /// Membuat baris langkah.
  const _BarisLangkah({
    required this.keadaan,
    required this.judul,
    this.keterangan,
    this.terakhir = false,
  });

  /// Keadaan langkah ini.
  final _Langkah keadaan;

  /// Nama langkah.
  final String judul;

  /// Penjelasan di bawah nama langkah, jika ada.
  final String? keterangan;

  /// Apakah ini langkah terakhir, yang tidak punya garis ke bawah.
  final bool terakhir;

  /// Ukuran tanda di kiri.
  static const _ukuranTanda = 28.0;

  /// Menyusun tanda, garis, dan tulisan.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final tanda = switch (keadaan) {
      _Langkah.selesai => const Icon(
        Icons.check_circle,
        color: Warna.positif,
        size: _ukuranTanda,
      ),
      _Langkah.gagal => const Icon(
        Icons.cancel,
        color: Warna.kesalahan,
        size: _ukuranTanda,
      ),
      _Langkah.menunggu => const Icon(
        Icons.radio_button_unchecked,
        color: Warna.netral,
        size: _ukuranTanda,
      ),
      _Langkah.berjalan => const Padding(
        padding: EdgeInsets.all(4),
        child: SizedBox.square(
          dimension: _ukuranTanda - 8,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            semanticsLabel: 'Sedang berjalan',
          ),
        ),
      ),
    };
    // IntrinsicHeight membuat garis penghubung setinggi tulisan di
    // kanannya, berapa pun panjang keterangannya.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              tanda,
              if (!terakhir)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: Warna.garisTepi,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 3, bottom: terakhir ? 0 : 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: teks.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: keadaan == _Langkah.menunggu
                          ? Warna.teksIsi
                          : Warna.teksJudul,
                    ),
                  ),
                  if (keterangan case final isi?) ...[
                    const SizedBox(height: 4),
                    Text(
                      isi,
                      style: teks.bodySmall?.copyWith(
                        color: keadaan == _Langkah.gagal
                            ? Warna.kesalahan
                            : Warna.teksIsi,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
