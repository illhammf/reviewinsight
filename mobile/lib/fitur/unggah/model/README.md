# Model Unggah

Folder ini berisi semua yang dibutuhkan sebelum file dikirim: membaca CSV, memeriksa file, memeriksa nama, dan membuka pemilih file. Tidak ada yang bertanya ke internet. Semua file di sini, kecuali `pemilih_berkas.dart`, tidak mengimpor Flutter, sehingga mudah diuji dan bisa dijalankan di isolate.

| File | Penjelasan | Diubah jika |
|---|---|---|
| `pembaca_csv.dart` | `bacaCsv()`, pembaca CSV yang membaca teks huruf demi huruf, dan `TandaKutipTerbuka` | Aturan membaca CSV berubah. Ubah juga `docs/contoh_csv/README.md` dan beri tahu backend |
| `pemeriksa_berkas.dart` | `periksaBerkas()`, batas 5 MB dan 5.000 baris, `BarisMentah`, hasil `BerkasLolos` atau `BerkasDitolak`, dan `periksaDiLatar()` | Syarat file berubah |
| `validasi_unggah.dart` | Pemeriksaan nama analisis (wajib, paling banyak 100 karakter) dan nama aplikasi (wajib, paling banyak 50 karakter) | Batas nama di PRD berubah |
| `pemilih_berkas.dart` | Antarmuka `PemilihBerkas` dan `PemilihBerkasSistem` yang memakai package `file_selector` | Package pemilih file diganti |

`BerkasCsv`, yaitu nama dan isi file, ada di `analisis/model/berkas_csv.dart`, karena layanan analisis juga memakainya untuk mengirim file.

## Membaca CSV huruf demi huruf

CSV kelihatannya mudah: pisahkan setiap baris dengan baris baru, lalu setiap sel dengan koma. Cara itu salah begitu ada ulasan seperti ini:

```text
"Bagus, cepat, dan murah",5,2026-11-01
```

Jika dipotong di setiap koma, hasilnya lima sel, padahal seharusnya tiga. Koma di dalam tanda kutip adalah bagian dari ulasan. Hal yang sama berlaku untuk baris baru di dalam tanda kutip.

Karena itu `bacaCsv()` membaca huruf satu per satu sambil mengingat satu keadaan penting: **apakah sekarang sedang di dalam tanda kutip**. Cara kerja seperti ini disebut *state machine*.

```text
Di luar tanda kutip                       Di dalam tanda kutip
├── pemisah    → akhiri sel               ├── ""          → tulis satu "
├── baris baru → akhiri baris             ├── "           → keluar dari tanda kutip
├── " di awal sel → masuk tanda kutip     └── huruf lain  → tulis apa adanya,
└── huruf lain → tulis ke sel                              termasuk koma dan baris baru
```

Pembaca ini sengaja ditulis sendiri, bukan memakai package `csv`, karena aturannya harus sama persis dengan backend dan harus bisa dijelaskan baris per baris. Aturan lengkapnya, termasuk cara memilih koma atau titik koma dan membuang BOM, ditulis di [`docs/contoh_csv/README.md`](../../../../../docs/contoh_csv/README.md).

Nomor baris untuk pesan "Tanda kutip di baris 4 tidak ditutup" dihitung dari baris di file, termasuk baris judul, karena itulah yang dilihat pengguna saat membuka file di Notepad.

## Hasil pemeriksaan

`periksaBerkas()` tidak melempar kesalahan. Ia selalu mengembalikan salah satu dari dua kelas:

```dart
switch (periksaBerkas(berkas)) {
  case BerkasLolos(:final jumlahBaris, :final kolom):
    // file boleh dikirim
  case BerkasDitolak(:final alasan, :final petunjuk):
    // tampilkan alasan dan petunjuk
}
```

`HasilPemeriksaan` adalah kelas `sealed`, artinya turunannya hanya dua itu. Dart memeriksa bahwa `switch` di atas menangani keduanya. Jika suatu hari ditambah hasil ketiga, semua `switch` yang lupa menanganinya langsung ditandai salah saat kode diperiksa, bukan baru ketahuan saat aplikasi dipakai.

Setiap penolakan punya dua bagian:

- **alasan**, apa yang salah, misalnya "Kolom ulasan tidak ditemukan."
- **petunjuk**, apa yang bisa dilakukan, misalnya "Baris pertama harus berisi judul kolom, misalnya ulasan,rating,tanggal."

`BerkasLolos` membawa semua baris dalam bentuk `BarisMentah`, yaitu isi kolom `ulasan`, `rating`, dan `tanggal` **apa adanya**. Rating `lima` masih berupa teks `lima`. Membersihkannya adalah tugas backend.

## Batas file

| Batas | Nilai | Alasan angka persisnya |
|---|---|---|
| Ukuran | 5.242.880 byte | 5 MB = 5 × 1.024 × 1.024 byte, sesuai PRD 1.6 bagian 7.2 |
| Baris | 5.000 baris data | Tidak termasuk baris judul. Dihitung sebelum baris kosong dan duplikat dibuang, karena aplikasi belum membersihkan apa pun |

Pengujian memeriksa tepat di batasnya: 5.242.880 byte diterima, 5.242.881 ditolak. 5.000 baris diterima, 5.001 ditolak. Kesalahan "lebih dari" dan "lebih dari atau sama dengan" adalah kesalahan yang sangat umum, dan hanya ketahuan jika batasnya diuji persis.

## Isolate

Dart menjalankan kode aplikasi di satu **isolate**, yaitu satu jalur kerja yang juga menggambar layar 60 kali per detik. Jika jalur itu sibuk membaca 5 juta huruf, layar tidak sempat digambar, dan aplikasi terlihat membeku.

`periksaDiLatar()` memindahkan pekerjaan itu ke isolate lain:

```dart
Future<HasilPemeriksaan> periksaDiLatar(BerkasCsv berkas) =>
    Isolate.run(() => periksaBerkas(berkas));
```

`Isolate.run` membuat isolate baru, menjalankan fungsinya, mengirim hasilnya kembali, lalu menutup isolate itu. Isolate tidak berbagi memori, jadi `berkas` disalin ke sana dan hasilnya disalin kembali. Karena itu semua yang dikirim harus data biasa, tanpa widget atau koneksi.

Di pengujian layar, isolate diganti dengan versi yang langsung memanggil `periksaBerkas()`, karena pengujian layar memakai waktu tiruan yang tidak menunggu isolate selesai.

## Pemilih file

Pemilih file adalah halaman milik Android, bukan milik aplikasi. Package `file_selector` membukanya lewat `ACTION_OPEN_DOCUMENT`. Karena Android sendiri yang menampilkan file, aplikasi **tidak perlu izin membaca penyimpanan**. Aplikasi hanya menerima file yang dipilih pengguna.

`PemilihBerkas` dibuat sebagai antarmuka dengan satu fungsi, `pilih()`. Presenter hanya mengenal antarmuka itu, sehingga pengujian bisa memberi pemilih tiruan yang langsung mengembalikan file buatan:

```dart
final pemilih = PemilihBerkasPalsu(buatBerkas('ulasan\nBagus\n'));
```

Jika suatu hari `file_selector` diganti, hanya `PemilihBerkasSistem` yang berubah.
