# E01 + E02 + E05 · Stockfish no Tabuleiro livre e no estudo

## O que foi feito
- **E01**: ícone que liga o motor nas duas telas (escolha guardada) e barra de avaliação à esquerda do tabuleiro.
- **E02**: bloco "STOCKFISH" com os melhores lances, a continuação e a seta azul; tocar joga; no estudo, ✓ e +.
- **E05**: seção "Stockfish" em Configurações, com tempo e linhas.
- Falhas na área nova "Stockfish" do Diagnóstico, com "Tentar de novo".

## Decisões
- Um processo por vez, com uma pilha de pedidos: vale o da tela da frente, e a busca nova só começa depois do "bestmove" da anterior.
- Abertura que falha com ida ao segundo plano no meio: mais uma tentativa na volta, sem mostrar a falha. Cálculo sem nenhuma linha: falha.
- Só a contagem de peças é conferida antes de mandar: o resto o dartchess já recusa.
- O espaço das linhas fica reservado também na falha: nada pula ao tentar de novo.
- O ✓ das opções cabe em 360 × 640 com a fonte a 1,3 e ficou.
- FEN com contador enorme: o teste usa "200 9999", o maior que o dartchess aceita.

## Banco
Não muda (versão 4).

## Casos de teste
- CT-105 · emulador · Tabuleiro livre, ligar o motor · barra, 3 linhas com a continuação e a seta azul do melhor
- CT-106 · emulador · estudo da Italiana em 3… Bc5 com o motor · ✓ em d3 e c3, + em O-O, seta azul em d3
- CT-107 · emulador · tocar na linha com + e em DESFAZER · o lance entra no repertório e depois sai
- CT-108 · emulador · Configurações, 5 linhas, voltar ao Tabuleiro livre · 5 linhas
- CT-109 · emulador · motor que falha e "Tentar de novo" · a mensagem; depois, as linhas
- CT-110 · emulador · motor de verdade com 5 s · linhas, fim do cálculo e nenhum erro
- CT-111 · celular · num repertório de verdade, andar depressa por 10 posições com o motor ligado e parar numa por 15 s · o tabuleiro não trava, os números são da posição na tela; anotar a profundidade a que chegou
- CT-112 · celular · com o motor calculando, ir para outro app e voltar; bloquear e desbloquear a tela · volta a calcular, sem erro no Diagnóstico
No emulador: capturas 10, 22, 23 e 70 a 73, comparadas com o mockup.

## O que os testes não cobrem
- O Android: os cenários rodaram só no computador da sessão, com o motor compilado para Linux e a captura simulada.
- Bateria, calor e a profundidade no celular (CT-111).

## Post-mortem
- Custou mais: o serviço (prazos, segundo plano e troca rápida de posição) e os testes dele no relógio falso.
- Rodar os cenários no computador achou uma corrida e um texto errado antes do Actions.
- Evitaria: esperar futuro do serviço sem `pump` no teste, que trava até o limite.
