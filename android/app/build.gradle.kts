// android/app/build.gradle.kts

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")   // Plugin de Firebase (KTS)
}

android {
    namespace = "com.example.infra_road_fl"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    defaultConfig {
        // ID único de la app Android
        applicationId = "com.example.infra_road_fl"

        // 👇 Importante para Firebase (mínimo 23)
        minSdk = flutter.minSdkVersion

        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Para que `flutter run --release` funcione sin clave propia
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    // Opciones de compilación Java
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    // Opciones de compilación Kotlin
    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }
}

// Configuración del plugin de Flutter
flutter {
    source = "../.."
}

