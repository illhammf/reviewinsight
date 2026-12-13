// Menguji Detail Analisis, Detail Topik, dan menu Topik di layar.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/analisis/model/analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/rincian_analisis.dart';

import 'bantuan_uji.dart';

/// Mendaftarkan semua pengujian di file ini.
void main() {
  setUpAll(muatFontInter);

  /// Menekan tulisan [teks] yang terakhir ditemukan, lalu menunggu layar tenang.
  ///
  /// Yang terakhir dipilih karena halaman baru berada di atas halaman lama.
  Future<void> tekan(WidgetTester tester, String teks) async {
    final sasaran = find.text(teks).last;
    await tester.ensureVisible(sasaran);
    await tester.pumpAndSettle();
    await tester.tap(sasaran);
    await tester.pumpAndSettle();
  }

  /// Membuka aplikasi dan masuk sebagai akun demo.
  ///
  /// Jika [analisis] diisi, layanan analisis tiruan itu yang dipakai.
  Future<void> masuk(
    WidgetTester tester, {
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
    await tester.enterText(find.byType(TextField).first, 'demo@contoh.com');
    await tester.enterText(find.byType(TextField).last, 'demo12345');
    await tekan(tester, 'Masuk');
  }

  /// Membuka Detail Analisis milik analisis bernama [nama] dari tab Analisis.
  Future<void> bukaDetail(WidgetTester tester, String nama) async {
    await tekan(tester, 'Analisis');
    await tester.scrollUntilVisible(
      find.text(nama),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tekan(tester, nama);
  }

  /// Memastikan [teks] ada di layar, setelah menggulir jika perlu.
  Future<void> lihat(WidgetTester tester, Finder teks) async {
    await tester.ensureVisible(teks);
    await tester.pumpAndSettle();
    expect(teks, findsOneWidget);
  }

  group('detail analisis', () {
    testWidgets('Gojek dibuka dari Daftar Analisis dengan empat tab', (
      tester,
    ) async {
      await masuk(tester);
      await bukaDetail(tester, 'Ulasan Gojek');

      expect(find.text('Detail Analisis'), findsOneWidget);
      for (final tab in ['Ringkasan', 'Sentimen', 'Topik', 'Ulasan']) {
        expect(find.widgetWithText(Tab, tab), findsOneWidget, reason: tab);
      }
      expect(find.text('Gojek • 1.250 ulasan • 20 Jun 2025'), findsOneWidget);
      expect(find.text('Data contoh'), findsOneWidget);
      expect(find.text('Positif (62%)'), findsOneWidget);
      await lihat(
        tester,
        find.text(
          'Sebagian besar ulasan bernada positif (62%). Keluhan yang paling '
          'sering muncul adalah Masalah Login, yaitu 36% dari ulasan negatif.',
        ),
      );
      await lihat(tester, find.text('Hasil prediksi AI dapat keliru.'));
    });

    testWidgets('kartu Analisis Terbaru di Beranda membuka detailnya', (
      tester,
    ) async {
      await masuk(tester);

      await tekan(tester, 'Ulasan Gojek');

      expect(find.text('Detail Analisis'), findsOneWidget);
      expect(find.widgetWithText(Tab, 'Ringkasan'), findsOneWidget);
    });

    testWidgets('tab Sentimen menampilkan jumlah dan tren', (tester) async {
      final semantik = tester.ensureSemantics();
      await masuk(tester);
      await bukaDetail(tester, 'Ulasan Gojek');

      await tekan(tester, 'Sentimen');

      expect(find.text('775 ulasan'), findsOneWidget);
      expect(find.text('62%'), findsOneWidget);
      await lihat(tester, find.text('Tren Sentimen'));
      expect(
        find.bySemanticsLabel(RegExp(r'^Tren sentimen\. 1 Jun: positif 130')),
        findsOneWidget,
      );
      semantik.dispose();
    });

    testWidgets('tab Topik menghitung dari ulasan negatif', (tester) async {
      await masuk(tester);
      await bukaDetail(tester, 'Ulasan Gojek');

      await tekan(tester, 'Topik');

      expect(find.textContaining('dari ulasan negatif'), findsOneWidget);
      expect(find.text('Masalah Login'), findsOneWidget);
      expect(find.text('117 ulasan negatif (36%)'), findsOneWidget);
      await lihat(tester, find.text('52 ulasan negatif (16%)'));
    });

    testWidgets('kartu topik membuka Detail Topik, lalu kembali', (
      tester,
    ) async {
      await masuk(tester);
      await bukaDetail(tester, 'Ulasan Gojek');
      await tekan(tester, 'Topik');

      await tekan(tester, 'Masalah Login');

      expect(find.text('Detail Topik'), findsOneWidget);
      expect(
        find.text(
          'Ulasan Gojek • 117 ulasan negatif • 36% dari ulasan negatif',
        ),
        findsOneWidget,
      );
      expect(find.text('otp'), findsOneWidget);
      await lihat(
        tester,
        find.text('“Kode OTP sering tidak masuk, jadi tidak bisa login.”'),
      );
      await lihat(tester, find.textContaining('Hasil prediksi AI'));

      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
      expect(find.text('Detail Analisis'), findsOneWidget);
      expect(find.text('Masalah Login'), findsOneWidget);
    });

    testWidgets('Shopee tanpa tren dan dengan sisa ulasan negatif', (
      tester,
    ) async {
      await masuk(tester);
      await bukaDetail(tester, 'Ulasan Shopee');

      await tekan(tester, 'Sentimen');
      await lihat(
        tester,
        find.text(
          'Tren waktu tidak ditampilkan karena file tidak memiliki tanggal '
          'ulasan.',
        ),
      );

      await tekan(tester, 'Topik');
      // 210 dari 600 ulasan negatif, bukan dari 570 ulasan yang masuk topik.
      expect(find.text('210 ulasan negatif (35%)'), findsOneWidget);
      await lihat(
        tester,
        find.text('30 ulasan negatif tidak masuk topik mana pun.'),
      );
    });

    testWidgets('Traveloka diberi catatan tanggal', (tester) async {
      await masuk(tester);
      await bukaDetail(tester, 'Ulasan Traveloka');

      await tekan(tester, 'Sentimen');

      await lihat(
        tester,
        find.text(
          'Dihitung dari 520 ulasan yang memiliki tanggal, dari total 650.',
        ),
      );
    });

    testWidgets('Flip menjelaskan bahwa topik belum dibentuk', (tester) async {
      await masuk(tester);
      await bukaDetail(tester, 'Ulasan Flip');

      await lihat(tester, find.textContaining('Topik keluhan tidak dibentuk'));
      await tekan(tester, 'Topik');

      expect(find.text('Topik belum dibentuk'), findsOneWidget);
      expect(
        find.text(
          'Ulasan negatif pada analisis ini hanya 12. Topik keluhan dibentuk '
          'jika ada minimal 20 ulasan negatif.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('ulasan negatif ('), findsNothing);
    });

    testWidgets('analisis tanpa ulasan negatif diberi kalimat sendiri', (
      tester,
    ) async {
      final layanan = LayananAnalisisPalsu([
        buatAnalisis(
          1,
          'Ulasan Puas',
          const Selesai(HasilSentimen(positif: 40, netral: 5, negatif: 0)),
        ),
      ]);
      layanan.rincian[1] = const RincianAnalisis(
        topik: TopikTidakDibentuk(jumlahNegatif: 0),
      );
      await masuk(tester, analisis: layanan);
      await bukaDetail(tester, 'Ulasan Puas');

      await tekan(tester, 'Topik');

      expect(
        find.text(
          'Analisis ini tidak memiliki ulasan negatif, jadi tidak ada topik '
          'keluhan.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('hanya 0'), findsNothing);
    });

    testWidgets('tab Ulasan masih berupa penanda', (tester) async {
      await masuk(tester);
      await bukaDetail(tester, 'Ulasan Gojek');

      await tekan(tester, 'Ulasan');

      expect(
        find.text('Daftar ulasan dibuat pada tahap berikutnya.'),
        findsOneWidget,
      );
    });

    testWidgets('analisis yang belum selesai membuka Status Proses', (
      tester,
    ) async {
      await masuk(tester);

      await bukaDetail(tester, 'Ulasan DANA');

      expect(find.text('Status Proses'), findsOneWidget);
    });

    testWidgets('gagal memuat dapat dicoba lagi', (tester) async {
      const hasil = HasilSentimen(positif: 30, netral: 10, negatif: 20);
      final layanan = LayananAnalisisPalsu([
        buatAnalisis(1, 'Ulasan Asli', const Selesai(hasil)),
      ]);
      layanan.rincian[1] = RincianAnalisis(
        topik: TopikDibentuk(
          daftar: [buatTopik(1, 'Masuk Akun', 20)],
          jumlahNegatif: 20,
        ),
      );
      layanan.kesalahanRincian = TimeoutException('server lambat');
      await masuk(tester, analisis: layanan);
      await bukaDetail(tester, 'Ulasan Asli');
      expect(find.text('Data tidak dapat dimuat'), findsWidgets);

      layanan.kesalahanRincian = null;
      await tekan(tester, 'Coba lagi');

      expect(find.text('Data contoh'), findsNothing);
      await tekan(tester, 'Topik');
      expect(find.text('20 ulasan negatif (100%)'), findsOneWidget);
    });

    testWidgets('analisis yang sudah dihapus tidak ditemukan', (tester) async {
      final layanan = LayananAnalisisPalsu([
        buatAnalisis(
          1,
          'Ulasan Asli',
          const Selesai(HasilSentimen(positif: 3, netral: 1, negatif: 1)),
        ),
      ]);
      await masuk(tester, analisis: layanan);
      await bukaDetail(tester, 'Ulasan Asli');

      expect(find.text('Analisis tidak ditemukan'), findsWidgets);
      await tekan(tester, 'Kembali');

      expect(find.text('Daftar Analisis'), findsOneWidget);
    });
  });

  group('menu topik', () {
    testWidgets('menampilkan topik dari analisis selesai terbaru', (
      tester,
    ) async {
      await masuk(tester);

      await tekan(tester, 'Topik');

      expect(find.text('Topik Keluhan'), findsOneWidget);
      expect(find.text('Dari Ulasan Gojek'), findsOneWidget);
      expect(find.text('Data contoh'), findsOneWidget);
      expect(find.textContaining('dari ulasan negatif'), findsOneWidget);
      await tekan(tester, 'Fitur Pembayaran');
      expect(find.text('Detail Topik'), findsOneWidget);
      expect(find.text('saldo'), findsOneWidget);
    });

    testWidgets('berpindah ke Shopee setelah Gojek dihapus', (tester) async {
      await masuk(tester);
      await tekan(tester, 'Analisis');
      final tombol = find.byTooltip('Pilihan untuk Ulasan Gojek');
      await tester.tap(tombol);
      await tester.pumpAndSettle();
      await tekan(tester, 'Hapus');
      await tekan(tester, 'Hapus');

      await tekan(tester, 'Topik');

      expect(find.text('Dari Ulasan Shopee'), findsOneWidget);
      expect(find.text('Pengiriman Lambat'), findsOneWidget);
    });

    testWidgets('dimuat ulang saat dibuka lagi setelah Gojek dihapus', (
      tester,
    ) async {
      await masuk(tester);
      await tekan(tester, 'Topik');
      expect(find.text('Dari Ulasan Gojek'), findsOneWidget);

      await tekan(tester, 'Analisis');
      await tester.tap(find.byTooltip('Pilihan untuk Ulasan Gojek'));
      await tester.pumpAndSettle();
      await tekan(tester, 'Hapus');
      await tekan(tester, 'Hapus');
      await tekan(tester, 'Topik');

      expect(find.text('Dari Ulasan Shopee'), findsOneWidget);
      expect(find.text('Dari Ulasan Gojek'), findsNothing);
    });

    testWidgets('akun tanpa analisis selesai', (tester) async {
      await masuk(
        tester,
        analisis: LayananAnalisisPalsu([
          buatAnalisis(1, 'Ulasan Baru', const Diproses()),
        ]),
      );

      await tekan(tester, 'Topik');

      expect(find.text('Belum ada analisis yang selesai'), findsOneWidget);
    });

    testWidgets('akun baru melihat keadaan kosong', (tester) async {
      await masuk(tester, analisis: LayananAnalisisPalsu());

      await tekan(tester, 'Topik');

      expect(find.text('Belum ada analisis'), findsOneWidget);
    });
  });

  for (final (ukuran, skala) in [
    (const Size(320, 568), 1.0),
    (const Size(320, 568), 1.3),
    (const Size(360, 800), 2.0),
    (const Size(800, 360), 1.0),
  ]) {
    testWidgets('halaman detail muat di $ukuran, teks ${skala}x', (
      tester,
    ) async {
      await masuk(tester, ukuran: ukuran, skalaTeks: skala);
      await bukaDetail(tester, 'Ulasan Gojek');
      await lihat(tester, find.text('Hasil prediksi AI dapat keliru.'));

      await tekan(tester, 'Sentimen');
      await lihat(tester, find.text('Tren Sentimen'));
      await lihat(tester, find.text('Hasil prediksi AI dapat keliru.'));

      await tekan(tester, 'Topik');
      await tekan(tester, 'Tampilan & Desain');
      await lihat(tester, find.text('“Tampilan baru kurang nyaman dibaca.”'));
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      await tekan(tester, 'Ulasan');
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      await tekan(tester, 'Topik');
      await lihat(tester, find.text('Tampilan & Desain'));
    });
  }
}
