plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Google services runs last: it reads the Android plugin's variants and the
// app's google-services.json, so it cannot be declared in the plugins block.
//
// It is applied only when this build actually has a config. A build the
// platform sends no config for (its Firebase project was full, or the app is
// not registered yet) must still produce an APK: without the plugin it simply
// has no push notifications, instead of failing the whole build at
// :app:processReleaseGoogleServices with "No matching client found for
// package name".
val bannaGoogleServices = file("google-services.json")
if (bannaGoogleServices.exists()) {
    apply(plugin = "com.google.gms.google-services")
} else {
    logger.lifecycle(
        "banna: no google-services.json for this build, so push notifications are off"
    )
}

// The one place the app's package name lives. It must match the Android app
// registered in Firebase character for character, or no push token issues.
val bannaApplicationId =
    (project.findProperty("bannaApplicationId") as String?) ?: "com.banna.store"

android {
    namespace = "com.banna.store"
    compileSdk = flutter.compileSdkVersion
    // No ndkVersion on purpose. Nothing in a generated app compiles C or C++:
    // there are no native sources, no externalNativeBuild and no plugin that
    // ships one. Setting it made the Android Gradle Plugin install a ~700 MB
    // NDK on every cold build machine, and on 18 Dec 2026 that download came
    // back corrupt ("Error reading Zip content from a SeekableByteChannel"),
    // sdkmanager exited 1 and the whole build died before a line of app code
    // was compiled - a customer's store app failing for a toolchain it never
    // used. Put it back, pinned, only if a feature ever ships native code.

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = bannaApplicationId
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

    // The Firebase plugins ship lint tasks that break on the CI's toolchain
    // (a Java 21 method missing at lint time), and a release build runs them
    // as lintVital. The app's own checks are the analyzer and the test suite,
    // so the Android lint pass is off for release builds.
    lint {
        checkReleaseBuilds = false
        abortOnError = false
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
