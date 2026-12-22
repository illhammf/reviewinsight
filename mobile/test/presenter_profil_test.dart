// Menguji logika tombol Keluar di halaman Profil.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/profil/presenter/presenter_profil.dart';
import 'package:reviewinsight/fitur/profil/tampilan/kontrak_profil.dart';

import 'bantuan_uji.dart';

/// Tampilan tiruan yang mencatat pertanyaan dan perpindahan ke halaman Masuk.
class _TampilanPencatat implements TampilanProfil {
  /// Jawaban pengguna atas pertanyaan "Keluar dari akun?".
  bool jawaban = true;

  /// Jika diisi, pertanyaan baru dijawab setelah penahan ini dilepas.
  Completer<void>? penahan;

  /// Banyaknya pertanyaan yang ditampilkan.
  int jumlahTanya = 0;

  /// Banyaknya perintah membuka halaman Masuk.
  int jumlahBukaMasuk = 0;

  /// Mencatat pertanyaan, lalu menjawab sesuai [jawaban].
  @override
  Future<bool> konfirmasiKeluar() async {
    jumlahTanya++;
    await penahan?.future;
    return jawaban;
  }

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

  test(
    'keluar bertanya dulu, lalu mengakhiri sesi dan membuka Masuk',
    () async {
      await presenter.keluar();

      expect(tampilan.jumlahTanya, 1);
      expect(layanan.panggilan, ['keluar']);
      expect(tampilan.jumlahBukaMasuk, 1);
    },
  );

  test('batal tidak mengakhiri sesi, dan bisa dicoba lagi', () async {
    tampilan.jawaban = false;
    await presenter.keluar();

    expect(layanan.panggilan, isEmpty);
    expect(tampilan.jumlahBukaMasuk, 0);

    tampilan.jawaban = true;
    await presenter.keluar();
    expect(layanan.panggilan, ['keluar']);
  });

  test('tetap keluar walaupun layanan sedang gangguan', () async {
    layanan.kesalahan = TimeoutException('server lambat');

    await presenter.keluar();

    expect(tampilan.jumlahBukaMasuk, 1);
  });

  test('ketukan ganda hanya bertanya dan keluar satu kali', () async {
    tampilan.penahan = Completer();
    final pertama = presenter.keluar();
    final kedua = presenter.keluar();
    tampilan.penahan!.complete();
    await Future.wait([pertama, kedua]);

    expect(tampilan.jumlahTanya, 1);
    expect(layanan.panggilan, ['keluar']);
    expect(tampilan.jumlahBukaMasuk, 1);
  });

  test('halaman yang ditutup saat pertanyaan terbuka tidak keluar', () async {
    tampilan.penahan = Completer();
    final proses = presenter.keluar();
    presenter.tutup();
    tampilan.penahan!.complete();
    await proses;

    expect(layanan.panggilan, isEmpty);
    expect(tampilan.jumlahBukaMasuk, 0);
  });
}
