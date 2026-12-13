// Halaman utama setelah masuk: menu bawah beserta keempat tabnya.

import 'package:flutter/material.dart';

import '../fitur/akun/model/layanan_akun.dart';
import '../fitur/akun/model/pengguna.dart';
import '../fitur/analisis/model/layanan_analisis.dart';
import '../fitur/analisis/tampilan/halaman_daftar_analisis.dart';
import '../fitur/beranda/tampilan/halaman_beranda.dart';
import '../fitur/profil/tampilan/halaman_profil.dart';
import '../inti/halaman_sementara.dart';
import 'tema/warna.dart';

/// Tab pada menu bawah, berurutan dari kiri ke kanan.
enum _Tab {
  /// Ringkasan analisis terbaru.
  beranda('Beranda', Icons.home_outlined, Icons.home),

  /// Daftar semua analisis.
  analisis('Analisis', Icons.insert_chart_outlined, Icons.insert_chart),

  /// Topik keluhan dari analisis terbaru.
  topik('Topik', Icons.category_outlined, Icons.category),

  /// Data akun dan tombol Keluar.
  profil('Profil', Icons.person_outline, Icons.person);

  /// Menentukan tulisan dan ikon sebuah tab.
  const _Tab(this.label, this.ikon, this.ikonAktif);

  /// Tulisan di bawah ikon.
  final String label;

  /// Ikon saat tab tidak dibuka.
  final IconData ikon;

  /// Ikon saat tab dibuka.
  final IconData ikonAktif;
}

/// Menampung keempat tab dan mengatur perpindahannya.
class KerangkaUtama extends StatefulWidget {
  /// Membuat halaman utama untuk [pengguna].
  const KerangkaUtama({
    required this.pengguna,
    required this.layananAkun,
    required this.layananAnalisis,
    super.key,
  });

  /// Pengguna yang sedang masuk.
  final Pengguna pengguna;

  /// Layanan untuk keluar dari akun.
  final LayananAkun layananAkun;

  /// Sumber data analisis.
  final LayananAnalisis layananAnalisis;

  /// Membuat penyimpan tab yang sedang dibuka.
  @override
  State<KerangkaUtama> createState() => _KerangkaUtamaState();
}

/// Menyimpan tab yang sedang dibuka.
class _KerangkaUtamaState extends State<KerangkaUtama> {
  _Tab _aktif = _Tab.beranda;

  /// Tab yang pernah dibuka. Tab lain belum dibuat agar tidak memuat data yang
  /// mungkin tidak dilihat.
  final _pernahDibuka = {_Tab.beranda};

  /// Membuka [tab] dan menutup keyboard milik tab sebelumnya.
  void _buka(_Tab tab) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _aktif = tab;
      _pernahDibuka.add(tab);
    });
  }

  /// Membuat halaman untuk [tab].
  Widget _halaman(_Tab tab) => switch (tab) {
    _Tab.beranda => HalamanBeranda(
      pengguna: widget.pengguna,
      layanan: widget.layananAnalisis,
      aktif: _aktif == tab,
      bukaDaftarAnalisis: () => _buka(_Tab.analisis),
    ),
    _Tab.analisis => HalamanDaftarAnalisis(
      layanan: widget.layananAnalisis,
      aktif: _aktif == tab,
    ),
    _Tab.topik => const HalamanSementara(
      judul: 'Topik Keluhan',
      keterangan: 'Topik dari analisis terbaru dibuat pada tahap berikutnya.',
      adaTombolKembali: false,
    ),
    _Tab.profil => HalamanProfil(
      pengguna: widget.pengguna,
      layanan: widget.layananAkun,
    ),
  };

  /// Menyusun tab dan menu bawah.
  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Tombol kembali di HP membuka Beranda dulu, baru menutup aplikasi.
      canPop: _aktif == _Tab.beranda,
      onPopInvokedWithResult: (sudahKeluar, _) {
        if (!sudahKeluar) _buka(_Tab.beranda);
      },
      child: Scaffold(
        // IndexedStack menyimpan tab yang tidak terlihat, sehingga pencarian
        // dan posisi gulirnya tidak hilang saat berpindah.
        body: IndexedStack(
          index: _aktif.index,
          children: [
            for (final tab in _Tab.values)
              _pernahDibuka.contains(tab)
                  ? _halaman(tab)
                  : const SizedBox.shrink(),
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Warna.garisTepi)),
          ),
          child: NavigationBar(
            selectedIndex: _aktif.index,
            onDestinationSelected: (letak) => _buka(_Tab.values[letak]),
            destinations: [
              for (final tab in _Tab.values)
                NavigationDestination(
                  icon: Icon(tab.ikon),
                  selectedIcon: Icon(tab.ikonAktif),
                  label: tab.label,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
