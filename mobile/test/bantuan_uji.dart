// Alat bantu yang dipakai bersama oleh beberapa file pengujian.
// Nama file tidak berakhiran _test.dart karena tidak berisi uji.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/aplikasi/aplikasi.dart';
import 'package:reviewinsight/fitur/akun/model/layanan_akun.dart';
import 'package:reviewinsight/fitur/akun/model/layanan_akun_contoh.dart';
import 'package:reviewinsight/fitur/akun/model/pengguna.dart';
import 'package:reviewinsight/fitur/akun/model/penyimpanan_email.dart';
import 'package:reviewinsight/fitur/analisis/model/analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/berkas_csv.dart';
import 'package:reviewinsight/fitur/analisis/model/detail_topik.dart';
import 'package:reviewinsight/fitur/analisis/model/hasil_ulasan.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis_contoh.dart';
import 'package:reviewinsight/fitur/analisis/model/rincian_analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/ulasan.dart';
import 'package:reviewinsight/fitur/pembuka/model/penyimpanan_onboarding.dart';
import 'package:reviewinsight/fitur/unggah/model/pemeriksa_berkas.dart';
import 'package:reviewinsight/fitur/unggah/model/pemilih_berkas.dart';

/// Pengganti penyimpanan HP yang hanya mencatat di memori.
///
/// [gagal] meniru penyimpanan HP yang rusak, kondisi yang sulit dibuat
/// dengan package aslinya.
class PenyimpananPalsu implements PenyimpananOnboarding {
  /// Membuat penyimpanan dengan status awal [selesai].
  PenyimpananPalsu({this.selesai = false, this.gagal = false});

  /// Status onboarding yang sedang tersimpan.
  bool selesai;

  /// Jika `true`, semua operasi melempar kesalahan.
  final bool gagal;

  /// Mengembalikan status tersimpan, atau gagal jika diminta.
  @override
  Future<bool> sudahSelesai() async {
    if (gagal) throw PlatformException(code: 'rusak');
    return selesai;
  }

  /// Mencatat onboarding selesai, atau gagal jika diminta.
  @override
  Future<void> tandaiSelesai() async {
    if (gagal) throw PlatformException(code: 'rusak');
    selesai = true;
  }
}

/// Memuat font Inter agar lebar teks saat pengujian sama dengan di HP.
///
/// Tanpa ini Flutter memakai font kotak khusus uji yang jauh lebih lebar.
Future<void> muatFontInter() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final pemuat = FontLoader('Inter');
  for (final tebal in ['Regular', 'SemiBold', 'Bold']) {
    pemuat.addFont(rootBundle.load('assets/font/Inter-$tebal.ttf'));
  }
  await pemuat.load();
}

