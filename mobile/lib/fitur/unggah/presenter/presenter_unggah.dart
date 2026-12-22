// Logika halaman Unggah Dataset: memilih, memeriksa, dan mengirim file.

import 'dart:developer';

import '../../analisis/model/berkas_csv.dart';
import '../../analisis/model/layanan_analisis.dart';
import '../model/pemeriksa_berkas.dart';
import '../model/pemilih_berkas.dart';
import '../model/validasi_unggah.dart';
import '../tampilan/kontrak_unggah.dart';

/// Mengatur isian, pemeriksaan file, dan pengiriman di Unggah Dataset.
class PresenterUnggah {
  /// Membuat presenter.
  ///
  /// [periksa] menjalankan pemeriksaan file. Aplikasi memakai
  /// [periksaDiLatar], sedangkan pengujian bisa memakai versi yang langsung
  /// selesai.
  PresenterUnggah({
    required this.tampilan,
    required this.layanan,
    required this.pemilih,
    this.periksa = periksaDiLatar,
  });

  /// Halaman yang diperintah.
  final TampilanUnggah tampilan;

  /// Tujuan pengiriman file.
  final LayananAnalisis layanan;

  /// Pembuka pemilih file.
  final PemilihBerkas pemilih;

  /// Pemeriksa file.
  final Future<HasilPemeriksaan> Function(BerkasCsv berkas) periksa;

  BerkasCsv? _berkas;

  // Hasil pemeriksaan _berkas. null berarti masih diperiksa.
  HasilPemeriksaan? _hasil;

  // Bertambah setiap kali file diganti, agar hasil pemeriksaan file lama
  // yang datang terlambat bisa dikenali dan dibuang.
  int _putaran = 0;

  Map<KolomUnggah, String> _kesalahan = const {};
  bool _memilih = false;
  bool _mengirim = false;
  bool _ditutup = false;

  /// Menandai halaman sudah ditutup agar tidak diperintah lagi.
  void tutup() => _ditutup = true;

  /// Membuka pemilih file, lalu memeriksa file yang dipilih.
  ///
  /// Jika pengguna batal, file yang sudah dipilih sebelumnya tetap dipakai.
  /// Selama mengirim, file tidak bisa diganti.
  Future<void> pilihBerkas() async {
    if (_memilih || _mengirim) return;
    _memilih = true;
    final BerkasCsv? berkas;
    try {
      berkas = await pemilih.pilih();
    } on Exception catch (gangguan) {
      log('Pemilih file gagal: ${gangguan.runtimeType}');
      if (!_ditutup) {
        tampilan.tampilkanPesan('File tidak dapat dibuka. Coba lagi.');
      }
      return;
    } finally {
      _memilih = false;
    }
    if (berkas == null || _ditutup) return;

    final putaran = ++_putaran;
    _berkas = berkas;
    _hasil = null;
    _tampilkanKesalahan({..._kesalahan}..remove(KolomUnggah.berkas));
    tampilan.tampilkanBerkas(BerkasDiperiksa(berkas.nama));

    HasilPemeriksaan hasil;
    try {
      hasil = await periksa(berkas);
    } catch (gangguan) {
      // Semua jenis kesalahan ditangkap, termasuk Error, karena kegagalan di
      // isolate datang sebagai RemoteError. Tanpa ini, kotak file terus
      // menampilkan "memeriksa".
      log('Pemeriksaan file gagal: ${gangguan.runtimeType}');
      hasil = const BerkasDitolak(
        'File tidak dapat diperiksa.',
        petunjuk: 'Pilih file lagi. Jika tetap gagal, simpan ulang filenya.',
      );
    }
    if (_ditutup || putaran != _putaran) return;
    _hasil = hasil;
    tampilan.tampilkanBerkas(switch (hasil) {
      BerkasLolos(:final ukuran, :final jumlahBaris, :final kolom) =>
        BerkasSiap(
          berkas.nama,
          ukuran: ukuran,
          jumlahBaris: jumlahBaris,
          kolom: kolom,
        ),
      BerkasDitolak(:final alasan, :final petunjuk) => BerkasSalah(
        berkas.nama,
        alasan: alasan,
        petunjuk: petunjuk,
      ),
    });
  }

  /// Memeriksa isian, lalu mengirim file dengan [nama] dan [namaAplikasi].
  ///
  /// File yang masih diperiksa atau ditolak tidak dikirim. Alasannya sudah
  /// tampil di kotak file, jadi cukup ditandai.
  Future<void> kirim({
    required String nama,
    required String namaAplikasi,
  }) async {
    if (_mengirim) return;
    final hasil = _hasil;
    final kesalahanBerkas = switch ((_berkas, hasil)) {
      (null, _) => 'Pilih file CSV.',
      (_, null) => 'Tunggu sampai file selesai diperiksa.',
      (_, BerkasDitolak()) => 'Ganti dengan file CSV yang benar.',
      _ => null,
    };
    _tampilkanKesalahan({
      KolomUnggah.nama: ?periksaNamaAnalisis(nama),
      KolomUnggah.namaAplikasi: ?periksaNamaAplikasi(namaAplikasi),
      KolomUnggah.berkas: ?kesalahanBerkas,
    });
    if (_kesalahan.isNotEmpty) return;

    final berkas = _berkas!;
    _mengirim = true;
    tampilan.tampilkanMengirim(true);
    // Hasil disimpan dulu sebagai aksi, agar tombol sudah kembali normal
    // sebelum halaman berganti.
    void Function() lanjutan;
    try {
      final analisis = await layanan.unggah(
        nama: nama.trim(),
        namaAplikasi: namaAplikasi.trim(),
        berkas: berkas,
      );
      lanjutan = () => tampilan.bukaStatusProses(analisis);
    } on DatasetDitolak catch (tolak) {
      lanjutan = () {
        // Dianggap seperti file yang ditolak aplikasi, agar tidak dikirim
        // ulang tanpa diganti.
        _hasil = BerkasDitolak(tolak.alasan, petunjuk: tolak.petunjuk ?? '');
        tampilan.tampilkanBerkas(
          BerkasSalah(
            berkas.nama,
            alasan: tolak.alasan,
            petunjuk: tolak.petunjuk,
          ),
        );
      };
    } on Exception catch (gangguan) {
      log('Unggah gagal: ${gangguan.runtimeType}');
      lanjutan = () => tampilan.tampilkanPesan(
        'File gagal dikirim. Periksa internet Anda, lalu coba lagi.',
      );
    } finally {
      _mengirim = false;
      if (!_ditutup) tampilan.tampilkanMengirim(false);
    }
    if (!_ditutup) lanjutan();
  }

  /// Menyimpan dan menampilkan [kesalahan].
  void _tampilkanKesalahan(Map<KolomUnggah, String> kesalahan) {
    _kesalahan = kesalahan;
    tampilan.tampilkanKesalahan(kesalahan);
  }
}
