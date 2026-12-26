# T07: Revisão do dia (repetição espaçada)

## O que foi feito
Cada lance respondido ganha um prazo de volta (1, 3, 7, 14, 30, 60 e 120 dias), refeito das respostas a cada leitura. Faixa em Meus treinos que soma os repertórios e abre a revisão direto; 1ª opção da folha, no lugar de "A rever"; linha no cartão; no fim, quando os lances voltam e o próximo repertório; "?" com a explicação.

## Decisões
- Certo antes do dia: a volta não passa do dia da resposta + o degrau. Sem isso, um acerto com o relógio adiantado prenderia o lance longe.
- O cartão guarda os prazos por degrau e dia, não o número pronto: a virada do dia só refaz a conta.
- "Próximo" usa `pushReplacement`, que termina o Future da rota trocada; um Completer passa de tela em tela, e quem abriu a 1ª revisão só segue no fim da última.
- "Próximo" que falha ou sem lance a pedir solta a trava, e o fim segue utilizável.
- Diferença do prompt: a revisão das "Defesas contra e4" começa em "1. e4", não em "3. d4". O c6 também está na revisão, e o app pergunta na 1ª posição com lance a pedir (regra da T08). Os cenários e a captura 61 seguem o app.

## Banco
O esquema não muda (versão 4); `TipoDeTreino` ganha `revisaoDoDia`, no fim. Depois da 1ª revisão gravada, um APK anterior abre o banco, mas falha em "Treinos anteriores" e no gráfico do fim: não conhece o tipo.

## Casos de teste
- CT-132 · emulador · Meus treinos com 2 repertórios treinados · a faixa soma os dois, e cada cartão mostra a sua parte
- CT-133 · emulador · "?" da faixa · a explicação, com os 7 degraus e as fontes
- CT-134 · emulador · "Treinar" da faixa, com 1 erro · pede os 8 lances; o fim diz quando cada um volta
- CT-135 · emulador · "Repetir o lance" e "Próximo" · abre o outro repertório; no fim, "Revisão em dia"
- CT-136 · emulador · tudo em dia, tema escuro · a faixa e o cartão dizem quando os lances voltam; a opção da folha fica apagada
- CT-137 · emulador · folha e "Treinos anteriores" · os dois grupos somam o total, e o tipo é "Revisão do dia"
- CT-138 · celular · treinar 20 "Novos" do "Índia do Rei Supi" e abrir o app no dia seguinte · a faixa mostra os acertados e os errados, sem demora para abrir
- No emulador: capturas 87 a 91 novas; 45, 55, 56, 60, 61 (agora 61-revisao) e 62 mudadas.

## O que os testes não cobrem
A virada do dia no celular e o tempo com o repertório real. O horário de verão só é provado num fuso que o tenha (rodado aqui com TZ=America/New_York; o Actions roda em UTC).

## Post-mortem
- Custou mais: os testes de tela do fim, com espera errada, e o compilador desta sessão, que estoura a memória com cenarios_do_treino.dart fora do emulador (também na versão anterior).
- Evitaria: conferir a ordem das perguntas no app antes de escrever o cenário.
- Ajudou: rodar os cenários aqui antes do envio.
