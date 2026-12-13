// Pembuat ulasan contoh untuk LayananAnalisisContoh.
//
// Ribuan ulasan tidak ditulis satu per satu. Kode di sini menyusunnya dari
// potongan kalimat, dengan jumlah yang sama dengan angka di tab lain. Semua
// teksnya karangan, bukan ulasan sungguhan.

import 'dart:math';

import 'analisis.dart';
import 'rincian_analisis.dart';
import 'ulasan.dart';

/// Membuat semua ulasan contoh milik analisis bernomor [idAnalisis].
///
/// Jumlahnya mengikuti [hasil], topiknya mengikuti [rincian], dan ulasan yang
/// bertanggal mengikuti titik tren. Kalimat setiap topik diambil dari
/// [keluhanTopik]. Jika [setiapTanpaRating] diisi, setiap baris ke-N tidak
/// punya rating. Nilai 1 berarti semua ulasan tanpa rating.
///
/// Hasilnya selalu sama untuk nomor analisis yang sama, karena pengacaknya
/// diberi benih [idAnalisis]. Daftarnya sudah urut seperti yang dijanjikan
/// `LayananAnalisis.ambilUlasan`.
List<Ulasan> buatUlasanContoh({
  required int idAnalisis,
  required HasilSentimen hasil,
  required RincianAnalisis rincian,
  required Map<int, List<String>> keluhanTopik,
  int? setiapTanpaRating,
}) {
  final acak = Random(idAnalisis);
  final kerangka = _buatKerangka(hasil, rincian.tren, acak)..shuffle(acak);

  // Urutan setelah diacak dianggap urutan baris di file CSV. Nomor ulasan
  // mengikuti urutan baris itu, jadi tidak searah dengan tanggalnya.
  for (final (baris, k) in kerangka.indexed) {
    k
      ..id = idAnalisis * 10000 + baris + 1
      ..rating =
          setiapTanpaRating != null && (baris + 1) % setiapTanpaRating == 0
          ? null
          : _rating(k.sentimen, acak)
      ..skor = (55 + acak.nextInt(45)) / 100;
  }
  _bagiTopik(kerangka, rincian.topik, acak);
  kerangka.sort(_bandingkan);

  // Teks diberikan setelah diurutkan, sehingga kalimat dasar setiap kelompok
  // jatuh ke ulasan terbarunya. Kalimat itulah yang tampil di Detail Topik.
  final urutanKelompok = <(Sentimen, int?), int>{};
  return [
    for (final k in kerangka)
      Ulasan(
        id: k.id,
        teks: _susunTeks(
          _bahanTeks(k, keluhanTopik),
          urutanKelompok.update(
            (k.sentimen, k.idTopik),
            (urutan) => urutan + 1,
            ifAbsent: () => 0,
          ),
        ),
        sentimen: k.sentimen,
        rating: k.rating,
        tanggal: k.tanggal,
        idTopik: k.idTopik,
        namaTopik: k.namaTopik,
        skor: k.skor,
      ),
  ];
}

/// Data satu ulasan yang sedang disusun, sebelum teksnya diberikan.
class _Kerangka {
  /// Membuat kerangka bersentimen [sentimen] dengan [tanggal] jika ada.
  _Kerangka(this.sentimen, this.tanggal);

  /// Hasil prediksi.
  final Sentimen sentimen;

  /// Tanggal ulasan, atau `null` jika tidak bertanggal.
  final DateTime? tanggal;

  /// Nomor ulasan, diisi setelah urutan baris file ditentukan.
  int id = 0;

  /// Bintang, atau `null` jika kolomnya kosong.
  int? rating;

  /// Keyakinan model terhadap [sentimen].
  double? skor;

  /// Nomor topik, khusus ulasan negatif yang masuk topik.
  int? idTopik;

  /// Nama topik, diisi bersama [idTopik].
  String? namaTopik;
}

