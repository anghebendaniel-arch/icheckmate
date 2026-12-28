#!/usr/bin/env bash
# Confere MES, PARTIDAS_LIDAS e PARTIDAS_POR_CELULA (variáveis de ambiente)
# antes de baixar qualquer coisa. Falha dizendo todas as que estão erradas.
# Copiado de ferramentas/base_de_lances/conferir_entradas.sh (R09a).
set -euo pipefail

falhou=0
errar() {
  echo "::error::$1"
  falhou=1
}

# Inteiro de $3 a $4, só com algarismos e sem zero na frente (o tamanho é
# limitado antes da conta, para um número enorme não dar a volta).
conferir_numero() {
  if ! [[ "$2" =~ ^[1-9][0-9]{0,8}$ ]] || (($2 < $3 || $2 > $4)); then
    errar "$1 tem de ser um número de $3 a $4, só com algarismos. Veio: '$2'"
  fi
}

mes="${MES:-}"
if ! [[ "$mes" =~ ^20[2-9][0-9]-(0[1-9]|1[0-2])$ ]]; then
  errar "mes tem de ser AAAA-MM, de 2020-01 em diante. Veio: '$mes'"
fi
conferir_numero partidas_lidas "${PARTIDAS_LIDAS:-}" 10000 20000000
conferir_numero partidas_por_celula "${PARTIDAS_POR_CELULA:-}" 10 5000
exit "$falhou"
