# R05: repertórios prontos

## O que foi feito
10 cursos dentro do app, com explicações e planos. "＋ Criar" → "Repertórios prontos", ou o botão da tela vazia → lista → curso → "Adicionar aos meus treinos", que grava um repertório comum e abre o estudo. Curso que a pessoa já tem: marca na lista, "Abrir o que já tenho" e "Adicionar outra cópia". Crédito na lista, no curso, na descrição e em Licenças.

## Decisões
- Lista, curso e estudo são uma chamada só de `abrirPorCima`. O estudo entra com `pushAndRemoveUntil`, e a chamada termina no fim dele (ou ao sair da lista sem abrir nada). O future da rota da lista acaba cedo nesse caso e não serve de sinal.
- O curso abre com o "já tenho" que a lista sabia e segue o banco; o rodapé congela no toque em "Adicionar" ou "Abrir o que já tenho".
- "Já tenho" é o nome igual, letra por letra, e a mesma cor.
- Os arquivos são lidos com `load`, sem cache: tentar de novo lê de novo.
- Curso sem planos para a cor dele, ou com a troca que falha, é erro; nunca grava sem os planos.
- Os números do catálogo bateram no leitor em Dart nos 10 cursos.

## Banco
Não muda (versão 4).

## Casos de teste
- CT-120 · emulador · abrir o app vazio e tocar em "Ver repertórios prontos" · lista com 10 cursos, brancas antes das pretas, com nível, posições e planos
- CT-121 · emulador · abrir o Italian Game e "Adicionar aos meus treinos" · o estudo abre com explicações e o plano; ← volta a Meus treinos, com 323 posições
- CT-122 · emulador · treinar daqui a partir do 13. Ng3 · o treino pede os 3 passos do plano, com o comentário de cada um
- CT-123 · emulador · com um "Caro-Kann Defense" de pretas, abrir a lista e o curso · "Nos seus treinos" e "Você já tem este repertório em Meus treinos."; "Abrir o que já tenho" não grava outro
- CT-124 · emulador · Configurações → Licenças → "Repertórios prontos (OpenRep, commit 10aa162)" · os 5 parágrafos
- CT-125 · emulador · "＋ Criar" · 3 itens, com "Repertórios prontos" no meio
- No emulador: capturas 01, 29 e 79 a 86, comparadas com o mockup; a 05 e a 33 mudam só no fundo.

## O que os testes não cobrem
O tempo de "Adicionando…" num celular lento.

## Política e loja
Dado, permissão e serviço não mudam. Conteúdo novo: textos de `assets/repertorios/`, do OpenRep (mje07) e do iCheckmate, CC BY-SA 4.0, compatível com GPL-3 num sentido só.

## Post-mortem
- Custou mais: o fim único da chamada nos três caminhos.
- Evitaria: testar dois toques só com `tap`; o Navigator barra o 2º, e o teste passava sem a trava.
- Ajudou: rodar os cenários aqui antes do envio.
