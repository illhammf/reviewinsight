// Kontrak antara presenter daftar ulasan dan tampilannya.

import '../../analisis/model/ulasan.dart';
import '../../analisis/tampilan/kontrak_analisis.dart';

/// Keadaan bagian paling bawah daftar ulasan.
enum KeadaanBerikutnya {
  /// Masih ada halaman berikutnya. Dimuat saat daftar digulir mendekati bawah.
  siap,

  /// Halaman berikutnya sedang dimuat. Tampil putaran kecil.
  memuat,

  /// Halaman berikutnya gagal dimuat. Tampil pesan dan tombol Coba lagi.
  gagal,

  /// Semua ulasan sudah tampil.
  habis,
}

/// Perintah yang boleh diberikan presenter kepada daftar ulasan.
///
/// Memuat, gagal, dan tidak ditemukan berlaku untuk halaman pertama.
/// Keadaan halaman berikutnya dikirim lewat [tampilkanUlasan].
abstract interface class TampilanDaftarUlasan implements TampilanMuatRincian {
  /// Memberi tahu bahwa analisis atau topik ini memang tidak punya ulasan.
  void tampilkanBelumAdaUlasan();

  /// Memberi tahu bahwa tidak ada ulasan yang cocok dengan kata kunci atau
  /// sentimen yang dipilih.
  void tampilkanTidakCocok();

  /// Menampilkan [daftar], yaitu semua ulasan yang sudah dimuat.
  ///
  /// [total] adalah jumlah semua ulasan yang cocok. [disaring] bernilai `true`
  /// jika pengguna sedang memakai kata kunci atau memilih sentimen.
  /// [berikutnya] menentukan isi bagian paling bawah.
  void tampilkanUlasan(
    List<Ulasan> daftar, {
    required int total,
    required bool disaring,
    required KeadaanBerikutnya berikutnya,
  });
}
