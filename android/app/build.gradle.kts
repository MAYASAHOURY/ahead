plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.ahead"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.ahead"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

// Record exact Android dependency versions in gradle.lockfile so OSV-Scanner can check
// them for known vulnerabilities (see .claude/skills/ahead-security).
// LENIENT: a stale lockfile never breaks the build; refresh it with
// `scripts/security-scan.ps1 -RefreshAndroidLocks` after adding/upgrading plugins.
// Scope: only the app's compile/runtime classpaths, i.e. code that is built into or
// runs with the app. Gradle/AGP/Kotlin build-tool internals (test platform, compiler
// tooling) are excluded; they are kept safe by keeping Flutter/AGP/Kotlin up to date.
dependencyLocking {
    lockMode.set(LockMode.LENIENT)
}
configurations.matching {
    it.name.endsWith("RuntimeClasspath") || it.name.endsWith("CompileClasspath")
}.configureEach {
    resolutionStrategy.activateDependencyLocking()
}
