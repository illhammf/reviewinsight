// Antarmuka layanan analisis: daftar hal yang harus bisa dilakukan backend.

import 'analisis.dart';
import 'berkas_csv.dart';
import 'detail_topik.dart';
import 'hasil_ulasan.dart';
import 'rincian_analisis.dart';
import 'ulasan.dart';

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

/// Dilempar [LayananAnalisis.unggah] jika isian atau file ditolak backend.
///
/// Pada layanan API, ini jawaban 422 beserta pesannya.
class DatasetDitolak implements Exception {
  /// Membuat penolakan karena [alasan].
  const DatasetDitolak(this.alasan, {this.petunjuk});

  /// Kesalahan yang ditemukan, misalnya "Kolom ulasan tidak ditemukan."
  final String alasan;

  /// Cara memperbaikinya, jika backend memberikannya.
  final String? petunjuk;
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

  /// Mengirim [berkas] untuk dianalisis dengan [nama] dan [namaAplikasi].
  ///
  /// Backend memeriksa ulang isian dan file, melewati baris kosong dan
  /// duplikat, lalu menyimpan analisis baru berstatus Menunggu. Yang
  /// dikembalikan adalah analisis itu beserta keterangan filenya. Melempar
  /// [DatasetDitolak] jika isian atau file tidak lolos pemeriksaan.
  Future<Analisis> unggah({
    required String nama,
    required String namaAplikasi,
    required BerkasCsv berkas,
  });

  /// Mengambil analisis bernomor [id] dengan status terbarunya.
  ///
  /// Dipakai Status Proses untuk menanyakan status secara berkala.
  Future<Analisis> ambilAnalisis(int id);

  /// Mengambil topik dan tren milik analisis bernomor [id].
  ///
  /// Hanya analisis yang selesai yang punya rincian. Analisis lain dianggap
  /// tidak ditemukan. Topiknya urut dari yang terbanyak.
  Future<RincianAnalisis> ambilRincian(int id);

  /// Mengambil kata kunci dan contoh ulasan milik topik bernomor [idTopik].
  Future<DetailTopik> ambilDetailTopik(int idTopik);

  /// Mengambil satu halaman ulasan milik analisis bernomor [idAnalisis].
  ///
  /// Hanya ulasan yang memuat [kataKunci], bersentimen [sentimen], dan masuk
  /// topik [idTopik] yang diambil. Nilai kosong berarti tidak disaring. Kata
  /// kunci tidak membedakan huruf besar, dan spasi di ujungnya diabaikan.
  ///
  /// Urutannya dari tanggal terbaru, ulasan tanpa tanggal di akhir, lalu nomor
  /// ulasan terkecil jika tanggalnya sama. Penentu kedua ini membuat urutan
  /// selalu sama pada setiap permintaan, sehingga tidak ada ulasan yang muncul
  /// dua kali atau terlewat di antara dua halaman.
  ///
  /// [halaman] dimulai dari 1. Topik milik analisis lain dianggap tidak
  /// ditemukan.
  Future<HasilUlasan> ambilUlasan(
    int idAnalisis, {
    String kataKunci = '',
    Sentimen? sentimen,
    int? idTopik,
    int halaman = 1,
  });
}

/// Penanda bagi layanan yang datanya hanya contoh.
///
/// Label "Data contoh" muncul hanya jika layanan memakai antarmuka ini. Layanan
/// API tidak memakainya, sehingga label itu hilang dengan sendirinya.
abstract interface class PunyaDataContoh {}
