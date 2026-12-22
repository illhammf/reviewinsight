// Menguji alur Profil di layar: Edit Profil, Ubah Kata Sandi, Tentang
// Aplikasi, dan Keluar.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/aplikasi/konten_bawaan.dart';
import 'package:reviewinsight/aplikasi/tema/tema.dart';
import 'package:reviewinsight/aplikasi/versi_aplikasi.dart';
import 'package:reviewinsight/fitur/akun/model/layanan_akun.dart';
import 'package:reviewinsight/fitur/akun/model/pengguna.dart';
import 'package:reviewinsight/fitur/profil/tampilan/halaman_profil.dart';
import 'package:reviewinsight/fitur/profil/tampilan/halaman_tentang.dart';

import 'bantuan_uji.dart';

/// Mendaftarkan semua pengujian di file ini.
void main() {
  setUpAll(muatFontInter);

  /// Menggulir halaman yang terbuka sampai [sasaran] terlihat.
  Future<void> gulirKe(WidgetTester tester, Finder sasaran) async {
    await tester.scrollUntilVisible(
      sasaran,
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
  }

  /// Menekan tulisan [teks] dan menunggu layar tenang.
  ///
  /// Jika tulisan yang sama ada di menu bawah, yang ditekan adalah yang di
  /// halaman, karena isi halaman disusun lebih dulu daripada menu bawah.
  Future<void> tekan(WidgetTester tester, String teks) async {
    final sasaran = find.text(teks).first;
    await tester.ensureVisible(sasaran);
    await tester.pumpAndSettle();
    await tester.tap(sasaran);
    await tester.pumpAndSettle();
  }

  /// Menekan tab [label] di menu bawah.
  Future<void> bukaTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Mengisi kolom berlabel [label].
  Future<void> isi(WidgetTester tester, String label, String teks) async {
    final kolom = find.widgetWithText(TextField, label);
    await tester.ensureVisible(kolom);
    await tester.enterText(kolom, teks);
  }

  /// Masuk sebagai akun demo dengan kata sandi [sandi].
  Future<void> masuk(WidgetTester tester, {String sandi = 'demo12345'}) async {
    final kolom = find.byType(TextField);
    await tester.enterText(kolom.first, 'demo@contoh.com');
    await tester.enterText(kolom.last, sandi);
    await tekan(tester, 'Masuk');
  }

  /// Membuka aplikasi, masuk sebagai akun demo, lalu membuka tab Profil.
  ///
  /// Tanpa [layanan], aplikasi memakai layanan contoh.
  Future<void> bukaProfil(
    WidgetTester tester, {
    Size ukuran = const Size(393, 852),
    double skalaTeks = 1,
    LayananAkun? layanan,
  }) async {
    aturLayar(tester, ukuran, skalaTeks: skalaTeks);
    await bukaAplikasi(tester, layanan: layanan);
    await tester.pumpAndSettle();
    await masuk(tester);
    await bukaTab(tester, 'Profil');
  }

  /// Kotak "Mode contoh" di halaman Tentang.
  final kotakModeContoh = find.textContaining('Mode contoh.');

  group('profil', () {
    testWidgets('menampilkan data akun dan empat menu sesuai desain', (
      tester,
    ) async {
      await bukaProfil(tester);

      for (final teks in [
        'Pengguna Demo',
        'demo@contoh.com',
        'Edit Profil',
        'Ubah Kata Sandi',
        'Tentang Aplikasi',
        'Keluar',
      ]) {
        expect(find.text(teks).hitTestable(), findsOneWidget, reason: teks);
      }
      // Judul halaman dan label menu bawah sama-sama "Profil".
      expect(find.text('Profil'), findsNWidgets(2));
      // Profil adalah tab, jadi tidak ada panah kembali.
      expect(find.byTooltip('Kembali'), findsNothing);
      expect(find.textContaining('tahap berikutnya'), findsNothing);
    });

    testWidgets('keluar bisa dibatalkan', (tester) async {
      await bukaProfil(tester);

      await tekan(tester, 'Keluar');
      expect(find.text('Keluar dari akun?'), findsOneWidget);
      await tekan(tester, 'Batal');

      expect(find.text('Keluar dari akun?'), findsNothing);
      expect(find.text('demo@contoh.com'), findsOneWidget);
    });

    testWidgets('keluar yang disetujui membuka halaman Masuk', (tester) async {
      await bukaProfil(tester);

      await keluarDariAkun(tester);

      expect(find.text('Masuk ke akun Anda'), findsOneWidget);
    });
  });

  group('edit profil', () {
    testWidgets('nama baru langsung tampil di Profil dan Beranda', (
      tester,
    ) async {
      await bukaProfil(tester);
      await tekan(tester, 'Edit Profil');

      await isi(tester, 'Nama Lengkap', '  Ilham Baru ');
      await tekan(tester, 'Simpan');

      expect(find.text('Nama berhasil diubah.'), findsOneWidget);
      expect(find.text('Ilham Baru'), findsOneWidget);
      await bukaTab(tester, 'Beranda');
      expect(find.text('Halo, Ilham Baru!'), findsOneWidget);
      // Analisisnya tetap milik akun yang sama.
      expect(find.text('Ringkasan dari Ulasan Gojek'), findsOneWidget);
    });

    testWidgets('Profil melaporkan nama baru, Beranda langsung berubah', (
      tester,
    ) async {
      await bukaProfil(tester);

      // Dipanggil langsung, tanpa membuka Edit Profil. Perpindahan halaman
      // kebetulan ikut menggambar ulang menu bawah, sehingga lupa memanggil
      // setState di KerangkaUtama tidak akan ketahuan lewat jalur itu.
      tester
          .widget<HalamanProfil>(find.byType(HalamanProfil))
          .saatPenggunaBerubah(
            const Pengguna(nama: 'Nama Lain', email: 'demo@contoh.com'),
          );
      await tester.pump();

      expect(find.text('Nama Lain'), findsOneWidget);
      await bukaTab(tester, 'Beranda');
      expect(find.text('Halo, Nama Lain!'), findsOneWidget);
    });

    testWidgets('email tampil tetapi tidak bisa diubah', (tester) async {
      await bukaProfil(tester);
      await tekan(tester, 'Edit Profil');

      final email = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Email'),
      );
      expect(email.controller!.text, 'demo@contoh.com');
      expect(email.readOnly, isTrue);
      expect(find.textContaining('Email dipakai untuk masuk'), findsOneWidget);
    });

    testWidgets('nama yang tidak berubah kembali tanpa pesan', (tester) async {
      await bukaProfil(tester);
      await tekan(tester, 'Edit Profil');

      await tekan(tester, 'Simpan');

      expect(find.text('Edit Profil').hitTestable(), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('Pengguna Demo'), findsOneWidget);
    });

    testWidgets('nama kosong ditolak dan halaman tetap terbuka', (
      tester,
    ) async {
      await bukaProfil(tester);
      await tekan(tester, 'Edit Profil');

      await isi(tester, 'Nama Lengkap', '   ');
      await tekan(tester, 'Simpan');

      expect(find.text('Nama lengkap wajib diisi.'), findsOneWidget);
      expect(find.byTooltip('Kembali'), findsOneWidget);
    });
  });

  group('ubah kata sandi', () {
    testWidgets('kata sandi lama salah ditandai, lalu berhasil dan tetap '
        'masuk', (tester) async {
      await bukaProfil(tester);
      await tekan(tester, 'Ubah Kata Sandi');

      await isi(tester, 'Kata Sandi Lama', 'bukan12345');
      await isi(tester, 'Kata Sandi Baru', 'baru12345');
      await isi(tester, 'Konfirmasi Kata Sandi Baru', 'baru12345');
      await tekan(tester, 'Simpan kata sandi');
      expect(find.text('Kata sandi lama salah.'), findsOneWidget);

      await isi(tester, 'Kata Sandi Lama', 'demo12345');
      await tekan(tester, 'Simpan kata sandi');
      expect(find.text('Kata sandi berhasil diubah.'), findsOneWidget);
      expect(find.text('demo@contoh.com'), findsOneWidget);

      // Tetap masuk: Beranda masih bisa memuat analisis milik akun ini.
      await bukaTab(tester, 'Beranda');
      expect(find.text('Ringkasan dari Ulasan Gojek'), findsOneWidget);
    });

    testWidgets('setelah keluar, hanya kata sandi baru yang diterima', (
      tester,
    ) async {
      await bukaProfil(tester);
      await tekan(tester, 'Ubah Kata Sandi');
      await isi(tester, 'Kata Sandi Lama', 'demo12345');
      await isi(tester, 'Kata Sandi Baru', 'baru12345');
      await isi(tester, 'Konfirmasi Kata Sandi Baru', 'baru12345');
      await tekan(tester, 'Simpan kata sandi');

      await keluarDariAkun(tester);
      await masuk(tester);
      expect(find.text('Email atau kata sandi salah.'), findsOneWidget);

      await masuk(tester, sandi: 'baru12345');
      expect(find.text('Halo, Pengguna Demo!'), findsOneWidget);
    });

    testWidgets('kolom memakai petunjuk pengelola kata sandi', (tester) async {
      await bukaProfil(tester);
      await tekan(tester, 'Ubah Kata Sandi');

      /// Petunjuk isi otomatis milik kolom berlabel [label].
      Iterable<String>? petunjuk(String label) => tester
          .widget<TextField>(find.widgetWithText(TextField, label))
          .autofillHints;

      expect(petunjuk('Kata Sandi Lama'), [AutofillHints.password]);
      expect(petunjuk('Kata Sandi Baru'), [AutofillHints.newPassword]);
      expect(petunjuk('Konfirmasi Kata Sandi Baru'), [
        AutofillHints.newPassword,
      ]);
    });
  });

  group('tentang aplikasi', () {
    testWidgets('dengan layanan contoh menampilkan kotak Mode contoh', (
      tester,
    ) async {
      await bukaProfil(tester);
      await tekan(tester, 'Tentang Aplikasi');

      expect(find.text(KontenBawaan.nama), findsOneWidget);
      expect(find.text('Versi ${versiTerbaca()}'), findsOneWidget);
      expect(kotakModeContoh, findsOneWidget);
      final kotak = tester.widget<Text>(kotakModeContoh).data!;
      expect(kotak, contains(TeksTetapTentang.modeContohAkun));
      expect(kotak, contains(TeksTetapTentang.modeContohAnalisis));

      // Setiap paragraf isi Tentang tampil utuh.
      for (final paragraf in KontenBawaan.tentang.split('\n\n')) {
        await gulirKe(tester, find.text(paragraf));
        expect(find.text(paragraf), findsOneWidget);
      }
      await gulirKe(tester, find.textContaining('Hasil prediksi AI'));
    });

    testWidgets('dengan layanan API tidak menampilkan kotak Mode contoh', (
      tester,
    ) async {
      await bukaProfil(tester, layanan: LayananAkunPalsu());
      await tekan(tester, 'Tentang Aplikasi');

      expect(find.text('Versi ${versiTerbaca()}'), findsOneWidget);
      expect(kotakModeContoh, findsNothing);
    });

    testWidgets('kalimat Mode contoh mengikuti layanan yang masih contoh', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buatTema(),
          home: const HalamanTentang(akunContoh: false, analisisContoh: true),
        ),
      );

      final kotak = tester.widget<Text>(kotakModeContoh).data!;
      expect(kotak, contains(TeksTetapTentang.modeContohAnalisis));
      expect(kotak, isNot(contains(TeksTetapTentang.modeContohAkun)));
    });

    testWidgets('tombol lisensi membuka daftar lisensi', (tester) async {
      await bukaProfil(tester);
      await tekan(tester, 'Tentang Aplikasi');

      await gulirKe(tester, find.text('Lisensi open source'));
      await tekan(tester, 'Lisensi open source');

      expect(find.byType(LicensePage), findsOneWidget);
    });
  });

  // Tinggi 568 dikurangi keyboard 260 adalah keadaan paling sempit yang diuji.
  for (final (ukuran, skala, keyboard) in [
    (const Size(320, 568), 1.3, 0.0),
    (const Size(320, 568), 1.0, 260.0),
    (const Size(360, 800), 2.0, 300.0),
    (const Size(800, 360), 1.0, 0.0),
  ]) {
    testWidgets('semua halaman profil muat di $ukuran, teks ${skala}x, '
        'keyboard $keyboard', (tester) async {
      await bukaProfil(tester, ukuran: ukuran, skalaTeks: skala);
      await gulirKe(tester, find.text('Keluar'));
      expect(find.text('Keluar').hitTestable(), findsOneWidget);

      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pumpAndSettle();

      await tekan(tester, 'Edit Profil');
      await isi(tester, 'Nama Lengkap', '');
      // Tombol "selesai" di keyboard menjalankan Simpan. Kolom yang sedang
      // diketik menjaga dirinya tetap terlihat, jadi pengujian tidak perlu
      // menggulir ke tombol Simpan di balik keyboard.
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      // hitTestable memastikan pesannya terlihat, bukan tergulir ke luar layar.
      expect(
        find.text('Nama lengkap wajib diisi.').hitTestable(),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      await gulirKe(tester, find.text('Ubah Kata Sandi'));
      await tekan(tester, 'Ubah Kata Sandi');
      await tekan(tester, 'Simpan kata sandi');
      expect(
        find.text('Kata sandi lama wajib diisi.').hitTestable(),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await gulirKe(tester, find.text('Tentang Aplikasi'));
      await tekan(tester, 'Tentang Aplikasi');
      await gulirKe(tester, find.text('Lisensi open source'));
      expect(find.text('Lisensi open source').hitTestable(), findsOneWidget);
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      await tekan(tester, 'Keluar');
      expect(find.text('Keluar dari akun?'), findsOneWidget);
    });
  }
}
