// Logika halaman Detail Analisis: intisari, topik, dan tren.

import '../../../inti/format.dart';
import '../model/analisis.dart';
import '../model/rincian_analisis.dart';
import '../tampilan/kontrak_detail_analisis.dart';
import 'intisari.dart';
import 'pemuat_rincian.dart';

/// Mengatur isi Detail Analisis untuk satu analisis yang selesai.
class PresenterDetailAnalisis
    extends PemuatRincian<RincianAnalisis, TampilanDetailAnalisis> {
  /// Membuat presenter untuk [analisis] dengan [hasil] sentimennya.
  PresenterDetailAnalisis({
    required super.tampilan,
    required super.layanan,
    required this.analisis,
    required this.hasil,
  });

  /// Analisis yang dibuka.
  final Analisis analisis;

  /// Jumlah setiap sentimen. Sudah diketahui dari daftar, jadi tidak dimuat
  /// ulang.
  final HasilSentimen hasil;

  /// Meminta topik dan tren dari layanan.
  @override
  Future<RincianAnalisis> ambil() => layanan.ambilRincian(analisis.id);

  /// Menyusun intisari dan keadaan tren, lalu menyerahkannya ke tampilan.
  @override
  void tampilkan(RincianAnalisis data) => tampilan.tampilkanRincian(
    intisari: susunIntisari(hasil, data.topik),
    topik: data.topik,
    tren: pilihKeadaanTren(data.tren, totalUlasan: hasil.total),
  );
}

/// Memutuskan apakah grafik tren ditampilkan (PRD 7.5).
///
/// Grafik garis membutuhkan minimal dua titik. Jika hanya sebagian ulasan
/// bertanggal, grafik tetap tampil dengan catatan agar angkanya tidak dikira
/// mencakup semua ulasan.
KeadaanTren pilihKeadaanTren(Tren? tren, {required int totalUlasan}) {
  if (tren == null || tren.titik.isEmpty) {
    return const TrenTidakTampil(
      'Tren waktu tidak ditampilkan karena file tidak memiliki tanggal '
      'ulasan.',
    );
  }
  if (tren.titik.length == 1) {
    return const TrenTidakTampil(
      'Tren waktu membutuhkan tanggal dari minimal dua periode.',
    );
  }
  return TrenTampil(
    tren,
    catatan: tren.jumlahBertanggal < totalUlasan
        ? 'Dihitung dari ${formatAngka(tren.jumlahBertanggal)} ulasan yang '
              'memiliki tanggal, dari total ${formatAngka(totalUlasan)}.'
        : null,
  );
}
