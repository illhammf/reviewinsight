// Kontrak antara presenter Beranda dan halamannya.

import '../../analisis/model/analisis.dart';
import '../../analisis/tampilan/kontrak_analisis.dart';

/// Perintah yang boleh diberikan presenter kepada halaman Beranda.
abstract interface class TampilanBeranda implements TampilanMuatAnalisis {
  /// Menampilkan [hasil] dari analisis [terbaru] yang sudah selesai.
  ///
  /// [belumSelesai] adalah banyaknya analisis yang masih menunggu atau
  /// diproses. [dataContoh] menentukan apakah label "Data contoh" ditampilkan.
  void tampilkanRingkasan(
    Analisis terbaru,
    HasilSentimen hasil, {
    required int belumSelesai,
    required bool dataContoh,
  });

  /// Memberi tahu bahwa ada analisis, tetapi belum ada yang selesai.
  void tampilkanBelumAdaHasil({required int belumSelesai});
}
