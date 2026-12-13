// Menguji logika tombol Keluar di halaman Profil.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/profil/presenter/presenter_profil.dart';
import 'package:reviewinsight/fitur/profil/tampilan/kontrak_profil.dart';

import 'bantuan_uji.dart';

/// Tampilan tiruan yang menghitung perpindahan ke halaman Masuk.
class _TampilanPencatat implements TampilanProfil {
  /// Banyaknya perintah membuka halaman Masuk.
  int jumlahBukaMasuk = 0;

  /// Mencatat satu perintah.
  @override
  void bukaMasuk() => jumlahBukaMasuk++;
}

/// Mendaftarkan semua pengujian di file ini.
void main() {
  late _TampilanPencatat tampilan;
  late LayananAkunPalsu layanan;
  late PresenterProfil presenter;

  setUp(() {
    tampilan = _TampilanPencatat();
    layanan = LayananAkunPalsu();
    presenter = PresenterProfil(tampilan: tampilan, layanan: layanan);
  });

  test('keluar mengakhiri sesi lalu kembali ke halaman masuk', () async {
    await presenter.keluar();

    expect(layanan.panggilan, ['keluar']);
    expect(tampilan.jumlahBukaMasuk, 1);
  });

  test('tetap keluar walaupun layanan sedang gangguan', () async {
    layanan.kesalahan = TimeoutException('server lambat');

    await presenter.keluar();

    expect(tampilan.jumlahBukaMasuk, 1);
  });

  test('ketukan ganda hanya keluar satu kali', () async {
    await Future.wait([presenter.keluar(), presenter.keluar()]);

    expect(layanan.panggilan, ['keluar']);
    expect(tampilan.jumlahBukaMasuk, 1);
  });
}
