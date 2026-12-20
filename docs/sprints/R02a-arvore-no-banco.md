# R02a: árvore do repertório no banco (20/12/2026)

## O que foi feito
- Banco v1 → v2: tabelas `posicoes` e `lances`, chaves estrangeiras ligadas em toda abertura, passo `stepByStep` gerado pelo make-migrations. `repertorios` não muda; `capa_fen` passa a guardar a chave da capa.
- Cópia antes de migrar (`copia_antes_da_migracao.dart`, sem Flutter), chamada pelo `main()` com `copiarBancoAntesDeAbrir`, que nunca lança e relata a falha.
- Regras da árvore em `lib/dominio/arvore.dart` e `RepositorioDaArvore` para a R02b. Nada muda na tela.

## Decisões
- En passant: o `Position.fen` do dartchess 0.15.0 escreve `_legalEpSquare()`, só com a captura legal. Teste: 1.e4 e5 2.Nf3 e 1.Nf3 e5 2.e4 dão a mesma chave (campo `-`) e um nó só; 1.e4 Nf6 2.e5 d5 põe `d6`.
- `versaoDoEsquema` é `static const` de `BancoDoApp`: o drift_dev só lê o `schemaVersion` de um número ou de um campo da classe.
- A cópia: `user_version` 0 conta como banco novo; `.tmp` que sobrou sai antes do `VACUUM INTO`; `temp_store = MEMORY` (o drift_flutter ainda não configurou a pasta temporária).
- `copiarBancoAntesDeAbrir({pasta, relatar})` relata a falha ela mesma (combinado no plano): o teste roda sem o `main()`.
- Caminho mais curto: busca em largura com os lances na ordem (ordem, id), então o empate é decidido lance a lance a partir da raiz.
- Gravar, apagar e restaurar exigem repertório ativo; restaurar devolve o atualizado_em de antes; a quantidade de posições do apagar não conta a inicial (Daniel, 20/12).
- Streams: ouvem as mudanças das tabelas e releem cada tabela uma vez, numa transação (sem estado misturado entre as duas).

## Banco
v2: `posicoes` (id, repertorio_id cascade, chave, criado_em; única repertorio+chave) e `lances` (id, repertorio_id, de_posicao_id e para_posicao_id cascade, uci, san, ordem, criado_em; única de_posicao+uci; índice `lances_para_posicao`). Migração só cria; teste com 3 repertórios da v1 (pretas, emoji, lixeira) iguais na v2.

## Casos de teste
- CT-013 · emulador · banco_real_abre: gravar repertório e 1.e4 e5, fechar, abrir · repertório e árvore iguais, com a raiz e 2 lances
- CT-014 · emulador · banco_real_abre: conferir o caminho do banco · icheckmate.sqlite existe no caminho que a cópia usa

No emulador: igual à R01c; nenhuma captura nova.

## O que os testes não cobrem
- Migração de verdade no celular (instalar por cima da R01c) e a cópia na pasta do Android: só na fumaça.
- O emulador começa com banco novo: não há cópia lá; o CT-014 só prova o caminho.

## Política e loja
sqlite3 (MIT) e path_provider (BSD-3) viram diretas; já estavam na tela de licenças. A cópia fica na pasta do app e entra no backup automático do Android; nada novo sai do aparelho.

## Post-mortem
- Custou mais: o drift_dev não lê constante de topo no `schemaVersion` e o `close()` no `onCancel` travava.
- Evitaria: ler antes o leitor do `schemaVersion` do drift_dev.
- Testes de registro com lista: comparar campo a campo.
