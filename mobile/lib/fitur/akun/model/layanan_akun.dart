// Antarmuka layanan akun: daftar hal yang harus bisa dilakukan backend.

import 'pengguna.dart';

/// Alasan permintaan akun ditolak.
enum JenisGagalAkun {
  /// Email atau kata sandi salah. Tidak dibedakan agar tidak bisa ditebak.
  kredensialSalah,

  /// Email sudah dipakai akun lain.
  emailTerpakai,

  /// Kode salah, kedaluwarsa, atau sudah dipakai.
  kodeTidakBerlaku,

  /// Kata sandi lama yang diisi di Ubah Kata Sandi tidak cocok.
  ///
  /// Boleh disebut terang-terangan, karena pengguna sudah masuk dan emailnya
  /// sudah diketahui. Tidak ada yang bisa ditebak dari pesan ini.
  sandiLamaSalah,

  /// Tidak ada pengguna yang sedang masuk, misalnya karena sesinya berakhir.
  ///
  /// Pada backend sungguhan ini adalah jawaban 401.
  belumMasuk,
}

/// Dilempar oleh [LayananAkun] ketika permintaan ditolak.
class GagalAkun implements Exception {
  /// Membuat kegagalan karena [jenis].
  const GagalAkun(this.jenis);

  /// Alasan penolakan.
  final JenisGagalAkun jenis;
}

/// Layanan akun yang dikenal oleh presenter.
///
/// Saat backend siap, buat pelaksana baru yang memanggil REST API, lalu ganti
/// pilihannya di `main.dart`. Presenter dan halaman tidak perlu diubah.
abstract interface class LayananAkun {
  /// Memeriksa email dan kata sandi, lalu mengembalikan data penggunanya.
  Future<Pengguna> masuk({required String email, required String sandi});

  /// Membuat akun baru.
  Future<void> daftar({
    required String nama,
    required String email,
    required String sandi,
  });

  /// Meminta kode 6 digit untuk mengatur ulang kata sandi.
  ///
  /// Tidak memberi tahu jika email tidak terdaftar, agar orang lain tidak bisa
  /// menebak siapa yang punya akun.
  Future<void> mintaKode({required String email});

  /// Mengganti kata sandi memakai kode dari [mintaKode].
  Future<void> aturUlangSandi({
    required String email,
    required String kode,
    required String sandiBaru,
  });

  /// Mengganti nama pengguna yang sedang masuk, lalu mengembalikan datanya
  /// yang terbaru.
  ///
  /// Email tidak dikirim, karena server mengenali pengguna dari tokennya.
  /// Email sendiri tidak dapat diubah (alasannya di laporan 015).
  Future<Pengguna> ubahNama(String nama);

  /// Mengganti kata sandi pengguna yang sedang masuk.
  ///
  /// Melempar [GagalAkun] berjenis [JenisGagalAkun.sandiLamaSalah] jika
  /// [sandiLama] tidak cocok. Sesi di HP ini tetap berjalan setelah berhasil.
  Future<void> ubahSandi({
    required String sandiLama,
    required String sandiBaru,
  });

  /// Mengakhiri sesi pengguna.
  Future<void> keluar();
}

/// Kemampuan tambahan yang hanya dimiliki layanan contoh.
///
/// Kotak "Mode contoh" muncul hanya jika layanan memakai antarmuka ini. Layanan
/// API tidak memakainya, sehingga kotak itu hilang dengan sendirinya.
abstract interface class PunyaModeContoh {
  /// Kode terakhir untuk [email], atau `null` jika emailnya tidak terdaftar.
  String? kodeContoh(String email);
}
