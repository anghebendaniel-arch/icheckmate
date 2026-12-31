# R14e + TEC-09: Ensinar desde o lance 1; testes e APK ao mesmo tempo

## R14e

### O que foi feito
- O app abre em Aprender, e o voltar leva a ela. Sem abertura, não lê as bases.
- Antes da 1ª pergunta, lance já treinado é relembrado; do 1º não treinado em diante, ensinado, com a seta.
- Variantes do livro primeiro, com o livrinho; nome do app para a que a base não nomeia.

### Decisões
- O trilho passa a Aprender já no lance do adversário de antes do 1º ensinado.
- Na Francesa, 2. d4 segue "Normal Variation": a lista à mão só vale sem nome na base.
- Conteúdo dos níveis comparado com o de antes em 23 aberturas e 7 faixas: igual; só a ordem mudou.

### Banco
Não muda (versão 4).

### Casos de teste
- CT-246 · ambos · abrir o app e, de cada aba, tocar em voltar · abre em Aprender; voltar leva a ela e, nela, fecha o app
- CT-247 · ambos · "＋ Abertura", uma nova, e "Treinar" · a seta mostra os lances desde o 1; a trilha começa em Aprender; depois, a escolha e o teste
- CT-248 · celular · depois do teste, "Treinar" a variante seguinte · a trilha começa em Relembrar, e os lances de partida são de memória
- CT-249 · ambos · abrir a London System · as do livro vêm antes, com o livrinho; nenhuma só com o lance
- CT-250 · ambos · tocar numa variante com nome do app · o cartão diz o lance e "nome dado pelo app"
- No emulador: 174 (nova), 01, 154 a 160, 162, 163, 165 e 169 a 171.

### O que os testes não cobrem
O voltar fechando o app de verdade e o tempo de abrir com aberturas no celular. Ensaiados no computador, todos passaram: 154 a 174. A 01 só roda no emulador.

### Post-mortem
- Custou mais: atualizar os testes que supunham relembrar tudo.
- Evitaria: dois `flutter test` ao mesmo tempo, que estragaram o cache do compilador.
- Ajudou: ensaiar os cenários com imagem; um lia a frase do jeito errado.

## TEC-09

### O que foi feito
Quatro jobs: `testes` e `build` juntos, `publicar` e `emulador`. Aviso do APK em 50 MB.

### Decisões
- Antes: testes 292 s, APK 251 s, um depois do outro; APK em 11,0 min. Meta: até 10; estimativa: uns 7.
- `publicar` falhou: rode de novo só ele, no mesmo dia. Se o artefato já foi apagado ou venceu, rode também o `build`.

### Banco
Não muda.

### Casos de teste
- CT-251 · emulador · execução do Actions · `testes` e `build` ao mesmo tempo; a release `teste` só muda com os dois verdes; o artefato dos APKs some no fim
- No emulador: igual.

### O que os testes não cobrem
O workflow: conferido só como YAML; a 1ª execução é a prova.

### Post-mortem
- Custou mais: o destino do artefato quando só um job roda de novo.
- Evitaria: nada a apontar.
- Falta: medir os tempos na 1ª execução.
