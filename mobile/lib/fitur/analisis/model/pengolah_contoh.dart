// Pengganti model AI untuk file yang diunggah selama backend belum ada.
// Hapus file ini bersama layanan contoh saat backend siap.

import 'analisis.dart';
import 'rincian_analisis.dart';
import 'ulasan.dart';

/// Pesan status Gagal jika tidak ada ulasan yang berisi huruf atau angka.
///
/// Meniru kegagalan tahap pembersihan teks (PRD 9): ulasan yang hanya berisi
/// emoji atau tanda baca menjadi kosong setelah dibersihkan.
const pesanTanpaTeks =
    'Tidak ada teks yang dapat dianalisis setelah ulasan dibersihkan.';

/// Satu ulasan yang sudah lolos pembersihan backend, siap diolah.
class UlasanBersih {
  /// Membuat ulasan bersih.
  const UlasanBersih({required this.teks, this.rating, this.tanggal});

  /// Teks ulasan tanpa spasi di ujung.
  final String teks;

  /// Rating 1 sampai 5, atau `null` jika kosong atau tidak sesuai.
  final int? rating;

  /// Tanggal ulasan, atau `null` jika kosong atau tidak sesuai.
  final DateTime? tanggal;
}

/// Hasil mengolah semua ulasan sebuah unggahan.
class HasilOlahan {
  /// Membuat hasil olahan.
  const HasilOlahan({
    required this.hasil,
    required this.rincian,
    required this.ulasan,
    required this.kataKunci,
  });

  /// Jumlah setiap sentimen.
  final HasilSentimen hasil;

  /// Topik dan tren.
  final RincianAnalisis rincian;

  /// Semua ulasan, urut seperti yang diminta Daftar Ulasan.
  final List<Ulasan> ulasan;

  /// Kata kunci setiap topik, dengan nomor topik sebagai kunci.
  final Map<int, List<String>> kataKunci;
}

// Daftar kata kecil untuk menebak sentimen. Jauh lebih bodoh daripada model
// AI, hanya untuk mencoba alur aplikasi.
const _kataPositif = {
  'bagus', 'mantap', 'puas', 'cepat', 'mudah', 'membantu', 'suka', 'keren', //
  'lancar', 'terbaik', 'praktis', 'ramah', 'nyaman', 'senang', 'hebat',
  'memuaskan', 'aman', 'berguna', 'oke', 'top',
};
const _kataNegatif = {
  'error', 'lambat', 'gagal', 'kecewa', 'lemot', 'susah', 'buruk', 'jelek', //
  'crash', 'macet', 'hilang', 'ribet', 'parah', 'payah', 'bug', 'rusak',
  'mahal', 'kesal', 'hang', 'lag',
};

/// Kata yang membalik arti kata sesudahnya, misalnya "tidak bagus".
const _penyangkal = {
  'tidak', 'tak', 'gak', 'ga', 'nggak', 'enggak', 'kurang', 'belum', //
  'bukan',
};

/// Kata biasa yang menjadi keluhan jika disangkal, misalnya "tidak bisa".
const _negatifJikaDisangkal = {
  'bisa', 'masuk', 'muncul', 'jalan', 'berfungsi', 'terkirim', 'terbuka', //
};

/// Kamus topik: nama topik dan kata kuncinya, urut menurut prioritas.
///
/// Ulasan negatif masuk ke topik pertama yang salah satu kata kuncinya ada.
const _kamusTopik = [
  (
    nama: 'Masalah Login',
    kata: ['login', 'masuk', 'otp', 'akun', 'sandi', 'password', 'verifikasi'],
  ),
  (
    nama: 'Performa Aplikasi',
    kata: [
      'lambat', 'lemot', 'lag', 'crash', 'error', 'macet', 'hang', //
      'loading', 'berat',
    ],
  ),
  (
    nama: 'Pembayaran',
    kata: [
      'bayar', 'pembayaran', 'saldo', 'topup', 'transfer', 'refund', //
      'tagihan', 'transaksi', 'uang',
    ],
  ),
  (
    nama: 'Tampilan',
    kata: [
      'tampilan', 'desain', 'warna', 'tombol', 'menu', 'huruf', //
      'tulisan', 'ikon',
    ],
  ),
];

/// Huruf atau angka dari bahasa apa pun.
final _hurufAtauAngka = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// Pemisah kata: semua yang bukan huruf atau angka.
final _bukanKata = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// Memecah [teks] menjadi kata berhuruf kecil.
List<String> _kata(String teks) => [
  for (final kata in teks.toLowerCase().split(_bukanKata))
    if (kata.isNotEmpty) kata,
];

