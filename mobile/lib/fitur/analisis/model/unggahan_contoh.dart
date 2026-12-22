// Pengganti backend untuk file yang diunggah selama backend belum ada.
// Hapus file ini bersama layanan contoh saat backend siap. Aturan
// pembersihan barisnya ditulis juga di docs/contoh_csv/README.md sebagai
// acuan backend.

import '../../unggah/model/pemeriksa_berkas.dart';
import '../../unggah/model/validasi_unggah.dart';
import 'analisis.dart';
import 'berkas_csv.dart';
import 'layanan_analisis.dart';
import 'pengolah_contoh.dart';

/// Hasil membersihkan baris data sebuah file.
class HasilPembersihan {
  /// Membuat hasil pembersihan.
  const HasilPembersihan({required this.ulasan, required this.keterangan});

  /// Ulasan yang diterima, sesuai urutan di file.
  final List<UlasanBersih> ulasan;

  /// Jumlah ulasan yang diterima dan baris yang dilewati atau dibersihkan.
  final KeteranganBerkas keterangan;
}

/// Rating yang sah: satu angka 1 sampai 5.
final _polaRating = RegExp(r'^[1-5]$');

/// Tanggal yang sah bentuknya: YYYY-MM-DD.
final _polaTanggal = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// Spasi berlebih, termasuk tab dan baris baru.
final _spasi = RegExp(r'\s+');

/// Membersihkan [baris] dengan aturan backend (PRD 7.2).
///
/// Untuk setiap baris, sesuai urutan di file:
///
/// 1. Baris tanpa teks ulasan, yaitu kosong atau hanya spasi, dilewati dan
///    dihitung sebagai baris kosong.
/// 2. Rating dan tanggal dibersihkan. Yang kosong tetap kosong. Yang tidak
///    sesuai juga dianggap kosong.
/// 3. Baris yang teks ulasan, rating, dan tanggal bersihnya sama dengan baris
///    yang sudah diterima dilewati dan dihitung sebagai duplikat. Teks
///    dibandingkan tanpa membedakan huruf besar dan spasi berlebih.
/// 4. Baris lain diterima. Rating dan tanggal yang tidak sesuai hanya dihitung
///    pada baris yang diterima, agar satu kesalahan tidak terhitung dua kali.
HasilPembersihan bersihkanBaris(List<BarisMentah> baris) {
  final ulasan = <UlasanBersih>[];
  final sudahAda = <(String, int?, DateTime?)>{};
  var kosong = 0;
  var duplikat = 0;
  var ratingSalah = 0;
  var tanggalSalah = 0;

  for (final b in baris) {
    final teks = b.ulasan.trim();
    if (teks.isEmpty) {
      kosong++;
      continue;
    }
    final isiRating = b.rating.trim();
    final isiTanggal = b.tanggal.trim();
    final rating = _bacaRating(isiRating);
    final tanggal = _bacaTanggal(isiTanggal);

    // Record dibandingkan menurut isinya, jadi bisa langsung dipakai di Set.
    final kunci = (teks.replaceAll(_spasi, ' ').toLowerCase(), rating, tanggal);
    if (!sudahAda.add(kunci)) {
      duplikat++;
      continue;
    }
    if (rating == null && isiRating.isNotEmpty) ratingSalah++;
    if (tanggal == null && isiTanggal.isNotEmpty) tanggalSalah++;
    ulasan.add(UlasanBersih(teks: teks, rating: rating, tanggal: tanggal));
  }

  return HasilPembersihan(
    ulasan: ulasan,
    keterangan: KeteranganBerkas(
      jumlahUlasan: ulasan.length,
      barisKosong: kosong,
      duplikat: duplikat,
      ratingTidakSesuai: ratingSalah,
      tanggalTidakSesuai: tanggalSalah,
    ),
  );
}

/// Rating dari [isi], atau `null` jika bukan satu angka 1 sampai 5.
///
/// "4.5" dan "4,0" juga ditolak, karena rating Play Store selalu bulat.
int? _bacaRating(String isi) =>
    _polaRating.hasMatch(isi) ? int.parse(isi) : null;

/// Tanggal dari [isi], atau `null` jika bukan YYYY-MM-DD yang ada di
/// kalender.
///
/// DateTime(2025, 2, 30) diam-diam menjadi 2 Maret, jadi hasilnya dibandingkan
/// lagi dengan angka aslinya untuk menolak tanggal seperti itu.
DateTime? _bacaTanggal(String isi) {
  final cocok = _polaTanggal.firstMatch(isi);
  if (cocok == null) return null;
  final [tahun, bulan, hari] = [
    for (var i = 1; i <= 3; i++) int.parse(cocok.group(i)!),
  ];
  final tanggal = DateTime(tahun, bulan, hari);
  final sah =
      tanggal.year == tahun && tanggal.month == bulan && tanggal.day == hari;
  return sah ? tanggal : null;
}

/// Satu file yang sudah diterima.
class _Unggahan {
  /// Membuat catatan unggahan yang baru diterima.
  _Unggahan({
    required this.id,
    required this.nama,
    required this.namaAplikasi,
    required this.diterima,
    required this.ulasan,
    required this.keterangan,
  });

  final int id;
  final String nama;
  final String namaAplikasi;
  final DateTime diterima;
  final List<UlasanBersih> ulasan;
  final KeteranganBerkas keterangan;

  /// Hasil olahan, dihitung sekali saat pertama dibutuhkan. `null` berarti
  /// olahan gagal.
  late final HasilOlahan? olahan = olahUlasan(id, ulasan);
}

