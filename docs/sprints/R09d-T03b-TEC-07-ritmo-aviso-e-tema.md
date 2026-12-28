# R09d + T03b + TEC-07: ritmo, aviso do lance e tema claro

## O que foi feito
**R09d.** Guardar um lance mostra "guardado", o caminho até a próxima pergunta e só então as sugestões; um toque no tabuleiro pula. Lance que não estava à vista pergunta antes de gravar; o que perde 5 pontos ou mais mostra "não é recomendado" e as melhores. "perde N" virou "+0.3 → +2.5" em todas as telas.
**T03b.** Velocidades novas e "Treino · <tipo>" embaixo do nome.
**TEC-07.** Claro de fábrica; "Aparência" em Configurações.

## Decisões
- Durações só em `RitmoDaMontagem` (padrão 500/900/1200 ms); zero só quando o teste ou o cenário pede.
- "guardado" aparece com o movimento; os 0,9 s contam depois que a peça chega.
- O tabuleiro da montagem anima em 0,5 s também em "Voltar" e "Pular este": o pacote não deixa mudar por movimento.
- Posição a que se chega por outra ordem de lances: "Agora, outra linha.".
- O ✓ das opções de Configurações vai no texto (também no tempo e nas linhas): o do botão partia "Escuro" em 320 de largura.
- Capturas "-escuro": `abrirApp` põe "Igual ao celular" quando o cenário escurece o celular.

## Banco
Não muda (versão 4).

## Casos de teste
- CT-187 · ambos · Montar com ajuda, "+" numa sugestão · a peça anda, "guardado" fica à vista e depois vem o adversário
- CT-188 · ambos · guardar um lance cuja próxima pergunta é de outra linha · "Agora, outra linha." e a posição de onde ela sai; tocar no tabuleiro pula
- CT-189 · ambos · jogar um lance do "Mais N" fechado · pergunta com a avaliação; "Guardar" grava, "Escolher outro" não
- CT-190 · ambos · jogar um lance que perde vantagem · "não é recomendado", avaliação de antes e depois, "+" guarda uma sugestão
- CT-191 · celular · treinar em 1x, 2x e 3x · 1x mais calmo; 2x igual ao 1x de antes
- CT-192 · emulador · abrir treinos de tipos diferentes · "Treino · <tipo>" embaixo do nome
- CT-193 · emulador · Configurações, trocar o tema · muda na hora e fica guardado
- CT-194 · celular · celular no escuro, app no Claro, fechar e abrir · abre claro, com a hora e os botões do Android legíveis
- No emulador: 104, 137 a 141; o ritmo só se sente no celular.

## O que os testes não cobrem
- O instante de abertura e as barras do Android (CT-194).
- `montar_de_verdade`, com o Stockfish nativo e o ritmo do app: só no Actions.

## Post-mortem
- Custou mais: a altura fixa embaixo do tabuleiro para a pergunta, a espera e os 2 avisos.
- Evitaria: rodar todos os testes de Configurações logo que a seção nova entrou.
- Ajudou: rodar os cenários na sessão, com a captura simulada, antes de enviar.
