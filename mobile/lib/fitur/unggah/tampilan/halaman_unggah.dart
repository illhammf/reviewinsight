// Halaman Unggah Dataset: nama analisis, nama aplikasi, dan file CSV
// (PRD 6.3 dan 7.2). Desainnya tidak ada, jadi mengikuti gaya halaman lain.

import 'package:flutter/material.dart';

import '../../../aplikasi/rute.dart';
import '../../../aplikasi/tema/warna.dart';
import '../../../inti/bilah_judul.dart';
import '../../../inti/format.dart';
import '../../../inti/kolom_isian.dart';
import '../../../inti/kotak_keterangan.dart';
import '../../../inti/tombol_utama.dart';
import '../../analisis/model/analisis.dart';
import '../../analisis/model/berkas_csv.dart';
import '../../analisis/model/layanan_analisis.dart';
import '../model/pemeriksa_berkas.dart';
import '../model/pemilih_berkas.dart';
import '../presenter/presenter_unggah.dart';
import 'kontrak_unggah.dart';

/// Isian awal Unggah Dataset, dipakai tombol Unggah Ulang di Status Proses.
class ArgumenUnggah {
  /// Membuat isian awal.
  const ArgumenUnggah({required this.nama, required this.namaAplikasi});

  /// Nama analisis yang diisikan.
  final String nama;

  /// Nama aplikasi yang diisikan.
  final String namaAplikasi;
}

/// Halaman untuk mengirim file ulasan yang akan dianalisis.
class HalamanUnggah extends StatefulWidget {
  /// Membuat halaman Unggah Dataset.
  ///
  /// [periksa] dapat diganti pengujian agar pemeriksaan tidak memakai
  /// isolate. [isianAwal] diisi jika halaman dibuka dari Unggah Ulang.
  const HalamanUnggah({
    required this.layanan,
    required this.pemilih,
    this.periksa = periksaDiLatar,
    this.isianAwal,
    super.key,
  });

  /// Tujuan pengiriman file.
  final LayananAnalisis layanan;

  /// Pembuka pemilih file.
  final PemilihBerkas pemilih;

  /// Pemeriksa file sebelum dikirim.
  final Future<HasilPemeriksaan> Function(BerkasCsv berkas) periksa;

  /// Nama yang sudah terisi saat halaman dibuka.
  final ArgumenUnggah? isianAwal;

  /// Membuat penyimpan keadaan halaman.
  @override
  State<HalamanUnggah> createState() => _HalamanUnggahState();
}

