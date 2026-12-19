# TEC-02b — Cenários do emulador, capturas e código enxuto (19/12/2026)

## O que foi feito
- `cenarios_test.dart`: `ensureInitialized()` na 1ª linha do `main()` (`late final binding` no topo).
- `rodar.sh`: `timeout --kill-after=30s 15m flutter drive`; código 124 ou 137 dá "::error::" e o script sai com o código.
- `android.yml`: emulador com `contents: write` e o passo "Publicar as capturas no branch capturas" (`if: always()`, só os `.png`, um commit "Capturas de <SHA>", push --force); build com `--fatal-infos` e suíte em 2 partes.
- `analysis_options.yaml` do modelo na raiz (o modelo saiu de `docs/referencia/`); suíte `test/suite/` (parte 1: 12 s, parte 2: 9 s; 26 testes); 5 guardas mais `entradas_test.dart`; `docs/dependencias.md`.

## Decisões
- O código já passava no `--fatal-infos` com as regras novas: nada a corrigir, nenhum `// ignore:`.
- Guarda de erros: corpo vazio = só espaços ou só comentários, `=> null` ou `=> {}`; vale o `// erro-ignorado: <motivo>` no corpo, na linha ou na de cima.
- `--kill-after=30s`: se o SIGTERM não parar o drive, o SIGKILL (código 137) para.
- Tempos: antes (execução 50395537326), build 7,1 min (6,4 min do envio ao APK publicado) e emulador cancelado aos 40 min, 32 deles parado. Meta do depois: até 10 min do envio ao APK; emulador até 12 min. O chat mede.

## Banco
Não existe.

## Casos de teste
Sem CT novo; valem CT-001 a CT-004 da TEC-02.
Prova das guardas (exemplo errado criado só para isso, apagado antes do commit):
- erros: `catchError((e) {})`, `onError` com corpo só `// nada` e `=> null` falharam (linhas 1, 2 e 5); o corpo com `// erro-ignorado:` passou; sem o exemplo, passou.
- tamanho: `lib/telas/` com 401 linhas falhou; sem ele, passou.
- domínio: `package:flutter/foundation.dart` e `dart:io` falharam (dartchess não); sem eles, passou.
- textos: `Text(` com quebra de linha e `'Olá'` falhou; sem ele, passou.
- dependências: sem a linha do `intl` no doc, falhou; com ela, passou.
- entradas: arquivo fora das partes e import sem group falharam, com a parte e as 2 linhas; desfeito, passou.

No emulador: as capturas 01-apk-aberto, 02-posicao-inicial, 03-italiana e 04-recomecar, no branch capturas e no artefato capturas-emulador.

## O que os testes não cobrem
- O binding certo e o fim do flutter drive: só no emulador do Actions.
- O passo do branch `capturas` (push com o GITHUB_TOKEN) e o limite de 15 min: só no Actions.
- As guardas leem texto com expressões: uma forma rara (corpo com `}` dentro de texto) pode escapar.

## Post-mortem
- O que custou mais: as expressões das guardas de erros e da suíte, por aceitarem a quebra de linha do dart format.
- Provar cada guarda logo que ela foi escrita mostrou a falta da linha numa mensagem.
- Testar o modelo de lints antes do plano mostrou que não havia código a corrigir.
