// Susunan yang sama pada semua halaman akun.

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';

/// Halaman yang dapat digulir dengan jarak tepi sesuai desain.
class KerangkaAkun extends StatelessWidget {
  /// Membuat halaman berisi [isi] dari atas ke bawah.
  const KerangkaAkun({
    required this.isi,
    this.adaTombolKembali = true,
    super.key,
  });

  /// Bagian-bagian halaman.
  final List<Widget> isi;

  /// Apakah panah kembali ditampilkan di kiri atas.
  final bool adaTombolKembali;

  /// Menyusun panah kembali dan isi halaman.
  ///
  /// Panah berada di luar bagian yang digulir agar selalu terlihat.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (adaTombolKembali)
              Padding(
                padding: const EdgeInsets.only(left: 14, top: 5),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    tooltip: 'Kembali',
                    color: Warna.teksJudul,
                    icon: const Icon(Icons.arrow_back),
                  ),
                ),
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(25, 0, 25, 24),
                // Kolom yang dikelompokkan dapat diisi sekaligus oleh pengelola
                // kata sandi. Tawaran menyimpan hanya muncul setelah berhasil,
                // jadi dibatalkan jika halaman ditutup begitu saja.
                child: AutofillGroup(
                  onDisposeAction: AutofillContextAction.cancel,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: isi,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Judul halaman dan penjelasan di bawahnya, rata tengah.
class KepalaAkun extends StatelessWidget {
  /// Membuat kepala halaman berisi [judul] dan [penjelasan].
  const KepalaAkun({required this.judul, required this.penjelasan, super.key});

  /// Judul halaman.
  final String judul;

  /// Penjelasan singkat.
  final String penjelasan;

  /// Menyusun judul dan penjelasan.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    // Jarak atas dikurangi di layar pendek agar formulir cepat terlihat.
    final pendek = MediaQuery.sizeOf(context).height < 700;
    return Padding(
      padding: EdgeInsets.only(top: pendek ? 12 : 52, bottom: 32),
      child: Column(
        children: [
          Text(judul, textAlign: TextAlign.center, style: teks.headlineLarge),
          const SizedBox(height: 13),
          Text(
            penjelasan,
            textAlign: TextAlign.center,
            style: teks.bodyLarge?.copyWith(color: Warna.teksIsi),
          ),
        ],
      ),
    );
  }
}

/// Tulisan yang dapat ditekan, misalnya "Lupa kata sandi?".
class TautanAkun extends StatelessWidget {
  /// Membuat tautan berisi [teks]. Tidak bisa ditekan jika [saatDitekan] null.
  const TautanAkun({
    required this.teks,
    required this.saatDitekan,
    this.tebal = FontWeight.w700,
    super.key,
  });

  /// Tulisan tautan.
  final String teks;

  /// Aksi ketika ditekan.
  final VoidCallback? saatDitekan;

  /// Ketebalan huruf.
  final FontWeight tebal;

  /// Membuat tombol teks setinggi 48 agar mudah disentuh.
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: saatDitekan,
    style: TextButton.styleFrom(
      foregroundColor: Warna.utamaTua,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      minimumSize: const Size(48, 48),
      textStyle: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(fontWeight: tebal),
    ),
    child: Text(teks, textAlign: TextAlign.center),
  );
}

/// Kalimat ajakan pindah halaman, misalnya "Belum punya akun? Daftar".
class AjakanPindah extends StatelessWidget {
  /// Membuat ajakan berisi [tanya] yang diikuti tautan [tautan].
  const AjakanPindah({
    required this.tanya,
    required this.tautan,
    required this.saatDitekan,
    super.key,
  });

  /// Kalimat sebelum tautan.
  final String tanya;

  /// Tulisan yang dapat ditekan.
  final String tautan;

  /// Aksi ketika tautan ditekan.
  final VoidCallback? saatDitekan;

  /// Menyusun kalimat dan tautan; turun baris jika tidak muat.
  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(tanya, style: const TextStyle(color: Warna.teksIsi)),
      TautanAkun(teks: tautan, saatDitekan: saatDitekan),
    ],
  );
}
