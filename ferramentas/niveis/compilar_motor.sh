#!/usr/bin/env bash
# compilar_motor.sh <código do Stockfish> <pasta com a rede>: compila o motor do
# app para este computador e deixa em <pasta>/motor (C02b1). A rede entra no
# programa pelo INCBIN, que a procura na pasta onde o g++ roda.
set -euo pipefail

fonte="$(cd "$1" && pwd)"
aqui="$(cd "$(dirname "$0")" && pwd)"
cd "$2"
mkdir objetos

# As opções da bancada de 28/12/2026; o resultado da busca não depende delas, só
# a velocidade.
opcoes=(-std=c++17 -O3 -DNDEBUG -DUSE_PTHREADS -DIS_64BIT -DUSE_POPCNT
  -DUSE_AVX2 -DUSE_SSE41 -DUSE_SSSE3 -DUSE_SSE2 -mavx2 -mbmi -mpopcnt -msse4.1
  -fno-exceptions -funroll-loops "-I$fonte")

# Como o CMakeLists.txt do pacote: tudo menos universal/. O main.cpp dá lugar ao
# nosso entrada.cpp.
mapfile -d '' -t arquivos < <(find "$fonte" -name '*.cpp' \
  ! -path "$fonte/universal/*" ! -path "$fonte/main.cpp" -print0 | sort -z)
arquivos+=("$aqui/motor/entrada.cpp")

compilar() {
  local destino
  destino="objetos/$(basename "$1" .cpp)-$(cksum <<<"$1" | cut -d ' ' -f 1).o"
  shift
  g++ "$@" -o "$destino"
}
export -f compilar
# shellcheck disable=SC2016
printf '%s\0' "${arquivos[@]}" |
  xargs -0 -P "$(nproc)" -I '{}' bash -c 'compilar "$1" "${@:2}" -c "$1"' _ '{}' "${opcoes[@]}"
g++ objetos/*.o -o motor -lpthread
echo "Motor compilado: ${#arquivos[@]} arquivos."
