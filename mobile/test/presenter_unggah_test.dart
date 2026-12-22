// Menguji logika halaman Unggah Dataset: memilih, memeriksa, dan mengirim.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/analisis/model/analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/berkas_csv.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis.dart';
import 'package:reviewinsight/fitur/unggah/model/pemeriksa_berkas.dart';
import 'package:reviewinsight/fitur/unggah/presenter/presenter_unggah.dart';
import 'package:reviewinsight/fitur/unggah/tampilan/kontrak_unggah.dart';

import 'bantuan_uji.dart';

/// Tampilan tiruan yang mencatat semua perintah.
class _TampilanPencatat implements TampilanUnggah {
  /// Urutan perintah selain kesalahan isian dan keadaan mengirim.
  final perintah = <String>[];

  /// Kesalahan isian yang terakhir diminta tampil.
  Map<KolomUnggah, String> kesalahan = {};

  /// Keadaan tombol terakhir.
  bool mengirim = false;

  /// Mencatat keadaan kotak file secara ringkas.
  @override
  void tampilkanBerkas(KeadaanBerkas keadaan) => perintah.add(switch (keadaan) {
    BerkasDiperiksa(:final nama) => 'periksa $nama',
    BerkasSiap(:final nama, :final jumlahBaris, :final kolom) =>
      'siap $nama $jumlahBaris ${kolom.join(',')}',
    BerkasSalah(:final nama, :final alasan) => 'salah $nama: $alasan',
  });

  /// Mencatat kesalahan isian.
  @override
  void tampilkanKesalahan(Map<KolomUnggah, String> kesalahan) =>
      this.kesalahan = kesalahan;

  /// Mencatat keadaan tombol.
  @override
  void tampilkanMengirim(bool mengirim) => this.mengirim = mengirim;

  /// Mencatat pesan.
  @override
  void tampilkanPesan(String pesan) => perintah.add('pesan: $pesan');

  /// Mencatat pembukaan Status Proses.
  @override
  void bukaStatusProses(Analisis analisis) =>
      perintah.add('status ${analisis.id} ${analisis.nama}');
}

