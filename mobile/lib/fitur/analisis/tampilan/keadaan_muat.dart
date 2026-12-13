// Keadaan memuat, kosong, dan gagal untuk Beranda dan Daftar Analisis.

import 'package:flutter/material.dart';

import '../../../aplikasi/rute.dart';
import '../../../inti/pesan_keadaan.dart';
import 'kontrak_analisis.dart';

/// Keadaan halaman yang memuat analisis.
enum KeadaanMuat {
  /// Data belum pernah didapat.
  memuat,

  /// Pengguna belum punya analisis.
  kosong,

  /// Data tidak dapat dimuat.
  gagal,

  /// Data siap ditampilkan.
  adaData,
}

/// Menjalankan perintah [TampilanMuatAnalisis] untuk sebuah halaman.
///
/// Ditulis sekali di sini agar kalimat dan tombolnya sama di kedua halaman.
mixin PenampilKeadaan<T extends StatefulWidget> on State<T>
    implements TampilanMuatAnalisis {
  KeadaanMuat _keadaan = KeadaanMuat.memuat;

  /// Keadaan yang sedang ditampilkan.
  KeadaanMuat get keadaan => _keadaan;

  /// Menjalankan [simpan], lalu menampilkan datanya.
  void tampilkanData(VoidCallback simpan) => setState(() {
    simpan();
    _keadaan = KeadaanMuat.adaData;
  });

  /// Beralih ke keadaan memuat.
  @override
  void tampilkanMemuat() => setState(() => _keadaan = KeadaanMuat.memuat);

  /// Beralih ke keadaan kosong.
  @override
  void tampilkanKosong() => setState(() => _keadaan = KeadaanMuat.kosong);

  /// Beralih ke keadaan gagal.
  @override
  void tampilkanGagal() => setState(() => _keadaan = KeadaanMuat.gagal);

  /// Menampilkan pesan, menggantikan pesan sebelumnya jika masih ada.
  @override
  void tampilkanPesan(String pesan) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(pesan)));

  /// Membuka halaman untuk membuat analisis baru.
  void bukaAnalisisBaru() => Navigator.pushNamed(context, Rute.unggah);

  /// Isi halaman sesuai keadaan. [adaData] dipanggil jika datanya siap.
  Widget susunKeadaan({
    required VoidCallback saatCobaLagi,
    required Widget Function() adaData,
  }) => switch (_keadaan) {
    KeadaanMuat.memuat => const Padding(
      padding: EdgeInsets.symmetric(vertical: 120),
      child: Center(
        child: CircularProgressIndicator(semanticsLabel: 'Sedang memuat'),
      ),
    ),
    KeadaanMuat.kosong => PesanKeadaan(
      ikon: Icons.insert_chart_outlined,
      judul: 'Belum ada analisis',
      penjelasan:
          'Unggah file ulasan untuk melihat sentimen dan topik keluhannya.',
      teksTombol: 'Analisis Baru',
      saatDitekan: bukaAnalisisBaru,
    ),
    KeadaanMuat.gagal => PesanKeadaan(
      ikon: Icons.cloud_off_outlined,
      judul: 'Data tidak dapat dimuat',
      penjelasan: 'Periksa internet Anda, lalu coba lagi.',
      teksTombol: 'Coba lagi',
      saatDitekan: saatCobaLagi,
    ),
    KeadaanMuat.adaData => adaData(),
  };
}
