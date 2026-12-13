// Menguji alur akun di layar: daftar, masuk, lupa kata sandi, dan keluar.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/akun/model/layanan_akun.dart';
import 'package:reviewinsight/fitur/akun/model/layanan_akun_contoh.dart';
import 'package:reviewinsight/fitur/akun/model/penyimpanan_email.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'bantuan_uji.dart';

/// Mendaftarkan semua pengujian di file ini.
void main() {
  setUpAll(muatFontInter);

  /// Membuka halaman masuk pada layar berukuran [ukuran].
  Future<void> bukaMasuk(
    WidgetTester tester, {
    Size ukuran = const Size(393, 852),
    double skalaTeks = 1,
    LayananAkun? layanan,
    PenyimpananEmail? email,
  }) async {
    aturLayar(tester, ukuran, skalaTeks: skalaTeks);
    await bukaAplikasi(tester, layanan: layanan, email: email);
    await tester.pumpAndSettle();
  }

  /// Mengisi kolom berlabel [label].
  Future<void> isi(WidgetTester tester, String label, String teks) async {
    final kolom = find.widgetWithText(TextField, label);
    await tester.ensureVisible(kolom);
    await tester.enterText(kolom, teks);
  }

  /// Menekan tulisan [teks] dan menunggu layar tenang.
  Future<void> tekan(WidgetTester tester, String teks) async {
    await tester.ensureVisible(find.text(teks));
    await tester.pumpAndSettle();
    await tester.tap(find.text(teks));
    await tester.pumpAndSettle();
  }

  testWidgets('daftar, masuk, lalu keluar', (tester) async {
    await bukaMasuk(tester);

    await tekan(tester, 'Daftar');
    await isi(tester, 'Nama Lengkap', 'Ilham');
    await isi(tester, 'Email', 'ilham@contoh.com');
    await isi(tester, 'Kata Sandi', 'rahasia123');
    await isi(tester, 'Konfirmasi Kata Sandi', 'rahasia123');
    await tekan(tester, 'Daftar');

    expect(find.text('Masuk ke akun Anda'), findsOneWidget);
    expect(find.text('ilham@contoh.com'), findsOneWidget);
    await isi(tester, 'Kata Sandi', 'rahasia123');
    await tekan(tester, 'Masuk');
    expect(find.text('Halo, Ilham!'), findsOneWidget);

    // Tidak ada halaman lain di belakang Beranda, jadi tombol kembali tidak
    // membuka halaman masuk.
    expect(
      tester.state<NavigatorState>(find.byType(Navigator)).canPop(),
      false,
    );

    await tekan(tester, 'Profil');
    await tekan(tester, 'Keluar');
    expect(find.text('Masuk ke akun Anda'), findsOneWidget);
  });

  testWidgets('lupa kata sandi sampai masuk dengan sandi baru', (tester) async {
    final layanan = LayananAkunContoh(jeda: Duration.zero);
    await bukaMasuk(tester, layanan: layanan);

    await tekan(tester, 'Lupa kata sandi?');
    await isi(tester, 'Email', 'demo@contoh.com');
    await tekan(tester, 'Kirim kode verifikasi');

    final kode = layanan.kodeContoh('demo@contoh.com')!;
    expect(find.textContaining('Mode contoh'), findsOneWidget);
    expect(find.textContaining(kode), findsOneWidget);

    await isi(tester, 'Kode Verifikasi', kode);
    await isi(tester, 'Kata Sandi Baru', 'sandi-baru');
    await isi(tester, 'Konfirmasi Kata Sandi Baru', 'sandi-baru');
    await tekan(tester, 'Simpan kata sandi');

    expect(find.text('Masuk ke akun Anda'), findsOneWidget);
    await isi(tester, 'Kata Sandi', 'sandi-baru');
    await tekan(tester, 'Masuk');
    expect(find.text('Halo, Pengguna Demo!'), findsOneWidget);
  });

  testWidgets('kirim ulang mengganti kode yang ditampilkan', (tester) async {
    final layanan = LayananAkunContoh(jeda: Duration.zero);
    await bukaMasuk(tester, layanan: layanan);
    await tekan(tester, 'Lupa kata sandi?');
    await isi(tester, 'Email', 'demo@contoh.com');
    await tekan(tester, 'Kirim kode verifikasi');
    final lama = layanan.kodeContoh('demo@contoh.com')!;

    await tekan(tester, 'Kirim ulang kode');

    expect(find.textContaining(lama), findsNothing);
    expect(
      find.textContaining(layanan.kodeContoh('demo@contoh.com')!),
      findsOneWidget,
    );
  });

  testWidgets('mode contoh tidak muncul saat memakai layanan API', (
    tester,
  ) async {
    await bukaMasuk(tester, layanan: LayananAkunPalsu());
    await tekan(tester, 'Lupa kata sandi?');
    await isi(tester, 'Email', 'demo@contoh.com');
    await tekan(tester, 'Kirim kode verifikasi');

    expect(find.text('Atur Ulang Kata Sandi'), findsOneWidget);
    expect(find.textContaining('Mode contoh'), findsNothing);
  });

  testWidgets('menekan kembali saat pendaftaran diproses tetap aman', (
    tester,
  ) async {
    final layanan = LayananAkunPalsu()..penahan = Completer<void>();
    await bukaMasuk(tester, layanan: layanan);
    await tekan(tester, 'Daftar');
    await isi(tester, 'Nama Lengkap', 'Ilham');
    await isi(tester, 'Email', 'ilham@contoh.com');
    await isi(tester, 'Kata Sandi', 'rahasia123');
    await isi(tester, 'Konfirmasi Kata Sandi', 'rahasia123');
    await tester.ensureVisible(find.text('Daftar'));
    await tester.tap(find.text('Daftar'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    // Jawaban datang ketika halaman Daftar masih bergerak menutup.
    layanan.penahan!.complete();
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke akun Anda'), findsOneWidget);
  });

  testWidgets('kesalahan isian hilang saat diperbaiki', (tester) async {
    await bukaMasuk(tester);
    await tekan(tester, 'Masuk');
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
    expect(find.textContaining('email yang benar'), findsOneWidget);

    await isi(tester, 'Kata Sandi', 'r');
    await tester.pump();

    expect(find.text('Kata sandi wajib diisi.'), findsNothing);
    expect(find.textContaining('email yang benar'), findsOneWidget);
  });

  testWidgets('tombol mata menampilkan dan menyembunyikan sandi', (
    tester,
  ) async {
    await bukaMasuk(tester);

    /// Membaca apakah isi kolom kata sandi sedang disamarkan.
    bool disamarkan() => tester
        .widget<TextField>(find.widgetWithText(TextField, 'Kata Sandi'))
        .obscureText;

    expect(disamarkan(), isTrue);
    await tester.tap(find.byTooltip('Tampilkan kata sandi'));
    await tester.pump();
    expect(disamarkan(), isFalse);
    await tester.tap(find.byTooltip('Sembunyikan kata sandi'));
    await tester.pump();
    expect(disamarkan(), isTrue);
  });

  testWidgets('kolom sandi memberi petunjuk kepada pengelola kata sandi', (
    tester,
  ) async {
    await bukaMasuk(tester);

    /// Membaca petunjuk isi otomatis pada kolom berlabel [label].
    Iterable<String>? petunjuk(String label) => tester
        .widget<TextField>(find.widgetWithText(TextField, label))
        .autofillHints;

    expect(petunjuk('Email'), contains(AutofillHints.username));
    expect(petunjuk('Kata Sandi'), [AutofillHints.password]);

    await tekan(tester, 'Daftar');
    expect(petunjuk('Kata Sandi'), [AutofillHints.newPassword]);
    expect(petunjuk('Konfirmasi Kata Sandi'), [AutofillHints.newPassword]);
  });

  testWidgets('ingat saya menyimpan email, bukan kata sandi', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await bukaMasuk(tester, email: PenyimpananEmailLokal());
    await isi(tester, 'Email', 'demo@contoh.com');
    await isi(tester, 'Kata Sandi', 'demo12345');
    await tekan(tester, 'Ingat saya');
    await tekan(tester, 'Masuk');
    expect(find.text('Halo, Pengguna Demo!'), findsOneWidget);

    final data = await SharedPreferences.getInstance();
    final semuaNilai = [for (final k in data.getKeys()) '${data.get(k)}'];
    expect(semuaNilai, ['demo@contoh.com']);

    await tekan(tester, 'Profil');
    await tekan(tester, 'Keluar');
    expect(find.text('demo@contoh.com'), findsOneWidget);
    expect(find.text('demo12345'), findsNothing);
  });

  // Tinggi 568 dikurangi keyboard 260 adalah keadaan paling sempit yang diuji.
  for (final (ukuran, skala, keyboard) in [
    (const Size(320, 568), 1.3, 0.0),
    (const Size(320, 568), 1.0, 260.0),
    (const Size(360, 800), 2.0, 300.0),
  ]) {
    testWidgets('semua halaman muat di $ukuran, teks ${skala}x, '
        'keyboard $keyboard', (tester) async {
      await bukaMasuk(tester, ukuran: ukuran, skalaTeks: skala);
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pumpAndSettle();

      await tekan(tester, 'Daftar');
      await tekan(tester, 'Daftar');
      // hitTestable memastikan pesannya terlihat, bukan tergulir ke luar layar.
      expect(
        find.text('Nama lengkap wajib diisi.').hitTestable(),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      await tekan(tester, 'Lupa kata sandi?');
      await isi(tester, 'Email', 'demo@contoh.com');
      await tekan(tester, 'Kirim kode verifikasi');
      await tekan(tester, 'Simpan kata sandi');
      expect(
        find.text('Kode terdiri dari 6 angka.').hitTestable(),
        findsOneWidget,
      );
    });
  }
}
