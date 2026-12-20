# R02c — correções da revisão independente da R02a

## O que foi feito
- Migração numa transação só: o `onUpgrade` roda o `stepByStep` dentro de `transaction` e termina com `PRAGMA user_version = <para>`; passo e versão entram juntos ou não entram. O passo 1→2 tolera um banco v1 que já tenha as tabelas e o índice (o índice só é criado se não existe).
- Desfazer do ramo: `RamoApagado` guarda o `atualizado_em` que o apagar gravou e o maior id de lance que ficou; `restaurarRamo` confere os dois na mesma transação e, se o repertório mudou, lança `StateError` sem mudar nada.
- Promoção sem peça (`a7a8`) é ilegal.
- Cópia antes de migrar: o `.tmp` é renomeado direto por cima da anterior.
- `observarResumos` agrupa posições e lances por repertório numa passada; o `onError` de `_observar` confere `saida.isClosed`.
- CLAUDE.md (seção Banco) e `docs/regras-do-app.md` (Árvore do repertório) com as regras novas.

## Decisões
- O `atualizadoEmDoApagar` é relido do banco depois do apagar (em segundos, como o drift grava), para comparar com o mesmo valor que o restaurar lê.
- O drift ainda grava a versão depois do `onUpgrade`; com a nossa gravação dentro da transação, a dele só repete o mesmo número.
- `PRAGMA foreign_keys` continua no `beforeOpen`, fora da transação.
- O teste do rename que falha não foi possível: a sessão roda como root e pasta sem permissão não segura; o teste da cópia cobre a falha do `VACUUM INTO` (a anterior fica).
- Apagar outro ramo no mesmo segundo do 1º apagar não muda data nem aumenta o id: o desfazer ainda tentaria; se o ramo dependesse do que saiu, a chave estrangeira recusa e nada muda. Fica como está (combinado no prompt: data + id).

## Banco
Esquema igual (v2, `drift_schema_v2.json`); muda só como o passo 1→2 roda. Teste novo: v1 com 2 repertórios e os 3 CREATE da v2 já rodados, `user_version` 1: abre, fica na v2, valida o esquema e os repertórios continuam iguais (sem a correção: "index lances_para_posicao already exists").

## Casos de teste
Nenhum novo; os testes automáticos cobrem.
Automáticos novos: migração interrompida (test/drift/banco/migration_test.dart); restaurar recusado no exemplo da revisão (círculo Nf3/Ng4), depois de outro ramo apagado e com o relógio parado no mesmo segundo, e restaurar logo em seguida ainda vale; promoção sem peça no domínio e no repositório; resumos com linhas intercaladas de 2 repertórios. Os 5 testes novos de R02c falham sem a correção (conferido).
No emulador: igual à R02a; nenhuma captura nova.

## O que os testes não cobrem
- A migração no celular do Daniel, com os repertórios reais.
- O tempo da cópia antes de migrar num aparelho real.
- O rename da cópia falhando no meio.

## Post-mortem
- Custou mais: achar um jeito de provocar a falha do rename (root ignora permissões); ficou só documentado.
- A ordem certa ajudou: conferir cada teste novo contra o código antigo antes de seguir.
- Evitaria: escrever a posição de teste da promoção já sem xeque (o san pedido era `a8=Q`).
