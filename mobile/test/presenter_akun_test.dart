// Menguji logika keempat halaman akun dan tombol Keluar.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/akun/model/layanan_akun.dart';
import 'package:reviewinsight/fitur/akun/model/layanan_akun_contoh.dart';
import 'package:reviewinsight/fitur/akun/model/pengguna.dart';
import 'package:reviewinsight/fitur/akun/model/validasi_akun.dart';
import 'package:reviewinsight/fitur/akun/presenter/presenter_atur_ulang_sandi.dart';
import 'package:reviewinsight/fitur/akun/presenter/presenter_daftar.dart';
import 'package:reviewinsight/fitur/akun/presenter/presenter_lupa_sandi.dart';
import 'package:reviewinsight/fitur/akun/presenter/presenter_masuk.dart';
import 'package:reviewinsight/fitur/akun/tampilan/kontrak_akun.dart';
import 'package:reviewinsight/fitur/beranda/presenter/presenter_beranda.dart';
import 'package:reviewinsight/fitur/beranda/tampilan/kontrak_beranda.dart';

import 'bantuan_uji.dart';

/// Tampilan tiruan untuk semua halaman akun. Semua perintah dicatat.
class _TampilanPencatat
    implements
        TampilanMasuk,
        TampilanDaftar,
        TampilanLupaSandi,
        TampilanAturUlangSandi,
        TampilanBeranda {
  /// Urutan perintah selain kesalahan isian dan keadaan memproses.
  final perintah = <String>[];

  /// Kesalahan isian yang terakhir diminta tampil.
  Map<KolomAkun, String> kesalahan = {};

  /// Keadaan tombol terakhir.
  bool memproses = false;

  /// Mencatat kesalahan isian.
  @override
  void tampilkanKesalahan(Map<KolomAkun, String> kesalahan) =>
      this.kesalahan = kesalahan;

  /// Mencatat keadaan tombol.
  @override
  void tampilkanMemproses(bool memproses) => this.memproses = memproses;

  /// Mencatat pesan.
  @override
  void tampilkanPesan(String pesan) => perintah.add('pesan: $pesan');

  /// Mencatat pengisian email.
  @override
  void isiEmailTersimpan(String email) => perintah.add('isi $email');

  /// Mencatat pembukaan Beranda.
  @override
  void bukaBeranda(Pengguna pengguna) =>
      perintah.add('beranda ${pengguna.nama}');

  /// Mencatat pembukaan halaman atur ulang.
  @override
  void bukaAturUlang(String email) => perintah.add('atur ulang $email');

  /// Mencatat kotak mode contoh.
  @override
  void tampilkanModeContoh(String? kode) =>
      perintah.add('mode contoh ${kode == null ? 'tanpa' : 'dengan'} kode');

  /// Mencatat formulir yang selesai.
  @override
  void selesai(String email) => perintah.add('selesai $email');

  /// Mencatat kembalinya ke halaman masuk.
  @override
  void bukaMasuk() => perintah.add('masuk');
}

