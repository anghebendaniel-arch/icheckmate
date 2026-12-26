# R09a: base de lances (teoria e mais jogados)

## O que foi feito
- `ferramentas/base_de_lances/`: lê PGN em fluxo, conta os lances por posição e escreve a base e o relatório.
- Workflow "Base de lances", só por botão, que publica no branch `base-de-lances`.
- `lib/dominio/base_de_lances.dart`: leitor e regra da teoria. Nenhuma tela usa, e o APK não muda.
- Limite dos cenários do emulador: 20 min.

## Decisões
- Uma passada só com o dartchess: ela anota em cada nó a posição e o lance; o resto é soma em listas.
- Posições juntadas pelo resumo de 64 bits (o nó guarda o índice dele). O de 48 vai no arquivo; o escritor ordena por ele e falha se dois vizinhos forem iguais (há teste). Só confere as posições que entram.
- Corte de memória: cada nó perde até 2 passagens, então um na profundidade d perde até 2 × d. Lance recusado nessas passagens não aparece.
- Parada: pela cota ou tempo, vale qualquer código do curl e do zstd; no fim do arquivo, os três têm de dar 0.
- Posição repetida na mesma partida conta de novo.
- `dart compile exe` funcionou aqui (Dart 3.14.4), mesmo com o hook do sqlite3; não testado no 3.14.3. Ficou o `dart run`.

## Medidas
- Leitura: 150 mil partidas/s com PGN sintético de 2,3 KB por partida, relógio em todos os lances (arquivo de 300 MB, lido 10 vezes). Meta: 30 mil.
- Montagem: 15,5 milhões de nós em 1 min 51 s e 1,2 GB.

## Banco
Não muda (versão 4).

## Casos de teste
Nenhum CT: sem tela, a conferência é pelo relatório da execução.
- No emulador: igual ao de antes, só com o limite de 20 min.

## O que os testes não cobrem
- Nada foi visto com dado real: nem o formato exato das partidas e transmissões do Lichess, nem o tamanho da base, nem as quatro linhas da teoria.
- O workflow nunca rodou. O roteiro foi ensaiado com um servidor local: cota (também com `trap '' PIPE`: o zstd saiu com 70), fim do arquivo, arquivo cortado, conexão que cai, mês faltando e publicação.

## Política e loja
Nada muda no que o app guarda ou envia. Fontes novas, que só entram no app na R09b: partidas do Lichess (CC0), transmissões (CC BY-SA 4.0, com crédito) e lista do Scid (GPL). A base sai sob a GPL-3.

## Post-mortem
- Custou mais: o leitor de PGN byte a byte, pelos casos de texto livre.
- Evitaria: roteiro que limpa pasta antiga; exigir pasta nova é mais simples e seguro.
- Ajudou: medir o dartchess e as listas antes do plano.
