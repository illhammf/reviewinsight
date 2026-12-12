// Logika halaman Daftar.

import '../model/validasi_akun.dart';
import '../tampilan/kontrak_akun.dart';
import 'presenter_formulir.dart';

/// Mengatur pembuatan akun baru.
class PresenterDaftar extends PresenterFormulir<TampilanDaftar> {
  /// Membuat presenter halaman Daftar.
  PresenterDaftar({required super.tampilan, required super.layanan});

  /// Memeriksa isian, lalu membuat akun.
  Future<void> daftar({
    required String nama,
    required String email,
    required String sandi,
    required String konfirmasi,
  }) {
    final emailRapi = rapikanEmail(email);
    return kirim(
      pemeriksaan: {
        KolomAkun.nama: periksaNama(nama),
        KolomAkun.email: periksaEmail(email),
        KolomAkun.sandi: periksaSandiBaru(sandi),
        KolomAkun.konfirmasi: periksaKonfirmasi(sandi, konfirmasi),
      },
      permintaan: () =>
          layanan.daftar(nama: nama.trim(), email: emailRapi, sandi: sandi),
      berhasil: (_) => tampilan.selesai(emailRapi),
    );
  }
}
