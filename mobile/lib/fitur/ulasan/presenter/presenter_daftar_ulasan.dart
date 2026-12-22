// Logika daftar ulasan: cari, filter sentimen, dan pemuatan bertahap.

import 'dart:async';
import 'dart:developer';

import '../../analisis/model/hasil_ulasan.dart';
import '../../analisis/model/layanan_analisis.dart';
import '../../analisis/model/ulasan.dart';
import '../tampilan/kontrak_ulasan.dart';

/// Mengatur daftar ulasan milik satu analisis, atau satu topik di dalamnya.
///
/// Ulasan diambil per halaman. Halaman pertama dimuat oleh [muat], dan
/// halaman berikutnya oleh [muatBerikutnya] saat daftar hampir habis
/// digulir. Mengganti kata kunci atau sentimen mengulang dari halaman pertama.
class PresenterDaftarUlasan {
  /// Membuat presenter untuk analisis bernomor [idAnalisis].
  ///
  /// Jika [idTopik] diisi, hanya ulasan topik itu yang diambil. Kata kunci
  /// baru dikirim setelah pengguna berhenti mengetik selama [jedaCari].
  PresenterDaftarUlasan({
    required this.tampilan,
    required this.layanan,
    required this.idAnalisis,
    this.idTopik,
    this.jedaCari = const Duration(milliseconds: 400),
  });

  /// Daftar yang diperintah.
  final TampilanDaftarUlasan tampilan;

  /// Sumber data.
  final LayananAnalisis layanan;

  /// Nomor analisis pemilik ulasan.
  final int idAnalisis;

  /// Nomor topik yang tetap, untuk halaman Ulasan Topik, atau `null` untuk
  /// tab Ulasan yang topiknya bisa dipilih dengan [pilihTopik].
  final int? idTopik;

  /// Lama menunggu setelah ketikan terakhir sebelum kata kunci dikirim.
  final Duration jedaCari;

  String _kataKunci = '';
  Sentimen? _sentimen;
  int? _topikPilihan;

  // Kata kunci yang sudah diketik tetapi belum dikirim karena masih dalam
  // jeda, beserta penghitung waktunya.
  String? _kataTertunda;
  Timer? _penunda;

  final _daftar = <Ulasan>[];
  int _total = 0;
  // Nomor halaman terakhir yang sudah tampil. 0 berarti belum ada.
  int _halaman = 0;
  bool _adaLagi = false;
  bool _memuatBerikutnya = false;
  bool _gagalBerikutnya = false;

  // Naik setiap kali daftar dimulai lagi dari halaman pertama. Jawaban yang
  // membawa nomor lama sudah tidak sesuai saringan, jadi dibuang.
  int _putaran = 0;
  bool _ditutup = false;

  /// Apakah label "Data contoh" perlu ditampilkan.
  bool get dataContoh => layanan is PunyaDataContoh;

  /// Sentimen yang sedang dipilih, atau `null` untuk semua.
  Sentimen? get sentimen => _sentimen;

  /// Nomor topik yang dipilih lewat tombol filter, atau `null` untuk semua.
  int? get topik => _topikPilihan;

  /// Apakah pengguna sedang menyaring dengan kata kunci, sentimen, atau topik.
  bool get _disaring =>
      _kataKunci.isNotEmpty || _sentimen != null || _topikPilihan != null;

  /// Menandai halaman sudah ditutup agar tidak diperintah lagi.
  void tutup() {
    _ditutup = true;
    _penunda?.cancel();
  }

  /// Memuat halaman pertama dengan saringan yang sedang dipakai.
  ///
  /// Ulasan yang sudah tampil dibuang, karena mungkin tidak cocok lagi
  /// dengan saringan baru. Dipakai juga oleh tombol Coba lagi.
  Future<void> muat() async {
    final putaran = ++_putaran;
    _daftar.clear();
    _halaman = 0;
    _adaLagi = false;
    _memuatBerikutnya = false;
    _gagalBerikutnya = false;
    tampilan.tampilkanMemuat();

    final HasilUlasan hasil;
    try {
      hasil = await _ambil(1);
    } on Exception catch (gangguan) {
      if (_basi(putaran)) return;
      if (_tidakDitemukan(gangguan)) return tampilan.tampilkanTidakDitemukan();
      log('Gagal memuat ulasan: ${gangguan.runtimeType}');
      return tampilan.tampilkanGagal();
    }
    if (!_basi(putaran)) _terima(hasil);
  }

  /// Memuat halaman sesudah halaman terakhir yang tampil.
  ///
  /// Dipanggil setiap kali daftar digulir mendekati bawah, jadi bisa
  /// terpanggil berkali-kali. Permintaan hanya dikirim jika masih ada halaman
  /// berikutnya, tidak ada yang sedang berjalan, dan halaman sebelumnya tidak
  /// gagal. Setelah gagal, hanya [cobaLagiBerikutnya] yang meminta ulang, agar
  /// gangguan internet tidak memicu permintaan beruntun setiap kali digulir.
  Future<void> muatBerikutnya() async {
    // _adaLagi juga bernilai false selama halaman pertama belum datang,
    // karena muat() mengosongkannya lebih dulu.
    if (_ditutup || !_adaLagi || _memuatBerikutnya || _gagalBerikutnya) {
      return;
    }
    final putaran = _putaran;
    _memuatBerikutnya = true;
    _susun();

    final HasilUlasan hasil;
    try {
      hasil = await _ambil(_halaman + 1);
    } on Exception catch (gangguan) {
      if (_basi(putaran)) return;
      _memuatBerikutnya = false;
      if (_tidakDitemukan(gangguan)) return tampilan.tampilkanTidakDitemukan();
      log('Gagal memuat ulasan berikutnya: ${gangguan.runtimeType}');
      _gagalBerikutnya = true;
      return _susun();
    }
    if (_basi(putaran)) return;
    _memuatBerikutnya = false;
    _terima(hasil);
  }

