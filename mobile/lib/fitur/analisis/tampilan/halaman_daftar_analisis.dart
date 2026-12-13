// Halaman Daftar Analisis, mengikuti gambar 08 di docs/design/.

import 'package:flutter/material.dart';

import '../../../aplikasi/rute.dart';
import '../../../aplikasi/tema/warna.dart';
import '../../../inti/pesan_keadaan.dart';
import '../../../inti/tombol_utama.dart';
import '../model/analisis.dart';
import '../model/layanan_analisis.dart';
import '../presenter/presenter_daftar_analisis.dart';
import 'kartu_analisis.dart';
import 'keadaan_muat.dart';
import 'kontrak_analisis.dart';

/// Semua analisis milik pengguna, beserta pencarian dan hapus.
class HalamanDaftarAnalisis extends StatefulWidget {
  /// Membuat halaman Daftar Analisis.
  const HalamanDaftarAnalisis({
    required this.layanan,
    required this.aktif,
    super.key,
  });

  /// Sumber data analisis.
  final LayananAnalisis layanan;

  /// Apakah tab ini yang sedang dibuka.
  final bool aktif;

  /// Membuat penyimpan keadaan halaman.
  @override
  State<HalamanDaftarAnalisis> createState() => _HalamanDaftarAnalisisState();
}

/// Menyimpan data yang tampil dan menjalankan [PresenterDaftarAnalisis].
class _HalamanDaftarAnalisisState extends State<HalamanDaftarAnalisis>
    with PenampilKeadaan
    implements TampilanDaftarAnalisis {
  // Di bawah tinggi ini, tombol ikut digulir agar daftar tetap terlihat.
  static const _tinggiTombolTetap = 420.0;

  final _kataCari = TextEditingController();
  List<Analisis> _daftar = const [];
  Set<int> _sedangDihapus = const {};

  late final _presenter = PresenterDaftarAnalisis(
    tampilan: this,
    layanan: widget.layanan,
  );

  /// Memuat data saat tab pertama kali dibuka.
  @override
  void initState() {
    super.initState();
    _presenter.muat();
  }

  /// Memuat ulang setiap kali pengguna kembali ke tab ini.
  @override
  void didUpdateWidget(HalamanDaftarAnalisis lama) {
    super.didUpdateWidget(lama);
    if (widget.aktif && !lama.aktif) _presenter.muat();
  }

  /// Melepas presenter dan kolom cari ketika halaman ditutup.
  @override
  void dispose() {
    _presenter.tutup();
    _kataCari.dispose();
    super.dispose();
  }

  /// Menampilkan kartu setiap analisis.
  @override
  void tampilkanDaftar(
    List<Analisis> daftar, {
    required Set<int> sedangDihapus,
  }) => tampilkanData(() {
    _daftar = daftar;
    _sedangDihapus = sedangDihapus;
  });

  /// Mengosongkan daftar. Kolom cari tetap tampil agar katanya bisa diganti.
  @override
  void tampilkanTidakCocok() => tampilkanData(() => _daftar = const []);

  /// Menanyakan kepastian lewat kotak dialog.
  ///
  /// Menutup dialog tanpa memilih dianggap batal.
  @override
  Future<bool> konfirmasiHapus(Analisis analisis) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Hapus ${analisis.nama}?'),
          titleTextStyle: Theme.of(context).textTheme.titleMedium,
          content: const Text(
            'Hasil analisis dan ulasannya akan dihapus permanen.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: Warna.kesalahan),
              child: const Text('Hapus'),
            ),
          ],
        ),
      ) ??
      false;

  /// Menyusun judul, kolom cari, daftar, dan tombol Analisis Baru.
  @override
  Widget build(BuildContext context) {
    final adaData = keadaan == KeadaanMuat.adaData;
    final tombol = TombolUtama(
      teks: 'Analisis Baru',
      saatDitekan: bukaAnalisisBaru,
    );

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, batas) {
          final tombolTetap = batas.maxHeight >= _tinggiTombolTetap;
          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _presenter.muat,
                  child: ListView(
                    // Dapat ditarik walaupun isinya lebih pendek dari layar.
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(23, 19, 23, 20),
                    children: [
                      Text(
                        'Daftar Analisis',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 33),
                      if (adaData) ...[
                        _KolomCari(
                          pengendali: _kataCari,
                          saatBerubah: _presenter.cari,
                        ),
                        const SizedBox(height: 26),
                      ],
                      susunKeadaan(
                        saatCobaLagi: _presenter.muat,
                        adaData: _susunDaftar,
                      ),
                      if (adaData && !tombolTetap) tombol,
                    ],
                  ),
                ),
              ),
              if (adaData && tombolTetap)
                Padding(
                  padding: const EdgeInsets.fromLTRB(23, 8, 23, 12),
                  child: tombol,
                ),
            ],
          );
        },
      ),
    );
  }

  /// Menyusun kartu, atau keterangan jika pencarian tidak menemukan apa pun.
  Widget _susunDaftar() {
    if (_daftar.isEmpty) {
      return const PesanKeadaan(
        ikon: Icons.search_off,
        judul: 'Tidak ada analisis yang cocok',
        penjelasan: 'Coba kata lain, atau hapus pencarian.',
      );
    }
    return Column(
      children: [
        for (final analisis in _daftar)
          Padding(
            key: ValueKey(analisis.id),
            padding: const EdgeInsets.only(bottom: 20),
            child: KartuAnalisis(
              analisis: analisis,
              sedangDihapus: _sedangDihapus.contains(analisis.id),
              saatDibuka: () => Navigator.pushNamed(
                context,
                Rute.detailAnalisis,
                arguments: analisis,
              ),
              saatDihapus: () => _presenter.hapus(analisis),
            ),
          ),
      ],
    );
  }
}

/// Kolom pencarian berbentuk kapsul.
class _KolomCari extends StatelessWidget {
  /// Membuat kolom yang isinya dipegang [pengendali].
  const _KolomCari({required this.pengendali, required this.saatBerubah});

  /// Pemegang kata yang dicari.
  final TextEditingController pengendali;

  /// Dijalankan setiap kata berubah.
  final ValueChanged<String> saatBerubah;

  /// Membuat garis tepi berwarna [warna].
  OutlineInputBorder _tepi(Color warna) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(26),
    borderSide: BorderSide(color: warna, width: 1.5),
  );

  /// Menyusun ikon cari, kolom, dan tombol hapus kata.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme.bodyMedium;
    return TextField(
      controller: pengendali,
      style: teks,
      onChanged: saatBerubah,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Cari analisis...',
        hintStyle: teks?.copyWith(color: Warna.teksIsi),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        prefixIcon: const Icon(Icons.search, size: 26, color: Warna.teksIsi),
        prefixIconConstraints: const BoxConstraints(minWidth: 50),
        // Hanya tombol ini yang disusun ulang setiap kata berubah.
        suffixIcon: ValueListenableBuilder(
          valueListenable: pengendali,
          builder: (_, isi, _) => isi.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  onPressed: () {
                    pengendali.clear();
                    saatBerubah('');
                  },
                  tooltip: 'Hapus pencarian',
                  color: Warna.teksIsi,
                  icon: const Icon(Icons.close),
                ),
        ),
        enabledBorder: _tepi(Warna.garisTepi),
        focusedBorder: _tepi(Warna.utama),
      ),
    );
  }
}
