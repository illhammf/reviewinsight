// Menguji hitungan total dan persentase sentimen.

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/analisis/model/analisis.dart';

/// Mendaftarkan semua pengujian di file ini.
void main() {
  /// Menghitung persentase dari ketiga jumlah secara berurutan.
  List<int> persen(int positif, int netral, int negatif) {
    final hasil = HasilSentimen(
      positif: positif,
      netral: netral,
      negatif: negatif,
    );
    return [hasil.persen.positif, hasil.persen.netral, hasil.persen.negatif];
  }

  test('total adalah jumlah ketiga sentimen', () {
    const hasil = HasilSentimen(positif: 775, netral: 150, negatif: 325);

    expect(hasil.total, 1250);
  });

  test('persentase sesuai desain 07', () {
    expect(persen(775, 150, 325), [62, 12, 26]);
  });

  test('persentase selalu berjumlah 100', () {
    // Pembulatan biasa menghasilkan 33 + 33 + 33 = 99.
    expect(persen(1, 1, 1), [34, 33, 33]);
    // Pembulatan biasa menghasilkan 13 + 13 + 75 = 101.
    expect(persen(1, 1, 6), [13, 12, 75]);

    for (var positif = 0; positif < 12; positif++) {
      for (var netral = 0; netral < 12; netral++) {
        final hasil = persen(positif, netral, 7);
        expect(hasil.reduce((a, b) => a + b), 100, reason: '$positif/$netral');
      }
    }
  });

  test('tanpa ulasan, semua persentase nol', () {
    expect(persen(0, 0, 0), [0, 0, 0]);
  });

  group('analisis selesai terbaru', () {
    const hasil = HasilSentimen(positif: 6, netral: 3, negatif: 1);

    /// Membuat analisis bernomor [id] dengan [status].
    Analisis buat(int id, StatusAnalisis status) => Analisis(
      id: id,
      nama: 'Analisis $id',
      namaAplikasi: 'Aplikasi',
      dibuatPada: DateTime(2025, 6, id),
      status: status,
    );

    test('melewati yang menunggu, diproses, dan gagal', () {
      final terbaru = analisisSelesaiTerbaru([
        buat(5, const Menunggu()),
        buat(4, const Diproses()),
        buat(3, const Gagal('Terhenti')),
        buat(2, const Selesai(hasil)),
        buat(1, const Selesai(hasil)),
      ]);

      expect(terbaru?.analisis.id, 2);
      expect(terbaru?.hasil.total, 10);
    });

    test('tanpa analisis selesai, hasilnya null', () {
      expect(analisisSelesaiTerbaru([buat(1, const Diproses())]), isNull);
      expect(analisisSelesaiTerbaru([]), isNull);
    });
  });
}
