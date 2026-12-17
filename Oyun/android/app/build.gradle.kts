import java.util.Properties

plugins {
    id("com.android.application")
}

// Yayın imzası: android/keystore.properties dosyasından okunur (git'e girmez).
// Dosyayı oluşturmak için android/anahtar-olustur.ps1 betiğini çalıştır.
val keystoreProps = Properties().apply {
    val f = rootProject.file("keystore.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}

android {
    namespace = "com.metropol.citybuilder"
    compileSdk = 36

    defaultConfig {
        applicationId = "com.metropol.citybuilder"
        minSdk = 26
        targetSdk = 36
        versionCode = 1
        versionName = "1.0"
    }

    signingConfigs {
        if (keystoreProps.getProperty("storeFile") != null) {
            create("release") {
                storeFile = rootProject.file(keystoreProps.getProperty("storeFile"))
                storePassword = keystoreProps.getProperty("storePassword")
                keyAlias = keystoreProps.getProperty("keyAlias")
                keyPassword = keystoreProps.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
            signingConfig = signingConfigs.findByName("release")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}

/** Oyunun HTML dosyasını (repo kökündeki tek dosya) her derlemede uygulamanın assets klasörüne index.html olarak kopyalar. */
abstract class CopyGameTask : DefaultTask() {
    @get:InputFile
    abstract val gameFile: RegularFileProperty

    @get:OutputDirectory
    abstract val outputDir: DirectoryProperty

    @TaskAction
    fun copy() {
        val out = outputDir.get().asFile
        out.deleteRecursively()
        out.mkdirs()
        gameFile.get().asFile.copyTo(File(out, "index.html"), overwrite = true)
    }
}

val copyGame = tasks.register<CopyGameTask>("copyGame") {
    gameFile.set(rootProject.layout.projectDirectory.file("../ehir_kurma_oyunu_city_builder.html"))
}

androidComponents {
    onVariants { variant ->
        variant.sources.assets?.addGeneratedSourceDirectory(copyGame, CopyGameTask::outputDir)
    }
}
