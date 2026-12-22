# Presenter Ulasan

Keputusan untuk daftar ulasan dibuat di sini. Seperti presenter lain, file di folder ini tidak mengimpor Flutter, sehingga dapat diuji tanpa layar di `test/presenter_ulasan_test.dart`.

| File | Penjelasan | Diubah jika |
|---|---|---|
| `presenter_daftar_ulasan.dart` | Memuat halaman pertama dan berikutnya, menunda kata kunci, menyaring sentimen, dan memilih isi bagian bawah daftar | Aturan pemuatan, pencarian, atau saringan berubah |

Detail Ulasan tidak punya presenter. Halaman itu hanya menampilkan ulasan yang sudah ada di daftar, tanpa meminta data lagi.

## Yang diingat presenter

| Data | Artinya |
|---|---|
| `_daftar` | Semua ulasan yang sudah dimuat, dari halaman 1 sampai halaman terakhir yang tampil |
| `_halaman` | Nomor halaman terakhir yang berhasil dimuat. 0 berarti halaman pertama belum datang |
| `_adaLagi` | Jawaban `adaLagi` dari halaman terakhir |
| `_memuatBerikutnya` | Halaman berikutnya sedang diminta |
| `_gagalBerikutnya` | Halaman berikutnya gagal dan menunggu tombol Coba lagi |
| `_kataKunci`, `_sentimen`, `_topikPilihan` | Saringan yang sedang dipakai |
| `_putaran` | Nomor untuk mengenali jawaban lama, dijelaskan di bawah |

## Halaman pertama dan halaman berikutnya

`muat()` dan `muatBerikutnya()` sengaja dipisah karena akibat kegagalannya berbeda:

```text
muat()                                    muatBerikutnya()
├── buang semua ulasan lama               ├── ulasan lama tetap tampil
├── tampilkanMemuat()                     ├── bagian bawah: putaran kecil
└── ambil halaman 1                       └── ambil halaman berikutnya
    ├── berhasil ──> tampilkan daftar         ├── berhasil ──> tambahkan di bawah
    ├── tidak ditemukan ──> tombol Kembali     ├── tidak ditemukan ──> tombol Kembali
    └── gagal ──> seluruh halaman gagal        └── gagal ──> bagian bawah: Coba lagi
```

Jika halaman 3 gagal, 40 ulasan yang sudah tampil tidak ikut hilang. Hanya bagian bawahnya yang berubah menjadi "Ulasan berikutnya gagal dimuat" dengan tombol **Coba lagi**.

## Satu permintaan dalam satu waktu

`muatBerikutnya()` dipanggil setiap kali daftar digulir mendekati bawah, jadi bisa terpanggil puluhan kali dalam satu detik. Presenter yang menyaringnya. Permintaan tidak dikirim jika salah satu keadaan ini terjadi:

```dart
if (_ditutup ||           // halamannya sudah ditutup
    !_adaLagi ||          // semua ulasan sudah tampil, atau halaman pertama belum datang
    _memuatBerikutnya ||  // halaman berikutnya sedang diminta
    _gagalBerikutnya) {   // halaman sebelumnya gagal
  return;
}
```

`!_adaLagi` sekaligus menjaga saat halaman pertama belum datang, karena `muat()` selalu mengosongkan `_adaLagi` lebih dulu. Halaman 2 tidak mungkin diminta sebelum halaman 1 tiba.

Syarat terakhir mencegah permintaan beruntun saat internet mati. Tanpa syarat itu, setiap gerakan jari mengirim permintaan baru yang pasti gagal lagi. Setelah gagal, permintaan hanya dikirim lewat `cobaLagiBerikutnya()`, yaitu saat pengguna sendiri menekan Coba lagi.

## Menunggu pengguna selesai mengetik

Jika setiap huruf langsung dikirim, mengetik "otp" menjadi tiga permintaan: "o", "ot", dan "otp". Dua yang pertama sia-sia. Karena itu `cari()` menunggu dulu 0,4 detik. Setiap huruf baru membatalkan hitungan sebelumnya dan memulai hitungan baru. Teknik ini disebut **debounce**.

```text
waktu   0,0 s  ketik "o"   mulai hitung
        0,1 s  ketik "t"   hitungan lama dibatalkan, mulai lagi
        0,2 s  ketik "p"   hitungan lama dibatalkan, mulai lagi
        0,6 s              0,4 detik tanpa ketikan, kirim "otp"
```

