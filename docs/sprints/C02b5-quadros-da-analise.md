# C02b5: Quadros da análise num padrão só (29/12/2026)

## O que foi feito
- Um cartão no lugar de dois: legenda, "Fases do jogo" e "Momentos que decidem", oito linhas com a mesma régua. À direita é sempre melhor.
- O nível virou texto embaixo da régua, só em abertura e erros graves e só quando há um. Faixa larga demais deixou de virar "poucas partidas".
- Detalhe com a mesma régua e etiqueta com as mesmas palavras; "?" e textos ajustados.
- Alto de "Minhas partidas" e da análise em três linhas, com quantas partidas são de cada site.

## Decisões
- Nível que contradiz a cor é como não ter nível (Daniel, 29/12): a escala vai de 1000 a 2200, e quem tem 850 e está pior veria "Nível de 1000 a 1100". A regra fica só em `leitura_da_analise.dart`.
- Abertura e erros graves reservam a altura do nível: sem ele, sobra um espaço na linha.
- Sem nível, o detalhe mostra também o cartão de erros por rating. No normal, com ou sem nível, a explicação é a de sempre ("… como eles").
- Uma partida só: "Sua única partida" e "Todas do Lichess", como no prompt.

## Banco
Não muda.

## Casos de teste
- CT-203 · ambos · Análise completa pronta, comparar as linhas com as frases · bolinha verde à direita, laranja à esquerda e cinza no meio, sem contradizer a frase
- CT-204 · ambos · alto de Minhas partidas e da Análise completa · as mesmas contas nas duas telas, e a soma dos sites é o total
- CT-205 · ambos · tocar em Erros graves e em Salvar posição perdida · a mesma régua da lista, e a etiqueta com as mesmas palavras

No emulador: 143 a 151 mudam (cartão, régua, "?" e o alto), com as outras que mostram o alto de "Minhas partidas"; nenhuma captura nova.

## O que os testes não cobrem
- Os cenários 120 a 136 e 142 a 152 chegaram à última captura numa cópia temporária, sem Android; `analise_de_verdade` e `pasta_sem_backup` só rodam no emulador.
- Níveis com partidas de verdade: os testes usam tabela e partidas inventadas.

## Post-mortem
- O que custou mais: trocar os textos do .arb e os testes que travavam os dois cartões.
- O que evitaria: saber antes que a escala do nível é menor que a dos ratings; a contradição já existia nas frases.
- `textoDe`, dos cenários, devolve vazio para `Text.rich`: a espera pelo fim da análise travaria no emulador. O cenário passou a procurar o texto.
- Achado: `limpar` está repetida no app_pt.arb, de antes; as duas têm o mesmo texto. Não mexi.
