#!/usr/bin/env bash
# Um motor de mentira que fala UCI (C02b1). A avaliação sai do texto do FEN, e
# por isso é sempre a mesma. $1 diz como ele se porta:
#   certo         responde tudo, com a prova do motor certa
#   prova-errada  a prova dá outros números
#   morre         sai com código 3 na 5ª busca
#   mudo          não responde à 5ª busca
# $2, se vier: arquivo onde ele escreve o que recebeu.
modo="$1" registro="${2:-/dev/null}"
prova='position fen r1bqkbnr/pp2pppp/2n5/2ppP3/3P4/5N2/PPP2PPP/RNBQKB1R b KQkq - 0 1'
buscas=0
posicao=''
while IFS= read -r linha; do
  printf '%s\n' "$linha" >>"$registro"
  case "$linha" in
    uci) printf 'id name Falso\nuciok\n' ;;
    isready) echo readyok ;;
    position*) posicao="$linha" ;;
    go*)
      buscas=$((buscas + 1))
      if [ "$posicao" = "$prova" ]; then
        nos=30027
        if [ "$modo" = prova-errada ]; then nos=30111; fi
        echo "info depth 9 multipv 1 score cp 61 nodes 25101 pv c8g4 b1d2"
        echo "info depth 10 multipv 1 score cp 51 upperbound nodes $nos pv c8g4"
        echo 'bestmove c8g4 ponder f1b5'
        continue
      fi
      if [ "$buscas" -ge 5 ]; then
        case "$modo" in
          morre) exit 3 ;;
          mudo) continue ;;
        esac
      fi
      fen="${posicao#position fen }"
      soma=0
      for ((i = 0; i < ${#fen}; i += 3)); do
        printf -v letra '%d' "'${fen:i:1}"
        soma=$(((soma * 31 + letra) % 9973))
      done
      # De -450 a +450, pelo lado de quem joga. A última linha é um limite, que
      # não vale.
      echo "info depth 9 multipv 1 score cp $((soma % 901 - 450)) nodes 29000 pv a1a2"
      echo 'info depth 10 multipv 1 score cp 9999 lowerbound nodes 30001 pv a1a2'
      echo 'bestmove a1a2'
      ;;
  esac
done
