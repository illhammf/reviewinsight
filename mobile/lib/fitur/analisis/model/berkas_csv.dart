// Isi file CSV yang dipilih pengguna untuk diunggah.

import 'dart:typed_data';

/// File CSV beserta namanya, apa adanya seperti yang dipilih pengguna.
///
/// Dipakai pemeriksa di aplikasi dan dikirim utuh ke layanan, karena backend
/// memeriksa ulang dan membaca isinya sendiri.
class BerkasCsv {
  /// Membuat berkas bernama [nama] dengan [isi].
  const BerkasCsv({required this.nama, required this.isi});

  /// Nama file, misalnya `ulasan_gojek.csv`.
  final String nama;

  /// Isi file dalam bentuk byte, belum diubah menjadi teks.
  ///
  /// Disimpan sebagai byte agar pengodeannya masih bisa diperiksa. Setelah
  /// menjadi teks, file Windows-1252 dan UTF-8 tidak bisa dibedakan lagi.
  final Uint8List isi;
}
