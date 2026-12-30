# R12 + C02d + POL-02b: sete faixas, aba Análise e ícone novo

## O que foi feito
- R12: sete faixas em "Rating dos adversários", numa tabela com as duas escalas; "a sua" na faixa da pessoa. Base de lances na versão 2, refeita com elas.
- C02d: aba Análise na barra de baixo, no lugar da faixa em Meus treinos; relevo nos cartões (relevo.dart); toque na notificação pela aba.

## Decisões
- Leitura de 300 min: a de 27/12 leu 19,8 milhões de partidas em 200 min, com o download a uns 0,5 MB/s (o leitor aguenta 90 vezes mais), e a faixa mais alta, dividida em duas, teria poucas. As duas de cima não encheram.
- Corte de 1 em 50.000, com 9,97 MB: com 40.000 (8,86 MB), as posições sem dados até 1 em 200 subiriam de 9% para 12% (16 aberturas, 3 faixas).
- Cenários, rodados na sessão: mudaram o 100 (Caro-Kann a 8%) e o 103 (faixa até 1200, 38%). Continuar, ritmo e rever: iguais.
- O nome escrito e não buscado fica nas contas ao trocar de aba.

## POL-02b: ícone novo
- Feito: a dama batendo no rei, em marrom, igual no app e no de teste; gerador só com o Pillow, a partir de `ferramentas/icone/camadas/`; a licença das peças antigas saiu.
- Decisões: junção pedida pelo Daniel, para uma execução e um APK só.
- Política e loja: nenhum dado, permissão ou serviço novo. Mudam a imagem do site e a de 512 px da Play. Desenho gerado no Google Gemini, sem licença de terceiro.

## Banco
Não muda.

## Casos de teste
CT-214 · emulador · Montar com ajuda pela 1ª vez, e Configurações → Rating dos adversários · as sete linhas nas duas escalas; com partidas, "a sua" na faixa certa
CT-215 · emulador · montar a Caro-Kann com ajuda, na faixa 1000–1300 · 2. d4, 3. e5, 4. Nf3…, com as porcentagens novas
CT-216 · emulador · aba Análise com e sem partidas · quatro botões; contas ou resumo, com ANÁLISE COMPLETA em cima, sem seta de voltar
CT-217 · celular · com um treino aberto, tocar na notificação da análise; repetir em Meus treinos · a análise abre; voltar leva ao treino, ou ao resumo na aba
CT-218 · emulador · apagar contas e partidas em Configurações e ir à aba Análise · as contas, com os campos vazios
CT-219 · emulador · aba Análise e análise completa, no claro e no escuro · o mesmo relevo em todos os cartões
CT-228 · celular · instalar por cima do anterior e olhar a tela inicial e a gaveta de apps · "iCheckmate teste" com a dama batendo no rei, em marrom, sem nada cortado
CT-229 · celular · Android 13 ou mais novo: ligar os ícones temáticos e olhar a tela inicial · a dama, a explosão e o rei numa cor só, o rei mais claro
No emulador: 153 é nova; mudam 101, 100 a 110, 120 a 136, 142 a 152 e as de Meus treinos.

## O que os testes não cobrem
O toque na notificação de verdade, o Stockfish nativo e o recorte do ícone em cada celular.

## Post-mortem
- Custou mais: a aba guardar o estado certo com busca, retrato e apagar no meio.
- Evitaria: rodar os cenários na sessão já na parte 2.
- No máximo duas rodadas de teste ao mesmo tempo: mais que isso estraga `build/test_cache`.
