// Cara memuat daftar analisis yang dipakai Beranda dan Daftar Analisis.

import 'dart:developer';

import '../model/analisis.dart';
import '../model/layanan_analisis.dart';
import '../tampilan/kontrak_analisis.dart';

/// Dasar bagi presenter yang membutuhkan daftar analisis.
///
/// Disatukan di sini agar keadaan memuat, kosong, dan gagal diputuskan dengan
/// cara yang sama di kedua halaman.
abstract class PemuatAnalisis<T extends TampilanMuatAnalisis> {
  /// Membuat pemuat untuk [tampilan] dan [layanan].
  PemuatAnalisis({required this.tampilan, required this.layanan});

  /// Halaman yang diperintah.
  final T tampilan;

  /// Sumber data analisis.
  final LayananAnalisis layanan;

  List<Analisis>? _data;
  int _permintaanTerakhir = 0;
  bool _ditutup = false;

  /// Data terakhir yang berhasil didapat.
  List<Analisis> get data => _data ?? const [];

  /// Apakah data sudah pernah berhasil didapat.
  bool get sudahDimuat => _data != null;

  /// Apakah halaman sudah ditutup. Diperiksa setiap selesai menunggu.
  bool get ditutup => _ditutup;

  /// Menandai halaman sudah ditutup agar tidak diperintah lagi.
  void tutup() => _ditutup = true;

  /// Memuat daftar dari layanan.
  ///
  /// Putaran dan halaman gagal hanya tampil jika belum ada data. Saat memuat
  /// ulang, data lama tetap terlihat walaupun permintaannya gagal.
  Future<void> muat() async {
    final nomor = ++_permintaanTerakhir;
    if (_data == null) tampilan.tampilkanMemuat();

    final List<Analisis> jawaban;
    try {
      jawaban = await layanan.ambilDaftar();
    } on Exception catch (gangguan) {
      log('Gagal memuat analisis: ${gangguan.runtimeType}');
      if (_basi(nomor)) return;
      _data == null
          ? tampilan.tampilkanGagal()
          : tampilan.tampilkanPesan(
              'Data gagal diperbarui. Yang tampil adalah data terakhir.',
            );
      return;
    }
    if (!_basi(nomor)) perbarui(jawaban);
  }

  /// Memakai [baru] sebagai data terakhir, lalu menyusun ulang tampilan.
  ///
  /// Pemuatan yang belum dijawab diabaikan, karena isinya sudah lebih lama
  /// daripada [baru]. Tanpa ini, analisis yang baru dihapus bisa muncul lagi.
  void perbarui(List<Analisis> baru) {
    _permintaanTerakhir++;
    _data = baru;
    if (!_ditutup) susun();
  }

  /// Memberi perintah kepada tampilan berdasarkan [data].
  void susun();

  /// Apakah jawaban untuk permintaan [nomor] tidak perlu dipakai lagi.
  bool _basi(int nomor) => _ditutup || nomor != _permintaanTerakhir;
}