/// Mendaftarkan semua pengujian di file ini.
void main() {
  late _TampilanPencatat tampilan;
  late LayananAkunPalsu layanan;

  setUp(() {
    tampilan = _TampilanPencatat();
    layanan = LayananAkunPalsu();
  });

  group('masuk', () {
    late PenyimpananEmailPalsu simpan;
    late PresenterMasuk presenter;

    /// Membuat presenter dengan penyimpanan email [tersimpan].
    void buat({String? tersimpan, bool gagal = false}) {
      simpan = PenyimpananEmailPalsu(email: tersimpan, gagal: gagal);
      presenter = PresenterMasuk(
        tampilan: tampilan,
        layanan: layanan,
        penyimpananEmail: simpan,
      );
    }

    /// Mengirim isian yang benar.
    Future<void> kirim({bool ingat = false}) => presenter.masuk(
      email: ' Ilham@Contoh.com ',
      sandi: 'rahasia123',
      ingatSaya: ingat,
    );

    setUp(buat);

    test('isian salah tidak memanggil layanan', () async {
      await presenter.masuk(email: 'salah', sandi: '', ingatSaya: false);

      expect(layanan.panggilan, isEmpty);
      expect(tampilan.kesalahan.keys, {KolomAkun.email, KolomAkun.sandi});
    });

    test('isian benar mengirim email rapi lalu membuka Beranda', () async {
      await kirim();

      expect(layanan.panggilan, ['masuk ilham@contoh.com rahasia123']);
      expect(tampilan.perintah, ['beranda Ilham']);
      expect(tampilan.memproses, isFalse);
    });

    test('ketukan ganda hanya mengirim satu permintaan', () async {
      layanan.penahan = Completer();
      final pertama = kirim();
      final kedua = kirim();
      expect(tampilan.memproses, isTrue);

      layanan.penahan!.complete();
      await Future.wait([pertama, kedua]);

      expect(layanan.panggilan, hasLength(1));
      expect(tampilan.perintah, ['beranda Ilham']);
    });

    test('gagal masuk tidak menyebut bagian yang salah', () async {
      layanan.kesalahan = const GagalAkun(JenisGagalAkun.kredensialSalah);

      await kirim();

      expect(tampilan.perintah, ['pesan: Email atau kata sandi salah.']);
      expect(tampilan.kesalahan, isEmpty);
      expect(tampilan.memproses, isFalse);
    });

    test('bisa mencoba lagi setelah gagal', () async {
      layanan.kesalahan = const GagalAkun(JenisGagalAkun.kredensialSalah);
      await kirim();
      layanan.kesalahan = null;

      await kirim();

      expect(tampilan.perintah.last, 'beranda Ilham');
    });

    test('gangguan tidak terduga memberi pesan umum', () async {
      layanan.kesalahan = TimeoutException('server lambat');

      await kirim();

      expect(tampilan.perintah, ['pesan: Terjadi gangguan. Coba lagi.']);
    });

    test('kesalahan program tidak membuat tombol terkunci', () async {
      layanan.kesalahan = StateError('jawaban server tidak sesuai');

      await expectLater(kirim(), throwsStateError);

      expect(tampilan.memproses, isFalse);
    });

    test('halaman yang ditutup saat menunggu tidak diperintah', () async {
      layanan.penahan = Completer();
      final proses = kirim();
      presenter.tutup();
      tampilan.memproses = false;

      layanan.penahan!.complete();
      await proses;

      expect(tampilan.perintah, isEmpty);
      expect(tampilan.memproses, isFalse);
    });

    test('ingat saya menyimpan email', () async {
      await kirim(ingat: true);

      expect(simpan.email, 'ilham@contoh.com');
    });

    test('tanpa ingat saya, email lama dihapus', () async {
      buat(tersimpan: 'lama@contoh.com');

      await kirim();

      expect(simpan.email, isNull);
    });

    test('email tidak disimpan jika gagal masuk', () async {
      layanan.kesalahan = const GagalAkun(JenisGagalAkun.kredensialSalah);

      await kirim(ingat: true);

      expect(simpan.email, isNull);
    });

    test('penyimpanan rusak tidak menggagalkan masuk', () async {
      buat(gagal: true);

      await presenter.siapkan();
      await kirim(ingat: true);

      expect(tampilan.perintah, ['beranda Ilham']);
    });

    test('email tersimpan diisikan saat halaman dibuka', () async {
      buat(tersimpan: 'ilham@contoh.com');

      await presenter.siapkan();

      expect(tampilan.perintah, ['isi ilham@contoh.com']);
    });

    test('tombol Google memberi tahu bahwa fitur belum tersedia', () {
      presenter.masukDenganGoogle();

      expect(tampilan.perintah, ['pesan: Masuk dengan Google belum tersedia.']);
      expect(layanan.panggilan, isEmpty);
    });
  });

  group('daftar', () {
    /// Mengirim formulir daftar dengan [konfirmasi] tertentu.
    Future<void> kirim({String konfirmasi = 'rahasia123'}) =>
        PresenterDaftar(tampilan: tampilan, layanan: layanan).daftar(
          nama: '  Ilham F ',
          email: 'Ilham@contoh.com',
          sandi: 'rahasia123',
          konfirmasi: konfirmasi,
        );

    test('konfirmasi berbeda tidak memanggil layanan', () async {
      await kirim(konfirmasi: 'rahasia124');

      expect(layanan.panggilan, isEmpty);
      expect(tampilan.kesalahan.keys, {KolomAkun.konfirmasi});
    });

    test('berhasil mengirim data rapi lalu selesai', () async {
      await kirim();

      expect(layanan.panggilan, ['daftar Ilham F ilham@contoh.com rahasia123']);
      expect(tampilan.perintah, ['selesai ilham@contoh.com']);
    });

    test('email terpakai ditandai pada kolom email', () async {
      layanan.kesalahan = const GagalAkun(JenisGagalAkun.emailTerpakai);

      await kirim();

      expect(tampilan.kesalahan, {KolomAkun.email: 'Email sudah digunakan.'});
      expect(tampilan.perintah, isEmpty);
    });
  });

  group('lupa kata sandi', () {
    test('email salah tidak meminta kode', () async {
      await PresenterLupaSandi(
        tampilan: tampilan,
        layanan: layanan,
      ).kirimKode(email: 'salah');

      expect(layanan.panggilan, isEmpty);
      expect(tampilan.kesalahan.keys, {KolomAkun.email});
    });

    test('email benar meminta kode lalu membuka halaman berikutnya', () async {
      await PresenterLupaSandi(
        tampilan: tampilan,
        layanan: layanan,
      ).kirimKode(email: 'Ilham@contoh.com');

      expect(layanan.panggilan, ['kode ilham@contoh.com']);
      expect(tampilan.perintah, ['atur ulang ilham@contoh.com']);
    });
  });

  group('atur ulang kata sandi', () {
    /// Membuat presenter dengan [layananLain] atau layanan tiruan.
    PresenterAturUlangSandi buat([LayananAkun? layananLain]) =>
        PresenterAturUlangSandi(
          tampilan: tampilan,
          layanan: layananLain ?? layanan,
          email: 'demo@contoh.com',
        );

    test('semua isian diperiksa sebelum dikirim', () async {
      await buat().simpan(kode: '123', sandi: 'pendek', konfirmasi: 'beda');

      expect(layanan.panggilan, isEmpty);
      expect(tampilan.kesalahan.keys, {
        KolomAkun.kode,
        KolomAkun.sandi,
        KolomAkun.konfirmasi,
      });
    });

    test('isian benar mengganti sandi lalu selesai', () async {
      await buat().simpan(
        kode: '123456',
        sandi: 'sandi-baru',
        konfirmasi: 'sandi-baru',
      );

      expect(layanan.panggilan, ['atur demo@contoh.com 123456 sandi-baru']);
      expect(tampilan.perintah, ['selesai demo@contoh.com']);
    });

    test('kode yang ditolak ditandai pada kolom kode', () async {
      layanan.kesalahan = const GagalAkun(JenisGagalAkun.kodeTidakBerlaku);

      await buat().simpan(
        kode: '123456',
        sandi: 'sandi-baru',
        konfirmasi: 'sandi-baru',
      );

      expect(tampilan.kesalahan.keys, {KolomAkun.kode});
    });

    test('layanan API tidak pernah memunculkan mode contoh', () async {
      final presenter = buat()..siapkan();
      await presenter.kirimUlangKode();

      expect(layanan.panggilan, ['kode demo@contoh.com']);
      expect(tampilan.perintah.where((p) => p.contains('contoh ')), isEmpty);
    });

    test('layanan contoh memunculkan mode contoh dan memperbaruinya', () async {
      final contoh = LayananAkunContoh(jeda: Duration.zero);
      final presenter = buat(contoh)..siapkan();
      await presenter.kirimUlangKode();

      expect(tampilan.perintah.first, 'mode contoh tanpa kode');
      expect(tampilan.perintah, contains('mode contoh dengan kode'));
    });
  });

  group('beranda', () {
    test('keluar kembali ke halaman masuk', () async {
      await PresenterBeranda(tampilan: tampilan, layanan: layanan).keluar();

      expect(layanan.panggilan, ['keluar']);
      expect(tampilan.perintah, ['masuk']);
    });

    test('tetap keluar walaupun layanan sedang gangguan', () async {
      layanan.kesalahan = TimeoutException('server lambat');

      await PresenterBeranda(tampilan: tampilan, layanan: layanan).keluar();

      expect(tampilan.perintah, ['masuk']);
    });
  });
}
