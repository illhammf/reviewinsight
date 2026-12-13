// Logika halaman Detail Topik: memuat kata kunci dan contoh ulasan.

import '../../analisis/model/detail_topik.dart';
import '../../analisis/presenter/pemuat_rincian.dart';
import '../tampilan/kontrak_topik.dart';

/// Mengatur isi Detail Topik untuk satu topik.
class PresenterDetailTopik
    extends PemuatRincian<DetailTopik, TampilanDetailTopik> {
  /// Membuat presenter untuk topik bernomor [idTopik].
  PresenterDetailTopik({
    required super.tampilan,
    required super.layanan,
    required this.idTopik,
  });

  /// Nomor topik yang dibuka.
  final int idTopik;

  /// Meminta detail topik dari layanan.
  @override
  Future<DetailTopik> ambil() => layanan.ambilDetailTopik(idTopik);

  /// Menyerahkan detail apa adanya, karena tidak ada yang perlu dihitung.
  @override
  void tampilkan(DetailTopik data) => tampilan.tampilkanDetail(data);
}
