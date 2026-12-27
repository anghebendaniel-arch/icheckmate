# T22: Aviso no lance fora do repertório e tratar no fim do treino

## O que foi feito
A peça errada vai, leva o ✗ e volta; embaixo da mensagem, a avaliação e, se o lance também é bom, "Rever no fim"; a lista com posições, setas e etiquetas; a tela da posição, com "Guardar … também", DESFAZER e "Montar daqui com ajuda".

## Decisões
- A fase continua "sua vez" com a peça fora: só o tabuleiro não aceita lance.
- A avaliação não passa pelo motor do bloco: ele avisa depois de cada pedido, e a dela é refeita para ficar na frente.
- Falhou no meio: as etiquetas que chegaram ficam; as outras somem e são tentadas na próxima abertura da lista.
- A ordem nova é só da lista: "Repetir os N" e o ramo mais fraco não mudam.
- Seta do lance já guardado: verde, também em treino antigo.
- Junto, da R09c: caixa da avaliação na largura dela e nome da variante sem repetir o de agora.

## Banco
Não muda (versão 4). A marca e as avaliações ficam na memória.

## Casos de teste
- CT-163 · ambos · treinar e errar um lance · a peça vai, leva o ✕ e volta; a mensagem fica
- CT-164 · ambos · errar com um lance bom · mostra a avaliação, "Também é bom" e "Rever no fim"
- CT-165 · ambos · errar com um lance ruim · mostra quanto perde, sem "Rever no fim"
- CT-166 · ambos · marcar, terminar o treino e abrir a lista · o marcado vem primeiro, com as duas setas
- CT-167 · ambos · abrir o item e tocar em "Guardar … também" · fica guardado, e DESFAZER tira só ele
- CT-168 · ambos · depois de guardar, "Montar daqui com ajuda" e X · volta à mesma posição, com o treino embaixo
- CT-169 · emulador · abrir a lista de um treino antigo · as etiquetas aparecem uma a uma
- CT-170 · celular · treinar em 3x, errando alguns lances · a avaliação chega rápido e nada trava
- No emulador: as sete capturas novas; mudam a 47, a 49, a 53, a 58, a 63, a 89, a 102, a 103 e a 111.

## O que os testes não cobrem
O Stockfish nativo na avaliação do treino e o tempo dela no celular (CT-170). O ✕ não tem captura, e a CT-169 é provada só em teste de tela. Os cenários do treino e da montagem passaram num ensaio aqui, menos os que precisam do aparelho.

## Post-mortem
- Custou mais: os testes das duas telas novas e a navegação da montagem de volta ao treino.
- Evitaria: supor que dois toques rápidos caem na mesma gravação; o teste mostrou duas.
- Ajudou: ensaiar os cenários no computador e olhar as imagens antes do Actions.
