# C02a: Minhas partidas

## O que foi feito
Faixa "Minhas partidas" em Meus treinos: a pessoa põe o nome do Chess.com ou do Lichess, e o app busca até 300 partidas e mostra resultado, relógio, como perdeu, aberturas, teoria e variantes. De cada abertura, "Treinar" ou "Montar com ajuda". Seção em Configurações. É a 1ª vez que o app usa a internet.

## Decisões
- Nome sem ":" é cortado na 1ª vírgula; a variante vai até a próxima. London é um grupo só; "Vienna Gambit" vira variante do "Vienna Game". `familia` e `ramificacao` não mudam (item 6).
- "Montar" usa a linha mais repetida que não passa duas vezes pela mesma posição; sem ela, apagado (item 7).
- Regra 2 do CLAUDE.md: duas saídas de dados (item 8).
- Lichess usa `createdAt`; no Chess.com, partida sem vencedor nem motivo de empate é pulada; com nome e sem partidas, "Nenhuma partida neste aparelho" (item 9).
- "Cancelar" solta a busca na hora; a conexão fechada termina sozinha.
- Uma derrota só, no tempo: "Sua única derrota foi no tempo".

## Banco
Não muda (versão 4). As partidas ficam em `partidas.json`, fora do backup.

## Casos de teste
- CT-171 · ambos · pôr o nome e "Buscar partidas" · andamento e, no fim, o resumo
- CT-172 · ambos · cancelar no meio · volta como estava
- CT-173 · ambos · nome que não existe · aviso no campo, e nada muda
- CT-174 · ambos · "Ver todas", trocar de cor, abrir uma abertura · números, teoria e variantes dela
- CT-175 · ambos · "Montar com ajuda", guardar um lance e voltar · o botão vira "Treinar"
- CT-176 · ambos · "Apagar contas e partidas" · a faixa e a tela voltam ao começo
- CT-177 · emulador · pasta das partidas · fora do backup
- CT-178 · celular · contas de verdade, no Wi-Fi e sem internet · os números batem com os dos sites; sem internet, ficam as guardadas
- No emulador: 120 a 127 novas; mudam 01, 05, 06, 08, 09, 10, 12, 22, 23, 29, 33, 34, 36, 39, 55, 56, 79, 87, 88, 90, 99 e 108.

## O que os testes não cobrem
Nunca vistos com resposta de verdade: as duas APIs, os erros reais de rede e o tempo de uma busca de 300 (CT-178). A rede foi testada contra um servidor local. Os cálculos de 300 partidas levaram 0,15 s na sessão. O canal da pasta só roda no emulador; no CT-175, ele não guarda o lance (o teste de tela guarda).

## Política e loja
Permissão nova: internet. Saída nova, opcional: o nome de usuário, só ao Chess.com e ao Lichess. Página da política atualizada (27/12). A declaração de dados da Play terá de citar o nome de usuário. Nenhuma dependência nova.

## Post-mortem
- Custou mais: a busca (cancelar, dois sites, nome trocado) e os nomes da base fora do padrão.
- Evitaria: chave repetida nos avisos, que só o teste dos dois sites falhando juntos pegou.
- Ajudou: ensaiar os cenários do emulador na sessão, com os canais do Android trocados.
