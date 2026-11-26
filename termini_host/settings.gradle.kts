pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.PREFER_SETTINGS)
    repositories {
        google()
        mavenCentral()
        maven(url = "../termini_modul/build/host/outputs/repo")
        maven(url = "https://storage.googleapis.com/download.flutter.io")
    }
}

rootProject.name = "termini_host"
include(":app")
