// Isi data contoh untuk LayananAnalisisContoh.
//
// Semua nama aplikasi dipakai sebagai contoh. Angka, topik, dan teks ulasan di
// sini adalah karangan, bukan data atau penilaian sungguhan.

import 'analisis.dart';
import 'detail_topik.dart';
import 'rincian_analisis.dart';
import 'ulasan.dart';

/// Membuat analisis setiap akun contoh, dengan email sebagai kunci.
///
/// Dibuat baru setiap dipanggil, sehingga analisis yang dihapus muncul lagi
/// setelah aplikasi dibuka ulang.
Map<String, List<Analisis>> buatAnalisisContoh() => {
  'demo@contoh.com': [
    Analisis(
      id: 8,
      nama: 'Ulasan Flip',
      namaAplikasi: 'Flip',
      dibuatPada: DateTime(2025, 6, 12),
      status: const Selesai(
        HasilSentimen(positif: 90, netral: 18, negatif: 12),
      ),
    ),
    Analisis(
      id: 1,
      nama: 'Ulasan Traveloka',
      namaAplikasi: 'Traveloka',
      dibuatPada: DateTime(2025, 6, 15),
      status: const Selesai(
        HasilSentimen(positif: 403, netral: 117, negatif: 130),
      ),
    ),
    Analisis(
      id: 2,
      nama: 'Ulasan Tokopedia',
      namaAplikasi: 'Tokopedia',
      dibuatPada: DateTime(2025, 6, 17),
      status: const Gagal(
        'Proses analisis terhenti. Unggah ulang file untuk mencoba lagi.',
      ),
    ),
    Analisis(
      id: 3,
      nama: 'Ulasan Shopee',
      namaAplikasi: 'Shopee',
      dibuatPada: DateTime(2025, 6, 18),
      status: const Selesai(
        HasilSentimen(positif: 1100, netral: 300, negatif: 600),
      ),
    ),
    Analisis(
      id: 4,
      nama: 'Ulasan Gojek',
      namaAplikasi: 'Gojek',
      dibuatPada: DateTime(2025, 6, 20),
      status: const Selesai(
        HasilSentimen(positif: 775, netral: 150, negatif: 325),
      ),
    ),
    Analisis(
      id: 5,
      nama: 'Ulasan DANA',
      namaAplikasi: 'DANA',
      dibuatPada: DateTime(2025, 6, 21),
      status: const Diproses(),
    ),
    Analisis(
      id: 6,
      nama: 'Ulasan BRImo',
      namaAplikasi: 'BRImo',
      dibuatPada: DateTime(2025, 6, 22),
      status: const Menunggu(),
    ),
  ],
  'gagal@contoh.com': [
    Analisis(
      id: 7,
      nama: 'Ulasan Blibli',
      namaAplikasi: 'Blibli',
      dibuatPada: DateTime(2025, 6, 10),
      status: const Selesai(
        HasilSentimen(positif: 300, netral: 75, negatif: 125),
      ),
    ),
  ],
};

