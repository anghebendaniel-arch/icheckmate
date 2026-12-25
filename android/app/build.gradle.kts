plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "app.icheckmate"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "app.icheckmate"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        // Aqui a opção está ligada em android/gradle.properties: o versionCode é o do pubspec.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Nome na tela inicial do Android (AndroidManifest.xml, ${nomeDoApp}).
        manifestPlaceholders["nomeDoApp"] = "iCheckmate"
    }

    // Chave de teste fixa, versionada de propósito (CLAUDE.md, regra 8): o APK
    // de teste de cada envio instala por cima do anterior sem perder dados.
    // Nunca publicar na loja com ela (o workflow da loja vem na TEC-04).
    signingConfigs {
        getByName("debug") {
            storeFile = file("debug.keystore")
            storePassword = "android"
            keyAlias = "androiddebugkey"
            keyPassword = "android"
        }
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
        // APK de teste "iCheckmate teste" (app.icheckmate.teste): instala ao
        // lado do app da loja. O tipo profile é criado pelo plugin do Flutter
        // (initWith(debug)); aqui só ganha o sufixo, o nome e a chave fixa.
        getByName("profile") {
            applicationIdSuffix = ".teste"
            manifestPlaceholders["nomeDoApp"] = "iCheckmate teste"
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    // O app só abre o sabor light do Stockfish (lib/app/processo_do_stockfish.dart).
    // Os outros dois compilam com o multistockfish, mas ficam fora do APK em
    // todos os tipos de build (no debug também, para o emulador provar).
    packaging {
        jniLibs {
            excludes += setOf("**/libmultistockfish_chess.so", "**/libmultistockfish_variant.so")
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

// O chessground traz 41 conjuntos de peças e os tabuleiros de imagem; o app usa
// só o conjunto padrão e o tabuleiro de cor lisa. O resto sai aqui, depois da
// cópia dos assets: a tarefa do Flutter não é uma Copy (não aceita exclude), e o
// androidResources.ignoreAssetsPattern não a alcança. O test/guarda_do_apk_test.dart
// confere que este é o conjunto que o app desenha.
val pecasDoApp = "cburnett"
tasks.matching { it.name.startsWith("copyFlutterAssets") }.configureEach {
    val pecas = pecasDoApp
    inputs.property("pecasDoApp", pecas)
    doLast {
        val pacote = outputs.files.singleFile
            .resolve("flutter_assets/packages/chessground/assets")
        val conjuntos = pacote.resolve("piece_sets")
        check(conjuntos.resolve(pecas).isDirectory) {
            "O chessground não tem mais as peças $pecas em $conjuntos."
        }
        conjuntos.listFiles().orEmpty()
            .filter { it.name != pecas }
            .forEach { it.deleteRecursively() }
        pacote.resolve("boards").deleteRecursively()
    }
}
