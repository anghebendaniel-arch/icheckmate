#!/usr/bin/env bash
# publicar.sh <pasta> <repositório git> <mensagem>: põe a tabela por rating, o
# relatório e a origem no branch niveis-por-rating, num único commit que troca o
# anterior. Copiado de ferramentas/base_de_lances/publicar.sh (R09a).
set -euo pipefail

origem="$1" repositorio="$2" mensagem="$3"
nova="$(mktemp -d)"
cp "$origem"/{niveis_por_rating.tsv,relatorio.md,ORIGEM.md} "$nova/"
cd "$nova"
git init -q -b niveis-por-rating
git add -A
git -c user.name='github-actions[bot]' \
  -c user.email='41898282+github-actions[bot]@users.noreply.github.com' \
  commit -q -m "$mensagem"
git push --force -q "$repositorio" niveis-por-rating
echo "Branch niveis-por-rating: $(ls | tr '\n' ' ')"