/// Mengatur ukuran layar dan pembesaran teks, lalu memulihkannya setelah uji.
void aturLayar(WidgetTester tester, Size ukuran, {double skalaTeks = 1}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = ukuran;
  tester.platformDispatcher.textScaleFactorTestValue = skalaTeks;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Pengganti penyimpanan email yang hanya mencatat di memori.
class PenyimpananEmailPalsu implements PenyimpananEmail {
  /// Membuat penyimpanan dengan [email] awal.
  PenyimpananEmailPalsu({this.email, this.gagal = false});

  /// Email yang sedang tersimpan.
  String? email;

  /// Jika `true`, semua operasi melempar kesalahan.
  final bool gagal;

  /// Mengembalikan email tersimpan, atau gagal jika diminta.
  @override
  Future<String?> baca() async {
    if (gagal) throw PlatformException(code: 'rusak');
    return email;
  }

  /// Mencatat email, atau gagal jika diminta.
  @override
  Future<void> simpan(String email) async {
    if (gagal) throw PlatformException(code: 'rusak');
    this.email = email;
  }

  /// Menghapus email, atau gagal jika diminta.
  @override
  Future<void> hapus() async {
    if (gagal) throw PlatformException(code: 'rusak');
    email = null;
  }
}

/// Layanan akun tiruan yang berperan seperti API sungguhan.
///
/// Sengaja tidak menyediakan mode contoh. Setiap panggilan dicatat, dan
/// hasilnya dapat ditahan atau digagalkan.
class LayananAkunPalsu implements LayananAkun {
  /// Urutan panggilan yang diterima, beserta data yang dikirim.
  final panggilan = <String>[];

  /// Kesalahan yang dilempar oleh setiap panggilan, jika diisi.
  Object? kesalahan;

  /// Jika diisi, panggilan menunggu sampai penahan ini dilepas.
  Completer<void>? penahan;

  /// Mencatat panggilan, lalu menunggu atau gagal sesuai pengaturan.
  Future<void> _catat(String isi) async {
    panggilan.add(isi);
    await penahan?.future;
    final kesalahan = this.kesalahan;
    if (kesalahan != null) throw kesalahan;
  }

  /// Meniru masuk yang selalu mengembalikan pengguna bernama Ilham.
  @override
  Future<Pengguna> masuk({required String email, required String sandi}) async {
    await _catat('masuk $email $sandi');
    return Pengguna(nama: 'Ilham', email: email);
  }

  /// Meniru pendaftaran.
  @override
  Future<void> daftar({
    required String nama,
    required String email,
    required String sandi,
  }) => _catat('daftar $nama $email $sandi');

  /// Meniru permintaan kode.
  @override
  Future<void> mintaKode({required String email}) => _catat('kode $email');

  /// Meniru penggantian kata sandi.
  @override
  Future<void> aturUlangSandi({
    required String email,
    required String kode,
    required String sandiBaru,
  }) => _catat('atur $email $kode $sandiBaru');

  /// Meniru penggantian nama. Email tetap seperti saat masuk.
  @override
  Future<Pengguna> ubahNama(String nama) async {
    await _catat('nama $nama');
    return Pengguna(nama: nama, email: 'ilham@contoh.com');
  }

  /// Meniru penggantian kata sandi.
  @override
  Future<void> ubahSandi({
    required String sandiLama,
    required String sandiBaru,
  }) => _catat('ubah sandi $sandiLama $sandiBaru');

  /// Meniru keluar dari akun.
  @override
  Future<void> keluar() => _catat('keluar');
}

/// Keluar lewat tab Profil: menekan Keluar, lalu menyetujui pertanyaannya.
///
/// Tombol tab dan tombol dialog dicari di tempatnya masing-masing, karena
/// tulisan "Profil" dan "Keluar" masing-masing bisa muncul dua kali di layar.
/// Tab lain yang tersembunyi tidak ikut dicari, karena berada di luar
/// panggung (offstage).
Future<void> keluarDariAkun(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Profil'),
    ),
  );
  await tester.pumpAndSettle();
  // Pesan singkat di bawah layar, misalnya "Analisis dihapus.", dapat menutupi
  // baris Keluar di layar pendek. Tunggu sampai hilang, seperti pengguna.
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
  // ListView hanya membangun baris yang dekat dengan layar. Di layar pendek
  // baris Keluar baru ada setelah digulir.
  final menuKeluar = find.text('Keluar');
  await tester.scrollUntilVisible(
    menuKeluar,
    100,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(menuKeluar);
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text('Keluar'),
    ),
  );
  await tester.pumpAndSettle();
}

/// Pengguna yang sama dengan akun demo di layanan contoh.
const penggunaDemo = Pengguna(nama: 'Pengguna Demo', email: 'demo@contoh.com');

/// Membuat analisis singkat. Nomor yang lebih besar berarti lebih baru.
Analisis buatAnalisis(
  int id,
  String nama,
  StatusAnalisis status, {
  String aplikasi = 'Aplikasi',
}) => Analisis(
  id: id,
  nama: nama,
  namaAplikasi: aplikasi,
  dibuatPada: DateTime(2025, 6, id),
  status: status,
);

/// Membuat [jumlah] ulasan bernomor 1, 2, dan seterusnya.
///
/// Teksnya "Ulasan 1", "Ulasan 2", dan seterusnya, dengan sentimen bergiliran
/// positif, netral, dan negatif.
List<Ulasan> buatUlasan(int jumlah) => [
  for (var i = 1; i <= jumlah; i++)
    Ulasan(id: i, teks: 'Ulasan $i', sentimen: Sentimen.values[(i - 1) % 3]),
];

