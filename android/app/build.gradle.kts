import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Load release signing credentials from the local, untracked android/key.properties file.
val keyPropertiesFile = rootProject.file("key.properties")
val keyProperties = Properties()
val hasReleaseSigning = keyPropertiesFile.exists()

if (hasReleaseSigning) {
    FileInputStream(keyPropertiesFile).use { keyProperties.load(it) }
} else {
    // Keep the fallback visible so an unsigned release build is not mistaken
    // for a production-ready build.
    logger.warn(
        "WARNING: android/key.properties not found -- release builds will " +
            "fall back to DEBUG signing. This build is NOT suitable for " +
            "Google Play or real distribution."
    )
}

android {
    namespace = "com.coinpath.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.coinpath.app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Use the configured release keystore; otherwise use debug signing
            // for local release builds only.
            signingConfig = if (hasReleaseSigning) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }

            // Shrink + obfuscate the release build.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )

            // Upload full native debug symbols (e.g. SQLite) so Play Console can
            // symbolicate NDK crashes instead of showing raw addresses.
            ndk {
                debugSymbolLevel = "FULL"
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    testImplementation("junit:junit:4.13.2")
}

flutter {
    source = "../.."
}

gradle.taskGraph.whenReady {
    if (System.getenv("CI") == "true" && !hasReleaseSigning) {
        val buildsRelease = allTasks.any {
            it.name.contains("Release") &&
                (it.name.startsWith("assemble") ||
                    it.name.startsWith("bundle") ||
                    it.name.startsWith("package"))
        }
        if (buildsRelease) {
            throw GradleException(
                "Release builds on CI require android/key.properties",
            )
        }
    }
}