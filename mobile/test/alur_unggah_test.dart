// Menguji Unggah Dataset dan Status Proses di layar, dari tombol Analisis
// Baru sampai hasilnya dibuka.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/analisis/model/analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/berkas_csv.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis.dart';

import 'bantuan_uji.dart';

/// Isi file contoh: 25 keluhan login, 5 ulasan positif, satu baris kosong,
/// dan satu duplikat. Hasilnya 30 ulasan dengan topik Masalah Login.
final _isiBenar = StringBuffer('ulasan,rating,tanggal\n')
  ..writeAll([
    for (var i = 1; i <= 25; i++)
      'Gagal login hari ke-$i,1,2026-11-${'$i'.padLeft(2, '0')}\n',
    for (var i = 1; i <= 5; i++) 'Mantap $i,5,2026-12-0$i\n',
    ',,\n',
    'Mantap 1,5,2026-12-01\n',
  ]);

/// Mendaftarkan semua pengujian di file ini.
void main() {
  setUpAll(muatFontInter);

  late DateTime waktu;
  late PemilihBerkasPalsu pemilih;

  setUp(() {
    waktu = DateTime(2026, 12, 13, 10);
    pemilih = PemilihBerkasPalsu(
      buatBerkas('$_isiBenar', nama: 'ulasan_gojek.csv'),
    );
  });

  /// Memajukan waktu sedikit demi sedikit, cukup untuk perpindahan halaman.
  ///
  /// Tidak memakai pumpAndSettle karena putaran di Status Proses terus
  /// bergerak selama analisis belum selesai.
  Future<void> jalan(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Menggulir sampai [sasaran] terlihat, lalu menekannya.
  Future<void> tekanSasaran(WidgetTester tester, Finder sasaran) async {
    await tester.ensureVisible(sasaran);
    await jalan(tester);
    await tester.tap(sasaran);
    await jalan(tester);
  }

  /// Menekan tulisan [teks] yang terakhir ditemukan.
  ///
  /// ListView hanya membangun isi yang dekat dengan layar. Jika tulisan
  /// belum dibangun, daftar di halaman teratas digulir dulu sampai
  /// tulisan itu muncul.
  Future<void> tekan(WidgetTester tester, String teks) async {
    final sasaran = find.text(teks);
    if (sasaran.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        sasaran,
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
    }
    await tekanSasaran(tester, sasaran.last);
  }

  /// Membuka aplikasi dan masuk dengan [email].
  ///
  /// Jika [analisis] diisi, layanan analisis tiruan itu yang dipakai.
  Future<void> masuk(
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
      pemilih: pemilih,
      sekarang: () => waktu,
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, email);
    await tester.enterText(find.byType(TextField).last, 'demo12345');
    await tekan(tester, 'Masuk');
    await tester.pumpAndSettle();
  }

  /// Membuka Unggah Dataset dari tab Analisis.
  Future<void> bukaUnggah(WidgetTester tester) async {
    await tekan(tester, 'Analisis');
    await tester.pumpAndSettle();
    await tekan(tester, 'Analisis Baru');
    await tester.pumpAndSettle();
  }

  /// Mengisi kedua nama di Unggah Dataset.
  Future<void> isiNama(
    WidgetTester tester, {
    String nama = 'Ulasan Gojek Juli',
    String aplikasi = 'Gojek',
  }) async {
    await tester.enterText(find.byType(TextField).at(0), nama);
    await tester.enterText(find.byType(TextField).at(1), aplikasi);
    await tester.pump();
  }

  /// Memajukan jam layanan contoh dan waktu pengujian sebanyak [detik].
  Future<void> tunggu(WidgetTester tester, int detik) async {
    waktu = waktu.add(Duration(seconds: detik));
    await tester.pump(Duration(seconds: detik));
    await tester.pump();
  }

  /// Membuka Status Proses milik analisis [nama] di tab Analisis.
  Future<void> bukaStatus(WidgetTester tester, String nama) async {
    await tekan(tester, 'Analisis');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(nama),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tekan(tester, nama);
  }

  group('unggah dataset', () {
    testWidgets('Analisis Baru membuka halaman dengan aturan format', (
      tester,
    ) async {
      await masuk(tester);

      await bukaUnggah(tester);

      expect(find.text('Unggah Dataset'), findsOneWidget);
      expect(find.text('Pilih file CSV'), findsOneWidget);
      expect(find.text('Kolom wajib: ulasan'), findsOneWidget);
      expect(
        find.text('Opsional: rating (1–5), tanggal (YYYY-MM-DD)'),
        findsOneWidget,
      );
      expect(find.text('UTF-8, maksimal 5 MB dan 5.000 baris'), findsOneWidget);
      expect(
        find.text(
          'Kolom lain, termasuk nama penulis, diabaikan dan tidak disimpan.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Data contoh: file tidak dikirim'), findsOne);
    });

    testWidgets('isian kosong dan file yang belum dipilih ditandai', (
      tester,
    ) async {
      await masuk(tester);
      await bukaUnggah(tester);

      await tekan(tester, 'Mulai Analisis');

      expect(find.text('Isi nama analisis.'), findsOneWidget);
      expect(find.text('Isi nama aplikasi.'), findsOneWidget);
      expect(find.text('Pilih file CSV.'), findsOneWidget);
      expect(find.text('Unggah Dataset'), findsOneWidget);
    });

    testWidgets('file yang benar menampilkan ukuran, baris, dan kolom', (
      tester,
    ) async {
      await masuk(tester);
      await bukaUnggah(tester);

      await tekan(tester, 'Pilih file CSV');

      expect(find.text('ulasan_gojek.csv'), findsOneWidget);
      expect(find.text('2 KB • 32 baris'), findsOneWidget);
      expect(find.text('Kolom: ulasan, rating, tanggal'), findsOneWidget);
      expect(find.text('Ganti'), findsOneWidget);
    });

    testWidgets('file yang salah menampilkan alasan, lalu dapat diganti', (
      tester,
    ) async {
      pemilih.berkas = buatBerkas('ulasan\nbagus', nama: 'catatan.txt');
      await masuk(tester);
      await bukaUnggah(tester);

      await tekan(tester, 'Pilih file CSV');

      expect(find.text('catatan.txt'), findsOneWidget);
      expect(find.text('Pilih file berakhiran .csv.'), findsOneWidget);
      expect(find.textContaining('CSV UTF-8'), findsOneWidget);

      pemilih.berkas = buatBerkas('$_isiBenar', nama: 'ulasan_gojek.csv');
      await tekan(tester, 'Ganti');
      expect(find.text('Pilih file berakhiran .csv.'), findsNothing);
      expect(find.text('ulasan_gojek.csv'), findsOneWidget);
    });

    testWidgets('penolakan backend tampil di kotak file dan isian tetap ada', (
      tester,
    ) async {
      // Lolos pemeriksaan di aplikasi, tetapi semua barisnya kosong.
      pemilih.berkas = buatBerkas('ulasan\n\n \n');
      await masuk(tester);
      await bukaUnggah(tester);
      await isiNama(tester);
      await tekan(tester, 'Pilih file CSV');

      await tekan(tester, 'Mulai Analisis');
      await tester.pumpAndSettle();

      expect(
        find.text('Tidak ada ulasan yang dapat dianalisis.'),
        findsOneWidget,
      );
      expect(find.text('Ulasan Gojek Juli'), findsOneWidget);
      expect(find.text('Unggah Dataset'), findsOneWidget);
    });
  });

  group('status proses', () {
    testWidgets('alur lengkap sampai hasil dan kembali ke Daftar Analisis', (
      tester,
    ) async {
      final semantik = tester.ensureSemantics();
      await masuk(tester);
      await bukaUnggah(tester);
      await isiNama(tester);
      await tekan(tester, 'Pilih file CSV');

      await tekan(tester, 'Mulai Analisis');

      expect(find.text('Status Proses'), findsOneWidget);
      expect(find.text('Ulasan Gojek Juli'), findsOneWidget);
      expect(find.text('Gojek • 13 Des 2026'), findsOneWidget);
      expect(find.text('Menunggu'), findsOneWidget);
      expect(find.text('File diterima'), findsOneWidget);
      expect(
        find.text(
          '30 ulasan diterima. 1 baris kosong dan 1 ulasan duplikat '
          'dilewati.',
        ),
        findsOneWidget,
      );
      expect(find.text('Menunggu giliran'), findsOneWidget);
      expect(
        find.text('Anda boleh menutup halaman ini. Analisis tetap berjalan.'),
        findsOneWidget,
      );

      await tunggu(tester, 3);
      expect(find.text('Diproses'), findsOneWidget);
      expect(find.text('Menganalisis sentimen dan topik'), findsOneWidget);

      await tunggu(tester, 3);
      await tunggu(tester, 3);
      expect(find.text('Selesai'), findsWidgets);
      expect(find.text('Lihat Hasil'), findsOneWidget);
      // Halaman tidak berpindah sendiri saat analisis selesai.
      expect(find.text('Status Proses'), findsOneWidget);

      await tekan(tester, 'Lihat Hasil');
      await tester.pumpAndSettle();
      expect(find.text('Detail Analisis'), findsOneWidget);
      expect(find.text('30 ulasan diterima.'), findsOneWidget);

      await tekan(tester, 'Ulasan');
      await tester.pumpAndSettle();
      expect(find.text('30 ulasan'), findsOneWidget);
      expect(find.byTooltip('Filter topik'), findsOneWidget);

      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
      // Daftar Analisis dimuat ulang setelah kembali, jadi analisis baru
      // langsung terlihat paling atas.
      expect(find.text('Ulasan Gojek Juli'), findsOneWidget);
      semantik.dispose();
    });

    testWidgets('Beranda memakai analisis baru setelah kembali', (
      tester,
    ) async {
      await masuk(tester);
      await tekan(tester, 'Analisis Baru');
      await tester.pumpAndSettle();
      await isiNama(tester, nama: 'Ulasan Terbaru');
      await tekan(tester, 'Pilih file CSV');
      await tekan(tester, 'Mulai Analisis');
      await tunggu(tester, 3);
      await tunggu(tester, 3);
      await tunggu(tester, 3);

      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      expect(find.text('Ringkasan dari Ulasan Terbaru'), findsOneWidget);
    });

    testWidgets('ulasan yang hanya emoji berakhir Gagal dengan Unggah Ulang', (
      tester,
    ) async {
      pemilih.berkas = buatBerkas('ulasan\n😀😀\n🙏\n');
      await masuk(tester);
      await bukaUnggah(tester);
      await isiNama(tester);
      await tekan(tester, 'Pilih file CSV');
      await tekan(tester, 'Mulai Analisis');

      await tunggu(tester, 3);
      await tunggu(tester, 3);
      await tunggu(tester, 3);

      expect(find.text('Gagal'), findsOneWidget);
      expect(
        find.text(
          'Tidak ada teks yang dapat dianalisis setelah ulasan dibersihkan.',
        ),
        findsOneWidget,
      );
      await tekan(tester, 'Unggah Ulang');
      await tester.pumpAndSettle();
      expect(find.text('Unggah Dataset'), findsOneWidget);
      expect(find.text('Ulasan Gojek Juli'), findsOneWidget);
      expect(find.text('Gojek'), findsOneWidget);
    });

    testWidgets('kartu Tokopedia yang gagal membuka Status Proses', (
      tester,
    ) async {
      await masuk(tester);

      await bukaStatus(tester, 'Ulasan Tokopedia');
      await tester.pumpAndSettle();

      expect(find.text('Status Proses'), findsOneWidget);
      expect(find.text('Gagal'), findsOneWidget);
      expect(
        find.text(
          'Proses analisis terhenti. Unggah ulang file untuk mencoba lagi.',
        ),
        findsOneWidget,
      );
      expect(find.text('Unggah Ulang'), findsOneWidget);
    });

    testWidgets('kartu DANA yang diproses membuka Status Proses', (
      tester,
    ) async {
      await masuk(tester);

      await bukaStatus(tester, 'Ulasan DANA');

      expect(find.text('Status Proses'), findsOneWidget);
      expect(find.text('Diproses'), findsOneWidget);
      expect(find.text('Lihat Hasil'), findsNothing);
      await tester.tap(find.byTooltip('Kembali'));
      await jalan(tester);
    });

    testWidgets('gangguan sementara diberi keterangan, lalu pulih', (
      tester,
    ) async {
      final layanan = LayananAnalisisPalsu([
        buatAnalisis(5, 'Ulasan DANA', const Diproses()),
      ]);
      await masuk(tester, analisis: layanan);
      await bukaStatus(tester, 'Ulasan DANA');

      layanan.kesalahanAnalisis = TimeoutException('putus');
      await tunggu(tester, 3);
      expect(find.text('Status belum dapat diperbarui.'), findsOneWidget);
      expect(find.text('Diproses'), findsOneWidget);

      layanan.kesalahanAnalisis = null;
      await tunggu(tester, 3);
      expect(find.text('Status belum dapat diperbarui.'), findsNothing);
      await tester.tap(find.byTooltip('Kembali'));
      await jalan(tester);
    });

    testWidgets('analisis yang dihapus menampilkan tidak ditemukan', (
      tester,
    ) async {
      final layanan = LayananAnalisisPalsu([
        buatAnalisis(5, 'Ulasan DANA', const Menunggu()),
      ]);
      await masuk(tester, analisis: layanan);
      await bukaStatus(tester, 'Ulasan DANA');

      layanan.data.clear();
      await tunggu(tester, 3);
      await tester.pumpAndSettle();

      expect(find.text('Analisis tidak ditemukan'), findsOneWidget);
      await tekan(tester, 'Kembali');
      await tester.pumpAndSettle();
      expect(find.text('Status Proses'), findsNothing);
    });

    testWidgets('berhenti bertanya selama aplikasi di latar belakang', (
      tester,
    ) async {
      final layanan = LayananAnalisisPalsu([
        buatAnalisis(5, 'Ulasan DANA', const Diproses()),
      ]);
      await masuk(tester, analisis: layanan);
      await bukaStatus(tester, 'Ulasan DANA');

      for (final keadaan in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(keadaan);
      }
      await tunggu(tester, 30);
      expect(layanan.permintaanAnalisis, isEmpty);

      for (final keadaan in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(keadaan);
      }
      await tester.pump();
      expect(layanan.permintaanAnalisis, hasLength(1));
      await tester.tap(find.byTooltip('Kembali'));
      await jalan(tester);
    });
  });

  group('ukuran layar', () {
    for (final (ukuran, skala) in [
      (const Size(320, 568), 1.0),
      (const Size(360, 800), 2.0),
      (const Size(800, 360), 1.0),
    ]) {
      testWidgets('unggah dan status muat di $ukuran, teks ${skala}x', (
        tester,
      ) async {
        pemilih.berkas = BerkasCsv(
          nama: 'nama_file_yang_sangat_panjang_sekali_ulasan_gojek.csv',
          isi: buatBerkas('$_isiBenar').isi,
        );
        await masuk(tester, ukuran: ukuran, skalaTeks: skala);
        await bukaUnggah(tester);
        await isiNama(tester);
        await tekan(tester, 'Pilih file CSV');
        await tekan(tester, 'Mulai Analisis');

        expect(find.text('Status Proses'), findsOneWidget);
        await tunggu(tester, 3);
        await tunggu(tester, 3);
        await tunggu(tester, 3);
        await tekan(tester, 'Lihat Hasil');
        await tester.pumpAndSettle();
        expect(find.text('Detail Analisis'), findsOneWidget);
      });
    }

    testWidgets('tombol Mulai Analisis dapat dicapai saat keyboard terbuka', (
      tester,
    ) async {
      await masuk(tester, ukuran: const Size(320, 568));
      await bukaUnggah(tester);
      await tekan(tester, 'Pilih file CSV');

      await tester.tap(find.byType(TextField).first);
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();
      await isiNama(tester);
      await tekan(tester, 'Mulai Analisis');

      expect(find.text('Status Proses'), findsOneWidget);
    });
  });
}
