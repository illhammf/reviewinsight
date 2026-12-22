// Pengganti backend untuk sementara. Semua data hanya ada di memori.

import 'dart:async';

import '../../akun/model/pengguna.dart';
import 'analisis.dart';
import 'berkas_csv.dart';
import 'data_contoh.dart';
import 'detail_topik.dart';
import 'hasil_ulasan.dart';
import 'layanan_analisis.dart';
import 'rincian_analisis.dart';
import 'ulasan.dart';
import 'ulasan_contoh.dart';
import 'unggahan_contoh.dart';

/// Layanan analisis tiruan yang mengikuti aturan PRD 6.3 dan 7.3 sampai 7.5.
///
/// Isinya ada di `data_contoh.dart`. Angkanya hanya contoh, bukan penilaian
/// terhadap aplikasi yang disebut. Analisis yang dihapus muncul lagi setelah
/// aplikasi dibuka ulang. File yang diunggah diserahkan ke [UnggahanContoh]
/// dan juga hilang setelah aplikasi dibuka ulang.
class LayananAnalisisContoh implements LayananAnalisis, PunyaDataContoh {
  /// Membuat layanan untuk pengguna yang ditunjuk [penggunaAktif].
  ///
  /// [penggunaAktif] berperan seperti token: ditanyakan pada setiap permintaan,
  /// sehingga data langsung tertutup setelah pengguna keluar. [jeda] meniru
  /// waktu tunggu internet. [sekarang] menentukan status unggahan, dan
  /// pengujian mengisinya dengan jam tiruan.
  LayananAnalisisContoh({
    required this.penggunaAktif,
    this.jeda = const Duration(milliseconds: 600),
    DateTime Function() sekarang = DateTime.now,
  }) : _unggahan = UnggahanContoh(sekarang: sekarang);

  /// Mengembalikan pengguna yang sedang masuk, atau `null`.
  final Pengguna? Function() penggunaAktif;

  /// Lama menunggu sebelum setiap permintaan dijawab.
  final Duration jeda;

  /// Akun yang pemuatan pertamanya sengaja digagalkan.
  ///
  /// Dipakai untuk mencoba keadaan gagal dan tombol "Coba lagi" di HP.
  final _akanGagal = {'gagal@contoh.com'};

  /// Analisis setiap pengguna, dengan email sebagai kuncinya.
  final _data = buatAnalisisContoh();

  /// Banyaknya ulasan dalam satu halaman.
  static const ukuranHalaman = 20;

  /// Ulasan setiap analisis yang sudah pernah diminta, sudah urut.
  ///
  /// Ulasan baru dibuat saat pertama kali diminta, bukan saat aplikasi dibuka,
  /// agar pembukaan aplikasi tidak melambat.
  final _ulasan = <int, List<Ulasan>>{};

  /// Analisis dari file yang diunggah.
  final UnggahanContoh _unggahan;

  /// Mengembalikan analisis milik pengguna aktif, terbaru lebih dulu.
  @override
  Future<List<Analisis>> ambilDaftar() async {
    final email = _emailAktif();
    await Future<void>.delayed(jeda);
    if (_akanGagal.remove(email)) {
      throw TimeoutException('Kegagalan contoh');
    }
    return [...?_data[email], ..._unggahan.daftar(email)]
      ..sort((a, b) => b.dibuatPada.compareTo(a.dibuatPada));
  }

  /// Mengambil satu analisis milik pengguna aktif.
  @override
  Future<Analisis> ambilAnalisis(int id) async {
    final email = _emailAktif();
    await Future<void>.delayed(jeda);
    final contoh = _data[email]?.where((analisis) => analisis.id == id);
    return _unggahan.cari(email, id) ??
        contoh?.firstOrNull ??
        (throw const GagalAnalisis(JenisGagalAnalisis.tidakDitemukan));
  }

  /// Menyerahkan file ke [UnggahanContoh], yang berperan sebagai backend.
  @override
  Future<Analisis> unggah({
    required String nama,
    required String namaAplikasi,
    required BerkasCsv berkas,
  }) async {
    final email = _emailAktif();
    await Future<void>.delayed(jeda);
    return _unggahan.unggah(
      email,
      nama: nama,
      namaAplikasi: namaAplikasi,
      berkas: berkas,
    );
  }

  /// Menghapus analisis, tetapi hanya dari daftar milik pengguna aktif.
  @override
  Future<void> hapus(int id) async {
    final email = _emailAktif();
    await Future<void>.delayed(jeda);
    if (_unggahan.hapus(email, id)) return;
    final milikSendiri = _data[email] ?? [];
    final letak = milikSendiri.indexWhere((analisis) => analisis.id == id);
    if (letak < 0) {
      throw const GagalAnalisis(JenisGagalAnalisis.tidakDitemukan);
    }
    milikSendiri.removeAt(letak);
  }

