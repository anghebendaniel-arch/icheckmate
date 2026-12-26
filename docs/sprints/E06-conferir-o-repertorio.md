# E06: Conferir o repertório com o Stockfish

## O que foi feito
"Conferir com o Stockfish" no "⋮" do cartão e do estudo. A tela confere os lances da pessoa um por um (0,2 s; 3 s nos suspeitos) e lista na hora os que perdem vantagem, pela régua do Lichess. Dá para parar, sair e continuar depois. Tocar num lance mostra os 2 lances no tabuleiro, "Manter" e "Abrir no estudo".

## Decisões
- O andamento é um controle à parte, da tela da lista: a tela do lance por cima não o para.
- Interrompido, o lance é refeito inteiro; nada parcial é gravado.
- O motor é desligado no começo da volta (seta, botão ou gesto), só se a escolha guardada for desligado. O `dispose` só para e guarda.
- Faltantes apagados: a conferência conta como terminada naquela hora, na volta do estudo ou ao abrir a tela.
- Lance novo entra no grupo pela ordem da árvore, não no fim.
- Só com mantidos, o quadro diz "Nenhum lance perde vantagem", e a lista os mostra.

## Banco
Não muda (versão 4). O resultado fica em `conferencias/<id>.json`, na pasta de suporte.

## Casos de teste
- CT-139 · emulador · "⋮" do cartão · a tela diz quantos lances e quanto tempo, sem começar
- CT-140 · emulador · "Começar" · os erros entram na lista durante a conferência
- CT-141 · emulador · fim da conferência · 5 lances, em 3 grupos, com a perda e o melhor lance
- CT-142 · emulador · abrir um lance e o estudo · 2 setas; o estudo abre com o motor ligado; o lance gravado vira "1 lance novo"
- CT-143 · emulador · parar, manter, desfazer, sair e continuar, tema escuro · nada se perde
- CT-144 · emulador · repertório sem erro, com lances novos, e o "?" · "Nenhum lance perde vantagem", "2 lances novos" e a explicação
- CT-145 · emulador · Stockfish de verdade · acha o 2… g6
- CT-146 · celular · conferir o "Índia do Rei Supi", sair do app no meio e fechá-lo antes do fim · a tela não apaga, continua de onde parou; anote o tempo total
- No emulador: capturas 92 a 98 novas; 08, 27 e 36 mudadas (o item no menu).

## O que os testes não cobrem
O tempo real e a tela que não apaga (CT-146). O Kotlin do canal e o Stockfish nativo só rodam no Actions; os cenários 92 a 98 foram ensaiados aqui, sem as imagens.

## Política e loja
Nenhuma permissão, nada sai do aparelho. A política cita a conferência guardada (site/privacidade.html, 26/12); ela entra no backup do Android.

## Post-mortem
- Custou mais: os testes de tela; um travou por gravar no banco com o app aberto, sem quadros.
- Evitaria: usar desde o início a gravação com quadros de `abrirEstudo`.
- Ajudou: o controle sem tela, testado em 1 s.
