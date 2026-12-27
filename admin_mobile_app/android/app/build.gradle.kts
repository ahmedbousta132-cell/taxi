plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "ch.swisstaxi.admin.taxi_admin_mobile"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "ch.swisstaxi.admin.taxi_admin_mobile"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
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

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

// Automatically export named release artifact: taxi-admin-v<versionName>.apk
afterEvaluate {
    tasks.named("assembleRelease").configure {
        doLast {
            val versionTag = "v${android.defaultConfig.versionName}"
            val artifactName = "taxi-admin-$versionTag.apk"
            val flutterApkDir = layout.buildDirectory.dir("../../build/app/outputs/flutter-apk").get().asFile
            val sourceApk = file("$flutterApkDir/app-release.apk")
            if (sourceApk.exists()) {
                sourceApk.copyTo(file("$flutterApkDir/$artifactName"), overwrite = true)
                val releasesDir = rootProject.file("../releases")
                releasesDir.mkdirs()
                sourceApk.copyTo(file("$releasesDir/$artifactName"), overwrite = true)
                println("Exported tagged artifact: $artifactName")
            }
        }
    }
}