/// Menyimpan isian dan menjalankan perintah [PresenterUnggah].
class _HalamanUnggahState extends State<HalamanUnggah>
    implements TampilanUnggah {
  /// Jarak kiri dan kanan isi.
  static const _tepi = 24.0;

  late final _presenter = PresenterUnggah(
    tampilan: this,
    layanan: widget.layanan,
    pemilih: widget.pemilih,
    periksa: widget.periksa,
  );

  late final _nama = TextEditingController(text: widget.isianAwal?.nama);
  late final _namaAplikasi = TextEditingController(
    text: widget.isianAwal?.namaAplikasi,
  );

  // null berarti belum ada file yang dipilih.
  KeadaanBerkas? _berkas;
  Map<KolomUnggah, String> _kesalahan = const {};
  bool _mengirim = false;
  final _kunci = {for (final kolom in KolomUnggah.values) kolom: GlobalKey()};

  /// Melepas presenter dan isian ketika halaman ditutup.
  @override
  void dispose() {
    _presenter.tutup();
    _nama.dispose();
    _namaAplikasi.dispose();
    super.dispose();
  }

  /// Menampilkan keadaan file yang baru.
  @override
  void tampilkanBerkas(KeadaanBerkas keadaan) =>
      setState(() => _berkas = keadaan);

  /// Menampilkan pesan di bawah kolom yang salah, lalu menggulir ke kolom
  /// salah yang paling atas agar terlihat di layar kecil.
  @override
  void tampilkanKesalahan(Map<KolomUnggah, String> kesalahan) {
    setState(() => _kesalahan = kesalahan);
    for (final kolom in KolomUnggah.values) {
      final letak = _kunci[kolom]!.currentContext;
      if (!kesalahan.containsKey(kolom) || letak == null) continue;
      Scrollable.ensureVisible(
        letak,
        duration: const Duration(milliseconds: 250),
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
      return;
    }
  }

  /// Mengganti tulisan tombol dengan putaran, atau sebaliknya.
  @override
  void tampilkanMengirim(bool mengirim) => setState(() => _mengirim = mengirim);

  /// Menampilkan pesan, menggantikan pesan sebelumnya jika masih ada.
  @override
  void tampilkanPesan(String pesan) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(pesan)));

  /// Mengganti halaman ini dengan Status Proses.
  ///
  /// Halaman diganti, bukan ditumpuk, agar tombol kembali dari Status Proses
  /// tidak membuka formulir yang sudah terkirim.
  @override
  void bukaStatusProses(Analisis analisis) {
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    Navigator.pushReplacementNamed(
      context,
      Rute.detailAnalisis,
      arguments: analisis,
    );
  }

  /// Menghapus pesan pada [kolom] karena isinya sedang diperbaiki.
  void _hapusKesalahan(KolomUnggah kolom) {
    if (!_kesalahan.containsKey(kolom)) return;
    setState(() => _kesalahan = {..._kesalahan}..remove(kolom));
  }

  /// Mengirim isian ke presenter.
  void _kirim() {
    FocusScope.of(context).unfocus();
    _presenter.kirim(nama: _nama.text, namaAplikasi: _namaAplikasi.text);
  }

  /// Menyusun keterangan, kedua kolom nama, kotak file, dan tombol kirim.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Scaffold(
      appBar: const BilahJudul(judul: 'Unggah Dataset'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(_tepi, 8, _tepi, 32),
          children: [
            if (widget.layanan is PunyaDataContoh) ...[
              const KotakKeterangan(
                ikon: Icons.science_outlined,
                teks:
                    'Data contoh: file tidak dikirim ke server, dan hasilnya '
                    'dibuat dengan aturan sederhana, bukan AI.',
              ),
              const SizedBox(height: 24),
            ],
            KolomIsian(
              key: _kunci[KolomUnggah.nama],
              label: 'Nama analisis',
              ikon: Icons.edit_note,
              pengendali: _nama,
              petunjukIsiOtomatis: const [],
              hurufBesar: TextCapitalization.sentences,
              kesalahan: _kesalahan[KolomUnggah.nama],
              saatBerubah: () => _hapusKesalahan(KolomUnggah.nama),
            ),
            const SizedBox(height: 18),
            KolomIsian(
              key: _kunci[KolomUnggah.namaAplikasi],
              label: 'Nama aplikasi',
              ikon: Icons.apps,
              pengendali: _namaAplikasi,
              petunjukIsiOtomatis: const [],
              hurufBesar: TextCapitalization.words,
              kesalahan: _kesalahan[KolomUnggah.namaAplikasi],
              saatBerubah: () => _hapusKesalahan(KolomUnggah.namaAplikasi),
            ),
            const SizedBox(height: 24),
            Text('File CSV', style: teks.titleSmall),
            const SizedBox(height: 10),
            KeyedSubtree(
              key: _kunci[KolomUnggah.berkas],
              child: _KotakBerkas(
                keadaan: _berkas,
                kesalahan: _kesalahan[KolomUnggah.berkas],
                saatDipilih: _mengirim ? null : _presenter.pilihBerkas,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Kolom lain, termasuk nama penulis, diabaikan dan tidak '
              'disimpan.',
              style: teks.bodySmall?.copyWith(color: Warna.teksIsi),
            ),
            const SizedBox(height: 28),
            TombolUtama(
              teks: 'Mulai Analisis',
              sedangMemproses: _mengirim,
              saatDitekan: _kirim,
            ),
          ],
        ),
      ),
    );
  }
}

