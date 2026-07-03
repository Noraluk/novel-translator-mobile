import com.android.build.gradle.internal.api.BaseVariantOutputImpl

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.novel_translator_mobile"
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
        applicationId = "com.example.novel_translator_mobile"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        // Reconfigure the built-in "debug" config to use a fixed, project-local
        // keystore (android/app/dev.keystore) instead of the auto-generated
        // ~/.android/debug.keystore. This keeps the DEBUG signing SHA-1 STABLE
        // across machines / reinstalls, so social-login fingerprints (Firebase
        // Google, LINE, Facebook) only ever need to be registered once.
        //
        // This committed keystore is NOT a secret: it signs debug builds only.
        getByName("debug") {
            storeFile = file("dev.keystore")
            storePassword = "android"
            keyAlias = "androiddebugkey"
            keyPassword = "android"
        }
    }

    buildTypes {
        release {
            // Staging release builds are signed with the project-local dev
            // keystore so testers can install the distributed APK (an unsigned
            // release APK fails with "package appears to be invalid") and the
            // social-login SHA-1 stays stable across builds.
            //
            // TODO: Before publishing to Play Store, switch this to a real,
            // secret (NOT committed) release signing config.
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    applicationVariants.all {
        outputs.all {
            val output = this as BaseVariantOutputImpl
            output.outputFileName = "novel hub-$versionName.apk"
        }
    }
}

flutter {
    source = "../.."
}
