// Pengaturan build yang berlaku untuk semua modul Android.

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Pindahkan hasil build ke mobile/build/ karena Flutter mencarinya di sana.
val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
// Modul app dievaluasi lebih dulu karena modul plugin bergantung padanya.
subprojects {
    project.evaluationDependsOn(":app")
}

/** Menghapus folder hasil build saat perintah `gradlew clean` dijalankan. */
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
