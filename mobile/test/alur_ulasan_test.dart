// Menguji tab Ulasan, halaman Ulasan Topik, dan Detail Ulasan di layar.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/analisis/model/analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/rincian_analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/ulasan.dart';
import 'package:reviewinsight/fitur/ulasan/tampilan/daftar_ulasan.dart';
import 'package:reviewinsight/fitur/ulasan/tampilan/kartu_ulasan.dart';

import 'bantuan_uji.dart';

/// Mendaftarkan semua pengujian di file ini.
void main() {
  setUpAll(muatFontInter);

  /// Menggulir sampai [sasaran] berada di tengah layar.
  ///
  /// Tidak memakai `ensureVisible` bawaan, karena itu meletakkan sasaran di
  /// tepi atas daftar, yaitu di bawah deretan tab yang menempel, sehingga
  /// tidak bisa ditekan.
  Future<void> tampakkan(WidgetTester tester, Finder sasaran) async {
    await Scrollable.ensureVisible(tester.element(sasaran), alignment: 0.5);
    await tester.pumpAndSettle();
  }

  /// Menekan [sasaran], lalu menunggu layar tenang.
  Future<void> tekanSasaran(WidgetTester tester, Finder sasaran) async {
    await tampakkan(tester, sasaran);
    await tester.tap(sasaran);
    await tester.pumpAndSettle();
  }

  /// Menekan tulisan [teks] yang terakhir ditemukan.
  ///
  /// Yang terakhir dipilih karena halaman baru berada di atas halaman lama.
  Future<void> tekan(WidgetTester tester, String teks) =>
      tekanSasaran(tester, find.text(teks).last);

  /// Menekan chip sentimen bertuliskan [nama].
  Future<void> pilihChip(WidgetTester tester, String nama) =>
      tekanSasaran(tester, find.widgetWithText(ChoiceChip, nama));

  /// Mengetik [kata] di kolom cari, lalu menunggu jeda cari selesai.
  Future<void> ketik(WidgetTester tester, String kata) async {
    await tester.enterText(find.byType(TextField), kata);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
  }

  /// Bagian yang dapat digulir milik daftar ulasan.
  Finder gulirUlasan() => find
      .descendant(
        of: find.byType(DaftarUlasan),
        matching: find.byType(Scrollable),
      )
      .first;

  /// Memastikan [teks] ada di layar, setelah menggulir jika perlu.
  ///
  /// Isi daftar yang jauh dari layar belum disusun, jadi daftar paling atas
  /// digulir dulu sampai [teks] muncul.
  Future<void> lihat(WidgetTester tester, Finder teks) async {
    if (teks.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        teks,
        200,
        scrollable: find.byType(Scrollable).last,
      );
    }
    await tampakkan(tester, teks);
    expect(teks.hitTestable(), findsOneWidget);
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

  /// Membuka Detail Analisis bernama [nama] dari tab Analisis, lalu
  /// membuka [tab].
  Future<void> buka(
    WidgetTester tester,
    String nama, {
    String tab = 'Ulasan',
  }) async {
    await tekan(tester, 'Analisis');
    await tester.scrollUntilVisible(
      find.text(nama),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tekan(tester, nama);
    await tekan(tester, tab);
  }

  /// Menekan tombol kembali di bilah judul.
  Future<void> kembali(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
  }

  /// Layanan tiruan berisi analisis Gojek yang selesai dengan [ulasan].
  LayananAnalisisPalsu layananGojek(List<Ulasan> ulasan) =>
      LayananAnalisisPalsu([
          buatAnalisis(
            4,
            'Ulasan Gojek',
            const Selesai(HasilSentimen(positif: 1, netral: 1, negatif: 1)),
            aplikasi: 'Gojek',
          ),
        ])
        ..rincian[4] = const RincianAnalisis(
          topik: TopikTidakDibentuk(jumlahNegatif: 1),
        )
        ..ulasan[4] = ulasan;

  group('tab ulasan', () {
    testWidgets('Gojek menampilkan kolom cari, chip, dan kartu ulasan', (
      tester,
    ) async {
      final semantik = tester.ensureSemantics();
      await masuk(tester);

      await buka(tester, 'Ulasan Gojek');

      expect(find.text('Cari ulasan...'), findsOneWidget);
      expect(find.byType(ChoiceChip), findsNWidgets(4));
      expect(
        tester.getSemantics(find.widgetWithText(ChoiceChip, 'Semua')),
        isSemantics(isSelected: true),
      );
      expect(find.text('1.250 ulasan'), findsOneWidget);
      expect(find.byType(KartuUlasan), findsWidgets);
      semantik.dispose();
    });

    testWidgets('chip Negatif menyaring ulasan dan mengubah jumlahnya', (
      tester,
    ) async {
      await masuk(tester);
      await buka(tester, 'Ulasan Gojek');

      await pilihChip(tester, 'Negatif');

      expect(find.text('325 ulasan ditemukan'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(KartuUlasan),
          matching: find.text('Positif'),
        ),
        findsNothing,
      );

      await pilihChip(tester, 'Semua');
      expect(find.text('1.250 ulasan'), findsOneWidget);
    });

    testWidgets('kata kunci "otp" menemukan ulasan tentang OTP', (
      tester,
    ) async {
      await masuk(tester);
      await buka(tester, 'Ulasan Gojek');

      await ketik(tester, 'otp');

      expect(find.textContaining('ulasan ditemukan'), findsOneWidget);
      expect(
        find.text('“Kode OTP sering tidak masuk, jadi tidak bisa login.”'),
        findsOneWidget,
      );
    });

    testWidgets('pencarian tanpa hasil dibedakan dari belum ada ulasan', (
      tester,
    ) async {
      await masuk(tester);
      await buka(tester, 'Ulasan Gojek');

      await ketik(tester, 'zzqx');

      expect(find.text('Tidak ada ulasan yang cocok'), findsOneWidget);
      expect(
        find.text('Coba kata lain atau pilih sentimen lain.'),
        findsOneWidget,
      );
      // Kolom cari dan chip tetap ada agar pencariannya bisa diubah.
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byType(ChoiceChip), findsNWidgets(4));

      await tester.tap(find.byTooltip('Hapus pencarian'));
      await tester.pumpAndSettle();
      expect(find.text('1.250 ulasan'), findsOneWidget);
    });

    testWidgets('analisis tanpa ulasan menampilkan belum ada ulasan', (
      tester,
    ) async {
      await masuk(tester, analisis: layananGojek([]));

      await buka(tester, 'Ulasan Gojek');

      expect(find.text('Belum ada ulasan'), findsOneWidget);
      expect(find.text('Analisis ini tidak memiliki ulasan.'), findsOneWidget);
    });

    testWidgets('kata kunci dan ulasan tetap tersimpan setelah berpindah tab', (
      tester,
    ) async {
      final layanan = layananGojek(buatUlasan(45));
      await masuk(tester, analisis: layanan);
      await buka(tester, 'Ulasan Gojek');
      await ketik(tester, '4');
      // Tombol cari di keyboard melepas fokus kolom cari. Kolom yang masih
      // fokus menahan daftarnya sendiri agar tidak dibuang, jadi tanpa
      // langkah ini pengujian lulus walaupun daftar tidak disimpan.
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      final jumlahPermintaan = layanan.permintaanUlasan.length;

      await tekan(tester, 'Ringkasan');
      await tekan(tester, 'Ulasan');

      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        '4',
      );
      // "Ulasan 4", "Ulasan 14", 24, 34, dan 40 sampai 45.
      expect(find.text('10 ulasan ditemukan'), findsOneWidget);
      // Ulasan tidak dimuat ulang saat kembali ke tab Ulasan.
      expect(layanan.permintaanUlasan, hasLength(jumlahPermintaan));
    });

    testWidgets('menggulir ke bawah memuat ulasan berikutnya sampai habis', (
      tester,
    ) async {
      final layanan = layananGojek(buatUlasan(45));
      await masuk(tester, analisis: layanan);
      await buka(tester, 'Ulasan Gojek');
      expect(find.text('45 ulasan'), findsOneWidget);
      // Halaman kedua belum diminta sebelum daftar digulir.
      expect(layanan.permintaanUlasan, hasLength(1));

      await tester.scrollUntilVisible(
        find.text('Semua ulasan sudah ditampilkan.'),
        300,
        scrollable: gulirUlasan(),
      );

      expect(find.text('“Ulasan 45”'), findsOneWidget);
      expect([for (final p in layanan.permintaanUlasan) p.halaman], [1, 2, 3]);
      await lihat(tester, find.text('Hasil prediksi AI dapat keliru.'));
    });

    testWidgets('layar yang belum penuh langsung memuat halaman berikutnya', (
      tester,
    ) async {
      final layanan = layananGojek(buatUlasan(10))..ukuranHalaman = 2;
      await masuk(tester, analisis: layanan);

      await buka(tester, 'Ulasan Gojek');

      // Dua ulasan belum memenuhi layar, jadi halaman berikutnya diminta
      // tanpa menunggu digulir.
      expect(layanan.permintaanUlasan.length, greaterThan(1));
      expect(find.text('“Ulasan 3”'), findsOneWidget);
    });

    testWidgets('halaman berikutnya yang gagal dapat dicoba lagi', (
      tester,
    ) async {
      final layanan = layananGojek(buatUlasan(45));
      await masuk(tester, analisis: layanan);
      await buka(tester, 'Ulasan Gojek');
      layanan.kesalahanUlasan = TimeoutException('lambat');

      await tester.scrollUntilVisible(
        find.text('Ulasan berikutnya gagal dimuat'),
        300,
        scrollable: gulirUlasan(),
      );
      await tester.drag(gulirUlasan(), const Offset(0, -300));
      await tester.pumpAndSettle();

      // Ulasan yang sudah tampil tetap ada, dan menggulir tidak meminta ulang.
      expect(find.text('“Ulasan 20”'), findsOneWidget);
      expect(layanan.permintaanUlasan, hasLength(2));

      layanan.kesalahanUlasan = null;
      await tekan(tester, 'Coba lagi');
      await tester.scrollUntilVisible(
        find.text('“Ulasan 40”'),
        300,
        scrollable: gulirUlasan(),
      );
      expect(find.text('Ulasan berikutnya gagal dimuat'), findsNothing);
    });

    testWidgets('halaman pertama yang gagal dapat dicoba lagi', (tester) async {
      final layanan = layananGojek(buatUlasan(2))
        ..kesalahanUlasan = TimeoutException('lambat');
      await masuk(tester, analisis: layanan);
      await buka(tester, 'Ulasan Gojek');
      expect(find.text('Data tidak dapat dimuat'), findsOneWidget);

      layanan.kesalahanUlasan = null;
      await tekan(tester, 'Coba lagi');

      expect(find.text('2 ulasan'), findsOneWidget);
    });

    testWidgets('Flip menampilkan kartu tanpa bintang dan tanpa tanggal', (
      tester,
    ) async {
      await masuk(tester);

      await buka(tester, 'Ulasan Flip');

      expect(find.text('120 ulasan'), findsOneWidget);
      expect(find.byType(KartuUlasan), findsWidgets);
      expect(find.byIcon(Icons.star_rounded), findsNothing);
      expect(
        find.descendant(
          of: find.byType(KartuUlasan),
          matching: find.textContaining('2025'),
        ),
        findsNothing,
      );
    });
  });

  group('filter topik', () {
    /// Membuka lembar filter topik, lalu memilih [nama].
    ///
    /// Tombolnya dicari lewat ikon, karena keterangannya berubah setelah
    /// topik dipilih.
    Future<void> pilihTopik(WidgetTester tester, String nama) async {
      await tekanSasaran(tester, find.byIcon(Icons.filter_list));
      await tekan(tester, nama);
    }

    testWidgets('memilih topik menyaring ulasan negatif topik itu', (
      tester,
    ) async {
      final semantik = tester.ensureSemantics();
      await masuk(tester);
      await buka(tester, 'Ulasan Gojek');

      await tekanSasaran(tester, find.byTooltip('Filter topik'));

      expect(find.text('Semua topik'), findsOneWidget);
      expect(find.text('Masalah Login'), findsOneWidget);
      expect(find.text('117'), findsOneWidget);
      expect(find.text('Topik hanya berisi ulasan negatif.'), findsOneWidget);
      expect(
        tester.getSemantics(
          find.widgetWithText(RadioListTile<int>, 'Semua topik'),
        ),
        isSemantics(isChecked: true),
      );

      await tekan(tester, 'Masalah Login');

      // Lembar tertutup sendiri setelah topik dipilih.
      expect(find.text('Topik hanya berisi ulasan negatif.'), findsNothing);
      expect(find.text('Topik: Masalah Login'), findsOneWidget);
      expect(find.text('117 ulasan ditemukan'), findsOneWidget);
      expect(
        tester.getSemantics(find.widgetWithText(ChoiceChip, 'Negatif')),
        isSemantics(isSelected: true),
      );
      expect(
        find.byTooltip('Filter topik, Masalah Login dipilih'),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(KartuUlasan),
          matching: find.text('Positif'),
        ),
        findsNothing,
      );
      semantik.dispose();
    });

    testWidgets('topik dapat dihapus lewat chip, Semua topik, atau Positif', (
      tester,
    ) async {
      await masuk(tester);
      await buka(tester, 'Ulasan Gojek');

      await pilihTopik(tester, 'Masalah Login');
      await tekanSasaran(tester, find.byTooltip('Hapus filter topik'));
      expect(find.text('Topik: Masalah Login'), findsNothing);
      // Chip Negatif tetap dipilih, jadi yang tampil semua ulasan negatif.
      expect(find.text('325 ulasan ditemukan'), findsOneWidget);

      await pilihTopik(tester, 'Performa Aplikasi');
      expect(find.text('91 ulasan ditemukan'), findsOneWidget);
      await pilihTopik(tester, 'Semua topik');
      expect(find.text('Topik: Performa Aplikasi'), findsNothing);
      expect(find.text('325 ulasan ditemukan'), findsOneWidget);

      await pilihTopik(tester, 'Fitur Pembayaran');
      await pilihChip(tester, 'Positif');
      expect(find.text('Topik: Fitur Pembayaran'), findsNothing);
      expect(find.byTooltip('Filter topik'), findsOneWidget);
    });

    testWidgets('Semua tetap memakai topik yang dipilih', (tester) async {
      await masuk(tester);
      await buka(tester, 'Ulasan Gojek');

      await pilihTopik(tester, 'Tampilan & Desain');
      await pilihChip(tester, 'Semua');

      expect(find.text('Topik: Tampilan & Desain'), findsOneWidget);
      expect(find.text('52 ulasan ditemukan'), findsOneWidget);
    });

    testWidgets('tombol filter tidak tampil jika topik tidak dibentuk', (
      tester,
    ) async {
      await masuk(tester);

      await buka(tester, 'Ulasan Flip');

      expect(find.text('Cari ulasan...'), findsOneWidget);
      expect(find.byTooltip('Filter topik'), findsNothing);
    });

    testWidgets('tombol filter tidak tampil jika daftar topik kosong', (
      tester,
    ) async {
      final layanan = layananGojek(buatUlasan(3))
        ..rincian[4] = const RincianAnalisis(
          topik: TopikDibentuk(daftar: [], jumlahNegatif: 30),
        );
      await masuk(tester, analisis: layanan);

      await buka(tester, 'Ulasan Gojek');

      expect(find.text('3 ulasan'), findsOneWidget);
      expect(find.byTooltip('Filter topik'), findsNothing);
    });

    testWidgets('tombol filter menunggu topik selesai dimuat', (tester) async {
      final layanan = layananGojek(buatUlasan(3))
        ..rincian[4] = RincianAnalisis(
          topik: TopikDibentuk(
            daftar: [buatTopik(41, 'Masalah Login', 2)],
            jumlahNegatif: 2,
          ),
        )
        ..penahanRincian = Completer<void>();
      await masuk(tester, analisis: layanan);

      // Putaran memuat topik terus bergerak, jadi layar tidak pernah tenang.
      // Karena itu waktunya dimajukan sendiri, bukan dengan pumpAndSettle.
      await tekan(tester, 'Analisis');
      await tester.tap(find.text('Ulasan Gojek'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Ulasan'));
      // Frame kedua menyelesaikan perpindahan tab dan membangun daftar ulasan.
      // Frame ketiga menampilkan ulasan yang sudah datang.
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.text('3 ulasan'), findsOneWidget);
      expect(find.byTooltip('Filter topik'), findsNothing);

      layanan.penahanRincian!.complete();
      await tester.pumpAndSettle();
      expect(find.byTooltip('Filter topik'), findsOneWidget);
    });

    testWidgets('tombol filter tidak tampil jika topik gagal dimuat', (
      tester,
    ) async {
      final layanan = layananGojek(buatUlasan(3))
        ..rincian[4] = RincianAnalisis(
          topik: TopikDibentuk(
            daftar: [buatTopik(41, 'Masalah Login', 2)],
            jumlahNegatif: 2,
          ),
        )
        ..kesalahanRincian = Exception('jaringan putus');
      await masuk(tester, analisis: layanan);

      await buka(tester, 'Ulasan Gojek');

      expect(find.text('3 ulasan'), findsOneWidget);
      expect(find.byTooltip('Filter topik'), findsNothing);
    });
  });

  group('detail ulasan', () {
    testWidgets('menampilkan semua baris dan arti keyakinan model', (
      tester,
    ) async {
      final semantik = tester.ensureSemantics();
      await masuk(
        tester,
        analisis: layananGojek([
          Ulasan(
            id: 1,
            teks: 'Sering error saat login. Mohon segera diperbaiki.',
            sentimen: Sentimen.negatif,
            rating: 1,
            tanggal: DateTime(2025, 6, 19),
            idTopik: 41,
            namaTopik: 'Masalah Login',
            skor: 0.92,
          ),
        ]),
      );
      await buka(tester, 'Ulasan Gojek');

      await tekan(
        tester,
        '“Sering error saat login. Mohon segera diperbaiki.”',
      );

      expect(find.text('Detail Ulasan'), findsOneWidget);
      expect(find.text('Negatif'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Rating 1 dari 5')), findsOneWidget);
      for (final (judul, isi) in [
        ('Tanggal', '19 Jun 2025'),
        ('Topik', 'Masalah Login'),
        ('Aplikasi', 'Gojek'),
        ('Keyakinan model', '92%'),
      ]) {
        expect(find.text(judul), findsOneWidget, reason: judul);
        expect(find.text(isi), findsOneWidget, reason: judul);
      }
      expect(find.text('Kategori'), findsNothing);
      await lihat(tester, find.textContaining('bukan jaminan'));
      expect(find.textContaining('Hasil prediksi AI dapat keliru.'), findsOne);
      // Layanan tiruan berperan seperti API, jadi bukan data contoh.
      expect(find.text('Data contoh'), findsNothing);
      semantik.dispose();
    });

    testWidgets('baris yang datanya kosong tidak ditampilkan', (tester) async {
      await masuk(
        tester,
        analisis: layananGojek([
          const Ulasan(id: 2, teks: 'Biasa saja.', sentimen: Sentimen.netral),
        ]),
      );
      await buka(tester, 'Ulasan Gojek');

      await tekan(tester, '“Biasa saja.”');

      expect(find.text('Detail Ulasan'), findsOneWidget);
      expect(find.text('Aplikasi'), findsOneWidget);
      for (final judul in ['Tanggal', 'Topik', 'Keyakinan model']) {
        expect(find.text(judul), findsNothing, reason: judul);
      }
      expect(find.byIcon(Icons.star_rounded), findsNothing);
      expect(find.textContaining('bukan jaminan'), findsNothing);
    });

    testWidgets('ulasan negatif bertopik punya baris Topik, positif tidak', (
      tester,
    ) async {
      await masuk(tester);
      await buka(tester, 'Ulasan Gojek');

      await pilihChip(tester, 'Negatif');
      await tekanSasaran(tester, find.byType(KartuUlasan).first);

      expect(find.text('Detail Ulasan'), findsOneWidget);
      expect(find.text('Topik'), findsOneWidget);
      expect(find.text('Gojek'), findsOneWidget);
      expect(find.text('Keyakinan model'), findsOneWidget);
      expect(find.text('Data contoh'), findsOneWidget);
      expect(find.text('Kategori'), findsNothing);

      await kembali(tester);
      await pilihChip(tester, 'Positif');
      await tekanSasaran(tester, find.byType(KartuUlasan).first);

      expect(find.text('Detail Ulasan'), findsOneWidget);
      expect(find.text('Topik'), findsNothing);
    });
  });

  group('ulasan topik', () {
    testWidgets('Detail Topik membuka semua ulasan topik tanpa chip', (
      tester,
    ) async {
      await masuk(tester);
      await buka(tester, 'Ulasan Gojek', tab: 'Topik');
      await tekan(tester, 'Masalah Login');

      await tekan(tester, 'Lihat semua ulasan topik ini');

      expect(find.text('Ulasan Topik'), findsOneWidget);
      expect(find.text('Masalah Login'), findsOneWidget);
      expect(find.text('Ulasan Gojek • 117 ulasan negatif'), findsOneWidget);
      expect(find.text('Data contoh'), findsOneWidget);
      expect(find.text('117 ulasan'), findsOneWidget);
      expect(find.byType(ChoiceChip), findsNothing);
      expect(find.byTooltip('Filter topik'), findsNothing);

      await tester.scrollUntilVisible(
        find.text('Semua ulasan sudah ditampilkan.'),
        500,
        scrollable: gulirUlasan(),
      );
      expect(
        find.descendant(
          of: find.byType(KartuUlasan),
          matching: find.text('Negatif'),
        ),
        findsWidgets,
      );
    });

    testWidgets('contoh ulasan di Detail Topik membuka Detail Ulasan', (
      tester,
    ) async {
      await masuk(tester);
      await buka(tester, 'Ulasan Gojek', tab: 'Topik');
      await tekan(tester, 'Masalah Login');

      await tekan(
        tester,
        '“Kode OTP sering tidak masuk, jadi tidak bisa login.”',
      );

      expect(find.text('Detail Ulasan'), findsOneWidget);
      expect(find.text('Masalah Login'), findsOneWidget);
      expect(find.text('Tanggal'), findsOneWidget);

      await kembali(tester);
      expect(find.text('Detail Topik'), findsOneWidget);
    });
  });

  group('ukuran layar', () {
    for (final (ukuran, skala) in [
      (const Size(320, 568), 1.0),
      (const Size(360, 800), 2.0),
      (const Size(800, 360), 1.0),
    ]) {
      testWidgets('halaman ulasan muat di $ukuran, teks ${skala}x', (
        tester,
      ) async {
        await masuk(tester, ukuran: ukuran, skalaTeks: skala);
        await buka(tester, 'Ulasan Gojek');

        await tekanSasaran(tester, find.byTooltip('Filter topik'));
        await tekan(tester, 'Tampilan & Desain');
        await lihat(tester, find.text('Topik: Tampilan & Desain'));
        await tester.scrollUntilVisible(
          find.byType(KartuUlasan).first,
          200,
          scrollable: gulirUlasan(),
        );
        await tekanSasaran(tester, find.byType(KartuUlasan).first);
        await lihat(tester, find.textContaining('Hasil prediksi AI'));
        await kembali(tester);

        await tekan(tester, 'Topik');
        await tekan(tester, 'Masalah Login');
        await tekan(tester, 'Lihat semua ulasan topik ini');
        await tester.scrollUntilVisible(
          find.text('“Kode OTP sering tidak masuk, jadi tidak bisa login.”'),
          200,
          scrollable: gulirUlasan(),
        );
        await tester.drag(gulirUlasan(), const Offset(0, -600));
        await tester.pumpAndSettle();
        await kembali(tester);
        await kembali(tester);
        expect(find.text('Detail Analisis'), findsOneWidget);
      });
    }

    testWidgets('kolom cari tetap terlihat saat keyboard terbuka', (
      tester,
    ) async {
      await masuk(tester, ukuran: const Size(320, 568));
      await buka(tester, 'Ulasan Gojek');

      await tester.tap(find.byType(TextField));
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();
      await ketik(tester, 'login');

      expect(find.byType(TextField).hitTestable(), findsOneWidget);
      expect(find.textContaining('ulasan ditemukan'), findsOneWidget);
    });
  });
}
