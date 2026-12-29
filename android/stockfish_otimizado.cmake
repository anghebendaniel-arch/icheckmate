# Stockfish sempre otimizado (TEC-08), também no APK de teste e no emulador.
# O tipo profile do Flutter nasce de initWith(debug), e o Gradle pede Debug ao
# CMake: o CMakeLists.txt do multistockfish_light sairia sem -O3 nem -DNDEBUG,
# e a análise ficaria muitas vezes mais lenta. O CMake inclui este arquivo logo
# depois do project() do pacote, antes de ele olhar o tipo. Quem o liga é o
# android/build.gradle.kts; quem confere o APK é o ferramentas/apk/conferir.sh.
set(CMAKE_BUILD_TYPE Release)
