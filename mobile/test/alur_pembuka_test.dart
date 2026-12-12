// Menguji alur lengkap di layar: splash, onboarding, sampai halaman masuk.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/aplikasi/aplikasi.dart';

import 'bantuan_uji.dart';

/// Mendaftarkan semua pengujian di file ini.
void main() {
  const durasi = Duration(milliseconds: 100);

  setUpAll(muatFontInter);

  /// Menjalankan aplikasi dengan splash singkat agar pengujian cepat.
  Future<void> bukaAplikasi(WidgetTester tester, PenyimpananPalsu simpan) =>
      tester.pumpWidget(
        AplikasiReviewInsight(penyimpanan: simpan, durasiSplash: durasi),
      );

  testWidgets('pengguna baru menyelesaikan onboarding dengan tombol', (
    tester,
  ) async {
    aturLayar(tester, const Size(393, 852));
    final simpan = PenyimpananPalsu();
    await bukaAplikasi(tester, simpan);
    expect(find.text('ReviewInsight'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Analisis Ulasan\ndengan AI'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Temukan\nTopik Keluhan'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Akses di Mana Saja'), findsOneWidget);
    expect(find.text('Lanjut'), findsNothing);

    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    expect(find.text('Halaman Masuk'), findsOneWidget);
    expect(simpan.selesai, isTrue);
  });

  testWidgets('menggeser layar mengganti halaman dan teks tombol', (
    tester,
  ) async {
    aturLayar(tester, const Size(393, 852));
    await bukaAplikasi(tester, PenyimpananPalsu());
    await tester.pumpAndSettle();

    for (var i = 0; i < 2; i++) {
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
    }
    expect(find.text('Mulai'), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Lanjut'), findsOneWidget);
  });

  testWidgets('onboarding tidak muncul lagi setelah dilewati', (tester) async {
    aturLayar(tester, const Size(393, 852));
    final simpan = PenyimpananPalsu();
    await bukaAplikasi(tester, simpan);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();

    // Kosongkan layar dulu agar aplikasi benar-benar dibuka dari awal.
    await tester.pumpWidget(const SizedBox());
    await bukaAplikasi(tester, simpan);
    await tester.pumpAndSettle();

    expect(find.text('Lewati'), findsNothing);
    expect(find.text('Halaman Masuk'), findsOneWidget);
  });

  testWidgets('menutup splash lebih awal membatalkan timer', (tester) async {
    await bukaAplikasi(tester, PenyimpananPalsu());

    // Tidak perlu expect: flutter_test menggagalkan uji secara otomatis jika
    // masih ada timer yang hidup setelah halaman ditutup.
    await tester.pumpWidget(const SizedBox());
  });

  // Ukuran HP umum dan HP kecil, dengan setelan huruf besar Android.
  for (final (ukuran, skala) in [
    (const Size(360, 800), 1.3),
    (const Size(320, 568), 1.0),
    (const Size(320, 568), 1.3),
  ]) {
    testWidgets('keterangan terlihat utuh di $ukuran dengan teks ${skala}x', (
      tester,
    ) async {
      aturLayar(tester, ukuran, skalaTeks: skala);
      await bukaAplikasi(tester, PenyimpananPalsu());
      await tester.pumpAndSettle();

      for (final awal in ['Ubah ribuan', 'Ketahui tema', 'Lihat hasil']) {
        final keterangan = tester.getRect(find.textContaining(awal));
        final ruang = tester.getRect(find.byType(PageView));
        expect(keterangan.bottom, lessThanOrEqualTo(ruang.bottom));

        if (awal != 'Lihat hasil') await tester.tap(find.text('Lanjut'));
        await tester.pumpAndSettle();
      }
    });
  }

  // Flutter menggagalkan uji secara otomatis jika ada tampilan yang meluap.
  for (final (ukuran, skala) in [
    (const Size(320, 480), 1.0),
    (const Size(320, 568), 2.0),
    (const Size(800, 360), 1.3),
  ]) {
    testWidgets('layar $ukuran dengan teks ${skala}x tetap bisa dipakai', (
      tester,
    ) async {
      aturLayar(tester, ukuran, skalaTeks: skala);
      await bukaAplikasi(tester, PenyimpananPalsu());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mulai'));
      await tester.pumpAndSettle();

      expect(find.text('Halaman Masuk'), findsOneWidget);
    });
  }
}
