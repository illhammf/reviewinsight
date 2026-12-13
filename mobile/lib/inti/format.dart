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
