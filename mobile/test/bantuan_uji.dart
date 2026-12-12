// Alat bantu yang dipakai bersama oleh beberapa file pengujian.
// Nama file tidak berakhiran _test.dart karena tidak berisi uji.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/aplikasi/aplikasi.dart';
import 'package:reviewinsight/fitur/akun/model/layanan_akun.dart';
import 'package:reviewinsight/fitur/akun/model/layanan_akun_contoh.dart';
import 'package:reviewinsight/fitur/akun/model/pengguna.dart';
import 'package:reviewinsight/fitur/akun/model/penyimpanan_email.dart';
import 'package:reviewinsight/fitur/pembuka/model/penyimpanan_onboarding.dart';

/// Pengganti penyimpanan HP yang hanya mencatat di memori.
///
/// [gagal] meniru penyimpanan HP yang rusak, kondisi yang sulit dibuat
/// dengan package aslinya.
class PenyimpananPalsu implements PenyimpananOnboarding {
  /// Membuat penyimpanan dengan status awal [selesai].
  PenyimpananPalsu({this.selesai = false, this.gagal = false});

  /// Status onboarding yang sedang tersimpan.
  bool selesai;

  /// Jika `true`, semua operasi melempar kesalahan.
  final bool gagal;

  /// Mengembalikan status tersimpan, atau gagal jika diminta.
  @override
  Future<bool> sudahSelesai() async {
    if (gagal) throw PlatformException(code: 'rusak');
    return selesai;
  }

  /// Mencatat onboarding selesai, atau gagal jika diminta.
  @override
  Future<void> tandaiSelesai() async {
    if (gagal) throw PlatformException(code: 'rusak');
    selesai = true;
  }
}

/// Memuat font Inter agar lebar teks saat pengujian sama dengan di HP.
///
/// Tanpa ini Flutter memakai font kotak khusus uji yang jauh lebih lebar.
Future<void> muatFontInter() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final pemuat = FontLoader('Inter');
  for (final tebal in ['Regular', 'SemiBold', 'Bold']) {
    pemuat.addFont(rootBundle.load('assets/font/Inter-$tebal.ttf'));
  }
  await pemuat.load();
}

/// Mengatur ukuran layar dan pembesaran teks, lalu memulihkannya setelah uji.
void aturLayar(WidgetTester tester, Size ukuran, {double skalaTeks = 1}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = ukuran;
  tester.platformDispatcher.textScaleFactorTestValue = skalaTeks;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Pengganti penyimpanan email yang hanya mencatat di memori.
class PenyimpananEmailPalsu implements PenyimpananEmail {
  /// Membuat penyimpanan dengan [email] awal.
  PenyimpananEmailPalsu({this.email, this.gagal = false});

  /// Email yang sedang tersimpan.
  String? email;

  /// Jika `true`, semua operasi melempar kesalahan.
  final bool gagal;

  /// Mengembalikan email tersimpan, atau gagal jika diminta.
  @override
  Future<String?> baca() async {
    if (gagal) throw PlatformException(code: 'rusak');
    return email;
  }

  /// Mencatat email, atau gagal jika diminta.
  @override
  Future<void> simpan(String email) async {
    if (gagal) throw PlatformException(code: 'rusak');
    this.email = email;
  }

  /// Menghapus email, atau gagal jika diminta.
  @override
  Future<void> hapus() async {
    if (gagal) throw PlatformException(code: 'rusak');
    email = null;
  }
}

/// Layanan akun tiruan yang berperan seperti API sungguhan.
///
/// Sengaja tidak menyediakan mode contoh. Setiap panggilan dicatat, dan
/// hasilnya dapat ditahan atau digagalkan.
class LayananAkunPalsu implements LayananAkun {
  /// Urutan panggilan yang diterima, beserta data yang dikirim.
  final panggilan = <String>[];

  /// Kesalahan yang dilempar oleh setiap panggilan, jika diisi.
  Object? kesalahan;

  /// Jika diisi, panggilan menunggu sampai penahan ini dilepas.
  Completer<void>? penahan;

  /// Mencatat panggilan, lalu menunggu atau gagal sesuai pengaturan.
  Future<void> _catat(String isi) async {
    panggilan.add(isi);
    await penahan?.future;
    final kesalahan = this.kesalahan;
    if (kesalahan != null) throw kesalahan;
  }

  /// Meniru masuk yang selalu mengembalikan pengguna bernama Ilham.
  @override
  Future<Pengguna> masuk({required String email, required String sandi}) async {
    await _catat('masuk $email $sandi');
    return Pengguna(nama: 'Ilham', email: email);
  }

  /// Meniru pendaftaran.
  @override
  Future<void> daftar({
    required String nama,
    required String email,
    required String sandi,
  }) => _catat('daftar $nama $email $sandi');

  /// Meniru permintaan kode.
  @override
  Future<void> mintaKode({required String email}) => _catat('kode $email');

  /// Meniru penggantian kata sandi.
  @override
  Future<void> aturUlangSandi({
    required String email,
    required String kode,
    required String sandiBaru,
  }) => _catat('atur $email $kode $sandiBaru');

  /// Meniru keluar dari akun.
  @override
  Future<void> keluar() => _catat('keluar');
}

/// Menjalankan aplikasi dengan splash singkat sampai halaman pertama tampil.
///
/// Secara bawaan onboarding dianggap selesai, sehingga langsung ke Masuk.
Future<void> bukaAplikasi(
  WidgetTester tester, {
  PenyimpananOnboarding? onboarding,
  PenyimpananEmail? email,
  LayananAkun? layanan,
}) => tester.pumpWidget(
  AplikasiReviewInsight(
    penyimpanan: onboarding ?? PenyimpananPalsu(selesai: true),
    penyimpananEmail: email ?? PenyimpananEmailPalsu(),
    layananAkun: layanan ?? LayananAkunContoh(jeda: Duration.zero),
    durasiSplash: const Duration(milliseconds: 100),
  ),
);
