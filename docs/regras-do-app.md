# Regras do app

Uma linha por regra de comportamento do iCheckmate, agrupadas por assunto, com o ID da sprint que criou ou mudou a regra entre parênteses no fim. Quando uma sprint muda uma regra, muda a linha aqui no mesmo commit. Vale o que está aqui; resumo de sprint é histórico.

Formato de uma linha: `- O treino na velocidade 2x responde ao seu lance na metade do tempo da 1x (T03)`.

## Contradições e dúvidas
Quando duas regras se contradizem, a dúvida entra aqui e vai para "Decisões em aberto" do docs/ESTADO.md até o Daniel decidir.

## Barra de baixo
- O app abre em Meus treinos, com a barra de baixo Meus treinos · Tabuleiro livre · Configurações (R01).
- Trocar de botão não perde o que estava na outra tela (o Tabuleiro livre guarda a linha jogada) (R01).
- O "voltar" do Android em Tabuleiro livre ou Configurações volta para Meus treinos; em Meus treinos, fecha o app; com um diálogo aberto, fecha só o diálogo (R01).

## Meus treinos
- Sem repertórios fora da lixeira: tabuleiro inicial pequeno e apagado, "Nenhum repertório ainda" e o convite para tocar em "Criar"; sem pesquisa nem filtro (R01).
- "Criar" abre "Novo repertório": Nome (até 60, uma linha), Descrição (opcional, até 200, aceita quebra de linha) e Brancas | Pretas, que começa em Brancas (R01).
- Nome e descrição perdem os espaços das pontas; nome vazio ou só com espaços desliga "Criar" e "Salvar"; nome repetido é permitido; descrição vazia vira '' (R01).
- "Criar" e "Salvar" desligam enquanto gravam (toque duplo não grava duas vezes). "Cancelar", tocar fora ou o "voltar" não gravam; durante a gravação ficam desligados e o diálogo não fecha (R01, R01c).
- Gravação que falha: aviso "Não foi possível salvar. Tente de novo.", o erro vai ao capturador do app e o diálogo fica aberto com o texto digitado (R01).
- O banco não abre: a lista mostra "Não foi possível abrir os repertórios." e o erro vai ao capturador do app (R01).
- Cartão: mini tabuleiro na posição inicial do lado da cor (pretas embaixo nos de pretas), nome, descrição (até 2 linhas; some se vazia) e "● <cor> · nenhum lance ainda" (R01).
- Ordem alfabética sem diferença de maiúscula e acento; nomes iguais, o mais antigo primeiro (depois, o menor id) (R01).
- Pesquisa filtra enquanto digita, no nome e na descrição, em qualquer parte, sem diferença de maiúscula e acento, sem contar os espaços das pontas; vale junto com o filtro Todos | Brancas | Pretas. Nada achado: "Nenhum repertório encontrado." Pesquisa e filtro não são guardados (R01).
- Tocar num cartão mostra "O estudo do repertório chega na próxima versão." (provisório até a R02) (R01).
- "⋮" → "Editar nome e descrição": mesmo diálogo, "Editar repertório" e "Salvar", sem a cor (a cor não muda depois de criado); muda o atualizado_em, não o criado_em (R01).
- "⋮" → "Mover para a lixeira", sem confirmação: o cartão some e o aviso "“<nome>” foi para a lixeira" fica 5 s com DESFAZER, que devolve o cartão como estava. O 2º aviso troca o 1º, e o 1º fica na lixeira. Nada é apagado de vez (R01).
- Repertório na lixeira não aparece em Meus treinos nem na pesquisa; a lixeira não muda o atualizado_em (R01).
- Os repertórios entram no backup automático do Android (conta Google da pessoa) e voltam ao reinstalar ou trocar de celular (R01c).
- Os repertórios ficam no banco do aparelho: fechar e abrir o app, ou instalar o APK de teste por cima, não apaga nada (R01).

## Configurações
- Seção "Sobre" com "Licenças" e "Versão" (POL-01).
- "Licenças" abre a tela de licenças do Flutter com "iCheckmate", a versão, o texto da GPL-3 com o endereço do código-fonte, todos os pacotes e a base de aberturas do Lichess (CC0) (POL-01).
- "Versão" mostra "<versão> (build <número>)" lida do app instalado; sem leitura, fica sem subtítulo (POL-01).

## Tabuleiro livre e nome da abertura
- O Tabuleiro livre (barra de baixo) mostra o tabuleiro na posição inicial, brancas embaixo, e o texto "Posição inicial" abaixo dele; título "Tabuleiro livre" (TEC-02, R01).
- O tabuleiro aceita lances legais dos dois lados, tocando a peça e a casa ou arrastando; promoção com a peça que a pessoa escolher (TEC-02).
- A cada lance, o texto mostra "<ECO> <nome>" da última posição da linha que está na base do Lichess (busca pela posição, então vale por transposição); se a linha sair da base, continua o último nome achado; antes do 1º nome, "Posição inicial" (TEC-02).
- Enquanto a base carrega, o texto fica "Posição inicial" e o tabuleiro já aceita lances; ao terminar, o nome é calculado para a linha já jogada (TEC-02).
- Xeque-mate, afogamento ou material insuficiente: o tabuleiro para de aceitar lances e o texto continua com o último nome (TEC-02).
- "Recomeçar" volta o tabuleiro à posição inicial e o texto a "Posição inicial" (TEC-02).
