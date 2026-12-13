// Data satu analisis: identitas, status, dan hasil sentimennya.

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
  /// Pembulatan biasa bisa menghasilkan 99 atau 101. Karena itu semua nilai
  /// dibulatkan ke bawah dulu, lalu sisanya diberikan kepada nilai dengan
  /// pecahan terbesar.
  ({int positif, int netral, int negatif}) get persen {
    if (total == 0) return (positif: 0, netral: 0, negatif: 0);

    final jumlah = [positif, netral, negatif];
    final hasil = [for (final nilai in jumlah) nilai * 100 ~/ total];
    final pecahan = [for (final nilai in jumlah) nilai * 100 % total];

    for (var sisa = 100 - hasil.reduce((a, b) => a + b); sisa > 0; sisa--) {
      var terbesar = 0;
      for (var i = 1; i < pecahan.length; i++) {
        if (pecahan[i] > pecahan[terbesar]) terbesar = i;
      }
      hasil[terbesar]++;
      // Setiap sentimen paling banyak mendapat satu tambahan.
      pecahan[terbesar] = -1;
    }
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

/// Satu analisis milik pengguna.
class Analisis {
  /// Membuat data analisis.
  const Analisis({
    required this.id,
    required this.nama,
    required this.namaAplikasi,
    required this.dibuatPada,
    required this.status,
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
}
