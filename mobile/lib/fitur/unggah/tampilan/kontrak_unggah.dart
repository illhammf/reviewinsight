// Kontrak antara presenter unggah dan halaman-halamannya.

import '../../analisis/model/analisis.dart';

/// Kolom isian di halaman Unggah Dataset.
enum KolomUnggah {
  /// Nama analisis.
  nama,

  /// Nama aplikasi yang diulas.
  namaAplikasi,

  /// File CSV.
  berkas,
}

/// Keadaan kotak file di halaman Unggah Dataset, setelah file dipilih.
///
/// Sebelum ada file yang dipilih, kotak menampilkan tombol "Pilih file CSV"
/// dan aturan formatnya. Keadaan itu tidak perlu dikirim presenter.
sealed class KeadaanBerkas {
  /// Dasar untuk setiap keadaan, dengan [nama] file.
  const KeadaanBerkas(this.nama);

  /// Nama file yang dipilih.
  final String nama;
}

/// File sedang diperiksa.
final class BerkasDiperiksa extends KeadaanBerkas {
  /// Membuat keadaan memeriksa.
  const BerkasDiperiksa(super.nama);
}

/// File lolos pemeriksaan di aplikasi.
final class BerkasSiap extends KeadaanBerkas {
  /// Membuat keadaan siap dikirim.
  const BerkasSiap(
    super.nama, {
    required this.ukuran,
    required this.jumlahBaris,
    required this.kolom,
  });

  /// Ukuran file dalam byte.
  final int ukuran;

  /// Banyaknya baris data, tanpa baris judul.
  final int jumlahBaris;

  /// Kolom yang dikenali.
  final List<String> kolom;
}

/// File ditolak, oleh aplikasi atau oleh backend.
final class BerkasSalah extends KeadaanBerkas {
  /// Membuat keadaan salah karena [alasan].
  const BerkasSalah(super.nama, {required this.alasan, this.petunjuk});

  /// Kesalahan yang ditemukan.
  final String alasan;

  /// Cara memperbaikinya, jika ada.
  final String? petunjuk;
}

/// Perintah untuk halaman Unggah Dataset.
abstract interface class TampilanUnggah {
  /// Menampilkan [keadaan] file di kotak file.
  void tampilkanBerkas(KeadaanBerkas keadaan);

  /// Menandai kolom yang salah. Map kosong berarti semua tanda dihapus.
  void tampilkanKesalahan(Map<KolomUnggah, String> kesalahan);

  /// Mengunci tombol dan menampilkan putaran selama file dikirim.
  void tampilkanMengirim(bool mengirim);

  /// Menampilkan pesan singkat di bawah layar.
  void tampilkanPesan(String pesan);

  /// Mengganti halaman ini dengan Status Proses untuk [analisis].
  void bukaStatusProses(Analisis analisis);
}

/// Perintah untuk halaman Status Proses.
abstract interface class TampilanStatusProses {
  /// Menampilkan [analisis] beserta statusnya.
  ///
  /// [gangguan] bernilai `true` jika pertanyaan terakhir gagal, sehingga
  /// status yang tampil mungkin sudah lama.
  void tampilkanStatus(Analisis analisis, {required bool gangguan});

  /// Menampilkan bahwa analisis sudah tidak ada, misalnya karena dihapus.
  void tampilkanTidakDitemukan();
}
