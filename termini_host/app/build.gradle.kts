plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "rs.raf.p08.host"
    compileSdk = 36

    defaultConfig {
        applicationId = "rs.raf.p08.host"
        minSdk = 24
        targetSdk = 36
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}

kotlin {
    jvmToolchain(17)
}

dependencies {
    releaseImplementation("rs.raf.p08.termini_modul:flutter_release:1.0")
    debugImplementation("rs.raf.p08.termini_modul:flutter_release:1.0")
}
