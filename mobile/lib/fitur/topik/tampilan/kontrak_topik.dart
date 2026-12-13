// Kontrak antara presenter topik dan halaman-halamannya.

import '../../analisis/model/analisis.dart';
import '../../analisis/model/detail_topik.dart';
import '../../analisis/model/rincian_analisis.dart';
import '../../analisis/tampilan/kontrak_analisis.dart';

/// Perintah untuk menu Topik, yang memuat daftar analisis lebih dulu.
abstract interface class TampilanTopikTerbaru implements TampilanMuatAnalisis {
  /// Memberi tahu bahwa ada analisis, tetapi belum ada yang selesai.
  void tampilkanBelumAdaHasil();

  /// Menampilkan [topik] milik [analisis].
  ///
  /// [dataContoh] menentukan apakah label "Data contoh" ditampilkan.
  void tampilkanTopik(
    Analisis analisis,
    TopikKeluhan topik, {
    required bool dataContoh,
  });
}

/// Perintah untuk halaman Detail Topik.
abstract interface class TampilanDetailTopik implements TampilanMuatRincian {
  /// Menampilkan kata kunci dan contoh ulasan.
  void tampilkanDetail(DetailTopik detail);
}
