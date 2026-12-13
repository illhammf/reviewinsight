// Menguji kalimat Intisari Analisis di tab Ringkasan.

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/analisis/model/analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/rincian_analisis.dart';
import 'package:reviewinsight/fitur/analisis/presenter/intisari.dart';

/// Mendaftarkan semua pengujian di file ini.
void main() {
  /// Kalimat sentimen untuk ketiga jumlah.
  String sentimen(int positif, int netral, int negatif) => kalimatSentimen(
    HasilSentimen(positif: positif, netral: netral, negatif: negatif),
  );

  /// Topik yang dibentuk dari [jumlah], dengan nama A, B, C, dan seterusnya.
  TopikDibentuk topik(List<int> jumlah, int jumlahNegatif) => TopikDibentuk(
    daftar: [
      for (var i = 0; i < jumlah.length; i++)
        Topik(id: i, nama: String.fromCharCode(65 + i), jumlah: jumlah[i]),
    ],
    jumlahNegatif: jumlahNegatif,
  );

  group('kalimat sentimen', () {
    test('lebih dari separuh disebut sebagian besar', () {
      expect(
        sentimen(775, 150, 325),
        'Sebagian besar ulasan bernada positif (62%).',
      );
      // Dua sentimen lain sama banyak, tetapi bukan yang tertinggi.
      expect(
        sentimen(20, 60, 20),
        'Sebagian besar ulasan bernada netral (60%).',
      );
    });

    test('tidak lebih dari separuh disebut terbanyak', () {
      expect(sentimen(35, 45, 20), 'Sentimen terbanyak adalah netral (45%).');
      // Tepat separuh belum termasuk sebagian besar.
      expect(sentimen(50, 30, 20), 'Sentimen terbanyak adalah positif (50%).');
      expect(sentimen(50, 25, 25), 'Sentimen terbanyak adalah positif (50%).');
    });

    test('sebagian besar ditentukan dari jumlah, bukan persen bulat', () {
      // 501 dari 1.000 sudah lebih dari separuh walaupun ditulis 50%.
      expect(
        sentimen(501, 250, 249),
        'Sebagian besar ulasan bernada positif (50%).',
      );
    });

    test('dua sentimen tertinggi yang sama disebut sama banyak', () {
      expect(
        sentimen(40, 20, 40),
        'Ulasan positif dan negatif sama banyak, masing-masing 40 ulasan.',
      );
      // Persen bulatnya 39% dan 38%, tetapi jumlahnya sama.
      expect(
        sentimen(5, 5, 3),
        'Ulasan positif dan netral sama banyak, masing-masing 5 ulasan.',
      );
      expect(
        sentimen(1000, 1000, 500),
        'Ulasan positif dan netral sama banyak, masing-masing 1.000 ulasan.',
      );
    });

    test('persen bulat yang sama belum tentu sama banyak', () {
      // Positif dan negatif sama-sama ditulis 40%, tetapi positif lebih banyak.
      expect(
        sentimen(1001, 499, 1000),
        'Sentimen terbanyak adalah positif (40%).',
      );
    });

    test('ketiganya sama banyak', () {
      expect(
        sentimen(10, 10, 10),
        'Ulasan positif, netral, dan negatif sama banyak.',
      );
    });

    test('tanpa ulasan', () {
      expect(sentimen(0, 0, 0), 'Belum ada ulasan yang diproses.');
    });
  });

  group('kalimat topik', () {
    test('menyebut topik terbesar dan persennya dari ulasan negatif', () {
      expect(
        kalimatTopik(topik([117, 91, 65, 52], 325)),
        'Keluhan yang paling sering muncul adalah A, yaitu 36% dari ulasan '
        'negatif.',
      );
    });

    test('topik terbesar dicari walaupun urutannya acak', () {
      expect(
        kalimatTopik(topik([10, 30, 20], 60)),
        startsWith(
          'Keluhan yang '
          'paling sering muncul adalah B,',
        ),
      );
    });

    test('topik terbesar yang sama disebut bersama', () {
      expect(
        kalimatTopik(topik([40, 40, 20], 100)),
        'Keluhan yang paling sering muncul adalah A dan B, masing-masing 40 '
        'ulasan negatif.',
      );
      expect(
        kalimatTopik(topik([30, 30, 30], 90)),
        'Keluhan yang paling sering muncul adalah A, B, dan C, masing-masing '
        '30 ulasan negatif.',
      );
    });

    test('topik yang tidak dibentuk dijelaskan', () {
      expect(
        kalimatTopik(const TopikTidakDibentuk(jumlahNegatif: 12)),
        'Topik keluhan tidak dibentuk karena ulasan negatifnya kurang dari 20.',
      );
    });

    test('tanpa topik, kalimatnya kosong', () {
      expect(kalimatTopik(topik([], 25)), isEmpty);
    });
  });

  test('intisari menggabungkan kedua kalimat', () {
    expect(
      susunIntisari(
        const HasilSentimen(positif: 90, netral: 18, negatif: 12),
        const TopikTidakDibentuk(jumlahNegatif: 12),
      ),
      'Sebagian besar ulasan bernada positif (75%). Topik keluhan tidak '
      'dibentuk karena ulasan negatifnya kurang dari 20.',
    );
    expect(
      susunIntisari(
        const HasilSentimen(positif: 6, netral: 3, negatif: 1),
        topik([], 1),
      ),
      'Sebagian besar ulasan bernada positif (60%).',
    );
  });
}
