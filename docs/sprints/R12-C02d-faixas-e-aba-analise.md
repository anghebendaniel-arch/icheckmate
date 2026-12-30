# R12 + C02d: sete faixas de rating e aba Análise

## O que foi feito
- R12: sete faixas em "Rating dos adversários", numa tabela com as duas escalas; "a sua" na faixa da pessoa. Base de lances na versão 2, refeita com elas.
- C02d: aba Análise na barra de baixo, no lugar da faixa em Meus treinos; relevo nos cartões (relevo.dart); toque na notificação pela aba.

## Decisões
- Leitura de 300 min: a de 27/12 leu 19,8 milhões de partidas em 200 min, porque o download vem a uns 0,5 MB/s (o leitor aguenta 90 vezes mais), e a faixa mais alta, dividida em duas, ficaria pequena. 2000 a 2199 (4.229.710) e 2200 ou mais (1.676.690) não encheram.
- Corte de 1 em 50.000, com 9,97 MB: com 40.000 (8,86 MB), as posições sem dados até 1 em 200 subiriam de 9% para 12% (16 aberturas, 3 faixas).
- Cenários com a base nova, rodados na sessão: mudaram o 100 (Caro-Kann a 8%) e o 103 (faixa até 1200, 38%). Continuar, ritmo e rever: iguais.
- O nome escrito e não buscado fica nas contas ao trocar de aba.

## Banco
Não muda.

## Casos de teste
CT-214 · emulador · Montar com ajuda pela 1ª vez, e Configurações → Rating dos adversários · as sete linhas nas duas escalas; com partidas, "a sua" na faixa certa
CT-215 · emulador · montar a Caro-Kann com ajuda, na faixa 1000–1300 · 2. d4, 3. e5, 4. Nf3…, com as porcentagens da base nova
CT-216 · emulador · aba Análise com e sem partidas · quatro botões; contas ou resumo, com ANÁLISE COMPLETA em cima, sem seta de voltar
CT-217 · celular · com um treino aberto, tocar na notificação da análise; repetir em Meus treinos · a análise abre; voltar leva ao treino, ou ao resumo na aba
CT-218 · emulador · apagar contas e partidas em Configurações e ir à aba Análise · as contas, com os campos vazios
CT-219 · emulador · aba Análise e análise completa, no claro e no escuro · o mesmo relevo em todos os cartões
No emulador: 153 é nova; mudam 101, 100 a 110, 120 a 136, 142 a 152 e as de Meus treinos.

## O que os testes não cobrem
- O toque na notificação de verdade e o Stockfish nativo.

## Post-mortem
- Custou mais: a aba guardar o estado certo com busca, retrato e apagar no meio.
- Evitaria: rodar os cenários na sessão desde a parte 2.
- Rodadas de teste ao mesmo tempo estragam `build/test_cache`: no máximo duas.