Hitungan memakai `Timer` dari `dart:async`:

```dart
_penunda?.cancel();                       // batalkan hitungan sebelumnya
_penunda = Timer(jedaCari, () => ...);    // mulai hitungan baru
```

Tombol cari di keyboard memanggil `cariSekarang()`, yang langsung mengirim tanpa menunggu. Memilih chip sentimen juga langsung mengirim, sekaligus memakai kata yang masih menunggu, sehingga tetap menjadi satu permintaan.

Spasi di ujung kata dibuang dulu. Jika hasilnya sama dengan kata sebelumnya, misalnya "otp" menjadi "otp ", tidak ada permintaan baru.

## Jawaban lama yang datang terlambat

Bayangkan pengguna mengetik "otp", lalu cepat-cepat menggantinya menjadi "lambat":

1. Permintaan "otp" dikirim.
2. Permintaan "lambat" dikirim.
3. Jawaban "lambat" datang lebih dulu dan ditampilkan.
4. Jawaban "otp" baru datang. Jika dipakai, layar menampilkan hasil "otp" padahal kolom cari bertuliskan "lambat".

Untuk mencegahnya, `muat()` menaikkan `_putaran` setiap kali daftar dimulai lagi dari halaman pertama. Setiap permintaan mengingat nomor putarannya. Saat jawaban datang, `_basi()` memeriksa apakah nomornya masih yang terbaru. Jika tidak, jawaban itu dibuang. Halaman berikutnya yang masih dalam perjalanan saat saringan berubah juga ikut dibuang dengan cara yang sama.

## Topik dan sentimen saling menyesuaikan

`pilihTopik()` dan `pilihSentimen()` menjaga agar saringan tidak saling bertentangan:

```dart
Future<void> pilihTopik(int? idTopik) {
  if (idTopik == _topikPilihan) return Future.value();  // tidak berubah
  _topikPilihan = idTopik;
  if (idTopik != null) _sentimen = Sentimen.negatif;    // topik hanya negatif
  return _terapkan(sentimenBerubah: true);
}

Future<void> pilihSentimen(Sentimen? sentimen) {
  ...
  // Positif atau Netral tidak mungkin punya topik, jadi topik dihapus.
  // Semua (null) dan Negatif membiarkan topik.
  if (sentimen != null && sentimen != Sentimen.negatif) _topikPilihan = null;
  ...
}
```

Di halaman Ulasan Topik, `idTopik` sudah diisi dari awal dan selalu dipakai, sehingga `_topikPilihan` diabaikan. Memilih topik juga dianggap menyaring, jadi daftar kosong karena topik menampilkan "Tidak ada ulasan yang cocok", bukan "Belum ada ulasan".

## Kosong karena belum ada atau karena tidak cocok

`_susun()` memilih perintah untuk tampilan. Jika daftarnya kosong, ia memeriksa apakah pengguna sedang menyaring:

```dart
if (_daftar.isEmpty) {
  return _disaring
      ? tampilan.tampilkanTidakCocok()      // ada kata kunci atau sentimen
      : tampilan.tampilkanBelumAdaUlasan(); // tanpa saringan pun kosong
}
```

Jika ada isinya, `tampilkanUlasan()` menerima satu dari empat keadaan bagian bawah:

| `KeadaanBerikutnya` | Artinya | Yang terlihat |
|---|---|---|
| `siap` | Masih ada halaman, belum diminta | Ruang kosong |
| `memuat` | Halaman berikutnya sedang diminta | Putaran kecil |
| `gagal` | Halaman berikutnya gagal | Pesan dan tombol Coba lagi |
| `habis` | Semua ulasan sudah tampil | "Semua ulasan sudah ditampilkan." |

## Memakai presenter di pengujian

Karena presenter hanya mengenal kontrak, pengujian cukup memberinya tampilan palsu yang mencatat perintah:

```dart
final presenter = PresenterDaftarUlasan(
  tampilan: tampilanPalsu,
  layanan: layananPalsu,
  idAnalisis: 4,
  jedaCari: Duration.zero,
);
await presenter.muat();
expect(tampilanPalsu.daftar, hasLength(20));
```

`jedaCari` bisa diisi `Duration.zero` atau nilai lain agar pengujian tidak perlu menunggu 0,4 detik sungguhan.
