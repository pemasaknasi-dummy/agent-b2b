import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "id.travelbuddies.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion
    val buildNumber = System.getenv("BUILD_NUMBER") ?: flutter.versionCode

    defaultConfig {
        applicationId = "id.travelbuddies.app"
        minSdk = flutter.minSdkVersion
        targetSdk = 35
        versionCode = buildNumber.toString().toInt()
        versionName = flutter.versionName
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    signingConfigs {
        create("release") {
            val props = Properties()
            val file = rootProject.file("key.properties")
            if (file.exists()) {
                props.load(FileInputStream(file))
                keyAlias = props["keyAlias"] as String?
                keyPassword = props["keyPassword"] as String?
                storePassword = props["storePassword"] as String?
                storeFile = props["storeFile"]?.let { file(it as String) }
            }
        }
    }

    buildTypes {
        getByName("release") {
            isMinifyEnabled = true
            isShrinkResources = true

            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )

            ndk {
                debugSymbolLevel = "FULL"
            }
        }
    }
}

flutter {
    source = "../.."
}
