// Menyusun kalimat Intisari Analisis dari angka, tanpa AI.

import '../../../inti/format.dart';
import '../model/analisis.dart';
import '../model/rincian_analisis.dart';
import '../model/ulasan.dart';

/// Menggabungkan kalimat sentimen dan kalimat topik menjadi satu paragraf.
///
/// Kalimat topik dilewati jika kosong.
String susunIntisari(HasilSentimen hasil, TopikKeluhan topik) => [
  kalimatSentimen(hasil),
  kalimatTopik(topik),
].where((kalimat) => kalimat.isNotEmpty).join(' ');

/// Menjelaskan sentimen mana yang paling banyak.
///
/// Semua perbandingan memakai jumlah ulasan, bukan persen yang sudah
/// dibulatkan. Persen 40% dan 40% bisa berasal dari 1.001 dan 1.000 ulasan,
/// dan sebaliknya jumlah yang sama bisa tampil sebagai 39% dan 38%.
String kalimatSentimen(HasilSentimen hasil) {
  if (hasil.total == 0) return 'Belum ada ulasan yang diproses.';

  final persen = hasil.persen;
  final semua = [
    (sentimen: Sentimen.positif, jumlah: hasil.positif, persen: persen.positif),
    (sentimen: Sentimen.netral, jumlah: hasil.netral, persen: persen.netral),
    (sentimen: Sentimen.negatif, jumlah: hasil.negatif, persen: persen.negatif),
  ];
  final tertinggi = semua.map((s) => s.jumlah).reduce((a, b) => a > b ? a : b);
  // Disaring tanpa diurutkan ulang, jadi urutannya tetap positif, netral,
  // negatif.
  final teratas = [
    for (final s in semua)
      if (s.jumlah == tertinggi) s,
  ];
  final nama = [for (final s in teratas) s.sentimen.name];

  if (teratas.length == 3) {
    return 'Ulasan ${gabungkan(nama)} sama banyak.';
  }
  if (teratas.length == 2) {
    return 'Ulasan ${gabungkan(nama)} sama banyak, masing-masing '
        '${formatAngka(tertinggi)} ulasan.';
  }
  final satu = teratas.single;
  // Lebih dari separuh dihitung dari jumlah agar 501 dari 1.000 tetap
  // termasuk, walaupun persennya tertulis 50%.
  return satu.jumlah * 2 > hasil.total
      ? 'Sebagian besar ulasan bernada ${satu.sentimen.name} (${satu.persen}%).'
      : 'Sentimen terbanyak adalah ${satu.sentimen.name} (${satu.persen}%).';
}

/// Menyebut topik keluhan terbesar, atau alasan topik tidak dibentuk.
///
/// Mengembalikan teks kosong jika topik dibentuk tetapi daftarnya kosong.
String kalimatTopik(TopikKeluhan topik) {
  switch (topik) {
    case TopikTidakDibentuk():
      return 'Topik keluhan tidak dibentuk karena ulasan negatifnya kurang '
          'dari ${TopikKeluhan.batasMinimal}.';
    case TopikDibentuk(:final daftar) when daftar.isEmpty:
      return '';
    case TopikDibentuk(:final daftar, :final persen):
      final tertinggi = daftar
          .map((t) => t.jumlah)
          .reduce((a, b) => a > b ? a : b);
      final teratas = [
        for (var i = 0; i < daftar.length; i++)
          if (daftar[i].jumlah == tertinggi) i,
      ];
      final nama = gabungkan([for (final i in teratas) daftar[i].nama]);
      if (teratas.length > 1) {
        return 'Keluhan yang paling sering muncul adalah $nama, masing-masing '
            '${formatAngka(tertinggi)} ulasan negatif.';
      }
      return 'Keluhan yang paling sering muncul adalah $nama, yaitu '
          '${persen[teratas.single]}% dari ulasan negatif.';
  }
}

/// Menggabungkan [nama] dengan koma dan "dan", misalnya "A, B, dan C".
String gabungkan(List<String> nama) => switch (nama) {
  [final satu] => satu,
  [final pertama, final kedua] => '$pertama dan $kedua',
  _ => '${nama.sublist(0, nama.length - 1).join(', ')}, dan ${nama.last}',
};
