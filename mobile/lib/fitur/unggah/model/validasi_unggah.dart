// Pemeriksaan isian nama di halaman Unggah Dataset (PRD 7.2).

/// Panjang nama analisis paling banyak, dalam karakter.
const batasNamaAnalisis = 100;

/// Panjang nama aplikasi paling banyak, dalam karakter.
const batasNamaAplikasi = 50;

/// Mengembalikan pesan kesalahan untuk nama analisis [nama], atau `null` jika
/// sudah benar.
String? periksaNamaAnalisis(String nama) =>
    _periksa(nama, 'Nama analisis', batasNamaAnalisis);

/// Mengembalikan pesan kesalahan untuk nama aplikasi [nama], atau `null` jika
/// sudah benar.
String? periksaNamaAplikasi(String nama) =>
    _periksa(nama, 'Nama aplikasi', batasNamaAplikasi);

/// Memeriksa [isi] yang wajib diisi dan paling banyak [batas] karakter.
///
/// Spasi di ujung dibuang dulu, karena tidak ikut disimpan. Panjangnya
/// dihitung per karakter Unicode (`runes`), sama seperti `mb_strlen` di PHP,
/// sehingga "é" dan "😀" masing-masing dihitung satu.
String? _periksa(String isi, String judul, int batas) {
  final bersih = isi.trim();
  if (bersih.isEmpty) return 'Isi ${judul.toLowerCase()}.';
  if (bersih.runes.length > batas) {
    return '$judul paling banyak $batas karakter.';
  }
  return null;
}
