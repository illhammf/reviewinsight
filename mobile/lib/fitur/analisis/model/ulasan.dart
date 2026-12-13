// Data satu ulasan beserta hasil prediksi sentimennya.

/// Label sentimen hasil prediksi (PRD 7.3).
enum Sentimen {
  /// Ulasan bernada baik.
  positif('Positif'),

  /// Ulasan yang tidak condong ke baik maupun buruk.
  netral('Netral'),

  /// Ulasan bernada buruk. Hanya ulasan ini yang dikelompokkan menjadi topik.
  negatif('Negatif');

  /// Menentukan tulisan setiap sentimen.
  const Sentimen(this.label);

  /// Tulisan yang ditampilkan, diawali huruf besar.
  final String label;
}

/// Satu ulasan dari file yang diunggah, beserta hasil analisisnya.
///
/// Nama penulis tidak ada di sini karena tidak disimpan (PRD 10).
class Ulasan {
  /// Membuat data ulasan.
  ///
  /// [rating] dan [tanggal] boleh kosong karena kolomnya tidak wajib di file
  /// CSV (PRD 7.2). [idTopik] dan [namaTopik] kosong jika ulasan tidak masuk
  /// topik mana pun, misalnya karena bukan ulasan negatif.
  const Ulasan({
    required this.id,
    required this.teks,
    required this.sentimen,
    this.rating,
    this.tanggal,
    this.idTopik,
    this.namaTopik,
    this.skor,
  });

  /// Nomor unik. Juga penentu urutan kedua jika tanggalnya sama.
  final int id;

  /// Isi ulasan apa adanya.
  final String teks;

  /// Hasil prediksi model.
  final Sentimen sentimen;

  /// Bintang 1 sampai 5, jika ada di file.
  final int? rating;

  /// Tanggal ulasan ditulis, jika ada di file.
  final DateTime? tanggal;

  /// Nomor topik keluhan, jika ulasan ini masuk salah satu topik.
  final int? idTopik;

  /// Nama topik keluhan, dikirim bersama [idTopik] agar tidak perlu dicari.
  final String? namaTopik;

  /// Keyakinan model terhadap [sentimen], dari 0 sampai 1 (kolom `skor`).
  ///
  /// Nilai 0,92 berarti model memberi peluang 92% untuk label yang dipilihnya.
  /// Ini bukan jaminan labelnya benar: model bisa sangat yakin dan tetap
  /// keliru, misalnya pada ulasan bernada sindiran.
  final double? skor;
}
