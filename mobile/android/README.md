# android

## Folder ini apa?

Bagian proyek yang khusus untuk Android. Sebagian besar dibuat otomatis oleh Flutter.

## Untuk apa?

Membungkus kode dari `lib/` menjadi aplikasi yang dapat dipasang di HP Android. Alat yang mengerjakannya bernama Gradle.

## Isi folder

| File | Kegunaan | Kapan diubah |
|---|---|---|
| `app/build.gradle.kts` | ID aplikasi, versi Android, dan penandatanganan APK | Saat menyiapkan APK rilis |
| `app/src/main/AndroidManifest.xml` | Nama aplikasi, ikon, dan izin | Saat mengganti nama atau menambah izin |
| `app/src/debug/AndroidManifest.xml` | Izin tambahan saat pengembangan | Hampir tidak pernah |
| `app/src/profile/AndroidManifest.xml` | Izin tambahan saat mengukur performa | Hampir tidak pernah |
| `app/src/main/kotlin/.../MainActivity.kt` | Layar Android yang menampung Flutter | Hanya jika perlu kode Android langsung |
| `app/src/main/res/` | Ikon, layar awal, dan tema jendela | Saat mengganti ikon atau layar awal |
| `build.gradle.kts` | Pengaturan build untuk semua modul | Hampir tidak pernah |
| `settings.gradle.kts` | Versi plugin Gradle dan Kotlin | Saat memperbarui versi build |
| `gradle.properties` | Batas memori build | Saat build kehabisan memori |
| `gradle/wrapper/gradle-wrapper.properties` | Versi Gradle yang dipakai | Saat memperbarui Gradle |
| `.gitignore` | File Android yang tidak masuk Git | Jarang |

Folder `res/` sengaja tidak diberi README, karena Android hanya menerima file sumber daya di sana.

File berikut dibuat otomatis, berbeda di tiap komputer, dan tidak masuk Git: `.gradle/`, `.kotlin/`, `local.properties`, `gradlew`, dan `gradlew.bat`.

**Penting:** jangan pernah memasukkan `key.properties`, `*.jks`, atau `*.keystore` ke Git. Semuanya kunci rahasia untuk menandatangani aplikasi.

## Contoh singkat

Mengganti nama yang tampil di bawah ikon, di `app/src/main/AndroidManifest.xml`:

```xml
android:label="ReviewInsight"
```

Setelah itu hentikan aplikasi dan jalankan lagi `flutter run`. Hot reload tidak berlaku untuk folder ini.
