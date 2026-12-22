// Penulisan angka dan tanggal sesuai kebiasaan Indonesia.

const _bulan = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

// Cocok dengan setiap posisi yang diikuti kelipatan tiga angka.
final _batasRibuan = RegExp(r'\B(?=(\d{3})+$)');

/// Menulis [angka] dengan titik pemisah ribuan, misalnya `1.250`.
String formatAngka(int angka) => '$angka'.replaceAll(_batasRibuan, '.');

/// Menulis [tanggal] secara singkat, misalnya `20 Jun 2025`.
String formatTanggal(DateTime tanggal) =>
    '${formatTanggalPendek(tanggal)} ${tanggal.year}';

/// Menulis [tanggal] tanpa tahun, misalnya `20 Jun`. Dipakai di sumbu grafik
/// yang sempit.
String formatTanggalPendek(DateTime tanggal) =>
    '${tanggal.day} ${_bulan[tanggal.month - 1]}';

/// Menulis ukuran file [byte], misalnya `245 KB` atau `6,2 MB`.
///
/// 1 KB = 1.024 byte dan 1 MB = 1.024 KB, sama seperti batas 5 MB di PRD 7.2.
/// Angkanya dibulatkan ke atas, agar file yang sedikit di atas batas tidak
/// tertulis "5,0 MB" lalu membingungkan karena ditolak.
String formatUkuran(int byte) {
  const kb = 1024;
  const mb = 1024 * kb;
  if (byte < mb) return '${formatAngka((byte + kb - 1) ~/ kb)} KB';
  // Pembagian bilangan bulat yang dibulatkan ke atas, dalam satuan 0,1 MB.
  final persepuluh = (byte * 10 + mb - 1) ~/ mb;
  return '${formatAngka(persepuluh ~/ 10)},${persepuluh % 10} MB';
}