/// Rincian setiap analisis yang selesai, dengan nomor analisis sebagai kunci.
///
/// Shopee dan Blibli tidak punya tren karena filenya dianggap tanpa tanggal.
/// Traveloka hanya sebagian bertanggal. Flip punya kurang dari 20 ulasan
/// negatif, sehingga topiknya tidak dibentuk.
final rincianContoh = <int, RincianAnalisis>{
  4: RincianAnalisis(
    topik: const TopikDibentuk(
      jumlahNegatif: 325,
      daftar: [
        Topik(id: 41, nama: 'Masalah Login', jumlah: 117),
        Topik(id: 42, nama: 'Performa Aplikasi', jumlah: 91),
        Topik(id: 43, nama: 'Fitur Pembayaran', jumlah: 65),
        Topik(id: 44, nama: 'Tampilan & Desain', jumlah: 52),
      ],
    ),
    tren: Tren(
      jumlahBertanggal: 1250,
      titik: [
        TitikTren(
          mulai: DateTime(2025, 6, 1),
          positif: 130,
          netral: 28,
          negatif: 50,
        ),
        TitikTren(
          mulai: DateTime(2025, 6, 5),
          positif: 145,
          netral: 30,
          negatif: 52,
        ),
        TitikTren(
          mulai: DateTime(2025, 6, 9),
          positif: 155,
          netral: 31,
          negatif: 48,
        ),
        TitikTren(
          mulai: DateTime(2025, 6, 13),
          positif: 165,
          netral: 30,
          negatif: 85,
        ),
        TitikTren(
          mulai: DateTime(2025, 6, 17),
          positif: 180,
          netral: 31,
          negatif: 90,
        ),
      ],
    ),
  ),
  3: RincianAnalisis(
    topik: const TopikDibentuk(
      jumlahNegatif: 600,
      daftar: [
        Topik(id: 31, nama: 'Pengiriman Lambat', jumlah: 210),
        Topik(id: 32, nama: 'Pembayaran Gagal', jumlah: 150),
        Topik(id: 33, nama: 'Aplikasi Lambat', jumlah: 120),
        Topik(id: 34, nama: 'Layanan Pelanggan', jumlah: 90),
      ],
    ),
  ),
  1: RincianAnalisis(
    topik: const TopikDibentuk(
      jumlahNegatif: 130,
      daftar: [
        Topik(id: 11, nama: 'Pengembalian Dana', jumlah: 52),
        Topik(id: 12, nama: 'Perubahan Jadwal', jumlah: 39),
        Topik(id: 13, nama: 'Aplikasi Error', jumlah: 39),
      ],
    ),
    tren: Tren(
      jumlahBertanggal: 520,
      titik: [
        TitikTren(
          mulai: DateTime(2025, 6, 1),
          positif: 100,
          netral: 30,
          negatif: 30,
        ),
        TitikTren(
          mulai: DateTime(2025, 6, 6),
          positif: 105,
          netral: 32,
          negatif: 35,
        ),
        TitikTren(
          mulai: DateTime(2025, 6, 11),
          positif: 115,
          netral: 33,
          negatif: 40,
        ),
      ],
    ),
  ),
  7: RincianAnalisis(
    topik: const TopikDibentuk(
      jumlahNegatif: 125,
      daftar: [
        Topik(id: 71, nama: 'Pengiriman Terlambat', jumlah: 50),
        Topik(id: 72, nama: 'Promo Tidak Berlaku', jumlah: 45),
        Topik(id: 73, nama: 'Aplikasi Lambat', jumlah: 30),
      ],
    ),
  ),
  8: const RincianAnalisis(topik: TopikTidakDibentuk(jumlahNegatif: 12)),
};

