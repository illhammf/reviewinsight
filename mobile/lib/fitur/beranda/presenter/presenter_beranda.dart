// Logika Beranda: memilih analisis yang ringkasannya ditampilkan.

import '../../analisis/model/analisis.dart';
import '../../analisis/model/layanan_analisis.dart';
import '../../analisis/presenter/pemuat_analisis.dart';
import '../tampilan/kontrak_beranda.dart';

/// Mengatur isi Beranda.
class PresenterBeranda extends PemuatAnalisis<TampilanBeranda> {
  /// Membuat presenter Beranda.
  PresenterBeranda({required super.tampilan, required super.layanan});

  /// Menampilkan analisis selesai yang terbaru.
  ///
  /// Analisis yang masih diproses belum punya angka, jadi hanya dihitung.
  @override
  void susun() {
    if (data.isEmpty) return tampilan.tampilkanKosong();

    final belumSelesai = data
        .where((a) => a.status is Menunggu || a.status is Diproses)
        .length;
    final terbaru = analisisSelesaiTerbaru(data);
    if (terbaru == null) {
      return tampilan.tampilkanBelumAdaHasil(belumSelesai: belumSelesai);
    }
    tampilan.tampilkanRingkasan(
      terbaru.analisis,
      terbaru.hasil,
      belumSelesai: belumSelesai,
      dataContoh: layanan is PunyaDataContoh,
    );
  }
}
