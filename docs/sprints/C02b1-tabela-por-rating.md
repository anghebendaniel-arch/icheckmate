# C02b1: medidas das partidas e tabela por rating

## O que foi feito
- `lib/dominio/medidas_da_partida.dart`: as 8 medidas de uma partida avaliada, de um lado, com soma, taxa e margem por partida.
- `lib/dominio/tabela_de_niveis.dart`: leitor da tabela, nível e normal do rating. Nenhuma tela usa, e o APK não muda.
- `ferramentas/niveis/`: sorteia, avalia com o Stockfish do app e escreve a tabela e o relatório.
- Workflow "Níveis por rating", só por botão, que publica no branch `niveis-por-rating`.

## Decisões
- Cada medida diz o lado bom e, à parte, se a taxa sobe com o rating. Salvar é 100 menos converter (as mesmas partidas): desce com o rating e nunca tem nível.
- O sorteio confere também o texto dos lances (`[%clk]` em todos, 4 ou mais), para cada válida ter a mesma chance.
- As sorteadas são embaralhadas: parada por tempo ainda deixa uma amostra do período todo.
- Valem a avaliação e o lance da última linha completa, como no app, e não o `bestmove`.
- A ordem das buscas muda o número (o Hash passa adiante): está em `regras-do-app.md`.
- Tabela com outro `nosPorPosicao` não abre. Números com 6 casas fixas, para o corte aparecer.
- A prova do motor roda antes da leitura e de novo em cada processo.
- 0+5 não conta no relógio. Faixa sem caso usa a alisada da vizinha, com aviso.

## Medidas da sessão
- Motor compilado em 11 s; a prova deu 30027 e c8g4.
- 156 posições por segundo com 4 processos: com 70 por partida, umas 130 partidas por minuto e 2 h para 16.000.

## Banco
Não muda (versão 4).

## Casos de teste
Nenhum CT: sem tela, a conferência é pelo relatório da execução.
- No emulador: igual ao de antes.

## O que os testes não cobrem
- Nada foi visto com dado real: nem o formato exato das partidas do Lichess, nem as taxas, nem se cada medida separa os ratings, nem se a célula mais rara enche.
- O workflow nunca rodou. O roteiro foi ensaiado com servidor local, partidas inventadas e o motor de verdade: cota, fim do arquivo, arquivo cortado, mês que não existe, rede errada e publicação num repositório local.
- O download da rede no site oficial: bloqueado na sessão. A do ensaio saiu do pacote stockfish 19.0.2 do npm, com o SHA-256 oficial.
- Parada por tempo com horas de verdade: só com relógio falso.

## Política e loja
Nada muda no que o app guarda ou envia. Nenhuma licença nova (Lichess CC0, Stockfish GPL-3).

## Post-mortem
- Custou mais: tirar a rede do pacote do npm, com o site bloqueado.
- Evitaria: gerar partidas de ensaio sem final; a 1ª execução boa parou nisso.
- Ajudou: compilar e medir o motor antes do plano.
