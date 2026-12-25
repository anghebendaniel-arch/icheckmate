# R08b + T20 + R08c + T16c · Planos no PGN e a próxima linha

## O que foi feito
- **R08b**: ao importar, o cartão "Trocar esperas por planos" troca as idas e voltas do rei por planos; ao exportar, os planos voltam a ser lances do rei.
- **T20**: "Próxima linha" da bifurcação ou do começo, na folha e no fim da linha; o app repete a linha sozinho.
- **R08c**: "Desfazer" tira tudo o que o passo gravou; leitura que falha não prende o modo plano.
- **T16c**: a ajuda só continua se o lance dela ainda falta; linha cortada com o tamanho atingido acaba o treino.

## Decisões
- Posição refeita que já existe na árvore não serve: na importação, a sequência fica como lances do rei; na exportação, tenta as outras casas do rei antes de deixar o plano fora.
- O último passo sozinho depois de uma bifurcação leva a volta do rei, como o plano de 1 passo.
- Ida e volta, além dos 3 casos do prompt: lance normal do rei encostado num plano pode voltar dentro dele; planos que se encontram, entre si ou com outra linha, por transposição, voltam como lances do rei.
- Na repetição, o último lance também fica o tempo dele na tela antes da pausa de sempre.
- Árvore que não abre, no modo plano: a faixa continua embaixo do aviso, para "Concluir" valer.
- treino.dart e repositorio_da_arvore.dart divididos (resultados num arquivo próprio).

## Banco
Não muda (versão 4).

## Casos de teste
- CT-099 · emulador · importar a amostra Albin · cartão "Trocar esperas por planos" ligado, com "2 idas e voltas do rei branco viram 1 plano."
- CT-100 · emulador · importar com a chave ligada, ⏭ e duas vezes ◀ · o plano "h5 → h4", "2 passos", com as setas numeradas
- CT-101 · emulador · exportar com um plano que cabe e, depois, com outro que não cabe · "PGN salvo."; depois, "PGN salvo. 1 plano ficou de fora."
- CT-102 · celular · importar o "Índia do Rei" real, exportar e importar o exportado · nas duas vezes, "918 posições" e "42 idas e voltas do rei branco viram 14 planos."
- CT-103 · emulador · no fim da 1ª linha, "Mudar para o começo" e "Próxima linha" · repete até 5. Nxf6+ e pergunta; "faltam 2 lances" não muda
- CT-104 · emulador · voltar ao estudo e abrir "Treinar" · "Do começo" marcado
No emulador: capturas 30, 45, 48, 60, 68 e 69, comparadas com o mockup; as outras, iguais.

## O que os testes não cobrem
- O arquivo real do Daniel (CT-102) e os cenários no Android.
- Fluidez da repetição em 3x.

## Post-mortem
- Custou mais: a exportação, com o rei fora de casa e posições que colidem.
- Árvores sorteadas acharam casos que os exemplos não mostravam.
- Evitaria: ler arquivos de cenário inteiros de uma vez.