/// Menebak sentimen [teks] dari banyaknya kata positif dan negatif.
///
/// Kata sesudah penyangkal dibalik artinya. Jika jumlahnya seimbang, termasuk
/// jika tidak ada sama sekali, sentimennya netral. Rating tidak dipakai,
/// sesuai PRD 7.3.
Sentimen tebakSentimen(String teks) {
  final kata = _kata(teks);
  var skor = 0;
  for (var i = 0; i < kata.length; i++) {
    final k = kata[i];
    // 1 untuk kata baik, -1 untuk kata buruk, 0 untuk kata lain.
    var nilai = _kataPositif.contains(k)
        ? 1
        : _kataNegatif.contains(k)
        ? -1
        : 0;
    if (i > 0 && _penyangkal.contains(kata[i - 1])) {
      // "tidak bagus" bernilai buruk dan "tidak lemot" bernilai baik.
      // "bisa" sendiri tidak dihitung, tetapi "tidak bisa" bernilai buruk.
      nilai = _negatifJikaDisangkal.contains(k) ? -1 : -nilai;
    }
    skor += nilai;
  }
  return skor > 0
      ? Sentimen.positif
      : skor < 0
      ? Sentimen.negatif
      : Sentimen.netral;
}

/// Mengolah [daftar] milik analisis bernomor [idAnalisis].
///
/// Mengembalikan `null` jika tidak satu pun ulasan berisi huruf atau angka,
/// yang berarti analisisnya Gagal dengan [pesanTanpaTeks].
///
/// Nomor ulasan dibuat dari `idAnalisis × 10.000 + urutan`, dan nomor topik
/// dari `idAnalisis × 100 + urutan di kamus`, agar tidak bertabrakan dengan
/// analisis lain.
HasilOlahan? olahUlasan(int idAnalisis, List<UlasanBersih> daftar) {
  if (!daftar.any((u) => _hurufAtauAngka.hasMatch(u.teks))) return null;

  final sentimen = [for (final u in daftar) tebakSentimen(u.teks)];
  final jumlahNegatif = sentimen.where((s) => s == Sentimen.negatif).length;
  final bentukTopik = jumlahNegatif >= TopikKeluhan.batasMinimal;

  // Letak topik di kamus untuk setiap ulasan, atau null jika tidak bertopik.
  final letakTopik = <int?>[];
  // Banyaknya setiap kata kunci, per letak topik.
  final hitungKata = [for (final _ in _kamusTopik) <String, int>{}];
  for (var i = 0; i < daftar.length; i++) {
    int? letak;
    if (bentukTopik && sentimen[i] == Sentimen.negatif) {
      final kata = _kata(daftar[i].teks).toSet();
      for (var t = 0; t < _kamusTopik.length && letak == null; t++) {
        final cocok = _kamusTopik[t].kata.where(kata.contains).toList();
        if (cocok.isEmpty) continue;
        letak = t;
        for (final k in cocok) {
          hitungKata[t][k] = (hitungKata[t][k] ?? 0) + 1;
        }
      }
    }
    letakTopik.add(letak);
  }

  /// Nomor topik ke-[letak] di kamus. Diawali nomor analisis, agar dari
  /// nomor topik saja bisa diketahui analisis pemiliknya.
  int idTopik(int letak) => idAnalisis * 100 + letak + 1;

  final ulasan = [
    for (var i = 0; i < daftar.length; i++)
      Ulasan(
        id: idAnalisis * 10000 + i + 1,
        teks: daftar[i].teks,
        sentimen: sentimen[i],
        rating: daftar[i].rating,
        tanggal: daftar[i].tanggal,
        idTopik: letakTopik[i] == null ? null : idTopik(letakTopik[i]!),
        namaTopik: letakTopik[i] == null
            ? null
            : _kamusTopik[letakTopik[i]!].nama,
      ),
  ]..sort(_urutanUlasan);

  final topik = [
    for (var t = 0; t < _kamusTopik.length; t++)
      if (letakTopik.contains(t))
        Topik(
          id: idTopik(t),
          nama: _kamusTopik[t].nama,
          jumlah: letakTopik.where((l) => l == t).length,
        ),
  ]..sort((a, b) => b.jumlah.compareTo(a.jumlah));

  return HasilOlahan(
    hasil: HasilSentimen(
      positif: sentimen.where((s) => s == Sentimen.positif).length,
      netral: sentimen.where((s) => s == Sentimen.netral).length,
      negatif: jumlahNegatif,
    ),
    rincian: RincianAnalisis(
      topik: bentukTopik
          ? TopikDibentuk(daftar: topik, jumlahNegatif: jumlahNegatif)
          : TopikTidakDibentuk(jumlahNegatif: jumlahNegatif),
      tren: _susunTren(ulasan),
    ),
    ulasan: ulasan,
    kataKunci: {
      for (var t = 0; t < _kamusTopik.length; t++)
        if (hitungKata[t].isNotEmpty)
          idTopik(t): [
            // Urut dari yang paling sering. sort() di Dart stabil, jadi
            // yang jumlahnya sama tetap urut seperti di kamus.
            ...(_kamusTopik[t].kata.where(hitungKata[t].containsKey).toList()
                  ..sort(
                    (a, b) => hitungKata[t][b]!.compareTo(hitungKata[t][a]!),
                  ))
                .take(5),
          ],
    },
  );
}

