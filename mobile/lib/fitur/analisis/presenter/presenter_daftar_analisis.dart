// Logika halaman Daftar Analisis: mencari dan menghapus.

import 'dart:developer';

import '../model/analisis.dart';
import '../model/layanan_analisis.dart';
import '../tampilan/kontrak_analisis.dart';
import 'pemuat_analisis.dart';

/// Mengatur isi Daftar Analisis.
class PresenterDaftarAnalisis extends PemuatAnalisis<TampilanDaftarAnalisis> {
  /// Membuat presenter Daftar Analisis.
  PresenterDaftarAnalisis({required super.tampilan, required super.layanan});

  String _kata = '';
  final _sedangDihapus = <int>{};

  /// Menampilkan analisis yang nama atau nama aplikasinya memuat [kata].
  ///
  /// Dicari dari data yang sudah dimuat, jadi tidak membutuhkan internet.
  void cari(String kata) {
    _kata = kata.trim().toLowerCase();
    susun();
  }

  /// Menghapus [analisis] setelah pengguna memastikannya.
  Future<void> hapus(Analisis analisis) async {
    // add() bernilai false jika analisis ini sudah dalam proses hapus.
    if (!_sedangDihapus.add(analisis.id)) return;
    try {
      if (!await tampilan.konfirmasiHapus(analisis) || ditutup) return;
      susun();
      await _hapusDiLayanan(analisis);
    } finally {
      _sedangDihapus.remove(analisis.id);
    }
  }

  /// Meminta layanan menghapus, lalu menampilkan hasilnya.
  Future<void> _hapusDiLayanan(Analisis analisis) async {
    var pesan = 'Analisis dihapus.';
    var hilang = true;
    try {
      await layanan.hapus(analisis.id);
    } on Exception catch (gangguan) {
      log('Gagal menghapus analisis: ${gangguan.runtimeType}');
      // Analisis bisa saja sudah dihapus lebih dulu dari HP lain.
      hilang =
          gangguan is GagalAnalisis &&
          gangguan.jenis == JenisGagalAnalisis.tidakDitemukan;
      pesan = hilang
          ? 'Analisis ini sudah tidak ada.'
          : 'Analisis gagal dihapus. Coba lagi.';
    }
    if (ditutup) return;
    // Tanda dilepas sebelum tampilan disusun, agar putarannya ikut hilang.
    _sedangDihapus.remove(analisis.id);
    hilang
        ? perbarui([
            for (final lain in data)
              if (lain.id != analisis.id) lain,
          ])
        : susun();
    tampilan.tampilkanPesan(pesan);
  }

  /// Memilih keadaan kosong, tidak cocok, atau daftar.
  @override
  void susun() {
    if (data.isEmpty) return tampilan.tampilkanKosong();

    final cocok = [
      for (final analisis in data)
        if (analisis.nama.toLowerCase().contains(_kata) ||
            analisis.namaAplikasi.toLowerCase().contains(_kata))
          analisis,
    ];
    cocok.isEmpty
        ? tampilan.tampilkanTidakCocok()
        : tampilan.tampilkanDaftar(cocok, sedangDihapus: {..._sedangDihapus});
  }
}
