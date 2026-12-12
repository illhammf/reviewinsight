// Logika halaman Masuk.

import 'dart:developer';

import '../model/penyimpanan_email.dart';
import '../model/validasi_akun.dart';
import '../tampilan/kontrak_akun.dart';
import 'presenter_formulir.dart';

/// Mengatur proses masuk dan pilihan "Ingat saya".
class PresenterMasuk extends PresenterFormulir<TampilanMasuk> {
  /// Membuat presenter halaman Masuk.
  PresenterMasuk({
    required super.tampilan,
    required super.layanan,
    required this._penyimpananEmail,
  });

  final PenyimpananEmail _penyimpananEmail;

  /// Mengisikan email tersimpan saat halaman dibuka.
  Future<void> siapkan() async {
    try {
      final email = await _penyimpananEmail.baca();
      if (email != null && !ditutup) tampilan.isiEmailTersimpan(email);
    } on Exception catch (gangguan) {
      // Pengguna masih bisa mengetik emailnya sendiri.
      log('Gagal membaca email tersimpan', error: gangguan);
    }
  }

  /// Memeriksa isian, lalu masuk dan membuka Beranda.
  Future<void> masuk({
    required String email,
    required String sandi,
    required bool ingatSaya,
  }) {
    final emailRapi = rapikanEmail(email);
    return kirim(
      pemeriksaan: {
        KolomAkun.email: periksaEmail(email),
        KolomAkun.sandi: periksaSandiMasuk(sandi),
      },
      permintaan: () async {
        final pengguna = await layanan.masuk(email: emailRapi, sandi: sandi);
        await _catatEmail(ingatSaya ? emailRapi : null);
        return pengguna;
      },
      berhasil: tampilan.bukaBeranda,
    );
  }

  /// Memberi tahu bahwa masuk dengan Google menunggu backend.
  void masukDenganGoogle() =>
      tampilan.tampilkanPesan('Masuk dengan Google belum tersedia.');

  /// Menyimpan [email], atau menghapus yang lama jika `null`.
  Future<void> _catatEmail(String? email) async {
    try {
      email == null
          ? await _penyimpananEmail.hapus()
          : await _penyimpananEmail.simpan(email);
    } on Exception catch (gangguan) {
      // Pengguna sudah berhasil masuk, jadi jangan digagalkan.
      log('Gagal mencatat email', error: gangguan);
    }
  }
}