/// Membuat kerangka setiap ulasan dengan sentimen dan tanggalnya.
///
/// Ulasan bertanggal dibuat per titik [tren], dengan hari yang diacak di dalam
/// periodenya. Sisanya, yaitu selisih antara [hasil] dan jumlah di tren, tidak
/// bertanggal.
List<_Kerangka> _buatKerangka(HasilSentimen hasil, Tren? tren, Random acak) {
  final titik = tren?.titik ?? const <TitikTren>[];
  // Panjang periode dihitung dari jarak dua titik pertama. Titik terakhir
  // dianggap sama panjang.
  final panjang = titik.length > 1
      ? titik[1].mulai.difference(titik[0].mulai).inDays
      : 1;
  final daftar = <_Kerangka>[];
  final sisa = {
    Sentimen.positif: hasil.positif,
    Sentimen.netral: hasil.netral,
    Sentimen.negatif: hasil.negatif,
  };

  for (final t in titik) {
    for (final (sentimen, jumlah) in [
      (Sentimen.positif, t.positif),
      (Sentimen.netral, t.netral),
      (Sentimen.negatif, t.negatif),
    ]) {
      for (var i = 0; i < jumlah; i++) {
        // Ditulis per hari, bukan dengan Duration, agar tidak bergeser oleh
        // perubahan jam musim panas di zona waktu lain.
        final tanggal = DateTime(
          t.mulai.year,
          t.mulai.month,
          t.mulai.day + acak.nextInt(panjang),
        );
        daftar.add(_Kerangka(sentimen, tanggal));
      }
      sisa[sentimen] = sisa[sentimen]! - jumlah;
    }
  }
  for (final MapEntry(key: sentimen, value: jumlah) in sisa.entries) {
    for (var i = 0; i < jumlah; i++) {
      daftar.add(_Kerangka(sentimen, null));
    }
  }
  return daftar;
}

/// Memberi topik kepada ulasan negatif sesuai jumlah setiap topik.
///
/// Ulasan negatif yang tersisa tidak masuk topik mana pun (PRD 11 nomor 5).
void _bagiTopik(List<_Kerangka> kerangka, TopikKeluhan topik, Random acak) {
  final jatah = <Topik?>[
    if (topik case TopikDibentuk(:final daftar))
      for (final t in daftar) ...List.filled(t.jumlah, t),
  ];
  final negatif = kerangka.where((k) => k.sentimen == Sentimen.negatif);
  jatah
    ..addAll(List.filled(negatif.length - jatah.length, null))
    ..shuffle(acak);
  for (final (i, k) in negatif.indexed) {
    k
      ..idTopik = jatah[i]?.id
      ..namaTopik = jatah[i]?.nama;
  }
}

/// Rating yang biasanya sejalan dengan [sentimen].
///
/// Satu dari 25 ulasan sengaja tidak sejalan, misalnya ulasan positif dengan
/// bintang 2. Di data sungguhan hal ini sering terjadi, dan itulah alasan
/// label ditentukan dari teks, bukan dari rating (PRD 7.3).
int _rating(Sentimen sentimen, Random acak) {
  final tidakSejalan = acak.nextInt(25) == 0;
  return switch (sentimen) {
    Sentimen.positif =>
      tidakSejalan ? 1 + acak.nextInt(2) : 4 + acak.nextInt(2),
    Sentimen.netral => tidakSejalan ? 2 + acak.nextInt(3) : 3,
    Sentimen.negatif =>
      tidakSejalan ? 4 + acak.nextInt(2) : 1 + acak.nextInt(2),
  };
}

/// Urutan yang dijanjikan layanan: tanggal terbaru, yang tanpa tanggal di
/// akhir, lalu nomor terkecil.
int _bandingkan(_Kerangka a, _Kerangka b) {
  final (ta, tb) = (a.tanggal, b.tanggal);
  if (ta != null && tb != null && ta != tb) return tb.compareTo(ta);
  if (ta == null && tb != null) return 1;
  if (ta != null && tb == null) return -1;
  return a.id.compareTo(b.id);
}

/// Potongan kalimat untuk satu kelompok ulasan.
typedef _Bahan = ({
  List<String> dasar,
  List<String> pembuka,
  List<String> penutup,
});

/// Memilih potongan kalimat yang sesuai dengan sentimen dan topik [k].
_Bahan _bahanTeks(_Kerangka k, Map<int, List<String>> keluhanTopik) =>
    switch ((k.sentimen, k.idTopik)) {
      (Sentimen.positif, _) => (
        dasar: _dasarPositif,
        pembuka: _pembukaPositif,
        penutup: _penutupPositif,
      ),
      (Sentimen.netral, _) => (
        dasar: _dasarNetral,
        pembuka: _pembukaNetral,
        penutup: _penutupNetral,
      ),
      (Sentimen.negatif, final int idTopik) => (
        dasar: keluhanTopik[idTopik]!,
        pembuka: _pembukaNegatif,
        penutup: _penutupNegatif,
      ),
      (Sentimen.negatif, null) => (
        dasar: _keluhanUmum,
        pembuka: _pembukaNegatif,
        penutup: _penutupNegatif,
      ),
    };

