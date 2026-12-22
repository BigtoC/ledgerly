pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "9.4.1" apply false
    // Pins the Kotlin compiler to 2.5.0. With AGP 9 and
    // android.builtInKotlin=true, AGP compiles Kotlin itself (Built-in
    // Kotlin) with whichever kotlin-gradle-plugin is on the build classpath.
    // AGP 9 only brings in 2.2.10 and the Flutter Gradle Plugin only 2.4.10,
    // so declaring the plugin here, with `apply false`, is what moves the
    // compiler to 2.5.0. It is not applied in app/build.gradle.kts: Built-in
    // Kotlin replaces the kotlin-android plugin there, and AGP 9 rejects it.
    // Gradle 9.8.1 and AGP 9.4.1 are the newest releases KGP 2.5.0 documents
    // support for (kotlinlang.org KGP compatibility table; see
    // docs/architecture/dependencies.md).
    id("org.jetbrains.kotlin.android") version "2.5.0" apply false
}

include(":app")