/// Membuat topik singkat untuk pengujian.
Topik buatTopik(int id, String nama, int jumlah) =>
    Topik(id: id, nama: nama, jumlah: jumlah);

/// Satu permintaan ulasan yang diterima [LayananAnalisisPalsu].
///
/// Jika [LayananAnalisisPalsu.tahanUlasan] bernilai `true`, permintaan ini
/// baru dijawab setelah [lepas] atau [gagalkan] dipanggil. Dengan begitu
/// pengujian bisa mengatur urutan datangnya jawaban.
class PermintaanUlasan {
  /// Mencatat permintaan dengan isi yang dikirim presenter.
  PermintaanUlasan(
    this.idAnalisis, {
    required this.kataKunci,
    required this.sentimen,
    required this.idTopik,
    required this.halaman,
  });

  /// Nomor analisis yang diminta.
  final int idAnalisis;

  /// Kata kunci yang dikirim.
  final String kataKunci;

  /// Sentimen yang dipilih, atau `null` untuk semua.
  final Sentimen? sentimen;

  /// Nomor topik, atau `null` untuk semua topik.
  final int? idTopik;

  /// Nomor halaman, dimulai dari 1.
  final int halaman;

  final _jawaban = Completer<void>();

  /// Menjawab permintaan yang ditahan.
  void lepas() => _jawaban.complete();

  /// Menggagalkan permintaan yang ditahan dengan [kesalahan].
  void gagalkan(Object kesalahan) => _jawaban.completeError(kesalahan);

  /// Ringkasan isi permintaan, misalnya `4 "otp" negatif - h2`.
  @override
  String toString() =>
      '$idAnalisis "$kataKunci" ${sentimen?.name ?? '-'} ${idTopik ?? '-'} '
      'h$halaman';
}

/// Layanan analisis tiruan yang berperan seperti API sungguhan.
///
/// Sengaja tidak menandai dirinya sebagai data contoh. Jawabannya dapat ditahan
/// atau digagalkan.
class LayananAnalisisPalsu implements LayananAnalisis {
  /// Membuat layanan yang berisi [data].
  LayananAnalisisPalsu([List<Analisis>? data]) : data = data ?? [];

  /// Analisis yang sedang tersimpan.
  final List<Analisis> data;

  /// Rincian setiap analisis, dengan nomor analisis sebagai kunci.
  final rincian = <int, RincianAnalisis>{};

  /// Detail setiap topik, dengan nomor topik sebagai kunci.
  final detailTopik = <int, DetailTopik>{};

  /// Kesalahan khusus untuk rincian dan detail topik, jika diisi.
  ///
  /// Dipisah dari [kesalahan] agar daftar bisa berhasil sementara rinciannya
  /// gagal.
  Object? kesalahanRincian;

  /// Jika diisi, rincian dan detail topik menunggu sampai penahan ini dilepas.
  Completer<void>? penahanRincian;

  /// Semua ulasan setiap analisis, sudah urut, dengan nomor analisis sebagai
  /// kunci. Analisis yang tidak ada di sini dianggap tidak ditemukan.
  final ulasan = <int, List<Ulasan>>{};

  /// Banyaknya ulasan dalam satu halaman.
  int ukuranHalaman = 20;

  /// Setiap permintaan ulasan yang diterima, sesuai urutan.
  final permintaanUlasan = <PermintaanUlasan>[];

  /// Jika `true`, setiap permintaan ulasan menunggu sampai dilepas lewat
  /// [permintaanUlasan].
  bool tahanUlasan = false;

  /// Kesalahan khusus untuk ulasan, jika diisi.
  Object? kesalahanUlasan;

  /// Nomor analisis yang diminta dihapus, sesuai urutan.
  final dihapus = <int>[];

  /// Setiap unggahan yang diterima, sesuai urutan.
  final unggahan = <({String nama, String namaAplikasi, BerkasCsv berkas})>[];

  /// Jika diisi, unggah menunggu sampai penahan ini dilepas.
  Completer<void>? penahanUnggah;

  /// Kesalahan khusus untuk unggah, jika diisi.
  Object? kesalahanUnggah;

  /// Nomor analisis yang ditanyakan lewat [ambilAnalisis], sesuai urutan.
  final permintaanAnalisis = <int>[];

