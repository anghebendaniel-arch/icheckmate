# R14: Aba Aprender

## O que foi feito
Aba nova: a abertura nasce pela "＋ Abertura", e cada variante é montada e treinada de uma vez, em cinco níveis pela chance de aparecer. "Passar para Aprender" e "para Treinar" no "⋮". Barra: Treinar, Aprender, Analisar, Tabuleiro, Ajustar.

## Decisões
- Montagem presa: entram as posições da variante, as que vêm depois dela e não eram de outra variante quando a sessão abriu, e as que nem existiam ali; no máximo 8.
- Variante = família + nome curto. A tela mostra o curto; vindo de mais de uma família, mostra a família (entre as aberturas da lista, só na Alekhine). Nome comprido usa as linhas que precisar.
- Peça e tabuleiro da bolinha não usam as posições do caminho comum, salvo se só houver elas.
- A conta anda em fatias, um quadro por vez; mudou a árvore, a faixa ou o repertório, recomeça. Lista, tela e montagem dividem a consulta da base.
- Contagens por nível, iguais às do prompt (A3): Caro-Kann 3, 5, 8, 15, 12; London 4, 4, 6, 7, 10; King's Indian 2, 1, 9, 11, 14; Italian 5, 6, 9, 7, 12; Siciliana 3, 6, 9, 12, 17.
- Medido nesta sessão: Caro-Kann 13 ms, English 20, Siciliana 17; a pior, King's Gambit, 22.

## Banco
Não muda (versão 4). `TipoDeTreino` ganha `variante` no fim. Quem está em Aprender fica nas preferências.

## Casos de teste
- CT-220 · emulador · tocar nos cinco botões e voltar · a tela certa; voltar cai em Treinar
- CT-221 · emulador · Aprender vazia, ＋ Abertura, Caro-Kann · nasce em Aprender e abre os níveis, latão aberto
- CT-222 · ambos · Treinar uma variante nova · escolhe os lances, treina do lance 1, ✓; errando um, "Repetir" fecha a bolinha e o lance fica na Revisão do dia
- CT-223 · celular · parar no meio da montagem e do treino · nada se perde, bolinha por fazer
- CT-224 · emulador · completar o latão · o bronze abre, e a que volta tem a seta
- CT-225 · celular · variante que volta mais funda · do lance 1, de memória, e segue com os novos
- CT-226 · ambos · passar para Aprender e de volta · numa aba só, treinos e revisão iguais
- CT-227 · celular · Aprender com todas as aberturas · lista na hora, porcentagens sem travar
- No emulador: as capturas 154 a 161.

## O que os testes não cobrem
O tempo no celular e o desenho em si: os cenários passaram num ensaio aqui, sem imagens.

## Política e loja
Nada muda no que o app guarda, envia ou pede. A página de privacidade diz "Ajustar", com a data.

## Post-mortem
- Custou mais: os nomes das variantes e a tela a 320 com a letra a 2,0.
- Evitaria: escrever os testes de tela antes de fixar as chaves dos botões.
- Ajudou: medir as contagens com a base de verdade antes de desenhar.