  /// Mencoba lagi halaman berikutnya yang gagal dimuat.
  Future<void> cobaLagiBerikutnya() {
    _gagalBerikutnya = false;
    return muatBerikutnya();
  }

  /// Menerima [teks] dari kolom cari setiap kali isinya berubah.
  ///
  /// Kata kunci baru dikirim setelah pengguna berhenti mengetik selama
  /// [jedaCari]. Setiap ketikan baru membatalkan penghitung waktu sebelumnya,
  /// sehingga mengetik "otp" hanya menjadi satu permintaan, bukan tiga.
  void cari(String teks) {
    if (_ditutup) return;
    _penunda?.cancel();
    _kataTertunda = teks;
    _penunda = Timer(
      jedaCari,
      () => unawaited(_terapkan(sentimenBerubah: false)),
    );
  }

  /// Langsung mengirim [teks] tanpa menunggu, misalnya saat tombol cari di
  /// keyboard ditekan.
  Future<void> cariSekarang(String teks) {
    _kataTertunda = teks;
    return _terapkan(sentimenBerubah: false);
  }

  /// Memakai [sentimen] sebagai saringan. `null` berarti semua sentimen.
  ///
  /// Topik hanya berisi ulasan negatif, jadi memilih Positif atau Netral
  /// sekaligus menghapus topik yang dipilih. Tanpa aturan ini, hasilnya pasti
  /// kosong.
  Future<void> pilihSentimen(Sentimen? sentimen) {
    if (sentimen == _sentimen) return Future.value();
    _sentimen = sentimen;
    if (sentimen != null && sentimen != Sentimen.negatif) _topikPilihan = null;
    return _terapkan(sentimenBerubah: true);
  }

  /// Memakai topik bernomor [idTopik] sebagai saringan. `null` berarti semua
  /// topik.
  ///
  /// Memilih topik memindahkan sentimen ke negatif, karena topik keluhan
  /// hanya dibentuk dari ulasan negatif (PRD 7.4).
  Future<void> pilihTopik(int? idTopik) {
    if (idTopik == _topikPilihan) return Future.value();
    _topikPilihan = idTopik;
    if (idTopik != null) _sentimen = Sentimen.negatif;
    return _terapkan(sentimenBerubah: true);
  }

  /// Memuat ulang jika kata kunci atau saringan lain benar-benar berubah.
  ///
  /// Kata kunci yang masih menunggu jeda ikut dipakai sekarang, sehingga
  /// memilih sentimen atau topik sambil mengetik tetap menjadi satu
  /// permintaan saja. [sentimenBerubah] berarti sentimen atau topik berubah.
  Future<void> _terapkan({required bool sentimenBerubah}) {
    _penunda?.cancel();
    final kata = _kataTertunda?.trim() ?? _kataKunci;
    _kataTertunda = null;
    final kataBerubah = kata != _kataKunci;
    _kataKunci = kata;
    if (_ditutup || !(kataBerubah || sentimenBerubah)) return Future.value();
    return muat();
  }

  /// Meminta [halaman] dengan saringan yang sedang dipakai.
  Future<HasilUlasan> _ambil(int halaman) => layanan.ambilUlasan(
    idAnalisis,
    kataKunci: _kataKunci,
    sentimen: _sentimen,
    idTopik: idTopik ?? _topikPilihan,
    halaman: halaman,
  );

  /// Menambahkan isi [hasil] di bawah ulasan yang sudah ada.
  void _terima(HasilUlasan hasil) {
    _daftar.addAll(hasil.daftar);
    _halaman++;
    _total = hasil.total;
    _adaLagi = hasil.adaLagi;
    _susun();
  }

  /// Memberi perintah kepada tampilan sesuai keadaan sekarang.
  ///
  /// Daftar kosong dibedakan dari sudut pandang pengguna: tanpa saringan
  /// berarti memang belum ada ulasan, dengan saringan berarti pencariannya
  /// tidak menemukan apa pun.
  void _susun() {
    if (_daftar.isEmpty) {
      return _disaring
          ? tampilan.tampilkanTidakCocok()
          : tampilan.tampilkanBelumAdaUlasan();
    }
    tampilan.tampilkanUlasan(
      List.unmodifiable(_daftar),
      total: _total,
      disaring: _disaring,
      berikutnya: _keadaanBerikutnya,
    );
  }

  /// Keadaan bagian paling bawah daftar.
  KeadaanBerikutnya get _keadaanBerikutnya {
    if (_memuatBerikutnya) return KeadaanBerikutnya.memuat;
    if (_gagalBerikutnya) return KeadaanBerikutnya.gagal;
    return _adaLagi ? KeadaanBerikutnya.siap : KeadaanBerikutnya.habis;
  }

  /// Apakah [gangguan] berarti analisis atau topiknya sudah tidak ada.
  ///
  /// Dibedakan dari gangguan internet karena mencoba lagi tidak akan berhasil.
  bool _tidakDitemukan(Exception gangguan) =>
      gangguan is GagalAnalisis &&
      gangguan.jenis == JenisGagalAnalisis.tidakDitemukan;

  /// Apakah jawaban dari [putaran] tidak perlu dipakai lagi.
  bool _basi(int putaran) => _ditutup || putaran != _putaran;
}
