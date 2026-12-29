# C02b3: Análise em segundo plano, com notificação (29/12/2026)

## O que foi feito
- Um serviço do Android (Kotlin, sem pacote novo) mantém o app acordado durante a análise; a conta segue no Dart.
- Notificações do andamento, da "pronta" e da "parou"; o toque abre a análise por cima do que estiver aberto.
- "Voltar" na tela inicial, com a análise rodando, só tira o app da frente.
- Quadros 1 e 2 novos. `limpar`, repetido no .arb, ficou um só.

## Decisões
- O canal só responde "ligou" depois do `startForeground`; parar antes disso encerra o pedido.
- O toque espera também as telas que gravam e se fecham (`semSerCoberta`): cobertas, elas ficariam presas.
- Notificação arrastada só volta ao começar ou continuar (Daniel, 29/12).
- As capturas 142 a 151 usam um serviço falso ligado.

## Banco
Não muda.

## Casos de teste
- CT-206 · celular · "Começar" pela 1ª vez, e negar as notificações · a análise roda; sair e voltar mostra que ela andou
- CT-207 · celular · sair do app com a análise rodando e apagar a tela por 5 minutos · o número subiu, e a notificação acompanha
- CT-208 · celular · "Parar" na notificação · ela some; no app, "Parado em…"
- CT-209 · celular · deixar terminar com o app fora da tela · aviso com som e as frases; tocar abre a Análise completa
- CT-210 · celular · "voltar" na tela inicial com a análise rodando · o app sai da frente, e a análise segue
- CT-211 · celular · tirar o app dos recentes · a notificação some; ao abrir, "Parado em…", sem perder o já visto
- CT-212 · celular · com a análise rodando, treinar e ligar o Stockfish no Tabuleiro livre · como antes
- CT-213 · emulador · servico_de_verdade · liga, atualiza e desliga, sem erro

No emulador: mudam 143 (linhas novas) e 144 ("Pode sair do app."); `servico_de_verdade` não captura.

## O que os testes não cobrem
- O Kotlin compilou e passou no lint numa cópia, com o SDK na sessão; rodar, só no Actions e no celular.
- Só no celular: a pergunta, as notificações, o som, a tela apagada, o limite de 6 h e o Android destruindo a tela.

## Política e loja
- Quatro permissões novas (serviço em primeiro plano, o tipo dataSync, notificações, processador acordado). Página atualizada; nada novo sai do aparelho.
- Na Play Console: declarar o serviço (dataSync), com descrição e vídeo.
- Ícone insights, do Material (Apache 2.0), na tela de licenças.

## Post-mortem
- O que custou mais: abrir pelo toque com outra tela gravando, e o Gradle da cópia (três tentativas com o espelho do Maven).
- O que evitaria: um roteiro pronto do espelho; o caminho está em docs/aprendizados.md.
- `telasOcupadas` é contador global: tela nova que grava e se fecha precisa do `semSerCoberta`.
