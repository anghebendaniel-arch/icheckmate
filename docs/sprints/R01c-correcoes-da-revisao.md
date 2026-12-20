# R01c: correções da revisão independente da R01 (20/12/2026)

## O que foi feito
- Limites do nome (60) e da descrição (200) contados como a pessoa vê (emoji = 1) com `characters`; o diálogo também confere a descrição.
- Mover para a lixeira só vale para o ativo: repetir dá `StateError` e o apagado_em da 1ª vez fica.
- Diálogo de repertório: durante a gravação, "Cancelar" desligado e tocar fora ou "voltar" não fecham (`PopScope`).
- Coluna `nome` sem `max` no esquema (o limite vive no domínio e no repositório); `banco.g.dart` e `drift_schemas/` não mudaram.
- Manifesto com `android:allowBackup="true"` explícito.
- Testes novos de repositório (desfazer inexistente, editar inválido, dois na lixeira, banco em arquivo) e de tela do diálogo.

## Decisões
- `characters` ^1.4.1 (BSD-3) entra como dependência direta; é Dart puro e vai em `lib/dominio/`.
- Backup automático do Android mantido (Daniel, 20/12): hoje é a única proteção contra perder os repertórios.
- `descricao` ganhou `onChanged` para o "Criar" reagir ao texto.

## Banco
Sem mudança: versão 1, sem migração.

## Casos de teste
Nenhum novo; os testes automáticos cobrem.
No emulador: igual à R01; nenhuma captura nova.

## O que os testes não cobrem
- Restaurar do backup do Android num celular de verdade.
- Restaurar um banco de versão mais nova num app mais antigo.

## Política e loja
Mudou o fluxo de dados: o banco (icheckmate.sqlite) vai para o backup da conta Google da pessoa e volta ao trocar de celular. Sem permissão nova. A política de privacidade terá de citar o backup do Android antes do 1º envio à Play.

## Post-mortem
- Custou mais: nada relevante; o erro síncrono de `editar` pegou o teste no 1º rascunho.
- Evitaria: conferir se a função é `async` antes de usar `expectLater` em erro.
