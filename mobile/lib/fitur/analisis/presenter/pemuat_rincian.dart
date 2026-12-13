// Cara memuat satu data rincian, dipakai Detail Analisis dan Detail Topik.

import 'dart:developer';

import '../model/layanan_analisis.dart';
import '../tampilan/kontrak_analisis.dart';

/// Dasar bagi presenter yang memuat satu data dari layanan.
///
/// [T] adalah jenis data yang dimuat, dan [V] adalah halaman yang diperintah.
/// Langkah memuat, gagal, dan tidak ditemukan ditulis sekali di sini.
abstract class PemuatRincian<T, V extends TampilanMuatRincian> {
  /// Membuat pemuat untuk [tampilan] dan [layanan].
  PemuatRincian({required this.tampilan, required this.layanan});

  /// Halaman yang diperintah.
  final V tampilan;

  /// Sumber data.
  final LayananAnalisis layanan;

  int _permintaanTerakhir = 0;
  bool _ditutup = false;

  /// Apakah label "Data contoh" perlu ditampilkan.
  bool get dataContoh => layanan is PunyaDataContoh;

  /// Menandai halaman sudah ditutup agar tidak diperintah lagi.
  void tutup() => _ditutup = true;

  /// Meminta data dari layanan. Diisi oleh setiap presenter.
  Future<T> ambil();

  /// Menyerahkan [data] kepada tampilan. Diisi oleh setiap presenter.
  void tampilkan(T data);

  /// Memuat data, lalu menampilkan hasilnya atau keadaan yang sesuai.
  ///
  /// Hanya jawaban permintaan terakhir yang dipakai, misalnya jika Coba lagi
  /// ditekan dua kali.
  Future<void> muat() async {
    final nomor = ++_permintaanTerakhir;
    tampilan.tampilkanMemuat();

    final T data;
    try {
      data = await ambil();
    } on Exception catch (gangguan) {
      if (_basi(nomor)) return;
      // Data yang sudah dihapus dibedakan dari gangguan internet, karena
      // mencoba lagi tidak akan berhasil.
      if (gangguan is GagalAnalisis &&
          gangguan.jenis == JenisGagalAnalisis.tidakDitemukan) {
        return tampilan.tampilkanTidakDitemukan();
      }
      log('Gagal memuat rincian: ${gangguan.runtimeType}');
      return tampilan.tampilkanGagal();
    }
    if (!_basi(nomor)) tampilkan(data);
  }

  /// Apakah jawaban untuk permintaan [nomor] tidak perlu dipakai lagi.
  bool _basi(int nomor) => _ditutup || nomor != _permintaanTerakhir;
}
