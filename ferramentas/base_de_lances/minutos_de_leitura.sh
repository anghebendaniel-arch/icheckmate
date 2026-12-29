#!/usr/bin/env bash
# minutos_de_leitura.sh <início do job> <agora>, em segundos: diz por quantos
# minutos as partidas comuns podem ser lidas. Até 300, ou até faltarem 20 para o
# limite do job (o timeout-minutes do base-de-lances.yml; um teste confere os
# dois), o que vier antes: os 20 são da montagem e da publicação. Falha se não
# sobra nenhum.
set -euo pipefail

limite_do_job=350
maximo_de_leitura=300
para_o_resto=20

passados=$((($2 - $1 + 59) / 60)) # para cima
restam=$((limite_do_job - para_o_resto - passados))
minutos=$((restam < maximo_de_leitura ? restam : maximo_de_leitura))
if ((minutos < 1)); then exit 1; fi
echo "$minutos"
