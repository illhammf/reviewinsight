// Logika halaman Atur Ulang Kata Sandi, yaitu langkah kedua: memakai kode.

import '../model/layanan_akun.dart';
import '../model/validasi_akun.dart';
import '../tampilan/kontrak_akun.dart';
import 'presenter_formulir.dart';

/// Mengatur pemakaian kode dan pembuatan kata sandi baru.
class PresenterAturUlangSandi
    extends PresenterFormulir<TampilanAturUlangSandi> {
  /// Membuat presenter untuk akun dengan alamat [email].
  PresenterAturUlangSandi({
    required super.tampilan,
    required super.layanan,
    required this.email,
  });

  /// Email yang diisi di halaman sebelumnya.
  final String email;

  /// Menampilkan kotak mode contoh jika diperlukan saat halaman dibuka.
  void siapkan() => _perbaruiModeContoh();

  /// Memeriksa isian, lalu mengganti kata sandi.
  Future<void> simpan({
    required String kode,
    required String sandi,
    required String konfirmasi,
  }) => kirim(
    pemeriksaan: {
      KolomAkun.kode: periksaKode(kode),
      KolomAkun.sandi: periksaSandiBaru(sandi),
      KolomAkun.konfirmasi: periksaKonfirmasi(sandi, konfirmasi),
    },
    permintaan: () =>
        layanan.aturUlangSandi(email: email, kode: kode, sandiBaru: sandi),
    berhasil: (_) => tampilan.selesai(email),
  );

  /// Meminta kode baru. Kode yang lama tidak berlaku lagi.
  Future<void> kirimUlangKode() => kirim(
    pemeriksaan: const {},
    permintaan: () => layanan.mintaKode(email: email),
    berhasil: (_) {
      _perbaruiModeContoh();
      tampilan.tampilkanPesan(
        'Permintaan kode baru berhasil. Kode lama tidak berlaku lagi.',
      );
    },
  );

  /// Memperlihatkan kode hanya jika [layanan] adalah layanan contoh.
  void _perbaruiModeContoh() {
    if (layanan case final PunyaModeContoh contoh) {
      tampilan.tampilkanModeContoh(contoh.kodeContoh(email));
    }
  }
}