/// Mendaftarkan semua pengujian di file ini.
void main() {
  late _TampilanPencatat tampilan;
  late LayananAnalisisPalsu layanan;
  late PemilihBerkasPalsu pemilih;
  late PresenterUnggah presenter;

  /// Pemeriksaan yang sedang ditahan, sesuai urutan. Hanya dipakai jika
  /// [tahanPemeriksaan] bernilai `true`.
  late List<Completer<HasilPemeriksaan>> pemeriksaan;
  late bool tahanPemeriksaan;

  final benar = buatBerkas('ulasan,rating\nbagus,5\nlambat,1\n');
  final salah = buatBerkas('ulasan\nbagus', nama: 'ulasan.txt');

  setUp(() {
    tampilan = _TampilanPencatat();
    layanan = LayananAnalisisPalsu();
    pemilih = PemilihBerkasPalsu(benar);
    pemeriksaan = [];
    tahanPemeriksaan = false;
    presenter = PresenterUnggah(
      tampilan: tampilan,
      layanan: layanan,
      pemilih: pemilih,
      // Pemeriksaan dijalankan langsung, tanpa isolate, agar mudah diatur.
      periksa: (BerkasCsv berkas) {
        if (!tahanPemeriksaan) return Future.value(periksaBerkas(berkas));
        final ditahan = Completer<HasilPemeriksaan>();
        pemeriksaan.add(ditahan);
        return ditahan.future;
      },
    );
  });

  /// Memilih [berkas] lewat pemilih tiruan.
  Future<void> pilih(BerkasCsv? berkas) {
    pemilih.berkas = berkas;
    return presenter.pilihBerkas();
  }

  /// Mengirim dengan nama yang benar.
  Future<void> kirim({
    String nama = 'Ulasan Gojek',
    String aplikasi = 'Gojek',
  }) => presenter.kirim(nama: nama, namaAplikasi: aplikasi);

  group('memilih file', () {
    test('file yang benar diperiksa, lalu ringkasannya ditampilkan', () async {
      await pilih(benar);

      expect(tampilan.perintah, [
        'periksa ulasan.csv',
        'siap ulasan.csv 2 ulasan,rating',
      ]);
    });

    test('file yang salah ditampilkan beserta alasannya', () async {
      await pilih(salah);

      expect(
        tampilan.perintah.last,
        'salah ulasan.txt: Pilih file berakhiran .csv.',
      );
    });

    test('batal memilih tidak mengubah file yang sudah dipilih', () async {
      await pilih(benar);
      await pilih(null);

      expect(tampilan.perintah, hasLength(2));
      await kirim();
      expect(layanan.unggahan.single.berkas, same(benar));
    });

    test('pemilih tidak dibuka dua kali bersamaan', () async {
      pemilih.penahan = Completer();

      final pertama = presenter.pilihBerkas();
      unawaited(presenter.pilihBerkas());
      pemilih.penahan!.complete();
      await pertama;

      expect(pemilih.dibuka, 1);
    });

    test('pemilih yang gagal dibuka memberi pesan', () async {
      pemilih.kesalahan = Exception('pemilih rusak');

      await presenter.pilihBerkas();

      expect(tampilan.perintah, ['pesan: File tidak dapat dibuka. Coba lagi.']);
    });

    test('hasil pemeriksaan file lama dibuang setelah file diganti', () async {
      tahanPemeriksaan = true;
      unawaited(pilih(salah));
      await pumpEventQueue();
      unawaited(pilih(benar));
      await pumpEventQueue();

      pemeriksaan[1].complete(periksaBerkas(benar));
      await pumpEventQueue();
      pemeriksaan[0].complete(periksaBerkas(salah));
      await pumpEventQueue();

      expect(tampilan.perintah, [
        'periksa ulasan.txt',
        'periksa ulasan.csv',
        'siap ulasan.csv 2 ulasan,rating',
      ]);
    });

    test(
      'pemeriksaan yang gagal dijalankan ditampilkan sebagai file salah',
      () async {
        tahanPemeriksaan = true;
        unawaited(pilih(benar));
        await pumpEventQueue();

        pemeriksaan.single.completeError(StateError('isolate mati'));
        await pumpEventQueue();

        expect(
          tampilan.perintah.last,
          'salah ulasan.csv: File tidak dapat diperiksa.',
        );
      },
    );

    test('memilih file menghapus tanda kesalahan file saja', () async {
      await kirim(nama: '');
      expect(tampilan.kesalahan.keys, {KolomUnggah.nama, KolomUnggah.berkas});

      await pilih(benar);

      expect(tampilan.kesalahan.keys, {KolomUnggah.nama});
    });
  });

  group('mengirim', () {
    test('isian kosong dan file yang belum dipilih ditandai', () async {
      await kirim(nama: ' ', aplikasi: '');

      expect(tampilan.kesalahan, {
        KolomUnggah.nama: 'Isi nama analisis.',
        KolomUnggah.namaAplikasi: 'Isi nama aplikasi.',
        KolomUnggah.berkas: 'Pilih file CSV.',
      });
      expect(layanan.unggahan, isEmpty);
    });

    test('nama yang terlalu panjang ditandai', () async {
      await pilih(benar);

      await kirim(nama: 'a' * 101, aplikasi: 'b' * 51);

      expect(tampilan.kesalahan, {
        KolomUnggah.nama: 'Nama analisis paling banyak 100 karakter.',
        KolomUnggah.namaAplikasi: 'Nama aplikasi paling banyak 50 karakter.',
      });
      expect(layanan.unggahan, isEmpty);
    });

    test('file yang salah tidak dikirim', () async {
      await pilih(salah);

      await kirim();

      expect(tampilan.kesalahan, {
        KolomUnggah.berkas: 'Ganti dengan file CSV yang benar.',
      });
      expect(layanan.unggahan, isEmpty);
    });

    test('file yang masih diperiksa tidak dikirim', () async {
      tahanPemeriksaan = true;
      unawaited(pilih(benar));
      await pumpEventQueue();

      await kirim();

      expect(tampilan.kesalahan, {
        KolomUnggah.berkas: 'Tunggu sampai file selesai diperiksa.',
      });
      expect(layanan.unggahan, isEmpty);
    });

    test('berhasil membuka Status Proses dengan nama yang dirapikan', () async {
      await pilih(benar);
      layanan.penahanUnggah = Completer();

      final kiriman = kirim(nama: '  Ulasan Gojek  ', aplikasi: ' Gojek ');
      await pumpEventQueue();
      expect(tampilan.mengirim, isTrue);
      layanan.penahanUnggah!.complete();
      await kiriman;

      expect(tampilan.mengirim, isFalse);
      expect(tampilan.kesalahan, isEmpty);
      expect(layanan.unggahan.single.nama, 'Ulasan Gojek');
      expect(layanan.unggahan.single.namaAplikasi, 'Gojek');
      expect(tampilan.perintah.last, 'status 901 Ulasan Gojek');
    });

    test('ketukan ganda hanya mengirim sekali', () async {
      await pilih(benar);
      layanan.penahanUnggah = Completer();

      final pertama = kirim();
      await kirim();
      layanan.penahanUnggah!.complete();
      await pertama;

      expect(layanan.unggahan, hasLength(1));
    });

    test('file tidak bisa diganti selama mengirim', () async {
      await pilih(benar);
      layanan.penahanUnggah = Completer();

      final kiriman = kirim();
      await pilih(salah);
      layanan.penahanUnggah!.complete();
      await kiriman;

      expect(pemilih.dibuka, 1);
    });

    test(
      'penolakan backend tampil di kotak file dan tidak dikirim ulang',
      () async {
        await pilih(benar);
        layanan.kesalahanUnggah = const DatasetDitolak(
          'Tidak ada ulasan yang dapat dianalisis.',
          petunjuk: 'Semua baris kosong atau duplikat.',
        );

        await kirim();

        expect(
          tampilan.perintah.last,
          'salah ulasan.csv: Tidak ada ulasan yang dapat dianalisis.',
        );
        expect(tampilan.mengirim, isFalse);

        await kirim();
        expect(layanan.unggahan, hasLength(1));
        expect(tampilan.kesalahan, {
          KolomUnggah.berkas: 'Ganti dengan file CSV yang benar.',
        });
      },
    );

    test('internet putus memberi pesan, lalu bisa dicoba lagi', () async {
      await pilih(benar);
      layanan.kesalahanUnggah = TimeoutException('putus');

      await kirim();

      expect(
        tampilan.perintah.last,
        'pesan: File gagal dikirim. Periksa internet Anda, lalu coba lagi.',
      );
      expect(tampilan.mengirim, isFalse);

      layanan.kesalahanUnggah = null;
      await kirim();
      expect(tampilan.perintah.last, startsWith('status'));
    });

    test('halaman yang ditutup saat mengirim tidak diperintah lagi', () async {
      await pilih(benar);
      layanan.penahanUnggah = Completer();

      final kiriman = kirim();
      await pumpEventQueue();
      presenter.tutup();
      final sebelum = [...tampilan.perintah];
      layanan.penahanUnggah!.complete();
      await kiriman;

      expect(tampilan.perintah, sebelum);
      expect(tampilan.mengirim, isTrue);
    });

    test('hasil pemeriksaan tidak dipakai setelah halaman ditutup', () async {
      tahanPemeriksaan = true;
      unawaited(pilih(benar));
      await pumpEventQueue();

      presenter.tutup();
      pemeriksaan.single.complete(periksaBerkas(benar));
      await pumpEventQueue();

      expect(tampilan.perintah, ['periksa ulasan.csv']);
    });
  });
}
