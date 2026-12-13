# Tampilan Analisis

Halaman Daftar Analisis mengikuti `docs/design/08-Daftar Analisis.png`. Label status, alasan gagal, dan tombol titik tiga ditambahkan karena ada di PRD, tetapi tidak digambar di desain.

| File | Penjelasan | Diubah jika |
|---|---|---|
| `halaman_daftar_analisis.dart` | Judul, kolom cari, daftar kartu, dan pertanyaan sebelum menghapus | Susunan halaman berubah |
| `kartu_analisis.dart` | Satu kartu, beserta baris "Gojek • 1.250 ulasan • 20 Jun 2025" | Isi kartu berubah |
| `label_status.dart` | Tulisan dan warna setiap status | Warna atau nama status berubah |
| `keadaan_muat.dart` | Tampilan memuat, kosong, dan gagal | Kalimat atau tombolnya berubah |
| `kontrak_analisis.dart` | Perintah yang boleh diberikan presenter | Presenter memerlukan perintah baru |

## Mixin untuk keadaan halaman

Beranda dan Daftar Analisis menampilkan putaran, pesan kosong, dan pesan gagal yang sama. Kodenya ditulis sekali di `PenampilKeadaan`, lalu dipakai dengan `with`:

```dart
class _HalamanBerandaState extends State<HalamanBeranda>
    with PenampilKeadaan
    implements TampilanBeranda {
```

`PenampilKeadaan` adalah **mixin**, yaitu kumpulan fungsi yang dititipkan ke kelas lain. Mixin dipakai karena halaman sudah memakai `extends State`, sedangkan Dart hanya mengizinkan satu `extends`.

Di dalam `build`, halaman cukup menyebutkan isi saat datanya ada:

```dart
susunKeadaan(
  saatCobaLagi: _presenter.muat,
  adaData: _susunDaftar,
)
```

## Menampilkan dan menyusun ulang

`setState()` memberi tahu Flutter bahwa data berubah dan halaman perlu digambar lagi. Karena itu setiap perintah dari presenter berakhir dengan `setState()` atau `tampilkanData()`, yang memanggil `setState()` di dalamnya.

## Pertanyaan sebelum menghapus

`konfirmasiHapus()` menunggu jawaban dari dialog. Hasilnya `true` hanya jika pengguna menekan **Hapus**. Menekan **Batal**, area luar dialog, atau tombol kembali di HP dianggap batal.

## Menambah pilihan di titik tiga

Tambahkan satu `PopupMenuItem` di `_tombolPilihan()` dalam `kartu_analisis.dart`:

```dart
PopupMenuItem(
  onTap: saatDiubah,
  child: const Text('Ubah nama'),
),
```

`saatDiubah` adalah parameter baru, dibuat dengan cara yang sama seperti `saatDihapus`.

## Layar kecil dan huruf besar

Tombol Analisis Baru tetap berada di bawah daftar. Jika ruangnya sempit, misalnya saat keyboard terbuka, tombol ikut digulir agar kartu tetap terlihat. Label status turun ke baris berikutnya jika nama analisisnya panjang.
