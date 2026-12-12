// Alat bantu yang dipakai bersama oleh beberapa file pengujian.
// Nama file tidak berakhiran _test.dart karena tidak berisi uji.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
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
