#!/usr/bin/env bash
# Faz a tabela por rating (C02b1), na raiz do projeto, depois do flutter pub
# get. Usado pelo .github/workflows/niveis-por-rating.yml; em outra máquina,
# precisa de curl, zstd, g++, um processador com AVX2 e Flutter:
#
#   MES=2026-11 PARTIDAS_LIDAS=300000 PARTIDAS_POR_CELULA=20 \
#     bash ferramentas/niveis/rodar.sh <pasta de trabalho, ainda sem existir>
#
# Deixa em <pasta>/publicar: niveis_por_rating.tsv, relatorio.md e ORIGEM.md.
# Qualquer falha para tudo, sem criar publicar/.
#
# falhar, baixar, baixar_arquivo e leitura_valeu vieram de
# ferramentas/base_de_lances/rodar.sh (R09a).
set -euo pipefail

pasta="${1:?diga a pasta de trabalho}"
aqui="$(cd "$(dirname "$0")" && pwd)"
# Trocados só no ensaio, por um servidor local.
lichess="${LICHESS:-https://database.lichess.org}"
site_da_rede="${SITE_DA_REDE:-}"
# O job tem 350 min: 60 de leitura e 230 de análise deixam 60 para o resto.
minutos_de_leitura=60
minutos_de_analise=230

bash "$aqui/conferir_entradas.sh"

falhar() {
  echo "::error::$1"
  exit 1
}

ferramenta() {
  dart run ferramentas/niveis/gerar.dart "$@"
}

# Rede parada (menos de 10 kB/s por 60 s) conta como falha, para não prender o
# job.
baixar=(curl --fail --silent --show-error --location --connect-timeout 30
  --speed-limit 10000 --speed-time 60)

# baixar_arquivo <endereço> <destino> [conferência...]: até 5 tentativas; a
# conferência roda com o destino no fim.
baixar_arquivo() {
  local endereco="$1" destino="$2" tentativa
  shift 2
  for tentativa in 1 2 3 4 5; do
    if "${baixar[@]}" --output "$destino" "$endereco" &&
      { [ "$#" -eq 0 ] || "$@" "$destino"; }; then
      return 0
    fi
    echo "Tentativa $tentativa falhou: $endereco"
    if [ "$tentativa" -lt 5 ]; then sleep "${ESPERA:-20}"; fi
  done
  falhar "Não consegui baixar $endereco"
}

rede_certa() {
  echo "$sha256_da_rede  $1" | sha256sum --check --quiet
}

# leitura_valeu <curl> <zstd> <ferramenta> <parada>: quando a ferramenta para
# pela cota ou pelo tempo, o curl e o zstd perdem o cano e saem com um código
# qualquer (depende de como o SIGPIPE está). No fim do arquivo, os três têm de
# ter dado certo: download cortado não passa por arquivo inteiro.
leitura_valeu() {
  [ "$3" -eq 0 ] || return 1
  case "$4" in
    cota | tempo) return 0 ;;
    fim) [ "$1" -eq 0 ] && [ "$2" -eq 0 ] ;;
    *) return 1 ;;
  esac
}

# Pasta nova: nada de uma execução anterior pode entrar nesta.
[ ! -e "$pasta" ] || falhar "A pasta de trabalho já existe: $pasta"
mkdir -p "$pasta/motor"

echo "== Partidas de $MES: o arquivo existe?"
partidas="$lichess/standard/lichess_db_standard_rated_$MES.pgn.zst"
"${baixar[@]}" --head --output /dev/null --retry 5 --retry-all-errors "$partidas" ||
  falhar "O arquivo do mês não existe ou não respondeu: $partidas"

echo "== Motor do app"
ferramenta pacote >"$pasta/pacote.txt"
{
  read -r fonte
  read -r versao
  read -r endereco_da_rede
  read -r rede
  read -r sha256_da_rede
} <"$pasta/pacote.txt"
echo "multistockfish_light $versao, rede $rede"
if [ -n "$site_da_rede" ]; then endereco_da_rede="$site_da_rede/$rede"; fi
baixar_arquivo "$endereco_da_rede" "$pasta/motor/$rede" rede_certa
inicio=$SECONDS
bash "$aqui/compilar_motor.sh" "$fonte" "$pasta/motor"
compilacao=$((SECONDS - inicio))
# Antes de meia hora de leitura; a análise prova de novo cada processo.
ferramenta provar --motor="$pasta/motor/motor"

echo "== Sorteio, em fluxo"
# Sem --retry: o curl recomeçaria do início no meio do cano.
set +e
"${baixar[@]}" "$partidas" |
  zstd --decompress --stdout --quiet |
  ferramenta sortear --saida="$pasta" --cota="$PARTIDAS_LIDAS" \
    --por-celula="$PARTIDAS_POR_CELULA" --minutos="$minutos_de_leitura"
codigos=("${PIPESTATUS[@]}")
set -e
parada=nenhuma
if [ -f "$pasta/sorteio.parada" ]; then parada="$(cat "$pasta/sorteio.parada")"; fi
echo "Códigos (curl, zstd, ferramenta): ${codigos[*]}; parada: $parada"
leitura_valeu "${codigos[@]}" "$parada" ||
  falhar "A leitura das partidas não terminou bem (códigos ${codigos[*]}; parada: $parada)."

echo "== Análise"
ferramenta avaliar --pasta="$pasta" --motor="$pasta/motor/motor" \
  --minutos="$minutos_de_analise"

echo "== Tabela e relatório"
ferramenta escrever --pasta="$pasta" --mes="$MES" --rede="$rede" \
  --por-celula="$PARTIDAS_POR_CELULA" --compilacao="$compilacao"

{
  cat "$aqui/ORIGEM.md"
  echo
  echo "## Esta execução"
  echo
  echo "- Partidas: $partidas, lidas até a parada \"$parada\"."
  echo "- Entradas: mes $MES, partidas_lidas $PARTIDAS_LIDAS, partidas_por_celula $PARTIDAS_POR_CELULA."
  echo "- Motor: multistockfish_light $versao."
  echo "- Rede: $rede, SHA-256 \`$sha256_da_rede\`."
  echo "- Ferramenta: commit $(git rev-parse HEAD)."
  echo "- Feita em $(date -u '+%d/%m/%Y %H:%M') UTC."
  echo "- SHA-256 da tabela: \`$(sha256sum "$pasta/niveis_por_rating.tsv" | cut -d ' ' -f 1)\`."
} >"$pasta/ORIGEM.md"
mkdir "$pasta/publicar"
mv "$pasta"/{niveis_por_rating.tsv,relatorio.md,ORIGEM.md} "$pasta/publicar/"
ls -l "$pasta/publicar"
