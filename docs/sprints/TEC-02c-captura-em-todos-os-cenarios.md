# TEC-02c — Captura em todos os cenários do emulador (19/12/2026)

## O que foi feito
- `cenarios_test.dart`: `setUp(() => _superficieConvertida = false)` logo após o `ensureInitialized()`; comentário de `_capturar` atualizado.
- `docs/aprendizados.md` (Testes) e `docs/ESTADO.md` atualizados.

## Decisões
- Hipótese confirmada no código: a marca de topo ficava `true` depois do 1º teste, mas o integration_test desfaz a conversão no tearDown; o `setUp` zera a marca por cenário.
- A conversão continua feita no máximo uma vez por teste (o integration_test tem um assert contra duas).

## Banco
Não existe.

## Casos de teste
Sem CT novo; valem CT-002 e CT-003 da TEC-02.

No emulador: as capturas 01-apk-aberto, 02-posicao-inicial, 03-italiana e 04-recomecar no branch capturas.

## O que os testes não cobrem
- A captura em si: só no emulador do Actions.

## Post-mortem
- O que custou mais: nada; o erro da execução apontava a causa.
- O que evitaria: um 2º cenário com captura já no primeiro teste do binding novo (TEC-02b).
