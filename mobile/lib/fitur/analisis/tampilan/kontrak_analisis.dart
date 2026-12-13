// Kontrak antara presenter analisis dan halaman-halamannya.

import '../model/analisis.dart';

/// Perintah untuk setiap halaman yang memuat daftar analisis.
abstract interface class TampilanMuatAnalisis {
  /// Menampilkan putaran karena data belum pernah didapat.
  void tampilkanMemuat();

  /// Memberi tahu bahwa pengguna belum punya analisis.
  void tampilkanKosong();

  /// Memberi tahu bahwa data tidak didapat, beserta tombol coba lagi.
  void tampilkanGagal();

  /// Menampilkan pesan singkat di bawah layar.
  void tampilkanPesan(String pesan);
}

/// Perintah untuk halaman Daftar Analisis.
abstract interface class TampilanDaftarAnalisis
    implements TampilanMuatAnalisis {
  /// Menampilkan [daftar]. Kartu bernomor [sedangDihapus] tidak bisa ditekan.
  void tampilkanDaftar(
    List<Analisis> daftar, {
    required Set<int> sedangDihapus,
  });

  /// Memberi tahu bahwa pencarian tidak menemukan apa pun.
  void tampilkanTidakCocok();

  /// Menanyakan kepastian menghapus. Mengembalikan `true` jika setuju.
  Future<bool> konfirmasiHapus(Analisis analisis);
}

/// Perintah untuk halaman yang memuat satu data rincian, misalnya Detail
/// Analisis dan Detail Topik.
abstract interface class TampilanMuatRincian {
  /// Menampilkan putaran selama data dimuat.
  void tampilkanMemuat();

  /// Memberi tahu bahwa data tidak didapat, beserta tombol coba lagi.
  void tampilkanGagal();

  /// Memberi tahu bahwa datanya tidak ada, misalnya sudah dihapus.
  void tampilkanTidakDitemukan();
}