/// Menyimpan file yang diunggah dan menentukan statusnya.
///
/// Status tidak diubah oleh pewaktu. Status dihitung dari umur unggahan
/// setiap kali diminta: Menunggu selama [lamaMenunggu], Diproses selama
/// [lamaDiproses], lalu Selesai atau Gagal. Dengan begitu tidak ada pewaktu
/// yang perlu dihentikan, dan pengujian cukup memajukan [sekarang].
class UnggahanContoh {
  /// Membuat penyimpan dengan jam [sekarang].
  UnggahanContoh({required this.sekarang});

  /// Mengembalikan waktu sekarang. Pengujian memakai jam tiruan.
  final DateTime Function() sekarang;

  /// Lama status Menunggu.
  static const lamaMenunggu = Duration(seconds: 2);

  /// Lama status Diproses.
  static const lamaDiproses = Duration(seconds: 4);

  /// Nomor analisis unggahan dimulai dari sini, di atas nomor data contoh.
  static const nomorPertama = 100;

  var _nomorBerikutnya = nomorPertama;

  /// Unggahan setiap pengguna, dengan email sebagai kuncinya.
  final _milik = <String, List<_Unggahan>>{};

  /// Apakah analisis bernomor [id] berasal dari unggahan.
  static bool termasuk(int id) => id >= nomorPertama;

  /// Nomor analisis pemilik topik bernomor [idTopik], atau `null` jika topik
  /// itu bukan dari unggahan.
  static int? analisisPemilikTopik(int idTopik) =>
      termasuk(idTopik ~/ 100) ? idTopik ~/ 100 : null;

  /// Memeriksa ulang isian dan [berkas], membersihkan barisnya, lalu
  /// menyimpannya sebagai milik [email].
  ///
  /// Melempar [DatasetDitolak] seperti backend yang menjawab 422.
  Analisis unggah(
    String email, {
    required String nama,
    required String namaAplikasi,
    required BerkasCsv berkas,
  }) {
    final salahNama =
        periksaNamaAnalisis(nama) ?? periksaNamaAplikasi(namaAplikasi);
    if (salahNama != null) throw DatasetDitolak(salahNama);

    final List<BarisMentah> baris;
    switch (periksaBerkas(berkas)) {
      case BerkasDitolak(:final alasan, :final petunjuk):
        throw DatasetDitolak(alasan, petunjuk: petunjuk);
      case BerkasLolos(baris: final semua):
        baris = semua;
    }

    final bersih = bersihkanBaris(baris);
    if (bersih.ulasan.isEmpty) {
      throw const DatasetDitolak(
        'Tidak ada ulasan yang dapat dianalisis.',
        petunjuk: 'Semua baris kosong atau duplikat. Periksa kolom ulasan.',
      );
    }

    final baru = _Unggahan(
      id: _nomorBerikutnya++,
      nama: nama.trim(),
      namaAplikasi: namaAplikasi.trim(),
      diterima: sekarang(),
      ulasan: bersih.ulasan,
      keterangan: bersih.keterangan,
    );
    (_milik[email] ??= []).add(baru);
    return _jadikanAnalisis(baru);
  }

  /// Semua unggahan milik [email] dengan status terbarunya.
  List<Analisis> daftar(String email) => [
    for (final unggahan in _milik[email] ?? const <_Unggahan>[])
      _jadikanAnalisis(unggahan),
  ];

  /// Unggahan bernomor [id] milik [email], atau `null` jika tidak ada.
  Analisis? cari(String email, int id) {
    final unggahan = _cari(email, id);
    return unggahan == null ? null : _jadikanAnalisis(unggahan);
  }

  /// Menghapus unggahan bernomor [id] milik [email]. Mengembalikan `false`
  /// jika tidak ada.
  bool hapus(String email, int id) {
    final unggahan = _cari(email, id);
    return unggahan != null && _milik[email]!.remove(unggahan);
  }

  /// Hasil olahan unggahan bernomor [id] milik [email], tetapi hanya jika
  /// statusnya sudah Selesai.
  HasilOlahan? hasilSelesai(String email, int id) {
    final unggahan = _cari(email, id);
    if (unggahan == null || _status(unggahan) is! Selesai) return null;
    return unggahan.olahan;
  }

  /// Unggahan bernomor [id] milik [email], atau `null` jika tidak ada.
  _Unggahan? _cari(String email, int id) {
    for (final unggahan in _milik[email] ?? const <_Unggahan>[]) {
      if (unggahan.id == id) return unggahan;
    }
    return null;
  }

  /// Status [unggahan] menurut umurnya.
  StatusAnalisis _status(_Unggahan unggahan) {
    final umur = sekarang().difference(unggahan.diterima);
    if (umur < lamaMenunggu) return const Menunggu();
    if (umur < lamaMenunggu + lamaDiproses) return const Diproses();
    final olahan = unggahan.olahan;
    return olahan == null ? const Gagal(pesanTanpaTeks) : Selesai(olahan.hasil);
  }

  /// Mengubah [unggahan] menjadi [Analisis] dengan status saat ini, dalam
  /// bentuk yang sama seperti jawaban backend.
  Analisis _jadikanAnalisis(_Unggahan unggahan) => Analisis(
    id: unggahan.id,
    nama: unggahan.nama,
    namaAplikasi: unggahan.namaAplikasi,
    dibuatPada: unggahan.diterima,
    status: _status(unggahan),
    berkas: unggahan.keterangan,
  );
}
