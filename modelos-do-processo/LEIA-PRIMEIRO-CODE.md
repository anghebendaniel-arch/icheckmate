# Para a sessão do Code da TEC-01 do iCheckmate (apague este arquivo no fim da sprint)

Esta pasta (`modelos-do-processo/`) foi enviada pelo site do GitHub (commit "TEC-00: modelos do processo") e traz o processo que funcionou no projeto iCan, já adaptado ao iCheckmate. A TEC-01 põe cada arquivo no lugar, troca as marcações `[LINK DO ESCOPO]` e `[PACOTE]` pelas respostas que vêm no prompt e apaga a pasta.

| Arquivo nesta pasta | Destino no repositório | O que fazer |
|---|---|---|
| `CLAUDE.md` | `CLAUDE.md` (raiz) | Trocar `[LINK DO ESCOPO]` e `[PACOTE]`; manter o teto de 120 linhas. A seção "Pipeline" fica como está até a TEC-02. |
| `docs/ESTADO.md` | `docs/ESTADO.md` | Trocar `[PACOTE]` e a data; a TEC-01 entra em "No main, esperando validação". |
| `docs/regras-do-app.md` | `docs/regras-do-app.md` | Como está (ainda não há regras). |
| `docs/mapa-do-codigo.md` | `docs/mapa-do-codigo.md` | Como está. |
| `docs/aprendizados.md` | `docs/aprendizados.md` | Como está. |
| `docs/sprints/README.md` | `docs/sprints/README.md` | Acrescentar a linha da TEC-01. |
| `docs/mockups/README.md` | `docs/mockups/README.md` | Como está. |
| `docs/referencia/formato-chess-prep.md` | `docs/referencia/formato-chess-prep.md` | Como está. |
| `amostras-chess-prep/` (4 arquivos) | `test/amostras/chess_prep/` | Mover sem mudar nenhum byte (o .txt tem fim de linha CRLF de propósito: confira com `file` depois de mover). |
| `referencia-ican/workflows/` | `docs/referencia/workflows/` | Mover sem mudar; a TEC-02 usa. |
| `referencia-ican/LEIA.md` | `docs/referencia/workflows/LEIA.md` | Mover sem mudar. |
| `claude-config/settings.json` | `.claude/settings.json` | Como está. |
| `claude-config/hooks/session-start.sh` | `.claude/hooks/session-start.sh` | Como está, com permissão de execução (`chmod +x`). |
| `LEIA-PRIMEIRO-CODE.md` | — | Apagar. |

No fim: a pasta `modelos-do-processo/` não existe mais; o resumo da TEC-01 está em `docs/sprints/TEC-01-esqueleto-do-processo.md`; o `README.md` da raiz ganha um parágrafo dizendo o que é o iCheckmate, que é código aberto (GPL-3) e onde estão as regras (CLAUDE.md e docs/).
Não crie o app, não instale SDK e não crie workflows nesta sprint: isso é a TEC-02.
Se o Git mudar o fim de linha do .txt ao mover, crie um `.gitattributes` com `test/amostras/** -text` e mova de novo.
