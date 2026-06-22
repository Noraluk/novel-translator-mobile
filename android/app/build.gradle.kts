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
            // TODO: Add a real (secret, NOT committed) release signing config
            // before publishing. Intentionally left unset — release builds must
            // not be signed with the committed dev keystore above.
        }
    }
}

flutter {
    source = "../.."
}
