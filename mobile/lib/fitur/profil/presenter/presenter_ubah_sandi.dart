// Logika halaman Ubah Kata Sandi.

import '../../akun/model/validasi_akun.dart';
import '../../akun/presenter/presenter_formulir.dart';
import '../tampilan/kontrak_profil.dart';

/// Memeriksa ketiga kolom kata sandi, lalu meminta layanan menggantinya.
///
/// Kata sandi hanya diteruskan ke layanan. Presenter tidak menyimpannya dan
/// dasar formulir tidak menulis isinya ke log.
class PresenterUbahSandi extends PresenterFormulir<TampilanUbahSandi> {
  /// Membuat presenter Ubah Kata Sandi.
  PresenterUbahSandi({required super.tampilan, required super.layanan});

  /// Memeriksa isian, mengganti kata sandi, lalu kembali ke Profil.
  ///
  /// Spasi tidak dibuang, karena spasi termasuk isi kata sandi.
  Future<void> simpan({
    required String sandiLama,
    required String sandiBaru,
    required String konfirmasi,
  }) => kirim(
    pemeriksaan: {
      KolomAkun.sandiLama: periksaSandiLama(sandiLama),
      KolomAkun.sandi: periksaSandiPengganti(sandiLama, sandiBaru),
      KolomAkun.konfirmasi: periksaKonfirmasi(sandiBaru, konfirmasi),
    },
    permintaan: () =>
        layanan.ubahSandi(sandiLama: sandiLama, sandiBaru: sandiBaru),
    berhasil: (_) => tampilan.selesai(),
  );
}
