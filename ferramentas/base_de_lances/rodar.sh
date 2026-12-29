#!/usr/bin/env bash
# Faz a base de lances (R09a), na raiz do projeto, depois do flutter pub get.
# Usado pelo .github/workflows/base-de-lances.yml; em outra máquina, precisa de
# curl, zstd e Flutter:
#
#   MES=2026-11 PARTIDAS_POR_FAIXA=20000 CORTE=50000 \
#     bash ferramentas/base_de_lances/rodar.sh <pasta de trabalho, ainda sem existir>
#
# Deixa em <pasta>/publicar: base_de_lances.bin, base_completa.bin,
# relatorio.md e ORIGEM.md. Qualquer falha para tudo, sem criar publicar/.
set -euo pipefail

pasta="${1:?diga a pasta de trabalho}"
aqui="$(cd "$(dirname "$0")" && pwd)"
# Trocados só no ensaio, por um servidor local.
lichess="${LICHESS:-https://database.lichess.org}"
scid="${SCID:-https://raw.githubusercontent.com/benini/scid/4a0d935680980ef135db089d7292bac18f76b1ca/scid.eco}"
scid_sha256=acd73837668a0791aa4d1b174fdfe8b19efa361ac2437b45735b397b0e20c4a7
# Quando o job começou, em segundos (sem isso, agora): daí sai quanto tempo há
# para a leitura.
inicio_do_job="${INICIO_DO_JOB:-$(date +%s)}"

bash "$aqui/conferir_entradas.sh"

falhar() {
  echo "::error::$1"
  exit 1
}

ferramenta() {
  dart run ferramentas/base_de_lances/gerar.dart "$@"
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

scid_certo() {
  echo "$scid_sha256  $1" | sha256sum --check --quiet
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
mkdir -p "$pasta/meses"

echo "== Listas de aberturas"
baixar_arquivo "$scid" "$pasta/scid.eco" scid_certo
ferramenta conferir-listas --scid="$pasta/scid.eco"

echo "== Partidas comuns de $MES: o arquivo existe?"
comuns="$lichess/standard/lichess_db_standard_rated_$MES.pgn.zst"
"${baixar[@]}" --head --output /dev/null --retry 5 --retry-all-errors "$comuns" ||
  falhar "O arquivo do mês não existe ou não respondeu: $comuns"

echo "== Transmissões, de 2020-01 a $MES"
meses=()
ano=2020
mes=1
while true; do
  este="$(printf '%d-%02d' "$ano" "$mes")"
  arquivo="$pasta/meses/$este.pgn.zst"
  baixar_arquivo "$lichess/broadcast/lichess_db_broadcast_$este.pgn.zst" \
    "$arquivo" zstd --test --quiet
  meses+=("$arquivo")
  if [ "$este" = "$MES" ]; then break; fi
  mes=$((mes + 1))
  if [ "$mes" -gt 12 ]; then
    mes=1
    ano=$((ano + 1))
  fi
done
echo "${#meses[@]} meses baixados."
# Uma linha em branco entre os meses, para a última partida de um não encostar
# na primeira do outro.
(
  set -e
  for arquivo in "${meses[@]}"; do
    zstd --decompress --stdout --quiet "$arquivo"
    printf '\n\n'
  done
) | ferramenta mestres --saida="$pasta"
# Os meses já lidos saem do disco (uns 790 MB).
rm -r "${pasta:?}/meses"

echo "== Partidas comuns, em fluxo"
minutos_de_leitura="$(bash "$aqui/minutos_de_leitura.sh" "$inicio_do_job" "$(date +%s)")" ||
  falhar "Não sobrou tempo para ler as partidas comuns: o começo demorou demais."
echo "Leitura de até $minutos_de_leitura min."
# Sem --retry: o curl recomeçaria do início no meio do cano.
set +e
"${baixar[@]}" "$comuns" |
  zstd --decompress --stdout --quiet |
  ferramenta comuns --saida="$pasta" --por-faixa="$PARTIDAS_POR_FAIXA" \
    --minutos="$minutos_de_leitura"
codigos=("${PIPESTATUS[@]}")
set -e
parada=nenhuma
if [ -f "$pasta/comuns.parada" ]; then parada="$(cat "$pasta/comuns.parada")"; fi
echo "Códigos (curl, zstd, ferramenta): ${codigos[*]}; parada: $parada"
leitura_valeu "${codigos[@]}" "$parada" ||
  falhar "A leitura das partidas comuns não terminou bem (códigos ${codigos[*]}; parada: $parada)."

echo "== Montagem"
ferramenta montar --pasta="$pasta" --scid="$pasta/scid.eco" --mes="$MES" \
  --por-faixa="$PARTIDAS_POR_FAIXA" --corte="$CORTE"

{
  cat "$aqui/ORIGEM.md"
  echo
  echo "## Esta execução"
  echo
  echo "- Partidas comuns: $MES, lidas por $(cat "$pasta/comuns.tempo") até a parada \"$parada\"; até $PARTIDAS_POR_FAIXA por faixa."
  echo "- Transmissões: 2020-01 a $MES (${#meses[@]} meses)."
  echo "- Corte da base do app: 1 em $CORTE; o da completa: 1 em 300000."
  echo "- Ferramenta: commit $(git rev-parse HEAD)."
  echo "- Feita em $(date -u '+%d/%m/%Y %H:%M') UTC."
  echo
  echo "SHA-256:"
  echo
  echo '```'
  (cd "$pasta" && sha256sum base_de_lances.bin base_completa.bin)
  echo '```'
} >"$pasta/ORIGEM.md"
mkdir "$pasta/publicar"
mv "$pasta"/{base_de_lances.bin,base_completa.bin,relatorio.md,ORIGEM.md} \
  "$pasta/publicar/"
ls -l "$pasta/publicar"
