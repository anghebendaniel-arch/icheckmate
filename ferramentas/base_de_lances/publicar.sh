#!/usr/bin/env bash
# publicar.sh <pasta> <repositório git> <mensagem>: põe os arquivos da pasta no
# branch base-de-lances, num único commit que troca o anterior (como o branch
# capturas). O GitHub recusa arquivo de 100 MB: acima de 95 MB, a base completa
# fica de fora (o relatório já avisa).
set -euo pipefail

origem="$1" repositorio="$2" mensagem="$3"
nova="$(mktemp -d)"
cp "$origem"/{base_de_lances.bin,relatorio.md,ORIGEM.md} "$nova/"
if [ "$(stat --format=%s "$origem/base_completa.bin")" -gt 95000000 ]; then
  echo "::warning::A base completa passou de 95 MB e não foi publicada."
else
  cp "$origem/base_completa.bin" "$nova/"
fi
cd "$nova"
git init -q -b base-de-lances
git add -A
git -c user.name='github-actions[bot]' \
  -c user.email='41898282+github-actions[bot]@users.noreply.github.com' \
  commit -q -m "$mensagem"
git push --force -q "$repositorio" base-de-lances
echo "Branch base-de-lances: $(ls | tr '\n' ' ')"
