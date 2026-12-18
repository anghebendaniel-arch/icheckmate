# TEC-01 — Esqueleto do processo (18/12/2026)

## O que foi feito
- Os arquivos de `modelos-do-processo/` (commit "TEC-00: modelos do processo") foram para os destinos da tabela do `LEIA-PRIMEIRO-CODE.md`, com `git mv`:
  - `CLAUDE.md` na raiz (44 linhas, teto de 120);
  - `docs/ESTADO.md`, `docs/regras-do-app.md`, `docs/mapa-do-codigo.md`, `docs/aprendizados.md`, `docs/sprints/README.md`, `docs/mockups/README.md`, `docs/referencia/formato-chess-prep.md`;
  - `docs/referencia/workflows/` com `android.yml`, `contrato.yml`, `play.yml` e `LEIA.md` (referência do iCan, fora de `.github/`, não roda);
  - `test/amostras/chess_prep/` com as 4 amostras, sem mudar nenhum byte;
  - `.claude/settings.json` e `.claude/hooks/session-start.sh` (agora 100755).
- Marcações trocadas: a do pacote por `app.icheckmate`, a do link do escopo pelo link do artefato de escopo e a da data do ESTADO por 18/12/2026.
- `docs/ESTADO.md`: D5 com a confirmação do pacote e linha nova com as siglas dos módulos dos IDs; TEC-01 em "No main, esperando validação"; TEC-02 segue em "Próximas".
- `README.md` ganhou um parágrafo: o que é o iCheckmate, licença GPL-3 e onde ficam as regras.
- `LEIA-PRIMEIRO-CODE.md` apagado e a pasta `modelos-do-processo/` removida.

## Decisões
- Todos os arquivos da pasta estavam na tabela: nenhum ficou sem destino.
- O Git não mudou o fim de linha do `.txt` ao mover (continua CRLF), então não foi preciso criar `.gitattributes`.
- `LICENSE` não foi tocado. Nenhum texto dos modelos mudou além das marcações, da data e das linhas pedidas.

## Banco
Não existe ainda; nada mudou.

## Casos de teste
Nenhum CT reservado (sprint só de documentação). Conferências feitas na sessão:
- O `grep` das três marcações em `CLAUDE.md` e `docs/` não acha nada.
- `bash -n .claude/hooks/session-start.sh` passa; `git ls-files -s` mostra 100755.
- `python3 -m json.tool .claude/settings.json` sem erro.
- `file test/amostras/chess_prep/amostra-albin-pretas-texto.txt` mostra CRLF.

No emulador: não se aplica (não há app).

## O que os testes não cobrem
- O hook de início só será exercido de verdade depois da TEC-02, quando houver `pubspec.yaml`; hoje ele sai sem fazer nada.

## Post-mortem
- O que custou mais: conferir a tabela de destinos contra os arquivos da pasta.
- Tudo estava na tabela e o fim de linha ficou intacto; nada a evitar.
- Para a TEC-02: partir de `docs/referencia/workflows/LEIA.md`.
