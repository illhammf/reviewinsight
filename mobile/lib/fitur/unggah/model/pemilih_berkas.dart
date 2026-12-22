// Cara membuka pemilih file HP untuk memilih CSV.

import 'package:file_selector/file_selector.dart';

import '../../analisis/model/berkas_csv.dart';

/// Pembuka pemilih file yang dikenal presenter.
///
/// Dibuat sebagai antarmuka agar pengujian bisa memakai pemilih tiruan, karena
/// pemilih file sungguhan adalah halaman Android yang tidak bisa dibuka di
/// pengujian. Jika package-nya diganti, hanya file ini yang berubah.
abstract interface class PemilihBerkas {
  /// Membuka pemilih file, lalu mengembalikan file yang dipilih.
  ///
  /// Mengembalikan `null` jika pengguna menutup pemilih tanpa memilih.
  Future<BerkasCsv?> pilih();
}

/// Pemilih file bawaan Android lewat package `file_selector`.
///
/// Android menampilkan pemilih dokumennya sendiri, termasuk folder Download
/// dan Google Drive, jadi aplikasi tidak perlu izin membaca penyimpanan.
class PemilihBerkasSistem implements PemilihBerkas {
  /// Membuat pemilih file.
  const PemilihBerkasSistem();

  /// Jenis file yang ditampilkan di pemilih.
  ///
  /// Android menamai jenis CSV berbeda-beda, misalnya `text/csv`,
  /// `text/comma-separated-values`, atau `text/plain`. Karena itu semua file
  /// teks ditampilkan, dan akhiran `.csv` diperiksa lagi oleh aplikasi.
  static const _jenis = XTypeGroup(
    label: 'CSV',
    extensions: ['csv'],
    mimeTypes: ['text/*', 'application/csv', 'application/vnd.ms-excel'],
  );

  /// Membuka pemilih dan membaca isi file yang dipilih.
  @override
  Future<BerkasCsv?> pilih() async {
    final file = await openFile(acceptedTypeGroups: const [_jenis]);
    if (file == null) return null;
    return BerkasCsv(nama: file.name, isi: await file.readAsBytes());
  }
}
