import com.android.build.gradle.internal.api.BaseVariantOutputImpl
import java.io.FileInputStream
import java.util.Properties

// Real (upload) signing config for Play Store builds. Loaded from
// android/key.properties (gitignored, NOT committed). When the file is
// absent — local dev, CI staging, external contributors — release builds
// fall back to the committed dev keystore so nothing breaks.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseKeystore = keystorePropertiesFile.exists()
if (hasReleaseKeystore) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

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
        applicationId = "nor.knn.novelhub"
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

        // Real release/upload key, only defined when key.properties is present.
        if (hasReleaseKeystore) {
            create("release") {
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Play Store builds sign with the real upload key from
            // key.properties. Without it (local dev, CI staging distributed via
            // Firebase, external contributors) fall back to the committed dev
            // keystore so the APK stays installable and the social-login SHA-1
            // stays stable.
            signingConfig = if (hasReleaseKeystore) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }

    applicationVariants.all {
        outputs.all {
            val output = this as BaseVariantOutputImpl
            output.outputFileName = "novel-hub.apk"
        }
    }
}

flutter {
    source = "../.."
}