/// Urutan Daftar Ulasan: tanggal terbaru, tanpa tanggal di akhir, lalu nomor
/// terkecil.
int _urutanUlasan(Ulasan a, Ulasan b) {
  final ta = a.tanggal;
  final tb = b.tanggal;
  if (ta != tb) {
    if (ta == null) return 1;
    if (tb == null) return -1;
    return tb.compareTo(ta);
  }
  return a.id.compareTo(b.id);
}

/// Menyusun tren dari ulasan yang bertanggal, atau `null` jika tidak ada.
///
/// Panjang periodenya per hari jika rentang tanggalnya paling lama 31 hari,
/// per minggu (mulai Senin) jika paling lama 26 minggu, dan per bulan jika
/// lebih lama. Periode tanpa ulasan tetap ditulis dengan angka nol, agar
/// jarak antartitik di grafik sesuai waktu.
Tren? _susunTren(List<Ulasan> ulasan) {
  final bertanggal = [
    for (final u in ulasan)
      if (u.tanggal != null) u,
  ];
  if (bertanggal.isEmpty) return null;
  final tanggal = [for (final u in bertanggal) u.tanggal!]..sort();
  final rentang = tanggal.last.difference(tanggal.first).inDays;

  final periode = rentang <= 31
      ? _Periode.hari
      : rentang <= 26 * 7
      ? _Periode.minggu
      : _Periode.bulan;

  final hitung = <DateTime, List<int>>{};
  for (
    var mulai = periode.awal(tanggal.first);
    !mulai.isAfter(tanggal.last);
    mulai = periode.berikutnya(mulai)
  ) {
    hitung[mulai] = [0, 0, 0];
  }
  for (final u in bertanggal) {
    // Urutan Sentimen adalah positif, netral, negatif.
    hitung[periode.awal(u.tanggal!)]![u.sentimen.index]++;
  }
  return Tren(
    titik: [
      for (final MapEntry(key: mulai, value: n) in hitung.entries)
        TitikTren(mulai: mulai, positif: n[0], netral: n[1], negatif: n[2]),
    ],
    jumlahBertanggal: bertanggal.length,
  );
}

/// Panjang satu periode tren.
enum _Periode {
  /// Satu hari.
  hari,

  /// Satu minggu, Senin sampai Minggu.
  minggu,

  /// Satu bulan kalender.
  bulan;

  /// Tanggal awal periode yang memuat [t]. Minggu dimulai hari Senin.
  DateTime awal(DateTime t) => switch (this) {
    hari => DateTime(t.year, t.month, t.day),
    minggu => DateTime(t.year, t.month, t.day - (t.weekday - 1)),
    bulan => DateTime(t.year, t.month),
  };

  /// Tanggal awal periode sesudah periode yang dimulai [mulai].
  ///
  /// Memakai konstruktor DateTime, bukan menambah Duration, agar pergantian
  /// jam musim panas di zona waktu lain tidak menggeser tanggal. Konstruktor
  /// ini juga merapikan sendiri hari ke-32 menjadi tanggal 1 bulan berikutnya.
  DateTime berikutnya(DateTime mulai) => switch (this) {
    hari => DateTime(mulai.year, mulai.month, mulai.day + 1),
    minggu => DateTime(mulai.year, mulai.month, mulai.day + 7),
    bulan => DateTime(mulai.year, mulai.month + 1),
  };
}
