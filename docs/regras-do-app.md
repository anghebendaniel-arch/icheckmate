# Regras do app

Uma linha por regra de comportamento do iCheckmate, agrupadas por assunto, com o ID da sprint que criou ou mudou a regra entre parênteses no fim. Quando uma sprint muda uma regra, muda a linha aqui no mesmo commit. Vale o que está aqui; resumo de sprint é histórico.

Formato de uma linha: `- O treino na velocidade 2x responde ao seu lance na metade do tempo da 1x (T03)`.

## Contradições e dúvidas
Quando duas regras se contradizem, a dúvida entra aqui e vai para "Decisões em aberto" do docs/ESTADO.md até o Daniel decidir.

## Tela inicial e nome da abertura
- O app abre com o tabuleiro na posição inicial, brancas embaixo, e o texto "Posição inicial" abaixo dele (TEC-02).
- O tabuleiro aceita lances legais dos dois lados, tocando a peça e a casa ou arrastando; promoção com a peça que a pessoa escolher (TEC-02).
- A cada lance, o texto mostra "<ECO> <nome>" da última posição da linha que está na base do Lichess (busca pela posição, então vale por transposição); se a linha sair da base, continua o último nome achado; antes do 1º nome, "Posição inicial" (TEC-02).
- Enquanto a base carrega, o texto fica "Posição inicial" e o tabuleiro já aceita lances; ao terminar, o nome é calculado para a linha já jogada (TEC-02).
- Xeque-mate, afogamento ou material insuficiente: o tabuleiro para de aceitar lances e o texto continua com o último nome (TEC-02).
- "Recomeçar" volta o tabuleiro à posição inicial e o texto a "Posição inicial" (TEC-02).
