// Pengaturan build aplikasi: ID aplikasi, versi Android, dan penandatanganan.

plugins {
    id("com.android.application")
    // Plugin Flutter harus dipasang setelah plugin Android.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.illhammf.reviewinsight"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Identitas unik aplikasi di HP dan Play Store. Jangan diubah setelah dirilis.
        applicationId = "com.illhammf.reviewinsight"
        // Batas versi Android mengikuti bawaan Flutter SDK.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Nomor versi berasal dari baris version di pubspec.yaml.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: buat kunci rilis sendiri sebelum APK dibagikan.
            // Sementara memakai kunci debug agar `flutter run --release` berjalan.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
