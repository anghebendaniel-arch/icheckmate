# TEC-10: Celular frio (31/12/2026)

## Causa
Não foi achada. A suspeita que sobra é o Stockfish que não fecha, que não consegui reproduzir. Medido no computador:
- (a) App inteiro parado (3 repertórios, 9.252 lances, 5 aberturas), 10 min em 23 pontos: 0 quadros, 0 consultas, 0 Timers.
- (b) Erro que se repete vira laço: provado (300 quadros seguidos), mas nenhum erro do app o dispara. Freio posto.
- (c) Lance guardado na montagem: a aba Treinar relê tudo em 26 a 46 ms. Não mexi.
- (d) Contas de Aprender: 10 a 20 ms por abertura (máximo 72); duração, até 548 ms.
- Stockfish parado: até 0,002% de um núcleo; "quit" no meio da busca saiu 2 de 2 vezes.

## O que foi feito
- `app_parado_test` guarda o app parado. Dez lances na montagem refaziam 10 contas de Aprender; agora, 0, e 1 na volta.
- O Stockfish fecha 1 min depois do último pedido ou ao sair da tela. Se não fecha, o Diagnóstico diz, e o app se encerra fora da tela.
- Medidor (processador, calor, tempo por uso, vigia), pausa por calor, sinal no Analisar e seção do Diagnóstico.
- `rodar.sh` mede o app parado e simula o calor.

## Decisões
- O treino dentro da sessão de uma variante conta como Aprender.
- Não encerra com o serviço ligado nem com "Abrir" ou "Salvar" por cima; texto não salvo pode se perder.
- Nos cenários, só o `parado_de_verdade` lê o calor real.

## Banco
Não muda.

## Casos de teste
- CT-252 · ambos · 1 min sem o Stockfish, abrir o Diagnóstico · "Parado", app abaixo de 10%, "Nenhuma vez"
- CT-253 · ambos · começar a Análise, trocar de aba e parar · a % aparece em todas e some
- CT-254 · emulador · Quente com a Análise e o Conferir; Normal · pausam com aviso e voltam
- CT-255 · emulador · trabalho sem motivo · cartão, contador, copiar e limpar
- CT-256 · emulador · `parado_de_verdade` · o Stockfish fecha e abre de novo
- CT-257 · emulador · app parado · menos de 20% de um núcleo, no log
- CT-258 · emulador · canal real · o tempo cresce, e o calor é o do Android
- CT-259 · celular · um dia de uso · "Stockfish hoje" combina, "Nenhuma vez", celular frio parado

No emulador: 175 a 178 novas; 22 e 23 mudam; 01, 96, 142 a 146, 150 e 151 iguais.

## O que os testes não cobrem
- O calor real, o Stockfish preso e o app se encerrando: só com dublês.
- Ensaiados no computador, todos verdes: 93 dos 96 cenários; `arquivos_reais`, `pasta_sem_backup` e `servico_de_verdade` só rodam no Android. Neles, o canal do processador é fingido, e o Stockfish, o do pacote compilado para Linux.

## Política e loja
Nenhuma permissão nova. A página diz o que o medidor guarda, só no aparelho e fora do backup.

## Post-mortem
- Custou mais: medir o app inteiro parado e o Stockfish fora do Android.
- Evitaria: ter o `app_parado_test` desde a aba Aprender.
- Ao reinstalar, "Copiar tudo" logo: o Diagnóstico antigo volta pelo backup.