  /// Jika diisi, [ambilAnalisis] menunggu sampai penahan ini dilepas.
  Completer<void>? penahanAnalisis;

  /// Kesalahan khusus untuk [ambilAnalisis], jika diisi.
  Object? kesalahanAnalisis;

  /// Kesalahan yang dilempar oleh setiap panggilan, jika diisi.
  Object? kesalahan;

  /// Jika diisi, pemuatan menunggu sampai penahan ini dilepas.
  Completer<void>? penahan;

  /// Mengembalikan isi pada saat dipanggil, walaupun jawabannya ditahan.
  @override
  Future<List<Analisis>> ambilDaftar() async {
    final jawaban = [...data];
    await penahan?.future;
    final kesalahan = this.kesalahan;
    if (kesalahan != null) throw kesalahan;
    return jawaban;
  }

  /// Mencatat permintaan, lalu menghapus data atau gagal.
  @override
  Future<void> hapus(int id) async {
    dihapus.add(id);
    await Future<void>.value();
    final kesalahan = this.kesalahan;
    if (kesalahan != null) throw kesalahan;
    data.removeWhere((analisis) => analisis.id == id);
  }

  /// Mencatat unggahan, lalu menyimpan analisis baru berstatus Menunggu di
  /// urutan teratas.
  ///
  /// Nomornya 900 ditambah urutan unggahan, dan isi filenya tidak dibaca.
  @override
  Future<Analisis> unggah({
    required String nama,
    required String namaAplikasi,
    required BerkasCsv berkas,
  }) async {
    unggahan.add((nama: nama, namaAplikasi: namaAplikasi, berkas: berkas));
    await penahanUnggah?.future;
    await Future<void>.value();
    final kesalahan = kesalahanUnggah ?? this.kesalahan;
    if (kesalahan != null) throw kesalahan;
    final baru = Analisis(
      id: 900 + unggahan.length,
      nama: nama.trim(),
      namaAplikasi: namaAplikasi.trim(),
      dibuatPada: DateTime(2026, 12, 13),
      status: const Menunggu(),
      berkas: const KeteranganBerkas(jumlahUlasan: 3, barisKosong: 1),
    );
    data.insert(0, baru);
    return baru;
  }

  /// Mencatat permintaan, lalu menjawab dengan analisis yang tersimpan saat
  /// dipanggil, walaupun jawabannya ditahan.
  @override
  Future<Analisis> ambilAnalisis(int id) async {
    permintaanAnalisis.add(id);
    final jawaban = data.where((analisis) => analisis.id == id).firstOrNull;
    await penahanAnalisis?.future;
    await Future<void>.value();
    final kesalahan = kesalahanAnalisis ?? this.kesalahan;
    if (kesalahan != null) throw kesalahan;
    return jawaban ??
        (throw const GagalAnalisis(JenisGagalAnalisis.tidakDitemukan));
  }

  /// Mengembalikan rincian yang tersimpan, atau gagal jika tidak ada.
  @override
  Future<RincianAnalisis> ambilRincian(int id) => _jawabRincian(rincian[id]);

  /// Mengembalikan detail topik yang tersimpan, atau gagal jika tidak ada.
  @override
  Future<DetailTopik> ambilDetailTopik(int idTopik) =>
      _jawabRincian(detailTopik[idTopik]);

  /// Mencatat permintaan, lalu menjawab dengan satu halaman ulasan yang cocok.
  ///
  /// Cara menyaringnya sama dengan layanan contoh: kata kunci tanpa
  /// membedakan huruf besar, sentimen, dan topik.
  @override
  Future<HasilUlasan> ambilUlasan(
    int idAnalisis, {
    String kataKunci = '',
    Sentimen? sentimen,
    int? idTopik,
    int halaman = 1,
  }) async {
    final permintaan = PermintaanUlasan(
      idAnalisis,
      kataKunci: kataKunci,
      sentimen: sentimen,
      idTopik: idTopik,
      halaman: halaman,
    );
    permintaanUlasan.add(permintaan);
    if (tahanUlasan) {
      await permintaan._jawaban.future;
    } else {
      await Future<void>.value();
    }
    final kesalahan = kesalahanUlasan ?? this.kesalahan;
    if (kesalahan != null) throw kesalahan;

    final semua =
        ulasan[idAnalisis] ??
        (throw const GagalAnalisis(JenisGagalAnalisis.tidakDitemukan));
    final kata = kataKunci.trim().toLowerCase();
    final cocok = [
      for (final u in semua)
        if (u.teks.toLowerCase().contains(kata) &&
            (sentimen == null || u.sentimen == sentimen) &&
            (idTopik == null || u.idTopik == idTopik))
          u,
    ];
    final awal = (halaman - 1) * ukuranHalaman;
    return HasilUlasan(
      daftar: cocok.skip(awal).take(ukuranHalaman).toList(),
      total: cocok.length,
      adaLagi: awal + ukuranHalaman < cocok.length,
    );
  }

