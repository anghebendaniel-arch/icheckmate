#!/usr/bin/env bash
# Confere um APK de teste antes de publicar (passo "Medir o APK" do
# .github/workflows/android.yml).
# Uso: bash ferramentas/apk/conferir.sh <caminho do APK> <processador>
#   processador: arm64-v8a (celular) ou x86_64 (emulador)
# Escreve o tamanho e as bibliotecas nativas no resumo da execução (na tela,
# fora do Actions), mostra todos os problemas e sai com 1 se houver algum.
set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "::error::Uso: conferir.sh <caminho do APK> <processador>"
  exit 1
fi
apk=$1
processador=$2
raiz=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
nome=$(basename "$apk")

pacote_certo=app.icheckmate.teste
limite_do_celular=50000000
bibliotecas=(libapp.so libflutter.so libsqlite3.so libmultistockfish_light.so)
do_chessground=assets/flutter_assets/packages/chessground/assets
conjunto=cburnett

falhas=0
falha() {
  echo "::error::$nome: $1"
  falhas=$((falhas + 1))
}

if [ ! -f "$apk" ]; then
  falha "o APK não existe em $apk."
  exit 1
fi

# As listas ficam em arquivos: com pipefail, "unzip | grep -q" falha à toa
# quando o grep para de ler antes do fim.
pasta=$(mktemp -d)
trap 'rm -rf "$pasta"' EXIT
if ! unzip -l "$apk" > "$pasta/unzip.txt"; then
  falha "não é um APK que dê para abrir (o unzip falhou)."
  exit 1
fi
# "<bytes> <caminho>" de cada arquivo, sem cabeçalho, total nem pastas.
awk '$1 ~ /^[0-9]+$/ && $3 ~ /^[0-9]+:[0-9]+$/ && $4 !~ /\/$/ { print $1, $4 }' \
  "$pasta/unzip.txt" > "$pasta/tamanhos.txt"
cut -d' ' -f2 "$pasta/tamanhos.txt" > "$pasta/arquivos.txt"

tem() { grep -qxF -- "$1" "$pasta/arquivos.txt"; }
# Os arquivos (1º argumento: o que procurar; 2º, opcional: o que descontar),
# numa linha só.
achar() {
  awk -v quero="$1" -v menos="${2:-}" \
    '$0 ~ quero && (menos == "" || $0 !~ menos) { printf "%s%s", s, $0; s = " " }' \
    "$pasta/arquivos.txt"
}

bytes=$(stat -c %s "$apk")
mb=$(awk -v b="$bytes" 'BEGIN { printf "%.1f", b / 1000000 }')
{
  echo "## $nome ($processador)"
  echo
  echo "APK: ${mb/./,} MB ($bytes bytes)"
  echo
  echo "| Biblioteca nativa | Tamanho (bytes) |"
  echo "|---|---|"
  awk '$2 ~ /^lib\/.*\.so$/ { print "| " $2 " | " $1 " |" }' "$pasta/tamanhos.txt"
  echo
} >> "${GITHUB_STEP_SUMMARY:-/dev/stdout}"

# Bibliotecas nativas.
outras=$(achar '^lib/' "^lib/$processador/")
if [ -n "$outras" ]; then
  falha "há biblioteca de outro processador que não o $processador: $outras"
fi
for biblioteca in "${bibliotecas[@]}"; do
  if ! tem "lib/$processador/$biblioteca"; then
    falha "falta a biblioteca lib/$processador/$biblioteca."
  fi
done
sabores=$(achar '/libmultistockfish_(chess|variant)[.]so$')
if [ -n "$sabores" ]; then
  falha "há sabor do Stockfish que o app não usa: $sabores"
fi
# Só os asserts deixam na biblioteca o caminho dos fontes do Stockfish; com
# -DNDEBUG (android/stockfish_otimizado.cmake) ele não aparece.
stockfish=lib/$processador/libmultistockfish_light.so
if tem "$stockfish"; then
  if ! unzip -p "$apk" "$stockfish" > "$pasta/stockfish.so"; then
    falha "não consegui tirar $stockfish do APK."
  elif grep -qaF 'StockfishLight/src/' "$pasta/stockfish.so"; then
    falha "o Stockfish foi compilado sem otimização (modo Debug): a análise fica muitas vezes mais lenta."
  fi
fi

# Peças: 12 em 4 densidades, só do conjunto que o app usa; nenhum tabuleiro.
pecas=0
for densidade in "" 2.0x/ 3.0x/ 4.0x/; do
  for peca in {b,w}{B,K,N,P,Q,R}; do
    if tem "$do_chessground/piece_sets/$conjunto/$densidade$peca.webp"; then
      pecas=$((pecas + 1))
    fi
  done
done
if [ "$pecas" -ne 48 ]; then
  falha "há $pecas das 48 imagens de peças do conjunto $conjunto."
fi
conjuntos=$(awk -v base="$do_chessground/piece_sets/" -v usado="$conjunto" '
  index($0, base) == 1 {
    split(substr($0, length(base) + 1), partes, "/")
    if (partes[1] != usado && !(partes[1] in visto)) {
      visto[partes[1]]; printf "%s%s", s, partes[1]; s = " "
    }
  }' "$pasta/arquivos.txt")
if [ -n "$conjuntos" ]; then
  falha "há conjunto de peças que o app não usa: $conjuntos"
fi
if [ -n "$(achar "^$do_chessground/boards/")" ]; then
  falha "há tabuleiros do chessground (pasta boards), que o app não usa."
fi

# Pacote e versionCode: diferentes, o APK não instalaria por cima do anterior.
aapt2=
if [ -n "${ANDROID_HOME:-}" ]; then
  aapt2=$(find "$ANDROID_HOME/build-tools" -mindepth 2 -maxdepth 2 -name aapt2 2>/dev/null \
    | sort -V | tail -n 1 || true)
fi
if [ -z "$aapt2" ]; then
  falha "não achei o aapt2 em \$ANDROID_HOME/build-tools para ler o pacote e o versionCode."
elif ! "$aapt2" dump badging "$apk" > "$pasta/badging.txt"; then
  falha "o aapt2 não conseguiu ler o APK."
else
  pacote=$(sed -n "s/^package: name='\([^']*\)'.*/\1/p" "$pasta/badging.txt")
  codigo=$(sed -n "s/^package: .* versionCode='\([^']*\)'.*/\1/p" "$pasta/badging.txt")
  esperado=$(sed -n 's/^version:[^+]*+\([0-9][0-9]*\).*/\1/p' "$raiz/pubspec.yaml")
  if [ "$pacote" != "$pacote_certo" ]; then
    falha "o pacote é \"$pacote\", e não $pacote_certo."
  fi
  if [ -z "$esperado" ]; then
    falha "não achei o número depois do \"+\" na versão do pubspec.yaml."
  elif [ "$codigo" != "$esperado" ]; then
    falha "o versionCode é \"$codigo\", e o do pubspec.yaml é $esperado."
  fi
fi

if [ "$processador" = arm64-v8a ] && [ "$bytes" -gt "$limite_do_celular" ]; then
  echo "::warning::$nome: o APK do celular tem ${mb/./,} MB e passou de 50 MB."
fi

if [ "$falhas" -gt 0 ]; then
  exit 1
fi
echo "$nome: conferido ($processador, ${mb/./,} MB)."
