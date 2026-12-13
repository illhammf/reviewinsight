// Rincian analisis yang selesai: topik keluhan dan tren waktu.

import 'persentase.dart';

/// Satu kelompok keluhan dari ulasan negatif.
class Topik {
  /// Membuat data topik.
  const Topik({required this.id, required this.nama, required this.jumlah});

  /// Nomor unik, dipakai untuk membuka Detail Topik.
  final int id;

  /// Nama dari kata kunci dominan. Admin boleh memperbaikinya (PRD 7.4).
  final String nama;

  /// Banyaknya ulasan negatif di topik ini.
  final int jumlah;
}

/// Hasil pengelompokan ulasan negatif menjadi topik (PRD 7.4).
///
/// Ada dua kemungkinan, dan keduanya wajib ditangani tampilan. Sealed class
/// membuat kode tidak bisa dijalankan jika salah satunya terlupa.
sealed class TopikKeluhan {
  /// Dasar untuk kedua kemungkinan.
  const TopikKeluhan({required this.jumlahNegatif});

  /// Topik hanya dibentuk jika ulasan negatif minimal sebanyak ini.
  static const batasMinimal = 20;

  /// Banyaknya ulasan negatif, yaitu dasar perhitungan persen topik.
  final int jumlahNegatif;
}

/// Topik berhasil dibentuk.
final class TopikDibentuk extends TopikKeluhan {
  /// Membuat hasil berisi [daftar], urut dari topik terbanyak.
  const TopikDibentuk({required this.daftar, required super.jumlahNegatif});

  /// Semua topik, urut dari yang terbanyak.
  final List<Topik> daftar;

  /// Persen setiap topik dari ulasan negatif, sesuai urutan [daftar].
  ///
  /// Jika semua ulasan negatif masuk topik, jumlahnya tepat 100.
  List<int> get persen =>
      bagiPersen([for (final topik in daftar) topik.jumlah], jumlahNegatif);

  /// Banyaknya ulasan negatif yang tidak masuk topik mana pun.
  ///
  /// PRD 11 nomor 5 hanya mensyaratkan jumlah semua topik tidak melebihi
  /// ulasan negatif, jadi sisa seperti ini boleh ada.
  int get tanpaTopik =>
      jumlahNegatif - daftar.fold(0, (jumlah, topik) => jumlah + topik.jumlah);
}

/// Topik tidak dibentuk karena ulasan negatifnya kurang dari
/// [TopikKeluhan.batasMinimal].
final class TopikTidakDibentuk extends TopikKeluhan {
  /// Membuat hasil tanpa topik.
  const TopikTidakDibentuk({required super.jumlahNegatif});
}

/// Jumlah ulasan setiap sentimen dalam satu periode waktu.
class TitikTren {
  /// Membuat satu titik tren.
  const TitikTren({
    required this.mulai,
    required this.positif,
    required this.netral,
    required this.negatif,
  });

  /// Tanggal awal periode. Panjang periodenya ditentukan backend.
  final DateTime mulai;

  /// Banyaknya ulasan positif.
  final int positif;

  /// Banyaknya ulasan netral.
  final int netral;

  /// Banyaknya ulasan negatif.
  final int negatif;

  /// Banyaknya semua ulasan di periode ini.
  int get total => positif + netral + negatif;
}

/// Perubahan jumlah ulasan dari waktu ke waktu (PRD 2.1 nomor 6).
class Tren {
  /// Membuat tren dari [titik] yang urut dari yang terlama.
  const Tren({required this.titik, required this.jumlahBertanggal});

  /// Setiap periode, urut dari yang terlama.
  final List<TitikTren> titik;

  /// Banyaknya ulasan yang memiliki tanggal. Hanya ulasan ini yang masuk tren.
  final int jumlahBertanggal;
}

/// Semua rincian yang dibutuhkan Detail Analisis selain angka sentimen.
class RincianAnalisis {
  /// Membuat rincian. [tren] dikosongkan jika file tidak punya tanggal.
  const RincianAnalisis({required this.topik, this.tren});

  /// Hasil pengelompokan topik.
  final TopikKeluhan topik;

  /// Tren waktu, atau `null` jika tidak ada ulasan yang bertanggal.
  final Tren? tren;
}
