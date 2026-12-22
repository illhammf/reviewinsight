// Menguji logika halaman Edit Profil: hanya nama yang bisa diubah.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/akun/model/layanan_akun.dart';
import 'package:reviewinsight/fitur/akun/model/pengguna.dart';
import 'package:reviewinsight/fitur/akun/model/validasi_akun.dart';
import 'package:reviewinsight/fitur/profil/presenter/presenter_edit_profil.dart';
import 'package:reviewinsight/fitur/profil/tampilan/kontrak_profil.dart';

import 'bantuan_uji.dart';

/// Tampilan tiruan yang mencatat semua perintah.
class _TampilanPencatat implements TampilanEditProfil {
  /// Urutan perintah selain kesalahan isian dan keadaan memproses.
  final perintah = <String>[];

  /// Kesalahan isian yang terakhir diminta tampil.
  Map<KolomAkun, String> kesalahan = {};

  /// Keadaan tombol terakhir.
  bool memproses = false;

  /// Mencatat kesalahan isian.
  @override
  void tampilkanKesalahan(Map<KolomAkun, String> kesalahan) =>
      this.kesalahan = kesalahan;

  /// Mencatat keadaan tombol.
  @override
  void tampilkanMemproses(bool memproses) => this.memproses = memproses;

  /// Mencatat pesan.
  @override
  void tampilkanPesan(String pesan) => perintah.add('pesan: $pesan');

  /// Mencatat kembalinya halaman ke Profil.
  @override
  void selesai(Pengguna? pengguna) =>
      perintah.add('selesai ${pengguna?.nama ?? 'tanpa perubahan'}');
}

/// Mendaftarkan semua pengujian di file ini.
void main() {
  late _TampilanPencatat tampilan;
  late LayananAkunPalsu layanan;
  late PresenterEditProfil presenter;

  setUp(() {
    tampilan = _TampilanPencatat();
    layanan = LayananAkunPalsu();
    presenter = PresenterEditProfil(
      tampilan: tampilan,
      layanan: layanan,
      pengguna: const Pengguna(nama: 'Ilham', email: 'ilham@contoh.com'),
    );
  });

  test('nama kosong tidak dikirim', () async {
    await presenter.simpan('   ');

    expect(layanan.panggilan, isEmpty);
    expect(tampilan.kesalahan, {KolomAkun.nama: 'Nama lengkap wajib diisi.'});
    expect(tampilan.perintah, isEmpty);
  });

  test('nama lebih dari 100 karakter tidak dikirim', () async {
    await presenter.simpan('a' * 101);

    expect(layanan.panggilan, isEmpty);
    expect(tampilan.kesalahan.keys, [KolomAkun.nama]);
  });

  test('nama dirapikan, dikirim, lalu kembali membawa data baru', () async {
    await presenter.simpan('  Ilham Firmansyah ');

    expect(layanan.panggilan, ['nama Ilham Firmansyah']);
    expect(tampilan.perintah, ['selesai Ilham Firmansyah']);
    expect(tampilan.memproses, isFalse);
  });

  test('nama yang tidak berubah tidak dikirim', () async {
    await presenter.simpan(' Ilham ');

    expect(layanan.panggilan, isEmpty);
    expect(tampilan.perintah, ['selesai tanpa perubahan']);
  });

  test('ketukan ganda hanya mengirim satu permintaan', () async {
    layanan.penahan = Completer();
    final pertama = presenter.simpan('Nama Baru');
    final kedua = presenter.simpan('Nama Baru');
    layanan.penahan!.complete();
    await Future.wait([pertama, kedua]);

    expect(layanan.panggilan, ['nama Nama Baru']);
    expect(tampilan.perintah, ['selesai Nama Baru']);
  });

  test('gangguan memberi pesan dan halaman tetap terbuka', () async {
    layanan.kesalahan = TimeoutException('server lambat');

    await presenter.simpan('Nama Baru');

    expect(tampilan.perintah, ['pesan: Terjadi gangguan. Coba lagi.']);
    expect(tampilan.memproses, isFalse);
  });

  test('sesi yang berakhir diberi tahu', () async {
    layanan.kesalahan = const GagalAkun(JenisGagalAkun.belumMasuk);

    await presenter.simpan('Nama Baru');

    expect(tampilan.perintah, [
      'pesan: Sesi Anda sudah berakhir. Silakan keluar, lalu masuk lagi.',
    ]);
  });

  test('halaman yang ditutup saat menunggu tidak diperintah', () async {
    layanan.penahan = Completer();
    final proses = presenter.simpan('Nama Baru');
    presenter.tutup();
    layanan.penahan!.complete();
    await proses;

    expect(tampilan.perintah, isEmpty);
  });
}
