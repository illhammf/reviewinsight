// Logika halaman Edit Profil. Hanya nama yang bisa diubah.

import '../../akun/model/pengguna.dart';
import '../../akun/model/validasi_akun.dart';
import '../../akun/presenter/presenter_formulir.dart';
import '../tampilan/kontrak_profil.dart';

/// Memeriksa dan mengirim nama baru.
///
/// Memakai dasar formulir akun, sehingga ketukan ganda dan gangguan ditangani
/// sama seperti di halaman Daftar.
class PresenterEditProfil extends PresenterFormulir<TampilanEditProfil> {
  /// Membuat presenter untuk mengubah nama [pengguna].
  PresenterEditProfil({
    required super.tampilan,
    required super.layanan,
    required this.pengguna,
  });

  /// Data pengguna saat halaman dibuka.
  final Pengguna pengguna;

  /// Memeriksa [nama], mengirimnya, lalu kembali ke Profil.
  ///
  /// Nama yang sama dengan sebelumnya tidak dikirim. Halaman langsung kembali
  /// tanpa membawa data baru.
  Future<void> simpan(String nama) {
    final bersih = nama.trim();
    return kirim<Pengguna?>(
      pemeriksaan: {KolomAkun.nama: periksaNama(bersih)},
      permintaan: () async =>
          bersih == pengguna.nama ? null : await layanan.ubahNama(bersih),
      berhasil: tampilan.selesai,
    );
  }
}
