// Langkah yang sama pada semua formulir akun: periksa, kirim, tangani hasil.

import 'dart:developer';

import '../model/layanan_akun.dart';
import '../model/validasi_akun.dart';
import '../tampilan/kontrak_akun.dart';

/// Dasar bagi presenter formulir akun.
///
/// Disatukan di sini agar pencegahan ketukan ganda dan penanganan gangguan
/// tidak perlu ditulis ulang di setiap halaman.
abstract class PresenterFormulir<T extends TampilanFormulir> {
  /// Membuat presenter untuk [tampilan] dan [layanan].
  PresenterFormulir({required this.tampilan, required this.layanan});

  /// Halaman yang diperintah.
  final T tampilan;

  /// Sumber data akun.
  final LayananAkun layanan;

  bool _memproses = false;
  bool _ditutup = false;

  /// Menandai halaman sudah ditutup agar tidak diperintah lagi.
  void tutup() => _ditutup = true;

  /// Apakah halaman sudah ditutup. Diperiksa setiap selesai menunggu.
  bool get ditutup => _ditutup;

  /// Memeriksa isian, menjalankan [permintaan], lalu menjalankan [berhasil].
  ///
  /// [pemeriksaan] berisi pesan kesalahan setiap kolom, atau `null` jika benar.
  /// Jika ada yang salah, [permintaan] tidak dijalankan.
  Future<void> kirim<H>({
    required Map<KolomAkun, String?> pemeriksaan,
    required Future<H> Function() permintaan,
    required void Function(H hasil) berhasil,
  }) async {
    if (_memproses) return;

    final kesalahan = {
      for (final MapEntry(:key, :value) in pemeriksaan.entries) key: ?value,
    };
    tampilan.tampilkanKesalahan(kesalahan);
    if (kesalahan.isNotEmpty) return;

    _memproses = true;
    tampilan.tampilkanMemproses(true);
    // Hasil disimpan dulu sebagai aksi, agar tombol sudah kembali normal
    // sebelum halaman berpindah.
    void Function() lanjutan;
    try {
      final hasil = await permintaan();
      lanjutan = () => berhasil(hasil);
    } on GagalAkun catch (gagal) {
      lanjutan = () => _tampilkanPenolakan(gagal.jenis);
    } on Exception catch (gangguan) {
      // Hanya jenisnya yang dicatat. Isi lengkapnya bisa memuat data yang
      // dikirim, termasuk kata sandi.
      log('Permintaan akun gagal: ${gangguan.runtimeType}');
      lanjutan = () => tampilan.tampilkanPesan('Terjadi gangguan. Coba lagi.');
    } finally {
      // Dijalankan apa pun yang terjadi, agar tombol tidak terkunci.
      _memproses = false;
      if (!_ditutup) tampilan.tampilkanMemproses(false);
    }
    if (!_ditutup) lanjutan();
  }

  /// Menerjemahkan alasan penolakan menjadi pesan untuk pengguna.
  void _tampilkanPenolakan(JenisGagalAkun jenis) => switch (jenis) {
    JenisGagalAkun.kredensialSalah => tampilan.tampilkanPesan(
      'Email atau kata sandi salah.',
    ),
    JenisGagalAkun.emailTerpakai => tampilan.tampilkanKesalahan({
      KolomAkun.email: 'Email sudah digunakan.',
    }),
    JenisGagalAkun.kodeTidakBerlaku => tampilan.tampilkanKesalahan({
      KolomAkun.kode: 'Kode tidak berlaku. Minta kode baru.',
    }),
    JenisGagalAkun.sandiLamaSalah => tampilan.tampilkanKesalahan({
      KolomAkun.sandiLama: 'Kata sandi lama salah.',
    }),
    JenisGagalAkun.belumMasuk => tampilan.tampilkanPesan(
      'Sesi Anda sudah berakhir. Silakan keluar, lalu masuk lagi.',
    ),
  };
}
