// Isi data contoh untuk LayananAnalisisContoh.
//
// Semua nama aplikasi dipakai sebagai contoh. Angka, topik, dan teks ulasan di
// sini adalah karangan, bukan data atau penilaian sungguhan.

import 'analisis.dart';
import 'rincian_analisis.dart';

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

/// Setiap berapa baris ulasan tidak punya rating, dengan nomor analisis
/// sebagai kunci.
///
/// Flip bernilai 1, artinya semua ulasannya tanpa rating, seperti file CSV
/// yang hanya berisi kolom `ulasan`. Analisis yang tidak disebut selalu punya
/// rating.
const tanpaRatingContoh = {8: 1, 3: 7, 1: 9};

/// Bahan setiap topik, dengan nomor topik sebagai kunci.
///
/// [idAnalisis] dipakai untuk memeriksa pemilik topik. [keluhan] adalah lima
/// kalimat dasar ulasan topik itu. Ulasan lain di topik yang sama disusun dari
/// kalimat ini ditambah pembuka dan penutup, di `ulasan_contoh.dart`. Kelima
/// kalimat ini menjadi ulasan terbaru topiknya, sehingga tampil sebagai contoh
/// di Detail Topik.
const topikContoh =
    <int, ({int idAnalisis, List<String> kataKunci, List<String> keluhan})>{
      41: (
        idAnalisis: 4,
        kataKunci: ['login', 'otp', 'masuk', 'akun'],
        keluhan: [
          'Kode OTP sering tidak masuk, jadi tidak bisa login.',
          'Tiap buka aplikasi disuruh login ulang terus.',
          'Akun tiba-tiba keluar sendiri dan susah masuk lagi.',
          'Verifikasi wajah gagal terus saat login.',
          'Lupa sandi, tapi email pemulihannya tidak pernah datang.',
        ],
      ),
      42: (
        idAnalisis: 4,
        kataKunci: ['lemot', 'lambat', 'loading', 'berat'],
        keluhan: [
          'Aplikasinya lemot sejak pembaruan terakhir.',
          'Loading peta lama, padahal sinyal bagus.',
          'Sering tertutup sendiri saat dipakai.',
          'Baterai cepat habis kalau aplikasinya dibuka.',
          'Pindah menu saja butuh waktu lama.',
        ],
      ),
      43: (
        idAnalisis: 4,
        kataKunci: ['saldo', 'bayar', 'transaksi', 'gagal'],
        keluhan: [
          'Saldo sudah terpotong tapi transaksinya gagal.',
          'Pembayaran pakai saldo sering tertunda.',
          'Riwayat transaksi tidak muncul.',
          'Isi saldo belum masuk padahal sudah bayar.',
          'Promo tidak terpakai saat membayar.',
        ],
      ),
      44: (
        idAnalisis: 4,
        kataKunci: ['menu', 'tampilan', 'tombol'],
        keluhan: [
          'Menu barunya membingungkan, susah mencari fitur.',
          'Tombolnya terlalu kecil di HP saya.',
          'Tampilan baru kurang nyaman dibaca.',
          'Ikon-ikonnya mirip, jadi sering salah tekan.',
          'Mode gelapnya membuat tulisan sulit dibaca.',
        ],
      ),
      31: (
        idAnalisis: 3,
        kataKunci: ['kirim', 'kurir', 'lambat', 'paket'],
        keluhan: [
          'Paket datang terlambat seminggu dari perkiraan.',
          'Status pengiriman tidak berubah berhari-hari.',
          'Kurir tidak bisa dihubungi.',
          'Perkiraan tiba selalu mundur.',
          'Paket tertahan di gudang transit.',
        ],
      ),
      32: (
        idAnalisis: 3,
        kataKunci: ['bayar', 'gagal', 'checkout', 'saldo'],
        keluhan: [
          'Checkout gagal terus padahal saldo cukup.',
          'Uang sudah terpotong tapi pesanan dibatalkan.',
          'Metode pembayaran sering tidak bisa dipilih.',
          'Bayar lewat virtual account tidak terverifikasi.',
          'Bayar di tempat tiba-tiba tidak tersedia.',
        ],
      ),
      33: (
        idAnalisis: 3,
        kataKunci: ['lambat', 'loading', 'macet'],
        keluhan: [
          'Halaman produk lama sekali terbuka.',
          'Aplikasi macet saat membuka keranjang.',
          'Gambar produk lama muncul.',
          'Pencarian produk butuh waktu lama.',
          'Aplikasi tidak merespons saat ada promo besar.',
        ],
      ),
      34: (
        idAnalisis: 3,
        kataKunci: ['cs', 'balas', 'komplain'],
        keluhan: [
          'Komplain tidak dibalas sudah tiga hari.',
          'Jawaban CS selalu sama dan tidak menyelesaikan masalah.',
          'Susah menghubungi layanan pelanggan.',
          'Obrolan dengan CS ditutup sebelum masalah selesai.',
          'Nomor tiket komplain tidak pernah diberikan.',
        ],
      ),
      11: (
        idAnalisis: 1,
        kataKunci: ['refund', 'dana', 'batal'],
        keluhan: [
          'Refund sudah sebulan belum masuk.',
          'Pembatalan disetujui tapi dananya belum kembali.',
          'Proses refund terlalu lama.',
          'Status refund tidak berubah sejak minggu lalu.',
          'Dana kembali tapi jumlahnya kurang.',
        ],
      ),
      12: (
        idAnalisis: 1,
        kataKunci: ['jadwal', 'reschedule', 'tiket'],
        keluhan: [
          'Biaya reschedule tiket tidak jelas.',
          'Jadwal berubah tanpa pemberitahuan.',
          'Tidak bisa mengubah jadwal lewat aplikasi.',
          'Jadwal penerbangan dimajukan tanpa kabar.',
          'Tidak ada pilihan jadwal pengganti.',
        ],
      ),
      13: (
        idAnalisis: 1,
        kataKunci: ['error', 'gagal', 'muat'],
        keluhan: [
          'Halaman pemesanan error terus.',
          'Gagal memuat e-tiket.',
          'Aplikasi tertutup sendiri saat membayar.',
          'Muncul pesan error saat memilih kursi.',
          'Pemesanan hotel gagal tanpa alasan.',
        ],
      ),
      71: (
        idAnalisis: 7,
        kataKunci: ['kirim', 'terlambat', 'kurir'],
        keluhan: [
          'Barang sampai lebih lama dari jadwal.',
          'Pesanan belum dikirim padahal sudah dibayar.',
          'Kurir salah alamat.',
          'Nomor resi tidak bisa dilacak.',
          'Barang baru tiba dua minggu kemudian.',
        ],
      ),
      72: (
        idAnalisis: 7,
        kataKunci: ['promo', 'voucher', 'diskon'],
        keluhan: [
          'Voucher tidak bisa dipakai saat membayar.',
          'Diskon hilang setelah checkout.',
          'Syarat promonya tidak jelas.',
          'Kode promo dibilang habis padahal baru mulai.',
          'Cashback tidak pernah masuk.',
        ],
      ),
      73: (
        idAnalisis: 7,
        kataKunci: ['lambat', 'loading'],
        keluhan: [
          'Aplikasi berat dan lama terbuka.',
          'Pencarian barang lama sekali.',
          'Sering muncul layar putih.',
          'Halaman keranjang lama terbuka.',
          'Aplikasi sering memuat ulang sendiri.',
        ],
      ),
    };
