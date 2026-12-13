// Antarmuka layanan analisis: daftar hal yang harus bisa dilakukan backend.

import 'analisis.dart';
import 'detail_topik.dart';
import 'rincian_analisis.dart';

/// Alasan permintaan analisis ditolak.
enum JenisGagalAnalisis {
  /// Analisis atau topik tidak ada, atau milik pengguna lain.
  ///
  /// Keduanya tidak dibedakan agar orang lain tidak bisa menebak nomor
  /// analisis yang terpakai.
  tidakDitemukan,

  /// Tidak ada pengguna yang sedang masuk.
  belumMasuk,
}

/// Dilempar oleh [LayananAnalisis] ketika permintaan ditolak.
class GagalAnalisis implements Exception {
  /// Membuat kegagalan karena [jenis].
  const GagalAnalisis(this.jenis);

  /// Alasan penolakan.
  final JenisGagalAnalisis jenis;
}

/// Layanan analisis yang dikenal oleh presenter.
///
/// Tidak ada fungsi yang menerima email atau nomor pengguna. Layananlah yang
/// mengetahui siapa yang sedang masuk, sehingga halaman tidak bisa meminta data
/// milik orang lain. Pada layanan API, tanda pengenalnya adalah token.
abstract interface class LayananAnalisis {
  /// Mengambil semua analisis milik pengguna, dimulai dari yang terbaru.
  Future<List<Analisis>> ambilDaftar();

  /// Menghapus analisis bernomor [id] beserta hasilnya.
  Future<void> hapus(int id);

  /// Mengambil topik dan tren milik analisis bernomor [id].
  ///
  /// Hanya analisis yang selesai yang punya rincian. Analisis lain dianggap
  /// tidak ditemukan. Topiknya urut dari yang terbanyak.
  Future<RincianAnalisis> ambilRincian(int id);

  /// Mengambil kata kunci dan contoh ulasan milik topik bernomor [idTopik].
  Future<DetailTopik> ambilDetailTopik(int idTopik);
}

/// Penanda bagi layanan yang datanya hanya contoh.
///
/// Label "Data contoh" muncul hanya jika layanan memakai antarmuka ini. Layanan
/// API tidak memakainya, sehingga label itu hilang dengan sendirinya.
abstract interface class PunyaDataContoh {}