  /// Mengembalikan rincian, tetapi hanya untuk analisis milik pengguna aktif.
  @override
  Future<RincianAnalisis> ambilRincian(int id) async {
    final email = _emailAktif();
    await Future<void>.delayed(jeda);
    final rincian = UnggahanContoh.termasuk(id)
        ? _unggahan.hasilSelesai(email, id)?.rincian
        : _milikSendiri(email, id)
        ? rincianContoh[id]
        : null;
    return rincian ??
        (throw const GagalAnalisis(JenisGagalAnalisis.tidakDitemukan));
  }

  /// Mengembalikan kata kunci topik dan lima ulasan terbarunya, tetapi hanya
  /// jika analisisnya milik pengguna aktif.
  ///
  /// Contoh ulasannya diambil dari ulasan analisis yang sama, sehingga pasti
  /// juga ada di Daftar Ulasan.
  @override
  Future<DetailTopik> ambilDetailTopik(int idTopik) async {
    final email = _emailAktif();
    await Future<void>.delayed(jeda);
    final idAnalisis =
        _analisisPemilikTopik(idTopik) ??
        (throw const GagalAnalisis(JenisGagalAnalisis.tidakDitemukan));
    final semua = _ulasanMilikSendiri(email, idAnalisis);
    final kataKunci = UnggahanContoh.termasuk(idAnalisis)
        ? _unggahan.hasilSelesai(email, idAnalisis)!.kataKunci[idTopik]
        : topikContoh[idTopik]!.kataKunci;
    return DetailTopik(
      kataKunci:
          kataKunci ??
          (throw const GagalAnalisis(JenisGagalAnalisis.tidakDitemukan)),
      contohUlasan: semua.where((u) => u.idTopik == idTopik).take(5).toList(),
    );
  }

  /// Mengembalikan satu halaman ulasan yang cocok, dengan aturan yang sama
  /// seperti yang diminta dari backend.
  @override
  Future<HasilUlasan> ambilUlasan(
    int idAnalisis, {
    String kataKunci = '',
    Sentimen? sentimen,
    int? idTopik,
    int halaman = 1,
  }) async {
    if (halaman < 1) {
      throw ArgumentError.value(halaman, 'halaman', 'Dimulai dari 1');
    }
    final email = _emailAktif();
    await Future<void>.delayed(jeda);
    final semua = _ulasanMilikSendiri(email, idAnalisis);
    if (idTopik != null && _analisisPemilikTopik(idTopik) != idAnalisis) {
      throw const GagalAnalisis(JenisGagalAnalisis.tidakDitemukan);
    }

    final kata = kataKunci.trim().toLowerCase();
    final cocok = [
      for (final u in semua)
        if ((sentimen == null || u.sentimen == sentimen) &&
            (idTopik == null || u.idTopik == idTopik) &&
            u.teks.toLowerCase().contains(kata))
          u,
    ];
    final awal = (halaman - 1) * ukuranHalaman;
    return HasilUlasan(
      daftar: cocok.skip(awal).take(ukuranHalaman).toList(),
      total: cocok.length,
      adaLagi: awal + ukuranHalaman < cocok.length,
    );
  }

  /// Semua ulasan analisis bernomor [id], jika analisis itu milik [email] dan
  /// sudah selesai.
  ///
  /// Analisis yang belum selesai belum punya ulasan berlabel, jadi dianggap
  /// tidak ditemukan, sama seperti rinciannya.
  List<Ulasan> _ulasanMilikSendiri(String email, int id) {
    if (UnggahanContoh.termasuk(id)) {
      return _unggahan.hasilSelesai(email, id)?.ulasan ??
          (throw const GagalAnalisis(JenisGagalAnalisis.tidakDitemukan));
    }
    for (final analisis in _data[email] ?? const <Analisis>[]) {
      if (analisis.status case Selesai(:final hasil) when analisis.id == id) {
        return _ulasan[id] ??= buatUlasanContoh(
          idAnalisis: id,
          hasil: hasil,
          rincian: rincianContoh[id]!,
          keluhanTopik: {
            for (final MapEntry(:key, :value) in topikContoh.entries)
              key: value.keluhan,
          },
          setiapTanpaRating: tanpaRatingContoh[id],
        );
      }
    }
    throw const GagalAnalisis(JenisGagalAnalisis.tidakDitemukan);
  }

  /// Nomor analisis pemilik topik bernomor [idTopik], atau `null` jika topik
  /// itu tidak ada.
  int? _analisisPemilikTopik(int idTopik) =>
      UnggahanContoh.analisisPemilikTopik(idTopik) ??
      topikContoh[idTopik]?.idAnalisis;

  /// Apakah analisis bernomor [id] ada di daftar milik [email].
  ///
  /// Analisis yang sudah dihapus tidak ada lagi di daftar, sehingga rinciannya
  /// ikut tertutup.
  bool _milikSendiri(String email, int id) =>
      _data[email]?.any((analisis) => analisis.id == id) ?? false;

  /// Email pengguna aktif. Permintaan ditolak jika belum ada yang masuk.
  String _emailAktif() =>
      penggunaAktif()?.email ??
      (throw const GagalAnalisis(JenisGagalAnalisis.belumMasuk));
}