  /// Menjawab dengan [isi] yang diambil saat dipanggil, setelah penahan dan
  /// kesalahan diperiksa.
  Future<T> _jawabRincian<T>(T? isi) async {
    await penahanRincian?.future;
    final kesalahan = kesalahanRincian ?? this.kesalahan;
    if (kesalahan != null) throw kesalahan;
    return isi ??
        (throw const GagalAnalisis(JenisGagalAnalisis.tidakDitemukan));
  }
}

/// Membuat file CSV bernama [nama] dari [teks] yang ditulis sebagai UTF-8.
BerkasCsv buatBerkas(String teks, {String nama = 'ulasan.csv'}) =>
    BerkasCsv(nama: nama, isi: Uint8List.fromList(utf8.encode(teks)));

/// Pemilih file tiruan, karena pemilih Android tidak bisa dibuka di pengujian.
class PemilihBerkasPalsu implements PemilihBerkas {
  /// Membuat pemilih yang akan memberikan [berkas].
  PemilihBerkasPalsu([this.berkas]);

  /// File yang diberikan saat dibuka. `null` meniru pengguna yang batal.
  BerkasCsv? berkas;

  /// Jika diisi, pemilih baru selesai setelah penahan ini dilepas.
  Completer<void>? penahan;

  /// Kesalahan yang dilempar saat dibuka, jika diisi.
  Object? kesalahan;

  /// Berapa kali pemilih dibuka.
  int dibuka = 0;

  /// Mencatat pembukaan, lalu memberikan [berkas] saat itu.
  @override
  Future<BerkasCsv?> pilih() async {
    dibuka++;
    await penahan?.future;
    final kesalahan = this.kesalahan;
    if (kesalahan != null) throw kesalahan;
    return berkas;
  }
}

/// Menjalankan aplikasi dengan splash singkat sampai halaman pertama tampil.
///
/// Secara bawaan onboarding dianggap selesai, sehingga langsung ke Masuk.
/// Analisis memakai data contoh jika akunnya juga contoh. [sekarang] menjadi
/// jam layanan contoh, untuk mengatur status analisis yang diunggah.
///
/// File diperiksa langsung, tanpa isolate, karena pesan dari isolate tidak
/// sampai selama waktu pengujian dimajukan dengan `pump`.
Future<void> bukaAplikasi(
  WidgetTester tester, {
  PenyimpananOnboarding? onboarding,
  PenyimpananEmail? email,
  LayananAkun? layanan,
  LayananAnalisis? analisis,
  PemilihBerkas? pemilih,
  DateTime Function()? sekarang,
}) {
  final akun = layanan ?? LayananAkunContoh(jeda: Duration.zero);
  return tester.pumpWidget(
    AplikasiReviewInsight(
      penyimpanan: onboarding ?? PenyimpananPalsu(selesai: true),
      penyimpananEmail: email ?? PenyimpananEmailPalsu(),
      layananAkun: akun,
      layananAnalisis:
          analisis ??
          (akun is LayananAkunContoh
              ? LayananAnalisisContoh(
                  penggunaAktif: () => akun.penggunaAktif,
                  jeda: Duration.zero,
                  sekarang: sekarang ?? DateTime.now,
                )
              : LayananAnalisisPalsu()),
      pemilihBerkas: pemilih ?? PemilihBerkasPalsu(),
      pemeriksaBerkas: (berkas) async => periksaBerkas(berkas),
      durasiSplash: const Duration(milliseconds: 100),
    ),
  );
}
