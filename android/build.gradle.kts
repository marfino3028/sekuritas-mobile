allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
// Beberapa plugin lama (mis. smart_auth) masih compile dengan SDK 31, sedangkan dependensi
// AndroidX-nya mensyaratkan SDK lebih baru. Paksa compileSdk plugin library mengikuti app.
subprojects {
    afterEvaluate {
        extensions.findByType(com.android.build.gradle.LibraryExtension::class.java)?.apply {
            compileSdk = 36
        }
    }
    // Lint vital AGP 9 crash saat menganalisis plugin pihak ketiga (image_picker_android);
    // lint tidak dibutuhkan untuk build APK demo.
    tasks.matching { it.name.startsWith("lintVital") }.configureEach { enabled = false }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