/// Menyusun teks ke-[urutan] dari [bahan].
///
/// Cara kerjanya seperti menghitung dengan beberapa roda angka. Roda pertama
/// memilih kalimat dasar, roda kedua pembuka, dan roda ketiga penutup.
/// Pembuka dan penutup pertama kosong, sehingga teks pertama adalah kalimat
/// dasar apa adanya. Selama [urutan] kurang dari hasil kali panjang ketiga
/// daftar, tidak ada dua urutan yang menghasilkan teks yang sama.
String _susunTeks(_Bahan bahan, int urutan) {
  final (:dasar, :pembuka, :penutup) = bahan;
  final kapasitas = dasar.length * pembuka.length * penutup.length;
  if (urutan >= kapasitas) {
    throw StateError('Potongan kalimat hanya cukup untuk $kapasitas ulasan.');
  }
  final i = urutan % dasar.length;
  final j = urutan ~/ dasar.length % pembuka.length;
  final k = urutan ~/ (dasar.length * pembuka.length);
  return '${pembuka[j]}${dasar[i]}${penutup[k]}';
}

/// Kalimat dasar ulasan positif.
const _dasarPositif = [
  'Aplikasinya mudah dipakai.',
  'Sangat membantu kegiatan sehari-hari.',
  'Pelayanannya cepat dan ramah.',
  'Tampilannya rapi dan enak dilihat.',
  'Banyak promo menarik.',
  'Prosesnya cepat, tidak ribet.',
  'Fiturnya lengkap.',
  'Jarang ada kendala.',
  'Pembayarannya praktis.',
  'Layanan pelanggannya cepat tanggap.',
];

/// Kalimat pembuka ulasan positif. Yang pertama sengaja kosong.
const _pembukaPositif = [
  '',
  'Mantap. ',
  'Puas sekali. ',
  'Keren. ',
  'Suka banget. ',
  'Sudah lama pakai. ',
  'Top. ',
  'Luar biasa. ',
  'Senang pakai aplikasi ini. ',
  'Rekomendasi. ',
];

/// Kalimat penutup ulasan positif. Yang pertama sengaja kosong.
const _penutupPositif = [
  '',
  ' Pertahankan!',
  ' Bintang lima.',
  ' Semoga makin sukses.',
  ' Terima kasih.',
  ' Pasti pakai lagi.',
  ' Wajib coba.',
  ' Makin cinta.',
  ' Sukses terus.',
  ' Pokoknya puas.',
  ' Terbaik.',
  ' Lanjutkan.',
];

/// Kalimat dasar ulasan netral.
const _dasarNetral = [
  'Lumayan, tapi masih bisa ditingkatkan.',
  'Biasa saja.',
  'Cukup membantu.',
  'Kadang lancar, kadang lambat.',
  'Fiturnya standar.',
  'Belum banyak dipakai, jadi belum bisa menilai.',
  'Ada kelebihan dan kekurangannya.',
  'Harganya sesuai.',
];

/// Kalimat pembuka ulasan netral. Yang pertama sengaja kosong.
const _pembukaNetral = [
  '',
  'Hmm. ',
  'Oke. ',
  'Baru coba. ',
  'Sejauh ini. ',
  'Ya begitulah. ',
];

/// Kalimat penutup ulasan netral. Yang pertama sengaja kosong.
const _penutupNetral = [
  '',
  ' Semoga ke depannya lebih baik.',
  ' Tiga bintang dulu.',
  ' Masih dipantau.',
  ' Lihat nanti saja.',
  ' Tidak buruk.',
  ' Ditunggu pembaruannya.',
];

/// Kalimat untuk ulasan negatif yang tidak masuk topik mana pun.
const _keluhanUmum = [
  'Kecewa dengan aplikasinya.',
  'Tidak sesuai harapan.',
  'Pengalaman yang buruk.',
  'Makin lama makin jelek.',
  'Tidak akan pakai lagi.',
];

/// Kalimat pembuka ulasan negatif. Yang pertama sengaja kosong.
const _pembukaNegatif = [
  '',
  'Kecewa. ',
  'Parah. ',
  'Sudah berkali-kali begini. ',
  'Jujur kesal. ',
  'Baru kali ini begini. ',
  'Aduh. ',
];

/// Kalimat penutup ulasan negatif. Yang pertama sengaja kosong.
const _penutupNegatif = [
  '',
  ' Tolong diperbaiki.',
  ' Mohon segera ditangani.',
  ' Jadi malas pakai.',
  ' Bikin rugi waktu.',
  ' Semoga cepat beres.',
  ' Kapok.',
];