/// Kotak file: ajakan memilih file, atau keterangan file yang dipilih.
class _KotakBerkas extends StatelessWidget {
  /// Membuat kotak untuk [keadaan].
  const _KotakBerkas({
    required this.keadaan,
    required this.kesalahan,
    required this.saatDipilih,
  });

  /// Keadaan file, atau `null` jika belum dipilih.
  final KeadaanBerkas? keadaan;

  /// Pesan kesalahan di bawah kotak, jika ada.
  final String? kesalahan;

  /// Membuka pemilih file. `null` selama file dikirim.
  final VoidCallback? saatDipilih;

  /// Menyusun kotak bergaris tepi dan pesan kesalahannya.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final salah = kesalahan != null || keadaan is BerkasSalah;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: salah ? Warna.kesalahan : Warna.indikatorPasif,
              width: 1.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: switch (keadaan) {
            null => _ajakan(context),
            final KeadaanBerkas ada => Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 6, 14),
              child: _keterangan(context, ada),
            ),
          },
        ),
        if (kesalahan case final pesan?)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              pesan,
              style: teks.bodySmall?.copyWith(color: Warna.kesalahan),
            ),
          ),
      ],
    );
  }

  /// Isi kotak sebelum file dipilih: tombol besar dan aturan formatnya.
  Widget _ajakan(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final keterangan = teks.bodySmall?.copyWith(color: Warna.teksIsi);
    return InkWell(
      onTap: saatDipilih,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          children: [
            const Icon(Icons.upload_file, size: 36, color: Warna.utama),
            const SizedBox(height: 8),
            Text(
              'Pilih file CSV',
              style: teks.titleSmall?.copyWith(color: Warna.utama),
            ),
            const SizedBox(height: 10),
            for (final aturan in [
              'Kolom wajib: ulasan',
              'Opsional: rating (1–5), tanggal (YYYY-MM-DD)',
              'UTF-8, maksimal 5 MB dan 5.000 baris',
            ])
              Text(aturan, textAlign: TextAlign.center, style: keterangan),
          ],
        ),
      ),
    );
  }

  /// Isi kotak setelah file dipilih: nama file, keterangannya, dan tombol
  /// Ganti.
  Widget _keterangan(BuildContext context, KeadaanBerkas keadaan) {
    final teks = Theme.of(context).textTheme;
    final keterangan = teks.bodySmall?.copyWith(color: Warna.teksIsi);
    final (ikon, warnaIkon) = switch (keadaan) {
      BerkasSalah() => (Icons.error_outline, Warna.kesalahan),
      _ => (Icons.description_outlined, Warna.utama),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(ikon, color: warnaIkon),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                keadaan.nama,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: teks.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              ...switch (keadaan) {
                BerkasDiperiksa() => [
                  Text('Memeriksa file...', style: keterangan),
                ],
                BerkasSiap(:final ukuran, :final jumlahBaris, :final kolom) => [
                  Text(
                    '${formatUkuran(ukuran)} • '
                    '${formatAngka(jumlahBaris)} baris',
                    style: keterangan,
                  ),
                  Text('Kolom: ${kolom.join(', ')}', style: keterangan),
                ],
                BerkasSalah(:final alasan, :final petunjuk) => [
                  Text(
                    alasan,
                    style: teks.bodySmall?.copyWith(color: Warna.kesalahan),
                  ),
                  if (petunjuk != null && petunjuk.isNotEmpty)
                    Text(petunjuk, style: keterangan),
                ],
              },
            ],
          ),
        ),
        TextButton(onPressed: saatDipilih, child: const Text('Ganti')),
      ],
    );
  }
}
