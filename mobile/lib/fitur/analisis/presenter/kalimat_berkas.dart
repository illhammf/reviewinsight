// Menyusun kalimat keterangan file yang diunggah (PRD 7.2).

import '../../../inti/format.dart';
import '../model/analisis.dart';

/// Kalimat-kalimat yang menjelaskan [berkas]: ulasan yang diterima, baris
/// yang dilewati, dan nilai yang dianggap kosong.
///
/// Angka nol tidak disebut, agar keterangannya pendek. Rating dan tanggal
/// yang tidak sesuai disertai format yang benar, supaya pengguna tahu cara
/// memperbaiki filenya untuk unggahan berikutnya.
List<String> kalimatBerkas(KeteranganBerkas berkas) {
  final dilewati = [
    if (berkas.barisKosong > 0)
      '${formatAngka(berkas.barisKosong)} baris kosong',
    if (berkas.duplikat > 0) '${formatAngka(berkas.duplikat)} ulasan duplikat',
  ];
  return [
    '${formatAngka(berkas.jumlahUlasan)} ulasan diterima.',
    if (dilewati.isNotEmpty) '${dilewati.join(' dan ')} dilewati.',
    if (berkas.ratingTidakSesuai > 0)
      '${formatAngka(berkas.ratingTidakSesuai)} rating tidak sesuai dianggap '
          'kosong. Rating harus angka bulat 1 sampai 5.',
    if (berkas.tanggalTidakSesuai > 0)
      '${formatAngka(berkas.tanggalTidakSesuai)} tanggal tidak sesuai '
          'dianggap kosong. Tanggal harus berbentuk YYYY-MM-DD, misalnya '
          '2025-06-20.',
  ];
}
