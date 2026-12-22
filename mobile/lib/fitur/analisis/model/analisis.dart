// Data satu analisis: identitas, status, dan hasil sentimennya.

import 'persentase.dart';

/// Jumlah ulasan pada setiap sentimen.
class HasilSentimen {
  /// Membuat hasil dari ketiga jumlah.
  const HasilSentimen({
    required this.positif,
    required this.netral,
    required this.negatif,
  });

  /// Banyaknya ulasan positif.
  final int positif;

  /// Banyaknya ulasan netral.
  final int netral;

  /// Banyaknya ulasan negatif.
  final int negatif;

  /// Banyaknya ulasan yang diproses.
  ///
  /// Dihitung, bukan disimpan, agar selalu sama dengan jumlah ketiga sentimen
  /// seperti yang diwajibkan PRD 11 nomor 4.
  int get total => positif + netral + negatif;

  /// Persentase setiap sentimen. Jumlahnya selalu 100, atau 0 jika tidak ada
  /// ulasan.
  ///
  /// Cara pembulatannya dijelaskan di [bagiPersen].
  ({int positif, int netral, int negatif}) get persen {
    final hasil = bagiPersen([positif, netral, negatif], total);
    return (positif: hasil[0], netral: hasil[1], negatif: hasil[2]);
  }
}

/// Status proses analisis menurut PRD 6.3.
///
/// Hasil hanya ada pada [Selesai] dan alasan hanya ada pada [Gagal]. Dengan
/// begitu, analisis yang masih diproses tidak mungkin punya angka sentimen.
sealed class StatusAnalisis {
  /// Dasar untuk keempat status.
  const StatusAnalisis();
}

/// Analisis tersimpan dan menunggu giliran.
final class Menunggu extends StatusAnalisis {
  /// Membuat status menunggu.
  const Menunggu();
}

/// Analisis sedang dikerjakan.
final class Diproses extends StatusAnalisis {
  /// Membuat status diproses.
  const Diproses();
}

/// Analisis selesai dan hasilnya dapat dilihat.
final class Selesai extends StatusAnalisis {
  /// Membuat status selesai dengan [hasil].
  const Selesai(this.hasil);

  /// Jumlah setiap sentimen.
  final HasilSentimen hasil;
}

/// Analisis berhenti karena kesalahan.
final class Gagal extends StatusAnalisis {
  /// Membuat status gagal karena [alasan].
  const Gagal(this.alasan);

  /// Penjelasan yang ditampilkan kepada pengguna.
  final String alasan;
}

/// Keterangan file yang diunggah: ulasan yang diterima dan baris yang
/// dilewati atau dibersihkan backend (PRD 7.2).
///
/// Disimpan di tabel `analisis`, sehingga tetap bisa dilihat setelah analisis
/// selesai.
class KeteranganBerkas {
  /// Membuat keterangan. Jumlah yang tidak diisi berarti nol.
  const KeteranganBerkas({
    required this.jumlahUlasan,
    this.barisKosong = 0,
    this.duplikat = 0,
    this.ratingTidakSesuai = 0,
    this.tanggalTidakSesuai = 0,
  });

  /// Banyaknya ulasan yang diterima dan dianalisis.
  final int jumlahUlasan;

  /// Baris tanpa teks ulasan, dilewati (kolom `baris_kosong`).
  final int barisKosong;

  /// Baris yang teks ulasan, rating, dan tanggalnya sama dengan baris
  /// sebelumnya, dilewati (kolom `ulasan_duplikat`).
  final int duplikat;

  /// Rating yang bukan angka 1 sampai 5. Nilainya dianggap kosong, tetapi
  /// ulasannya tetap dianalisis (kolom `rating_tidak_sesuai`).
  final int ratingTidakSesuai;

  /// Tanggal yang bukan YYYY-MM-DD atau tidak ada di kalender. Nilainya
  /// dianggap kosong, tetapi ulasannya tetap dianalisis (kolom
  /// `tanggal_tidak_sesuai`).
  final int tanggalTidakSesuai;
}

/// Satu analisis milik pengguna.
class Analisis {
  /// Membuat data analisis.
  ///
  /// [berkas] kosong untuk analisis contoh lama yang tidak punya keterangan
  /// file.
  const Analisis({
    required this.id,
    required this.nama,
    required this.namaAplikasi,
    required this.dibuatPada,
    required this.status,
    this.berkas,
  });

  /// Nomor unik.
  final int id;

  /// Nama yang diberikan pengguna.
  final String nama;

  /// Nama aplikasi yang diulas.
  final String namaAplikasi;

  /// Waktu analisis dibuat.
  final DateTime dibuatPada;

  /// Status prosesnya.
  final StatusAnalisis status;

  /// Keterangan file yang diunggah, jika ada.
  final KeteranganBerkas? berkas;
}

/// Mencari analisis selesai yang terbaru di [daftar] beserta hasilnya.
///
/// [daftar] harus urut dari yang terbaru, seperti yang dijamin layanan.
/// Analisis yang menunggu, diproses, atau gagal dilewati karena belum punya
/// hasil. Beranda dan menu Topik memakai fungsi ini agar selalu menunjuk
/// analisis yang sama. Mengembalikan `null` jika tidak ada yang selesai.
({Analisis analisis, HasilSentimen hasil})? analisisSelesaiTerbaru(
  List<Analisis> daftar,
) {
  for (final analisis in daftar) {
    if (analisis.status case Selesai(:final hasil)) {
      return (analisis: analisis, hasil: hasil);
    }
  }
  return null;
}
