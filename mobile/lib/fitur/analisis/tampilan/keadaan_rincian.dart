// Keadaan memuat, gagal, dan tidak ditemukan untuk halaman rincian.

import 'package:flutter/material.dart';

import '../../../inti/pesan_keadaan.dart';
import 'kontrak_analisis.dart';

/// Keadaan halaman yang memuat satu data rincian.
enum KeadaanRincian {
  /// Data sedang diminta.
  memuat,

  /// Data tidak dapat dimuat, misalnya karena internet putus.
  gagal,

  /// Datanya sudah tidak ada, misalnya karena dihapus.
  tidakDitemukan,

  /// Data siap ditampilkan.
  adaData,
}

/// Menjalankan perintah [TampilanMuatRincian] untuk sebuah halaman.
///
/// Dipakai Detail Analisis dan Detail Topik agar kalimat dan tombolnya sama.
mixin PenampilRincian<T extends StatefulWidget> on State<T>
    implements TampilanMuatRincian {
  KeadaanRincian _keadaan = KeadaanRincian.memuat;

  /// Keadaan yang sedang ditampilkan.
  KeadaanRincian get keadaan => _keadaan;

  /// Menjalankan [simpan], lalu menampilkan datanya.
  void tampilkanData(VoidCallback simpan) => setState(() {
    simpan();
    _keadaan = KeadaanRincian.adaData;
  });

  /// Beralih ke keadaan memuat.
  @override
  void tampilkanMemuat() => setState(() => _keadaan = KeadaanRincian.memuat);

  /// Beralih ke keadaan gagal.
  @override
  void tampilkanGagal() => setState(() => _keadaan = KeadaanRincian.gagal);

  /// Beralih ke keadaan tidak ditemukan.
  @override
  void tampilkanTidakDitemukan() =>
      setState(() => _keadaan = KeadaanRincian.tidakDitemukan);

  /// Isi halaman sesuai keadaan. [adaData] dipanggil jika datanya siap.
  ///
  /// [judulTidakDitemukan] dibedakan per halaman, misalnya "Analisis tidak
  /// ditemukan" atau "Topik tidak ditemukan".
  Widget susunKeadaanRincian({
    required VoidCallback saatCobaLagi,
    required String judulTidakDitemukan,
    required String penjelasanTidakDitemukan,
    required Widget Function() adaData,
  }) => switch (_keadaan) {
    KeadaanRincian.memuat => const Padding(
      padding: EdgeInsets.symmetric(vertical: 80),
      child: Center(
        child: CircularProgressIndicator(semanticsLabel: 'Sedang memuat'),
      ),
    ),
    KeadaanRincian.gagal => PesanKeadaan(
      ikon: Icons.cloud_off_outlined,
      judul: 'Data tidak dapat dimuat',
      penjelasan: 'Periksa internet Anda, lalu coba lagi.',
      teksTombol: 'Coba lagi',
      saatDitekan: saatCobaLagi,
    ),
    // Mencoba lagi tidak akan berhasil, jadi tombolnya mengajak kembali.
    KeadaanRincian.tidakDitemukan => PesanKeadaan(
      ikon: Icons.search_off,
      judul: judulTidakDitemukan,
      penjelasan: penjelasanTidakDitemukan,
      teksTombol: 'Kembali',
      saatDitekan: () => Navigator.maybePop(context),
    ),
    KeadaanRincian.adaData => adaData(),
  };
}
