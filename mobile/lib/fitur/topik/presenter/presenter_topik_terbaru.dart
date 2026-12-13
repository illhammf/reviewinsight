// Logika menu Topik: topik keluhan dari analisis selesai yang terbaru.

import 'dart:developer';

import '../../analisis/model/analisis.dart';
import '../../analisis/model/layanan_analisis.dart';
import '../../analisis/presenter/pemuat_analisis.dart';
import '../tampilan/kontrak_topik.dart';

/// Mengatur isi menu Topik (PRD 6.1).
///
/// Pemuatannya dua langkah: daftar analisis dimuat oleh [PemuatAnalisis],
/// lalu topik milik analisis selesai yang terbaru dimuat di sini.
class PresenterTopikTerbaru extends PemuatAnalisis<TampilanTopikTerbaru> {
  /// Membuat presenter menu Topik.
  PresenterTopikTerbaru({required super.tampilan, required super.layanan});

  int _permintaanTopik = 0;

  /// Apakah daftar topik sedang terlihat di layar.
  bool _adaTopik = false;

  /// Pemuatan topik yang terakhir dimulai, agar [muat] bisa menunggunya.
  Future<void>? _pemuatanTopik;

  /// Memuat ulang daftar analisis, lalu topiknya.
  ///
  /// Jika daftar sudah ada tetapi topik belum tampil, misalnya setelah gagal,
  /// putaran ditampilkan lagi. Tanpa ini, menekan Coba lagi tampak tidak
  /// memberi reaksi.
  ///
  /// Selesai setelah topiknya juga selesai dimuat, sehingga putaran tarik ke
  /// bawah berhenti pada saat yang tepat.
  @override
  Future<void> muat() async {
    if (sudahDimuat && !_adaTopik) tampilan.tampilkanMemuat();
    await super.muat();
    await _pemuatanTopik;
  }

  /// Memilih analisis yang topiknya ditampilkan.
  @override
  void susun() {
    if (data.isEmpty) {
      _lupakanTopik();
      return tampilan.tampilkanKosong();
    }
    final terbaru = analisisSelesaiTerbaru(data);
    if (terbaru == null) {
      _lupakanTopik();
      return tampilan.tampilkanBelumAdaHasil();
    }
    _pemuatanTopik = _muatTopik(terbaru.analisis);
  }

  /// Membatalkan permintaan topik yang masih berjalan dan menandai bahwa
  /// topik tidak lagi tampil.
  void _lupakanTopik() {
    _permintaanTopik++;
    _adaTopik = false;
    _pemuatanTopik = null;
  }

  /// Memuat topik milik [analisis], lalu menampilkannya.
  ///
  /// Seperti daftar, topik yang sudah tampil dipertahankan jika pemuatan
  /// ulangnya gagal.
  Future<void> _muatTopik(Analisis analisis) async {
    final nomor = ++_permintaanTopik;
    try {
      final rincian = await layanan.ambilRincian(analisis.id);
      if (_basi(nomor)) return;
      _adaTopik = true;
      tampilan.tampilkanTopik(
        analisis,
        rincian.topik,
        dataContoh: layanan is PunyaDataContoh,
      );
    } on Exception catch (gangguan) {
      log('Gagal memuat topik: ${gangguan.runtimeType}');
      if (_basi(nomor)) return;
      _adaTopik
          ? tampilan.tampilkanPesan(
              'Data gagal diperbarui. Yang tampil adalah data terakhir.',
            )
          : tampilan.tampilkanGagal();
    }
  }

  /// Apakah jawaban topik untuk permintaan [nomor] tidak perlu dipakai lagi.
  bool _basi(int nomor) => ditutup || nomor != _permintaanTopik;
}
