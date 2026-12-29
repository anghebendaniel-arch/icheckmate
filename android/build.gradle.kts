allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)

    // Stockfish otimizado em todo tipo de compilação: o motivo está no arquivo
    // .cmake. "multistockfish_light_library" é o nome no project() do
    // CMakeLists.txt do pacote. Tem de vir antes do evaluationDependsOn abaixo.
    if (name == "multistockfish_light") {
        pluginManager.withPlugin("com.android.library") {
            extensions.configure<com.android.build.api.dsl.LibraryExtension> {
                defaultConfig.externalNativeBuild.cmake.arguments +=
                    "-DCMAKE_PROJECT_multistockfish_light_library_INCLUDE=" +
                        rootProject.file("stockfish_otimizado.cmake").absolutePath
            }
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
