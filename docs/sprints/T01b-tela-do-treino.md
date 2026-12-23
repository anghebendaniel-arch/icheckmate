# T01b + T02 + T03 + T04 + T12 + T14 + T15 · Tela do treino

## O que foi feito
- **T01b, T02:** "Treinar" no estudo abre a folha com "Repertório inteiro" e "Daqui para a frente"; treino em tela cheia, "Rever a linha", sair no meio e "Continuar".
- **T03:** 1x, 2x e 3x, guardadas em `preferencias.json` (`Preferencias`).
- **T04:** "Dica" marca a peça; "Ver resposta" mostra a seta.
- **T12:** "Linha N de M", certos, a rever e quantos faltam.
- **T14:** comentário depois de acertar, com "Seguir".
- **T15:** fim com porcentagem e 4 contadores, "Repetir os N" e "Lances para rever", que abre o estudo na pergunta.

## Decisões
- `ControleDoTreino` tem um Timer só; `_decidir` escolhe o próximo passo pela `vez`. As regras do motor não mudaram.
- Treino e fim são a mesma rota: "Continuar" e a repetição não empilham telas.
- A casa do ✗ vem do `uci` de `oQueAconteceAoJogar`: no roque, a casa final do rei.
- A repetição lembra o fim de onde saiu (`RodadaDoTreino.anterior`).
- O ✕ do fim não vale nos primeiros 300 ms: fica no lugar do ✕ do treino, e dois toques sairiam sem mostrar o fim.
- Sem altura, o tabuleiro do treino diminui.

## Banco
Não muda (versão 3).

## Casos de teste
- CT-069 · emulador · no estudo, » e "Treinar" · as 2 opções com linhas e lances; na posição inicial, "Daqui para a frente" apagada
- CT-070 · emulador · acertar e jogar um lance fora do repertório · a peça volta, ✗ na casa, mensagem em vermelho, ✓ 3 e ✗ 1
- CT-071 · emulador · "Dica" e "Ver resposta" · 1º toque marca a peça; o 2º mostra a seta; a pessoa ainda joga
- CT-072 · emulador · acertar um lance com comentário e terminar a linha · espera o "Seguir"; depois "Linha completa." e de onde sai a próxima
- CT-073 · emulador · terminar, ver a lista e tocar num lance · números certos; o estudo abre na posição e o voltar traz de volta
- CT-074 · emulador · sair no meio e "Continuar" · fim com o parcial; volta à mesma pergunta
- CT-075 · emulador · escolher 3x e abrir de novo · continua 3x
- CT-076 · celular · treinar o "Índia do Rei Supi" uns 5 minutos, em 1x, 2x e 3x · a folha abre sem demora, os lances não engasgam e o placar bate
No emulador: as capturas 45 a 54, comparadas pelo chat com o mockup.

## O que os testes não cobrem
- Fluidez e tempo da folha com um repertório real grande (CT-076).
- O símbolo do ✓ e do ✗ na fonte do Android: só nas capturas 47, 48 e 52.
- Os cenários foram ensaiados na sessão, sem o Android.

## Política e loja
Nada muda: o `preferencias.json` só tem a velocidade e entra no backup automático do Android, como o `diagnostico.json`. Ícones próprios, sem licença nova.

## Post-mortem
- O que custou mais: os testes de tela com o relógio do treino e os muitos modos de sair e voltar.
- O ensaio achou um erro no cenário 47 (`textoDe` não lia a chave posta no próprio `Text`) antes do Actions.
- Evitaria: o controle num arquivo só; passou de 400 linhas e foi dividido.
