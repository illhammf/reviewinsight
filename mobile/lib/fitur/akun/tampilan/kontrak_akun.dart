// Kontrak antara presenter akun dan halaman-halamannya.

import '../model/pengguna.dart';
import '../model/validasi_akun.dart';

/// Perintah yang sama untuk semua formulir akun.
abstract interface class TampilanFormulir {
  /// Menandai kolom yang salah. Map kosong berarti semua tanda dihapus.
  void tampilkanKesalahan(Map<KolomAkun, String> kesalahan);

  /// Mengunci tombol dan menampilkan putaran selama permintaan berjalan.
  void tampilkanMemproses(bool memproses);

  /// Menampilkan pesan singkat di bawah layar.
  void tampilkanPesan(String pesan);
}

/// Perintah untuk halaman Masuk.
abstract interface class TampilanMasuk implements TampilanFormulir {
  /// Mengisikan email dari pilihan "Ingat saya".
  void isiEmailTersimpan(String email);

  /// Membuka Beranda setelah berhasil masuk.
  void bukaBeranda(Pengguna pengguna);
}

/// Perintah untuk halaman Daftar.
abstract interface class TampilanDaftar implements TampilanFormulir {
  /// Kembali ke halaman Masuk dengan membawa [email] akun baru.
  void selesai(String email);
}

/// Perintah untuk halaman Lupa Kata Sandi.
abstract interface class TampilanLupaSandi implements TampilanFormulir {
  /// Membuka halaman pengisian kode untuk [email].
  void bukaAturUlang(String email);
}

/// Perintah untuk halaman Atur Ulang Kata Sandi.
abstract interface class TampilanAturUlangSandi implements TampilanFormulir {
  /// Menampilkan kotak "Mode contoh" berisi [kode].
  ///
  /// [kode] bernilai `null` jika email tidak terdaftar di layanan contoh.
  void tampilkanModeContoh(String? kode);

  /// Kembali ke halaman Masuk dengan membawa [email].
  void selesai(String email);
}
