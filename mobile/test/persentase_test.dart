// Menguji pembagian persentase yang dipakai sentimen dan topik.

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/analisis/model/persentase.dart';
import 'package:reviewinsight/fitur/analisis/model/rincian_analisis.dart';

/// Mendaftarkan semua pengujian di file ini.
void main() {
  test('tanpa sisa, jumlahnya selalu 100', () {
    expect(bagiPersen([117, 91, 65, 52], 325), [36, 28, 20, 16]);
    expect(bagiPersen([1, 1, 1], 3), [34, 33, 33]);

    for (var a = 0; a < 15; a++) {
      for (var b = 0; b < 15; b++) {
        final hasil = bagiPersen([a, b, 7], a + b + 7);
        expect(hasil.reduce((x, y) => x + y), 100, reason: '$a/$b/7');
      }
    }
  });

  test('ada sisa, bagian sisanya tidak ikut ditampilkan', () {
    // 30 dari 600 ulasan negatif tidak masuk topik mana pun, yaitu 5%.
    expect(bagiPersen([210, 150, 120, 90], 600), [35, 25, 20, 15]);

    for (var sisa = 1; sisa < 20; sisa++) {
      final hasil = bagiPersen([5, 4, 3], 12 + sisa);
      expect(hasil.reduce((x, y) => x + y), lessThan(100), reason: '$sisa');
    }
  });

  test(
    'persen topik dihitung dari ulasan negatif, bukan dari jumlah topik',
    () {
      const topik = TopikDibentuk(
        daftar: [
          Topik(id: 1, nama: 'Pengiriman Lambat', jumlah: 210),
          Topik(id: 2, nama: 'Pembayaran Gagal', jumlah: 150),
          Topik(id: 3, nama: 'Aplikasi Lambat', jumlah: 120),
          Topik(id: 4, nama: 'Layanan Pelanggan', jumlah: 90),
        ],
        jumlahNegatif: 600,
      );

      expect(topik.persen, [35, 25, 20, 15]);
      expect(topik.tanpaTopik, 30);
    },
  );

  test('total nol menghasilkan semua nol', () {
    expect(bagiPersen([0, 0], 0), [0, 0]);
    expect(bagiPersen([], 0), isEmpty);
  });
}
