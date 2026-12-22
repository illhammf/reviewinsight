// Menguji logika halaman Ubah Kata Sandi.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/akun/model/layanan_akun.dart';
import 'package:reviewinsight/fitur/akun/model/validasi_akun.dart';
import 'package:reviewinsight/fitur/profil/presenter/presenter_ubah_sandi.dart';
import 'package:reviewinsight/fitur/profil/tampilan/kontrak_profil.dart';

import 'bantuan_uji.dart';

/// Tampilan tiruan yang mencatat semua perintah.
class _TampilanPencatat implements TampilanUbahSandi {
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
  void selesai() => perintah.add('selesai');
}

/// Mendaftarkan semua pengujian di file ini.
void main() {
  late _TampilanPencatat tampilan;
  late LayananAkunPalsu layanan;
  late PresenterUbahSandi presenter;

  setUp(() {
    tampilan = _TampilanPencatat();
    layanan = LayananAkunPalsu();
    presenter = PresenterUbahSandi(tampilan: tampilan, layanan: layanan);
  });

  /// Mengirim isian yang benar.
  Future<void> kirimBenar() => presenter.simpan(
    sandiLama: 'lama12345',
    sandiBaru: 'baru12345',
    konfirmasi: 'baru12345',
  );

  test('semua isian diperiksa sebelum dikirim', () async {
    await presenter.simpan(sandiLama: '', sandiBaru: '1234567', konfirmasi: '');

    expect(layanan.panggilan, isEmpty);
    expect(tampilan.kesalahan.keys, {
      KolomAkun.sandiLama,
      KolomAkun.sandi,
      KolomAkun.konfirmasi,
    });
  });

  test('kata sandi baru yang sama dengan yang lama tidak dikirim', () async {
    await presenter.simpan(
      sandiLama: 'rahasia123',
      sandiBaru: 'rahasia123',
      konfirmasi: 'rahasia123',
    );

    expect(layanan.panggilan, isEmpty);
    expect(tampilan.kesalahan, {
      KolomAkun.sandi: 'Kata sandi baru harus berbeda dari kata sandi lama.',
    });
  });

  test('konfirmasi yang berbeda tidak dikirim', () async {
    await presenter.simpan(
      sandiLama: 'lama12345',
      sandiBaru: 'baru12345',
      konfirmasi: 'baru12346',
    );

    expect(layanan.panggilan, isEmpty);
    expect(tampilan.kesalahan.keys, [KolomAkun.konfirmasi]);
  });

  test('isian benar dikirim apa adanya lalu kembali ke Profil', () async {
    await presenter.simpan(
      sandiLama: ' lama12345',
      sandiBaru: 'baru 12345 ',
      konfirmasi: 'baru 12345 ',
    );

    // Spasi termasuk isi kata sandi, jadi tidak dibuang.
    expect(layanan.panggilan, ['ubah sandi  lama12345 baru 12345 ']);
    expect(tampilan.perintah, ['selesai']);
    expect(tampilan.memproses, isFalse);
  });

  test('kata sandi lama yang salah ditandai pada kolomnya', () async {
    layanan.kesalahan = const GagalAkun(JenisGagalAkun.sandiLamaSalah);

    await kirimBenar();

    expect(tampilan.kesalahan, {KolomAkun.sandiLama: 'Kata sandi lama salah.'});
    expect(tampilan.perintah, isEmpty);
  });

  test('gangguan memberi pesan umum tanpa menyebut kata sandi', () async {
    layanan.kesalahan = TimeoutException('lama12345 baru12345');

    await kirimBenar();

    expect(tampilan.perintah, ['pesan: Terjadi gangguan. Coba lagi.']);
    expect(tampilan.memproses, isFalse);
  });

  test('ketukan ganda hanya mengirim satu permintaan', () async {
    layanan.penahan = Completer();
    final pertama = kirimBenar();
    final kedua = kirimBenar();
    layanan.penahan!.complete();
    await Future.wait([pertama, kedua]);

    expect(layanan.panggilan, hasLength(1));
    expect(tampilan.perintah, ['selesai']);
  });

  test('halaman yang ditutup saat menunggu tidak diperintah', () async {
    layanan.penahan = Completer();
    final proses = kirimBenar();
    presenter.tutup();
    layanan.penahan!.complete();
    await proses;

    expect(tampilan.perintah, isEmpty);
  });
}
