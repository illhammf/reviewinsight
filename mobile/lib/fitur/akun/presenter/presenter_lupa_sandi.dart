// Logika halaman Lupa Kata Sandi, yaitu langkah pertama: meminta kode.

import '../model/validasi_akun.dart';
import '../tampilan/kontrak_akun.dart';
import 'presenter_formulir.dart';

/// Mengatur permintaan kode atur ulang.
class PresenterLupaSandi extends PresenterFormulir<TampilanLupaSandi> {
  /// Membuat presenter halaman Lupa Kata Sandi.
  PresenterLupaSandi({required super.tampilan, required super.layanan});

  /// Memeriksa email, lalu meminta kode.
  Future<void> kirimKode({required String email}) {
    final emailRapi = rapikanEmail(email);
    return kirim(
      pemeriksaan: {KolomAkun.email: periksaEmail(email)},
      permintaan: () => layanan.mintaKode(email: emailRapi),
      berhasil: (_) => tampilan.bukaAturUlang(emailRapi),
    );
  }
}
