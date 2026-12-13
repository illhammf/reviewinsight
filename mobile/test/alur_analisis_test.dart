// Menguji Beranda, Daftar Analisis, dan menu bawah di layar.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/analisis/model/analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis.dart';

import 'bantuan_uji.dart';

/// Mendaftarkan semua pengujian di file ini.
void main() {
  setUpAll(muatFontInter);

  /// Menekan tulisan [teks] dan menunggu layar tenang.
  Future<void> tekan(WidgetTester tester, String teks) async {
    await tester.ensureVisible(find.text(teks));
    await tester.pumpAndSettle();
    await tester.tap(find.text(teks));
    await tester.pumpAndSettle();
  }

  /// Mengisi formulir Masuk dengan [email], lalu masuk.
  Future<void> masuk(
    WidgetTester tester, [
    String email = 'demo@contoh.com',
  ]) async {
    final kolom = find.byType(TextField);
    await tester.enterText(kolom.first, email);
    await tester.enterText(kolom.last, 'demo12345');
    await tekan(tester, 'Masuk');
  }

  /// Membuka aplikasi sampai Beranda pada layar berukuran [ukuran].
  Future<void> bukaBeranda(
    WidgetTester tester, {
    String email = 'demo@contoh.com',
    Size ukuran = const Size(393, 852),
    double skalaTeks = 1,
    LayananAnalisis? analisis,
  }) async {
    aturLayar(tester, ukuran, skalaTeks: skalaTeks);
    await bukaAplikasi(
      tester,
      analisis: analisis,
      layanan: analisis == null ? null : LayananAkunPalsu(),
    );
    await tester.pumpAndSettle();
    await masuk(tester, email);
  }

  /// Menggulir halaman sampai [sasaran] terlihat. [arah] negatif berarti naik.
  Future<void> gulirKe(
    WidgetTester tester,
    Finder sasaran, [
    double arah = 100,
  ]) async {
    await tester.scrollUntilVisible(
      sasaran,
      arah,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  /// Memilih Hapus dari menu milik [nama]. Pertanyaannya belum dijawab.
  Future<void> pilihHapus(WidgetTester tester, String nama) async {
    final tombol = find.byTooltip('Pilihan untuk $nama');
    await gulirKe(tester, tombol);
    await tester.tap(tombol);
    await tester.pumpAndSettle();
    await tekan(tester, 'Hapus');
  }

  group('beranda', () {
    testWidgets('menampilkan analisis selesai yang terbaru', (tester) async {
      await bukaBeranda(tester);

      expect(find.text('Halo, Pengguna Demo!'), findsOneWidget);
      expect(find.text('Ringkasan dari Ulasan Gojek'), findsOneWidget);
      for (final teks in ['1.250', '62%', '12%', '26%', '775 ulasan']) {
        expect(find.text(teks), findsOneWidget, reason: teks);
      }
      expect(find.text('Hasil prediksi AI dapat keliru.'), findsOneWidget);
      expect(find.text('Data contoh'), findsOneWidget);
    });

    testWidgets('analisis yang belum selesai membuka daftar', (tester) async {
      await bukaBeranda(tester);

      await tekan(tester, '2 analisis belum selesai');

      expect(find.text('Daftar Analisis'), findsOneWidget);
    });

    testWidgets('akun baru melihat keadaan kosong', (tester) async {
      await bukaBeranda(tester, analisis: LayananAnalisisPalsu());

      expect(find.text('Belum ada analisis'), findsOneWidget);
      expect(find.text('Analisis Baru'), findsOneWidget);
      expect(find.text('0%'), findsNothing);
    });

    testWidgets('data dari API tidak diberi label contoh', (tester) async {
      await bukaBeranda(
        tester,
        analisis: LayananAnalisisPalsu([
          buatAnalisis(
            1,
            'Ulasan Asli',
            const Selesai(HasilSentimen(positif: 5, netral: 3, negatif: 2)),
          ),
        ]),
      );

      expect(find.text('Ringkasan dari Ulasan Asli'), findsOneWidget);
      expect(find.text('Data contoh'), findsNothing);
    });

    testWidgets('gagal memuat dapat dicoba lagi', (tester) async {
      await bukaBeranda(tester, email: 'gagal@contoh.com');
      expect(find.text('Data tidak dapat dimuat'), findsOneWidget);

      await tekan(tester, 'Coba lagi');

      expect(find.text('Ringkasan dari Ulasan Blibli'), findsOneWidget);
    });

    testWidgets('nama aplikasi tidak menyusut pada huruf besar', (
      tester,
    ) async {
      await bukaBeranda(tester, ukuran: const Size(360, 800), skalaTeks: 2);

      expect(
        tester.getRect(find.text('ReviewInsight')).height,
        greaterThan(tester.getRect(find.text('Data contoh')).height),
      );
    });

    testWidgets('putaran tampil selama data dimuat', (tester) async {
      final analisis = LayananAnalisisPalsu()..penahan = Completer();
      aturLayar(tester, const Size(393, 852));
      await bukaAplikasi(
        tester,
        layanan: LayananAkunPalsu(),
        analisis: analisis,
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'a@contoh.com');
      await tester.enterText(find.byType(TextField).last, 'demo12345');
      await tester.tap(find.text('Masuk'));
      // Putaran tidak pernah berhenti, jadi pumpAndSettle tidak bisa dipakai.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      analisis.penahan!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Belum ada analisis'), findsOneWidget);
    });
  });

  group('daftar analisis', () {
    testWidgets('menampilkan semua status beserta alasannya', (tester) async {
      await bukaBeranda(tester, ukuran: const Size(393, 1200));
      await tekan(tester, 'Analisis');

      expect(find.text('Menunggu'), findsOneWidget);
      expect(find.text('Diproses'), findsOneWidget);
      expect(find.text('Selesai'), findsNWidgets(3));
      expect(find.text('Gagal'), findsOneWidget);
      expect(find.textContaining('Proses analisis terhenti'), findsOneWidget);
      expect(find.text('Gojek • 1.250 ulasan • 20 Jun 2025'), findsOneWidget);
      // Jumlah ulasan belum pasti selama analisis belum selesai.
      expect(find.text('DANA • 21 Jun 2025'), findsOneWidget);
    });

    testWidgets('mencari dan menghapus kata pencarian', (tester) async {
      await bukaBeranda(tester);
      await tekan(tester, 'Analisis');

      await tester.enterText(find.byType(TextField), 'shopee');
      await tester.pumpAndSettle();
      expect(find.text('Ulasan Shopee'), findsOneWidget);
      expect(find.text('Ulasan Gojek'), findsNothing);

      await tester.enterText(find.byType(TextField), 'xyz');
      await tester.pumpAndSettle();
      expect(find.text('Tidak ada analisis yang cocok'), findsOneWidget);

      await tester.tap(find.byTooltip('Hapus pencarian'));
      await tester.pumpAndSettle();
      expect(find.text('Ulasan Gojek'), findsOneWidget);
    });

    testWidgets('batal menghapus mempertahankan kartu', (tester) async {
      await bukaBeranda(tester);
      await tekan(tester, 'Analisis');
      await pilihHapus(tester, 'Ulasan Gojek');
      expect(find.text('Hapus Ulasan Gojek?'), findsOneWidget);

      await tekan(tester, 'Batal');

      expect(find.text('Ulasan Gojek'), findsOneWidget);
    });

    testWidgets('menutup pertanyaan dengan tombol kembali tidak menghapus', (
      tester,
    ) async {
      await bukaBeranda(tester);
      await tekan(tester, 'Analisis');
      await pilihHapus(tester, 'Ulasan Gojek');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Hapus Ulasan Gojek?'), findsNothing);
      expect(find.text('Ulasan Gojek'), findsOneWidget);
    });

    testWidgets('hapus ikut memperbarui Beranda', (tester) async {
      await bukaBeranda(tester);
      await tekan(tester, 'Analisis');
      await pilihHapus(tester, 'Ulasan Gojek');
      await tekan(tester, 'Hapus');

      expect(find.text('Ulasan Gojek'), findsNothing);
      expect(find.text('Analisis dihapus.'), findsOneWidget);

      await tekan(tester, 'Beranda');
      expect(find.text('Ringkasan dari Ulasan Shopee'), findsOneWidget);
    });

    testWidgets('menghapus semuanya memunculkan keadaan kosong', (
      tester,
    ) async {
      await bukaBeranda(tester);
      await tekan(tester, 'Analisis');
      for (final nama in [
        'BRImo',
        'DANA',
        'Gojek',
        'Shopee',
        'Tokopedia',
        'Traveloka',
      ]) {
        await pilihHapus(tester, 'Ulasan $nama');
        await tekan(tester, 'Hapus');
      }

      expect(find.text('Belum ada analisis'), findsOneWidget);
      await tekan(tester, 'Beranda');
      expect(find.text('Belum ada analisis'), findsOneWidget);
    });

    testWidgets('daftar dimuat ulang saat ditarik ke bawah', (tester) async {
      final analisis = LayananAnalisisPalsu([
        buatAnalisis(1, 'Ulasan Lama', const Diproses()),
      ]);
      await bukaBeranda(tester, analisis: analisis);
      await tekan(tester, 'Analisis');
      analisis.data.insert(0, buatAnalisis(2, 'Ulasan Baru', const Menunggu()));

      await tester.fling(find.text('Ulasan Lama'), const Offset(0, 300), 1000);
      await tester.pumpAndSettle();

      expect(find.text('Ulasan Baru'), findsOneWidget);
    });
  });

  group('menu bawah', () {
    testWidgets('halaman yang belum dibuat berupa penanda', (tester) async {
      await bukaBeranda(tester);
      await tekan(tester, 'Analisis Baru');
      expect(find.textContaining('tahap berikutnya'), findsOneWidget);
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      await tekan(tester, 'Ulasan Gojek');
      expect(find.text('Detail Analisis'), findsOneWidget);
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      await tekan(tester, 'Topik');
      expect(find.textContaining('tahap berikutnya'), findsOneWidget);
    });

    testWidgets('tombol kembali membuka Beranda sebelum menutup aplikasi', (
      tester,
    ) async {
      final perintahSistem = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (panggilan) async {
          perintahSistem.add(panggilan.method);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await bukaBeranda(tester);
      await tekan(tester, 'Profil');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Halo, Pengguna Demo!'), findsOneWidget);
      expect(perintahSistem, isNot(contains('SystemNavigator.pop')));

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(perintahSistem, contains('SystemNavigator.pop'));
    });

    testWidgets('akun berikutnya tidak melihat data akun sebelumnya', (
      tester,
    ) async {
      await bukaBeranda(tester);
      await tekan(tester, 'Profil');
      expect(find.text('demo@contoh.com'), findsOneWidget);
      await tekan(tester, 'Keluar');

      await masuk(tester, 'gagal@contoh.com');
      await tekan(tester, 'Coba lagi');
      await tekan(tester, 'Analisis');

      expect(find.text('Ulasan Blibli'), findsOneWidget);
      expect(find.text('Ulasan Gojek'), findsNothing);
    });
  });

  for (final (ukuran, skala) in [
    (const Size(320, 568), 1.0),
    (const Size(320, 568), 1.3),
    (const Size(360, 800), 2.0),
    (const Size(800, 360), 1.0),
  ]) {
    testWidgets('semua halaman muat di $ukuran, teks ${skala}x', (
      tester,
    ) async {
      await bukaBeranda(tester, ukuran: ukuran, skalaTeks: skala);
      await gulirKe(tester, find.text('Analisis Baru'));

      await tekan(tester, 'Analisis');
      await pilihHapus(tester, 'Ulasan Traveloka');
      await tekan(tester, 'Hapus');
      expect(find.text('Analisis dihapus.'), findsOneWidget);

      // Kartu hasil pencarian tetap terlihat saat keyboard terbuka.
      await gulirKe(tester, find.byType(TextField), -200);
      await tester.enterText(find.byType(TextField), 'gojek');
      tester.view.viewInsets = FakeViewPadding(bottom: ukuran.height * 0.4);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Ulasan Gojek'));
      await tester.pumpAndSettle();
      expect(find.text('Ulasan Gojek').hitTestable(), findsOneWidget);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();

      await tekan(tester, 'Topik');
      await tekan(tester, 'Profil');
      await tekan(tester, 'Keluar');
      expect(find.text('Masuk ke akun Anda'), findsOneWidget);
    });
  }
}
