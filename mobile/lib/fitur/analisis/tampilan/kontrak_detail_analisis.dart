// Kontrak antara presenter Detail Analisis dan halamannya.

import '../model/rincian_analisis.dart';
import 'kontrak_analisis.dart';

/// Keputusan presenter tentang grafik tren waktu.
sealed class KeadaanTren {
  /// Dasar untuk kedua keadaan.
  const KeadaanTren();
}

/// Grafik tren ditampilkan.
final class TrenTampil extends KeadaanTren {
  /// Membuat keadaan tampil untuk [tren], dengan [catatan] jika ada.
  const TrenTampil(this.tren, {this.catatan});

  /// Data yang digambar.
  final Tren tren;

  /// Keterangan tambahan di bawah grafik, misalnya jika tidak semua ulasan
  /// bertanggal.
  final String? catatan;
}

/// Grafik tren diganti kalimat penjelasan.
final class TrenTidakTampil extends KeadaanTren {
  /// Membuat keadaan tanpa grafik karena [alasan].
  const TrenTidakTampil(this.alasan);

  /// Kalimat yang ditampilkan sebagai ganti grafik.
  final String alasan;
}

/// Perintah yang boleh diberikan presenter kepada halaman Detail Analisis.
abstract interface class TampilanDetailAnalisis implements TampilanMuatRincian {
  /// Menampilkan isi ketiga tab.
  ///
  /// [intisari] untuk tab Ringkasan, [tren] untuk tab Sentimen, dan [topik]
  /// untuk tab Topik.
  void tampilkanRincian({
    required String intisari,
    required TopikKeluhan topik,
    required KeadaanTren tren,
  });
}
