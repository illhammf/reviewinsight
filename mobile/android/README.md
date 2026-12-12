# Pengaturan Android

Folder ini membungkus kode dari `lib/` menjadi aplikasi yang bisa dipasang di HP Android. Alat yang mengerjakannya bernama Gradle. Sebagian besar isinya dibuat oleh Flutter dan jarang perlu diubah.

## Identitas aplikasi

- `app/src/main/AndroidManifest.xml` berisi nama yang tampil di bawah ikon, ikon, dan izin. Ubah saat mengganti nama atau menambah izin.
- `app/build.gradle.kts` berisi ID aplikasi, versi Android yang didukung, dan penandatanganan APK. Ubah saat menyiapkan APK rilis.
- `app/src/main/kotlin/.../MainActivity.kt` adalah layar Android yang menampung Flutter. Ubah hanya jika perlu kode Android langsung.
- `app/src/debug/` dan `app/src/profile/` berisi izin tambahan untuk pengembangan. Hampir tidak pernah diubah.

Contohnya, nama aplikasi diatur oleh baris ini:

```xml
android:label="ReviewInsight"
```

Perubahan di folder ini tidak ikut *hot reload*. Hentikan aplikasi, lalu jalankan lagi `flutter run`.

## Layar awal berwarna ungu

Sebelum Flutter siap, Android menampilkan layar awalnya sendiri. Caranya berbeda pada tiap versi, jadi ada beberapa file di `app/src/main/res/`:

| File | Dipakai oleh |
|---|---|
| `values/colors.xml` | Semua versi. Menyimpan warna `ungu_splash` |
| `drawable/` dan `drawable-v21/launch_background.xml` | Android 11 ke bawah |
| `values-v31/styles.xml` | Android 12 ke atas, mode terang |
| `values-night-v31/styles.xml` | Android 12 ke atas, mode gelap |
| `drawable/logo_pembuka.xml` | Logo di layar awal Android 12 ke atas |
| `values/` dan `values-night/styles.xml` | Tema dasar pada mode terang dan gelap |
| `mipmap-*/ic_launcher.png` | Ikon aplikasi. Masih ikon bawaan Flutter |

Folder `res/` sengaja tidak diberi README, karena Android hanya menerima file sumber daya di sana.

## Pengaturan build

| File | Penjelasan |
|---|---|
| `build.gradle.kts` | Pengaturan untuk semua modul |
| `settings.gradle.kts` | Versi plugin Gradle dan Kotlin |
| `gradle.properties` | Batas memori. Turunkan jika laptop kehabisan memori saat build |
| `gradle/wrapper/gradle-wrapper.properties` | Versi Gradle |
| `.gitignore` | File Android yang tidak dikirim ke GitHub |

File `.gradle/`, `.kotlin/`, `local.properties`, `gradlew`, dan `gradlew.bat` dibuat otomatis dan berbeda di tiap komputer.

**Penting:** jangan memasukkan `key.properties`, `*.jks`, atau `*.keystore` ke Git. Semuanya kunci rahasia untuk menandatangani aplikasi.
