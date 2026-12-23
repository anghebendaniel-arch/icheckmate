# P05: colar FEN ou PGN no Tabuleiro livre

23/12/2026. Mockup: docs/mockups/P05.md.

## O que foi feito
- "Colar" no Tabuleiro livre e a janela "Colar FEN ou PGN", já com o texto da área de transferência (`janela_de_colar.dart`).
- `lerTextoColado` (`texto_colado.dart`) lê um FEN ou a linha principal do 1º jogo de um PGN.
- `LinhaJogada` começa em qualquer posição (`LinhaJogada.de`) e dá as fichas numeradas.
- `conferirTextoDosLances` ganhou 2 parâmetros opcionais; a importação não muda.
- "Posição colada" e a ação `lerAreaDeTransferencia` no Diagnóstico.

## Decisões
- O dartchess não para no 2º jogo: a conferência diz onde o 1º acaba (num "[" fora de comentário ou num lance depois do resultado) e só esse pedaço vai a ele.
- Os cabeçalhos saem antes da conferência: numa linha só, os lances depois deles são conferidos.
- Chess960 é recusado: o roque na forma e1g1 se confunde com um lance de rei.
- Número sem ponto ("10 dicas") não conta como número de lance: "Não deu para ler".
- Link com 7 barras não é FEN: fileira só tem letras, números e "~".
- Teclado: os 2 Scaffolds não encolhem com o Tabuleiro livre aberto.
- Trocar de aba durante a leitura: a janela não abre.

## Banco
Não muda (versão 3).

## Casos de teste
- CT-062 · emulador · Colar com um PGN copiado · botão à direita do título; texto e "Veio da área de transferência" (40, 41)
- CT-063 · emulador · Abrir um PGN com variante · fim da linha principal, fichas, aviso das variantes (42)
- CT-064 · emulador · Abrir um FEN de pretas e jogar · pretas embaixo; "Posição colada"; "40… Kd4"; ⏮ volta à posição colada (44)
- CT-065 · emulador · Digitar lance ilegal e Abrir · janela aberta com "Lance 3. Bb4: lance ilegal ou que não se entende." (43)
- CT-066 · ambos · Colar uma linha, ir a Meus treinos e voltar · linha, posição e lado continuam
- CT-067 · celular · Editor do Lichess, "From image" com um print; copiar o FEN; Colar · a posição do print abre
- CT-068 · celular · Colar com a área de transferência vazia e com texto de outro app · vazia: campo vazio, sem ajuda; com texto: campo preenchido e o aviso do Android
No emulador: botão "Colar", janela com o texto copiado, linha aberta com o aviso, erro no escuro e FEN com as pretas embaixo; 02, 03, 04, 19 e 20 passam a mostrar o botão.

## O que os testes não cobrem
- Área de transferência e teclado do Android: só nos cenários e no celular. Os cenários foram ensaiados na sessão com a área de transferência trocada.

## Política e loja
Nada muda: a área de transferência só é lida no toque em "Colar"; nada sai do aparelho.

## Post-mortem
- Custou mais: ler o código e os docs antes do plano.
- O teste do teclado foi visto falhar sem cada um dos 2 desligamentos.
- Evitaria: ler `docs/` inteiro de uma vez; as linhas são muito compridas.