/// Detail setiap topik beserta nomor analisis pemiliknya, dengan nomor topik
/// sebagai kunci. Nomor analisis dipakai untuk memeriksa pemilik topik.
final detailTopikContoh = <int, ({int idAnalisis, DetailTopik detail})>{
  41: (
    idAnalisis: 4,
    detail: DetailTopik(
      kataKunci: ['login', 'otp', 'masuk', 'akun'],
      contohUlasan: [
        Ulasan(
          id: 4101,
          teks: 'Kode OTP sering tidak masuk, jadi tidak bisa login.',
          sentimen: Sentimen.negatif,
          rating: 1,
          tanggal: DateTime(2025, 6, 18),
        ),
        Ulasan(
          id: 4102,
          teks: 'Tiap buka aplikasi disuruh login ulang terus.',
          sentimen: Sentimen.negatif,
          rating: 2,
          tanggal: DateTime(2025, 6, 14),
        ),
        Ulasan(
          id: 4103,
          teks: 'Akun tiba-tiba keluar sendiri dan susah masuk lagi.',
          sentimen: Sentimen.negatif,
          rating: 1,
          tanggal: DateTime(2025, 6, 6),
        ),
      ],
    ),
  ),
  42: (
    idAnalisis: 4,
    detail: DetailTopik(
      kataKunci: ['lemot', 'lambat', 'loading', 'berat'],
      contohUlasan: [
        Ulasan(
          id: 4201,
          teks: 'Aplikasinya lemot sejak pembaruan terakhir.',
          sentimen: Sentimen.negatif,
          rating: 1,
          tanggal: DateTime(2025, 6, 19),
        ),
        Ulasan(
          id: 4202,
          teks: 'Loading peta lama, padahal sinyal bagus.',
          sentimen: Sentimen.negatif,
          rating: 2,
          tanggal: DateTime(2025, 6, 11),
        ),
        Ulasan(
          id: 4203,
          teks: 'Sering tertutup sendiri saat dipakai.',
          sentimen: Sentimen.negatif,
          rating: 1,
          tanggal: DateTime(2025, 6, 3),
        ),
      ],
    ),
  ),
  43: (
    idAnalisis: 4,
    detail: DetailTopik(
      kataKunci: ['saldo', 'bayar', 'transaksi', 'gagal'],
      contohUlasan: [
        Ulasan(
          id: 4301,
          teks: 'Saldo sudah terpotong tapi transaksinya gagal.',
          sentimen: Sentimen.negatif,
          rating: 1,
          tanggal: DateTime(2025, 6, 17),
        ),
        Ulasan(
          id: 4302,
          teks: 'Pembayaran pakai saldo sering tertunda.',
          sentimen: Sentimen.negatif,
          rating: 2,
          tanggal: DateTime(2025, 6, 9),
        ),
        Ulasan(
          id: 4303,
          teks: 'Riwayat transaksi tidak muncul.',
          sentimen: Sentimen.negatif,
          rating: 2,
          tanggal: DateTime(2025, 6, 2),
        ),
      ],
    ),
  ),
  44: (
    idAnalisis: 4,
    detail: DetailTopik(
      kataKunci: ['menu', 'tampilan', 'tombol'],
      contohUlasan: [
        Ulasan(
          id: 4401,
          teks: 'Menu barunya membingungkan, susah mencari fitur.',
          sentimen: Sentimen.negatif,
          rating: 2,
          tanggal: DateTime(2025, 6, 20),
        ),
        Ulasan(
          id: 4402,
          teks: 'Tombolnya terlalu kecil di HP saya.',
          sentimen: Sentimen.negatif,
          rating: 3,
          tanggal: DateTime(2025, 6, 12),
        ),
        Ulasan(
          id: 4403,
          teks: 'Tampilan baru kurang nyaman dibaca.',
          sentimen: Sentimen.negatif,
          rating: 2,
          tanggal: DateTime(2025, 6, 7),
        ),
      ],
    ),
  ),
  31: (
    idAnalisis: 3,
    detail: DetailTopik(
      kataKunci: ['kirim', 'kurir', 'lambat', 'paket'],
      contohUlasan: [
        Ulasan(
          id: 3101,
          teks: 'Paket datang terlambat seminggu dari perkiraan.',
          sentimen: Sentimen.negatif,
          rating: 1,
        ),
        Ulasan(
          id: 3102,
          teks: 'Status pengiriman tidak berubah berhari-hari.',
          sentimen: Sentimen.negatif,
          rating: 2,
        ),
        Ulasan(
          id: 3103,
          teks: 'Kurir tidak bisa dihubungi.',
          sentimen: Sentimen.negatif,
        ),
      ],
    ),
  ),
  32: (
    idAnalisis: 3,
    detail: DetailTopik(
      kataKunci: ['bayar', 'gagal', 'checkout', 'saldo'],
      contohUlasan: [
        Ulasan(
          id: 3201,
          teks: 'Checkout gagal terus padahal saldo cukup.',
          sentimen: Sentimen.negatif,
          rating: 1,
        ),
        Ulasan(
          id: 3202,
          teks: 'Uang sudah terpotong tapi pesanan dibatalkan.',
          sentimen: Sentimen.negatif,
          rating: 1,
        ),
        Ulasan(
          id: 3203,
          teks: 'Metode pembayaran sering tidak bisa dipilih.',
          sentimen: Sentimen.negatif,
          rating: 2,
        ),
      ],
    ),
  ),
  33: (
    idAnalisis: 3,
    detail: DetailTopik(
      kataKunci: ['lambat', 'loading', 'macet'],
      contohUlasan: [
        Ulasan(
          id: 3301,
          teks: 'Halaman produk lama sekali terbuka.',
          sentimen: Sentimen.negatif,
          rating: 2,
        ),
        Ulasan(
          id: 3302,
          teks: 'Aplikasi macet saat membuka keranjang.',
          sentimen: Sentimen.negatif,
          rating: 1,
        ),
        Ulasan(
          id: 3303,
          teks: 'Gambar produk lama muncul.',
          sentimen: Sentimen.negatif,
        ),
      ],
    ),
  ),
  34: (
    idAnalisis: 3,
    detail: DetailTopik(
      kataKunci: ['cs', 'balas', 'komplain'],
      contohUlasan: [
        Ulasan(
          id: 3401,
          teks: 'Komplain tidak dibalas sudah tiga hari.',
          sentimen: Sentimen.negatif,
          rating: 1,
        ),
        Ulasan(
          id: 3402,
          teks: 'Jawaban CS selalu sama dan tidak menyelesaikan masalah.',
          sentimen: Sentimen.negatif,
          rating: 2,
        ),
        Ulasan(
          id: 3403,
          teks: 'Susah menghubungi layanan pelanggan.',
          sentimen: Sentimen.negatif,
          rating: 1,
        ),
      ],
    ),
  ),
  11: (
    idAnalisis: 1,
    detail: DetailTopik(
      kataKunci: ['refund', 'dana', 'batal'],
      contohUlasan: [
        Ulasan(
          id: 1101,
          teks: 'Refund sudah sebulan belum masuk.',
          sentimen: Sentimen.negatif,
          rating: 1,
          tanggal: DateTime(2025, 6, 10),
        ),
        Ulasan(
          id: 1102,
          teks: 'Pembatalan disetujui tapi dananya belum kembali.',
          sentimen: Sentimen.negatif,
          rating: 1,
        ),
        Ulasan(
          id: 1103,
          teks: 'Proses refund terlalu lama.',
          sentimen: Sentimen.negatif,
          rating: 2,
          tanggal: DateTime(2025, 6, 4),
        ),
      ],
    ),
  ),
  12: (
    idAnalisis: 1,
    detail: DetailTopik(
      kataKunci: ['jadwal', 'reschedule', 'tiket'],
      contohUlasan: [
        Ulasan(
          id: 1201,
          teks: 'Biaya reschedule tiket tidak jelas.',
          sentimen: Sentimen.negatif,
          rating: 2,
          tanggal: DateTime(2025, 6, 13),
        ),
        Ulasan(
          id: 1202,
          teks: 'Jadwal berubah tanpa pemberitahuan.',
          sentimen: Sentimen.negatif,
          rating: 1,
          tanggal: DateTime(2025, 6, 7),
        ),
        Ulasan(
          id: 1203,
          teks: 'Tidak bisa mengubah jadwal lewat aplikasi.',
          sentimen: Sentimen.negatif,
          rating: 2,
        ),
      ],
    ),
  ),
  13: (
    idAnalisis: 1,
    detail: DetailTopik(
      kataKunci: ['error', 'gagal', 'muat'],
      contohUlasan: [
        Ulasan(
          id: 1301,
          teks: 'Halaman pemesanan error terus.',
          sentimen: Sentimen.negatif,
          rating: 1,
          tanggal: DateTime(2025, 6, 12),
        ),
        Ulasan(
          id: 1302,
          teks: 'Gagal memuat e-tiket.',
          sentimen: Sentimen.negatif,
          rating: 1,
          tanggal: DateTime(2025, 6, 3),
        ),
        Ulasan(
          id: 1303,
          teks: 'Aplikasi tertutup sendiri saat membayar.',
          sentimen: Sentimen.negatif,
          rating: 2,
        ),
      ],
    ),
  ),
  71: (
    idAnalisis: 7,
    detail: DetailTopik(
      kataKunci: ['kirim', 'terlambat', 'kurir'],
      contohUlasan: [
        Ulasan(
          id: 7101,
          teks: 'Barang sampai lebih lama dari jadwal.',
          sentimen: Sentimen.negatif,
          rating: 2,
        ),
        Ulasan(
          id: 7102,
          teks: 'Pesanan belum dikirim padahal sudah dibayar.',
          sentimen: Sentimen.negatif,
          rating: 1,
        ),
        Ulasan(
          id: 7103,
          teks: 'Kurir salah alamat.',
          sentimen: Sentimen.negatif,
          rating: 1,
        ),
      ],
    ),
  ),
  72: (
    idAnalisis: 7,
    detail: DetailTopik(
      kataKunci: ['promo', 'voucher', 'diskon'],
      contohUlasan: [
        Ulasan(
          id: 7201,
          teks: 'Voucher tidak bisa dipakai saat membayar.',
          sentimen: Sentimen.negatif,
          rating: 1,
        ),
        Ulasan(
          id: 7202,
          teks: 'Diskon hilang setelah checkout.',
          sentimen: Sentimen.negatif,
          rating: 2,
        ),
        Ulasan(
          id: 7203,
          teks: 'Syarat promonya tidak jelas.',
          sentimen: Sentimen.negatif,
          rating: 2,
        ),
      ],
    ),
  ),
  73: (
    idAnalisis: 7,
    detail: DetailTopik(
      kataKunci: ['lambat', 'loading'],
      contohUlasan: [
        Ulasan(
          id: 7301,
          teks: 'Aplikasi berat dan lama terbuka.',
          sentimen: Sentimen.negatif,
          rating: 2,
        ),
        Ulasan(
          id: 7302,
          teks: 'Pencarian barang lama sekali.',
          sentimen: Sentimen.negatif,
          rating: 3,
        ),
        Ulasan(
          id: 7303,
          teks: 'Sering muncul layar putih.',
          sentimen: Sentimen.negatif,
          rating: 1,
        ),
      ],
    ),
  ),
};
