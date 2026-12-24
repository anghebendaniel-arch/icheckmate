# T08 + T11 + T16 + T19 + T06b · Escolher o que treinar

## O que foi feito
- **T08, T11:** "A rever" e "Novos" na folha "Treinar"; o app joga até a 1ª pergunta.
- **T16:** tamanho 20, 50 ou Tudo, guardado; acaba no fim da linha; "Continuar" pede os que faltaram, também depois de "Repetir os N".
- **T19:** "Treinar o ramo mais fraco" no fim e no treino antigo.
- **T06b:** fila única das respostas que não gravaram; "último hoje" muda ao voltar ao app.

## Decisões
- O motor simula o resto do treino para saber onde o tamanho corta; o total é recontado a cada escolha.
- A rodada leva tipo e rótulo; o nome do ramo usa a coluna `desde`.
- Aceito: se só o treino A falhar e o B gravar o mesmo lance na mesma passada, a resposta de A entra depois e vira a última vez.
- Abrir um treino antigo não tenta os pendentes.
- A lista e o gráfico são relidos na volta de um treino antigo, que pode ter criado um do ramo.

## Banco
Não muda (versão 4); `banco.g.dart` só no comentário. Um APK anterior abre o banco, mas não lê os tipos novos.

## Casos de teste
- CT-085 · emulador · abrir a folha com treino gravado · 4 opções com os totais e o tamanho 50 marcado
- CT-086 · emulador · "A rever" · o app joga até a 1ª pergunta; depois de acertar tudo, a opção fica apagada
- CT-087 · emulador · "Novos" · pede só os 5 lances nunca respondidos
- CT-088 · emulador · tamanho 20 e "Continuar" · acaba no fim da linha, com 21 lances; "Continuar" pede os 5 que faltam
- CT-089 · emulador · "Treinar o ramo mais fraco" · o ramo com mais lances para rever; pede todos os lances dele
- CT-090 · emulador · "Treinos anteriores" depois de um "A rever" · o tipo de cada treino
- CT-091 · celular · folha do "Índia do Rei Supi", tamanho 20, treinar e "Continuar" · a folha abre sem demora, e os números batem
- CT-092 · celular · treinar, deixar o app nos recentes e abrir no dia seguinte · o cartão diz "último ontem"
No emulador: as capturas 60 a 63, mais a 45 e a 58 mudadas, comparadas pelo chat com o mockup.

## O que os testes não cobrem
- Demora da folha com um repertório real no celular (CT-091).
- Cenários ensaiados na sessão, sem o Android e sem as fotos.

## Post-mortem
- Custou mais: contar linhas e lances do bloco com transposições e escolhas da pessoa.
- Um teste de tela achou a lista antiga na volta do ramo; o plano não previa.
- Evitaria: testes escritos só depois de todo o código.
