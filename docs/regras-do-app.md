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
- Sem repertórios fora da lixeira: tabuleiro inicial pequeno e apagado, "Nenhum repertório ainda", o convite para começar por um repertório pronto ou tocar em "Criar", para montar um ou importar um arquivo PGN, e o botão "Ver repertórios prontos"; sem pesquisa nem filtro. Se não couber (deitado, fonte grande), rola (R01, P01b, R05).
- "＋ Criar" abre um menu logo abaixo do botão: "Novo repertório", "Montar com ajuda" (R09b, ver "Montar com ajuda"), "Repertórios prontos" (R05, ver "Repertórios prontos") e "Importar arquivo PGN" (P01b, ver "Importação de PGN").
- "Novo repertório": Nome (até 60, uma linha), Descrição (opcional, até 200, aceita quebra de linha) e Brancas | Pretas, que começa em Brancas (R01).
- Nome e descrição perdem os espaços das pontas; nome vazio ou só com espaços desliga "Criar" e "Salvar"; nome repetido é permitido; descrição vazia vira '' (R01).
- "Criar" e "Salvar" desligam enquanto gravam; dois toques, mesmo antes do próximo quadro, gravam uma vez e fecham só o diálogo (P03c). "Cancelar", tocar fora ou o "voltar" não gravam; durante a gravação ficam desligados e o diálogo não fecha (R01, R01c).
- Gravação que falha em "Novo repertório" ou "Editar repertório": "Não foi possível salvar. Tente de novo." dentro do diálogo, acima dos botões (à vista com o teclado aberto), até tocar em "Criar" ou "Salvar" de novo; o erro vai ao Diagnóstico, em Repertórios, e o diálogo fica aberto com o texto digitado (R01, TEC-03, P03c).
- O banco não abre: a lista mostra "Não foi possível abrir os repertórios." e o erro vai ao Diagnóstico, em Repertórios (R01). Banco gravado por uma versão mais nova do app: no lugar do aviso, "Atualize o iCheckmate" com a explicação de que os repertórios continuam guardados, sem o botão "Criar"; o arquivo não muda e o erro também vai ao Diagnóstico, em Repertórios (TEC-03).
- Cartão: mini tabuleiro na capa do repertório, do lado da cor (pretas embaixo nos de pretas), sem coordenadas e com o último lance marcado; nome, descrição (até 2 linhas; some se vazia) e "● <cor> · <N> posições" ("1 posição"; sem lances, "nenhum lance ainda") (R01, R02b).
- Embaixo, com lances no repertório, os treinos: "N treinos · último hoje", a barra e "N certos · N a rever", ou "Ainda não treinado" (ver "Treinos guardados"); abaixo, os lances na revisão ou quando os próximos voltam (ver "Revisão do dia") (T06, T07).
- Faixa "Revisão do dia", o 1º item da lista, só com o filtro "Todos" e a pesquisa vazia (ver "Revisão do dia") (T07).
- Os resumos (capa e contagem) não abrem: o erro vai ao Diagnóstico, em Repertórios, e o cartão fica com a posição inicial e só "Brancas"/"Pretas", sem contagem; enquanto carregam, também só a cor (R02b).
- Ordem alfabética sem diferença de maiúscula e acento; nomes iguais, o mais antigo primeiro (depois, o menor id) (R01).
- Pesquisa filtra enquanto digita, no nome e na descrição, em qualquer parte, sem diferença de maiúscula e acento, sem contar os espaços das pontas; vale junto com o filtro Todos | Brancas | Pretas. Nada achado: "Nenhum repertório encontrado." Pesquisa e filtro não são guardados (R01).
- Tocar num cartão abre o estudo do repertório (dois toques rápidos abrem um só); o ← da barra e o "voltar" do sistema voltam para Meus treinos com a pesquisa e o filtro como estavam (R02b).
- "Criar" no "Novo repertório" grava e abre o estudo do repertório novo; "Salvar" do "Editar repertório" só fecha o diálogo (R02b).
- "⋮" → "Treinos anteriores", o 1º item: a lista dos treinos do repertório; apagado sem treino ou se a leitura falhou. Abrir tira o aviso, com o DESFAZER dele (T18).
- "⋮" → "Conferir com o Stockfish", logo depois: abre "Conferir lances"; apagado sem posições ou se o resumo não abriu (ver "Conferir o repertório") (E06).
- "⋮" → "Editar nome e descrição": mesmo diálogo, "Editar repertório" e "Salvar", sem a cor (a cor não muda depois de criado); muda o atualizado_em, não o criado_em (R01).
- "⋮" → "Mover para a lixeira", sem confirmação: o cartão some e o aviso "“<nome>” foi para a lixeira" fica 5 s com DESFAZER, que devolve o cartão como estava. O 2º aviso troca o 1º, e o 1º fica na lixeira. Nada é apagado de vez (R01).
- Repertório na lixeira não aparece em Meus treinos nem na pesquisa; a lixeira não muda o atualizado_em (R01).
- Os repertórios entram no backup automático do Android (conta Google da pessoa) e voltam ao reinstalar ou trocar de celular (R01c).
- Os repertórios ficam no banco do aparelho: fechar e abrir o app, ou instalar o APK de teste por cima, não apaga nada (R01).

## Árvore do repertório (R02a; tela na R02b)
- A árvore guarda posições e lances por repertório; uma posição por repertório, por qualquer caminho: transposição é um nó só (R02a).
- A chave da posição são os 4 primeiros campos do FEN (`chaveDaPosicao`, a mesma da base do Lichess); a casa de en passant só entra quando a captura é legal (R02a).
- Repertório sem lances não tem posição; a inicial (raiz) nasce com o 1º lance e sai quando fica sem lances (R02a).
- Lances de uma posição ficam na ordem de gravação (começa em 1, a próxima é a maior + 1; buracos depois de apagar são normais); a ordem não aparece na tela: serve ao ▶ e ao PGN (R02a).
- Repertório de pretas grava os lances das brancas também; não há trava por cor (R02a).
- Roque gravado sempre com o rei na casa final (e1g1), venha como vier (e1h1 também vale); promoção com a peça (e7e8q, e8=Q) (R02a).
- Jogar um lance: já guardado só navega; novo grava na hora (destino novo ou transposição); ilegal não grava (R02a).
- Lance que repete uma posição anterior (o destino já está na árvore e dele se chega à posição de origem, direto ou por outro caminho) não entra; o estudo mostra "Esse lance repete uma posição anterior e não entra no repertório." (R02a, R02b).
- "N posições" do cartão: todas as posições menos a inicial (0 sem lances); "posições depois": as alcançáveis a partir da posição, transposição contada uma vez (R02a).
- Caminho mais curto até uma posição: o de menos lances; no empate, o de menor ordem de gravação, lance a lance a partir da inicial (R02a).
- "Também se chega aqui por …": só quando chegam 2 ou mais lances à posição; é o caminho mais curto que termina por outro lance (R02a).
- Capa: a posição escolhida, se ainda está na árvore; se não, a automática: da inicial, seguir enquanto há um lance só, parando antes de um plano; sem lances, a inicial. O mini tabuleiro marca o último lance de verdade do caminho mais curto até ela (R02a, R08a).
- O desfazer de um ramo apagado só vale se o repertório não mudou depois (outro lance gravado, outro ramo apagado ou um comentário mudado); se mudou, nada volta (R02c, P03).
- Apagar um lance tira também o que deixar de se alcançar sem ele; posição que ainda se alcança por outro caminho fica, com o que vem depois. A quantidade de posições não conta a inicial e conta o destino do lance quando ele sai (R02a).
- Desfazer o apagar põe de volta as mesmas linhas e o atualizado_em de antes; se o mesmo lance foi gravado de novo, nada muda e o erro chega a quem pediu (R02a).
- Gravar lance, comentar, apagar ramo e desfazer só em repertório ativo: na lixeira ou inexistente, erro e nada muda (R02a).
- Gravar lance, apagar ou mudar um comentário muda o atualizado_em do repertório; escolher a capa não muda (R02a, P03).
- Comentário: um por lance, opcional, sem limite de tamanho; na transposição, cada lance que chega à posição tem o seu (P03).
- O comentário é limpo antes de gravar: quebras viram LF, espaços e linhas vazias saem das pontas, `{` vira `(` e `}` vira `)` (as chaves delimitam o comentário no PGN); vazio apaga o comentário. Texto igual ao gravado não grava nada nem muda o atualizado_em (P03).
- Apagar um ramo leva os comentários dele e o desfazer os devolve; mover para a lixeira e voltar não os muda (P03).
- Lixeira não apaga a árvore e restaurar devolve tudo; apagar o repertório de vez apaga a árvore junto (R02a).
- Antes de abrir um banco de versão anterior, o app copia o arquivo para `icheckmate-antes-da-migracao.sqlite` na mesma pasta (a anterior só sai com a nova pronta); se a cópia falhar, o erro vai ao Diagnóstico, em "Cópia antes de atualizar", e o app abre assim mesmo. Restaurar a cópia: sem tela, só manual (R02a).

## Importação de PGN (P01a, P01b, P02)
- "Importar arquivo PGN" abre o seletor do Android, com todos os arquivos. Voltar sem escolher: nada acontece. Do toque no item até o fim da leitura, a tela não aceita toques nem o voltar; "Lendo o arquivo…" só 1 s depois da volta do seletor. O app lê no máximo 2 MB + 1 byte e não deixa cópia no cache (P01b, P01c).
- Arquivo que não serve: "Não foi possível importar" sobre Meus treinos, com o motivo e "Nada foi importado.": lance ilegal (com o jogo e o lance), sem lances, mais de 2 MB, mais de 10.000 lances guardados. O sistema não entregou o arquivo: "Não foi possível abrir o arquivo.", e só esse erro vai ao Diagnóstico, em Outros (P01b).
- Tela "Importar repertório", em tela cheia: nome do arquivo, resumo (posições, comentários, transposições juntadas e, se houver, avisos, fechados até um toque, na ordem do leitor), nome, descrição e cor. Desenho em docs/mockups/P01b.md. A extensão mostrada é a que o seletor devolve e pode vir trocada (P01b).
- Nome inicial: o Event; sem ele, o nome do arquivo sem a extensão; cortado em 60 caracteres. Vazio desliga "Importar". Nomes podem repetir: importar o mesmo arquivo duas vezes cria dois repertórios (P01b).
- Cor: a sugerida já vem marcada e a pessoa pode trocar; a linha abaixo dos botões diz em quantas posições cada lado tem mais de um lance e não muda com a troca. Empate, inclusive 0 a 0: nenhuma cor marcada e "Importar" desligado até escolher (P02).
- Nada é gravado antes do "Importar", que grava o repertório, as posições e os lances de uma vez (falha em qualquer ponto: nada fica) e abre o estudo; o ← do estudo volta a Meus treinos. Enquanto grava, "Importando…", campos só de leitura e não dá para sair. Falha: a linha de erro acima dos botões, e o erro vai ao Diagnóstico, em Repertórios (P01b).
- "Cancelar", ← e o voltar do Android saem da tela sem gravar e sem perguntar (P01b).
- Comentários importados passam pela mesma limpeza dos digitados. Capa: nenhuma escolhida, vale a automática (P01b).
- Símbolos soltos de avaliação de outros programas ("+-", "-+", "=", "+=", "=+", "+/-", "-/+", "±", "∓", "∞") e "e.p." são aceitos e ignorados (P01b).
- Lê o PGN e o texto puro do Chess Prep e PGN de outros lugares; arquivo em UTF-8 ou, se o UTF-8 for inválido, Latin-1; o BOM do começo sai; CRLF e LF valem igual (P01a).
- O texto de lances é conferido palavra a palavra (fora do cabeçalho, das chaves e das linhas que começam com ";" ou "%"): número de lance, lance com sinais grudados (`e4!?`, `Qg7#`, `e8=Q+`), NAG, resultado e parênteses valem; o resto ("3. Cf3", "Nf3xyz") é lance ilegal (P01a).
- A árvore lida segue as regras do estudo: transposição é um nó só, um lance por origem e uci, roque com o rei na casa final, promoção com a peça; ordem a partir de 1, na ordem em que o lance sai daquela posição pela 1ª vez no texto (P01a).
- Lance ilegal, que não se entende, nulo (`--`, `Z0`, `0000`, `@@@@`) ou promoção sem peça: erro com o número do jogo e o lance numerado ("12… Kg8"); nada é devolvido pela metade (P01a).
- Lance que repete uma posição anterior não entra; a linha continua da posição de destino, com aviso (P01a).
- "Trocar esperas por planos": com uma cor escolhida e pelo menos uma ida e volta do rei do adversário que vira plano, o cartão aparece com a chave ligada ("42 idas e voltas do rei branco viram 14 planos."; o 1º número são os lances do rei que saem). Ligada, "Importar" grava os planos; desligada, os lances do rei. Trocar a cor recalcula; a chave fica como está até sair da tela, e não é guardada. O resumo e a linha da sugestão são sempre os do arquivo. Desenho em docs/mockups/R08.md (R08b).
- Vira plano a sequência "lance quieto do rei, um lance da pessoa, lance quieto do rei…" (sem captura, roque, comentário nem xeque), sem bifurcação nem transposição no meio, com 2 ou mais lances do rei, em que ele volta a uma casa onde já esteve. Os lances da pessoa são refeitos com o rei parado e têm de ser legais; posição refeita que já existe na árvore não serve; se vem mais coisa depois, a sequência só vale até onde a posição refeita é a do arquivo. Vale a maior sequência possível; os lances do rei que sobram ficam normais (R08b).
- Se a troca falha, o arquivo continua importável, sem o cartão, e o erro vai ao Diagnóstico ("Importar repertório"). Repertório já importado não é convertido (R08b).
- Nome: o 1º Event do arquivo sem espaços nas pontas; ausente, vazio ou "?" fica sem nome (a tela usa o nome do arquivo) (P01a).
- Vários jogos no mesmo arquivo entram na mesma árvore, em ordem. Jogo que começa fora da posição inicial (FEN diferente ou inválido, outra variante) fica de fora, com aviso. Sem nenhum lance (arquivo vazio, só espaços, só cabeçalho, nenhum jogo que sobrou): erro (P01a).
- Comentário: o texto entre chaves logo depois do lance; vários seguidos viram um, separados por espaço; sem espaços nas pontas e sem os comandos entre colchetes (`[%cal …]`, `[%clk …]`); vazio fica sem comentário (P01a).
- O mesmo lance com comentários diferentes por dois caminhos: fica o 1º não vazio, com aviso. Comentário antes do 1º lance do jogo ou de uma variante, ou de um lance que repete: fica de fora, com aviso (P01a).
- NAGs e resultado não mudam nada e não geram aviso (P01a).
- Cor sugerida: conta, na árvore juntada, as posições com 2 ou mais lances, pela cor de quem joga; o repertório é da cor que ramifica menos; empate, inclusive 0 a 0, fica sem sugestão (P01a, regra da P02).

## Repertórios prontos (R05)
- 10 cursos dentro do app, 4 de brancas e depois 6 de pretas, na ordem do catálogo, com explicações em português e planos. Funcionam sem internet. Desenho em docs/mockups/R05.md.
- Abrem pelo "＋ Criar" ou, sem repertórios, pelo botão da tela vazia (dois toques abrem uma lista só). O DESFAZER da lixeira sai.
- Tocar num curso abre a tela dele (dois toques abrem uma só): capa, números, descrição e o que tem dentro. Voltar sem adicionar: a lista está no mesmo lugar da rolagem.
- "Adicionar aos meus treinos" grava de uma vez um repertório comum, com o nome e a cor do curso, as explicações, os planos e a descrição "Do OpenRep (CC BY-SA 4.0), traduzido." ou "Do iCheckmate (CC BY-SA 4.0).", e abre o estudo dele. O ← do estudo volta a Meus treinos, não à lista. Capa automática. Depois disso, editar, comentar, exportar e apagar são os de sempre.
- Enquanto adiciona: "Adicionando…", botões apagados, e nem o ← nem o voltar do Android valem. Dois toques gravam uma vez.
- Falha ao adicionar (ler, trocar pelos planos ou gravar): "Não foi possível salvar. Tente de novo." acima do botão, nada fica gravado, e o erro vai ao Diagnóstico. Nunca grava um curso sem os planos.
- "Já tenho": um repertório fora da lixeira com o mesmo nome, letra por letra, e a mesma cor, também se foi a pessoa que o criou; renomeado, deixa de contar. Na lista, "Nos seus treinos"; no curso, "Abrir o que já tenho" (o mudado por último; empate, o de maior id; dois toques abrem um estudo só) e "Adicionar outra cópia". A tela do curso acompanha os repertórios até o toque num dos botões.
- O catálogo não abre: "Não foi possível abrir os repertórios prontos.", e o erro vai ao Diagnóstico; voltar e entrar tenta de novo. O banco não abre: a lista aparece sem as marcas, e o erro já foi ao Diagnóstico por Meus treinos.
- O crédito dos textos aparece no fim da lista, embaixo do botão do curso, na descrição gravada e em Licenças.

## Exportação de PGN (P04)
- "Exportar PGN" fica no menu do cartão, entre "Editar nome e descrição" e "Mover para a lixeira", e no "⋮" do estudo. Sem comentários no repertório, abre direto a tela "Salvar" do Android, com "<nome do repertório>.pgn"; com pelo menos um, antes vem a janela com a chave "Incluir comentários", ligada.
- Planos: entram como lances do rei do adversário, que sai de casa numa espera e volta na seguinte ("5. Kh1 d6 6. Kg1 a6"). A casa: a do lado, na direção da borda mais próxima; depois, as outras legais, da a1 à h8. O plano de 1 passo leva também a volta do rei, e o último passo sozinho depois de uma bifurcação também. A janela conta as posições e os comentários da árvore que vai ao arquivo (R08b).
- Plano que não cabe (sem casa que sirva para tudo o que vem depois) fica fora, com o que só se alcança por ele: "PGN salvo. 1 plano ficou de fora." / "PGN salvo. 3 planos ficaram de fora." (um por sequência); se todos cabem, "PGN salvo.". Antes de deixar um plano fora por cair numa posição que a árvore já tem, tenta as outras casas do rei (R08b).
- Importar de volta o arquivo exportado devolve os mesmos planos, salvo cinco casos, em que nenhum lance se perde. Voltam como lances normais do rei: plano com 2 lances guardados depois da mesma espera; com número ímpar de passos e mais lances do adversário depois; com mais lances do adversário depois, se o rei ainda podia rocar; e planos que se encontram, ou encontram outra linha, por transposição. E um lance normal do rei encostado num plano pode voltar dentro do plano (R08b).
- Salvou: "PGN salvo.". Voltou sem salvar ou cancelou a janela: nada. Falhou: "Não foi possível exportar. Tente de novo.", e o erro vai ao Diagnóstico, em Outros.
- No cartão, repertório sem lances: "Este repertório ainda não tem lances."; árvore que não abre: "Não foi possível abrir o repertório.", com o erro em Repertórios.
- Do toque até o fim, a tela não aceita toques nem o voltar (a janela aceita): dois toques abrem um "Salvar" só.
- O arquivo: 7 linhas de cabeçalho (Event com o nome, Site "iCheckmate", Date com o dia do aparelho, Round, White e Black "?", Result "*"), uma linha vazia e a árvore numa linha só, como o Chess Prep; UTF-8 sem BOM, LF. A cor e a descrição não vão.
- O 1º lance de cada posição, pela ordem de gravação, é a linha principal; os outros são variantes. Comentário entre chaves, depois do lance, numa linha só.
- Transposição: cada caminho que chega à posição repete a continuação inteira. Ciclo: a linha para na posição que já está no caminho. Se o arquivo passaria de 2 MB (bytes do UTF-8, com o cabeçalho), cada continuação sai só na 1ª vez em que a posição aparece, para o iCheckmate conseguir reimportar.
- Nome do arquivo: `\ / : * ? " < > |` e caracteres de controle viram `-`, sem espaços nas pontas; vazio ou só pontos: "repertorio.pgn".
- Falha no meio da gravação pode deixar um arquivo vazio ou incompleto na pasta escolhida: o app não apaga, porque pode ser um arquivo que a pessoa já tinha.

## Estudo do repertório (R02b, R03, A01, R07, P03)
- Abre em tela cheia, sem a barra de baixo, na posição inicial; o lado do tabuleiro volta ao da cor a cada abertura (⇅ não fica guardado) (R02b).
- Barra: ←, bolinha da cor, nome do repertório (uma linha, reticências; muda ao salvar o "Editar"), "Treinar" (T01b) e "⋮" com "Comentar <lance>" ou "Editar comentário de <lance>" ("Comentar o lance", apagado, na inicial ou se a árvore não abriu), "Treinos anteriores" (T18; como no cartão; não aparece no estudo aberto pela lista do treino), "Conferir com o Stockfish" (E06; apagado sem lances; não aparece no estudo aberto por uma lista), "Usar esta posição como capa" (apagado sem lances; aviso "Esta posição virou a capa do cartão."), "Editar nome e descrição" e "Exportar PGN" (apagado sem lances ou se a árvore não abriu) (R02b, P03, P04).
- "Treinar" abre uma folha com "Revisão do dia", "Repertório inteiro", "Daqui para a frente" (da posição na tela) e "Novos" (ver "Escolher o que treinar"), cada uma com o total dela, sem contar o tamanho. "Daqui para a frente" fica apagada na posição inicial; opção sem lance a pedir, também ("Nenhum lance seu para treinar."). O botão fica apagado sem lances, enquanto o repertório carrega e quando ele não abriu; abrir a folha tira o aviso, com o DESFAZER dele. O estudo aberto pela lista do treino não tem o botão (T01b, T02, T08).
- Linha atual: o caminho da inicial até a posição na tela; as fichas mostram os lances ("1. e4" "e5" "2. Nf3"…, a atual destacada) e tocar numa volta para ela (R02b).
- Nome da abertura acima do tabuleiro em 2 linhas, pela linha atual: "<ECO> <abertura>" (antes do 1º ":") e a ramificação (depois dele, sem espaços nas pontas); sem ":", a 2ª fica vazia; na inicial ou com a base carregando, "Posição inicial"; linha sem nome, as 2 vazias; nome comprido diminui até caber (A01).
- Tabuleiro: os dois lados jogam (o de pretas grava os lances das brancas também); pretas embaixo no repertório de pretas; coordenadas, último lance, xeque e uma seta verde para cada lance guardado da posição; fim de partida não aceita lance (R02b).
- Jogar um lance: já guardado só anda; novo grava na hora, anda e mostra "<lance> entrou no repertório" com DESFAZER por 5 s; repete posição anterior: não grava, o tabuleiro volta e mostra o aviso; promoção pede a peça, e desistir não faz nada (R02b).
- Enquanto um lance grava (ou um apagar ou desfazer está em curso), nenhum toque no tabuleiro, nos botões, nas fichas, nos itens, no "↔", no ícone ou no quadro do comentário, ou no item de comentar do "⋮" vale (R02b, P03).
- DESFAZER do lance novo apaga o lance; se a linha atual ainda passa por ele, volta à posição de onde ele saiu; se a pessoa já andou para outra posição, fica onde está (pedido do Daniel, 21/12) (R02b).
- Botões: ⇅ virar · ⏮ inicial · ◀ um lance atrás · ▶ o 1º lance gravado da posição · ⏭ repete o ▶ até a posição sem lances; ⏮ e ◀ apagados na inicial, ▶ e ⏭ sem lance guardado (R02b). ◀ e ▶ não param numa espera de onde sai um lance só (R08a).
- « e » (entre ⏮ e ◀ e entre ▶ e ⏭; 7 botões): bifurcação é uma posição com 2 ou mais lances guardados (seus ou do adversário); a posição mostrada nunca conta. « vai à bifurcação mais próxima antes da posição mostrada, na linha atual (as fichas depois dela somem, como no ◀); » segue o 1º lance guardado de cada posição e para na 1ª bifurcação. Sem bifurcação no caminho, o botão fica apagado; enquanto um lance grava, ficam travados como os outros (R07).
- "Também se chega aqui por <caminho>" (até 2 linhas), com o ícone ⇄ (swap_horiz) antes, quando a posição tem outro caminho no repertório; tocar troca a linha atual por ele (R03).
- "LANCES GUARDADOS": cada lance da posição na ordem de gravação, numerado ("4. c3", "5… exf6"), com o nome a que leva (some sem nome) e "<N> posições depois" / "1 posição depois" / "sem continuação"; tocar só anda; sem lances, "Nenhum lance guardado daqui. Jogue no tabuleiro para gravar." (R02b).
- 🗑 pede confirmação pelo que sai (R = posições que saem): R = 0 "Apagar só o lance <lance>? A posição continua por outro caminho."; R = 1 "Apagar <lance>?"; R = 2 "… e a posição depois dele?"; R > 2 "… e as <R − 1> posições depois dele?". Apagar mostra "<lance> saiu do repertório" com DESFAZER por 5 s (R02b).
- DESFAZER que não vale mais (o repertório mudou depois): "Não deu para desfazer: o repertório mudou depois."; outra falha ao gravar, apagar ou desfazer: "Não foi possível salvar. Tente de novo.", o erro vai ao Diagnóstico, em Repertórios, e o tabuleiro volta à posição de antes (R02b).
- Comentário (P03): é do último lance da linha atual. Com comentário, um quadro logo abaixo das fichas mostra o texto inteiro; sem, um ícone de balão no fim da linha de lances, à direita, na altura da 1ª linha. Na inicial, nem um nem outro. Desenho em docs/mockups/P03.md.
- Tocar no ícone, no quadro ou no 1º item do "⋮" abre a janela "Comentário de <lance>", com o texto atual; o "⋮" comenta o lance do momento em que abriu. Abrir a janela tira o aviso da tela, com o DESFAZER dele (P03).
- Janela do comentário: "Salvar" grava e fecha, sem aviso (vazio apaga; sem mudança, só fecha); "Cancelar" fecha sem gravar nem perguntar; o voltar do Android também, se o texto está igual ao de quando ela abriu; com texto mudado, pergunta "Descartar o comentário?" ("Continuar editando" volta com o texto; "Descartar" fecha as duas) (P03c). Tocar fora não fecha. Enquanto grava, nada fecha, os botões ficam desligados e o campo só leitura. Falha: "Não foi possível salvar. Tente de novo." como erro do campo, até voltar a digitar, com o texto mantido, e o erro vai ao Diagnóstico, em Repertórios (P03).
- A janela só fecha depois que a árvore com o texto novo está na tela: reabrir logo depois de salvar mostra sempre o texto gravado. Se só essa releitura falhar, a janela fecha (o texto está salvo) e o estudo mostra "Não foi possível abrir o repertório.". Dois toques em "Salvar" gravam uma vez e fecham só a janela (P03c).
- Lance que saiu com o "⋮" aberto (pelo DESFAZER): tocar em "Comentar <lance>" não faz nada (P03c).
- Em "LANCES GUARDADOS", o lance com comentário tem uma 3ª linha com o ícone e o começo do texto, numa linha só, com reticências (P03).
- O ícone do motor fica à direita do ícone de comentar; com ele ligado, o bloco "STOCKFISH" entra antes de "LANCES GUARDADOS" (ver "Stockfish") (E01).
- Com o teclado aberto (janela do comentário ou "Editar nome e descrição"), o tabuleiro atrás não muda de tamanho; o campo e os botões ficam acima do teclado (P03).
- A árvore não abre: "Não foi possível abrir o repertório." no lugar do painel, sem ícone nem quadro de comentário, e o erro vai ao Diagnóstico, em Repertórios (R02b).
- A cada mudança na árvore (lance novo, DESFAZER, ramo apagado), a linha atual é cortada antes do 1º lance que saiu (R02b).
- Dois avisos seguidos: o 2º troca o 1º e o DESFAZER do 1º some; sair do estudo tira o aviso (R02b).

## Treino (T01a, T01b, T02, T03, T04, T12, T14, T15)
- O app joga o adversário e a pessoa joga os lances guardados da cor do repertório; cada um é pedido e respondido uma vez só na sessão, mesmo quando se chega a ele por dois caminhos (T01a).
- O treino parte da posição inicial ou de outra posição da linha; os lances até o começo aparecem na linha e não são pedidos. Pode pedir só alguns lances (alvos): os outros da pessoa, no caminho, o app joga sozinho, sem contar (T01a).
- A ordem dos lances do adversário em cada posição é sorteada uma vez, no começo; a dos lances da pessoa é a de gravação. Lance do adversário que não leva a nada que falte não é jogado (T01a).
- A linha acaba quando não falta mais nada adiante; a próxima começa na posição mais funda dela de onde ainda falta um lance, nunca antes do começo da sessão (decisão do Daniel, 23/12). Sem nada faltando, é o fim do treino, não o da linha (T01a).
- "Linha N de M": M conta as terminadas e as que faltam, com a atual; muda quando a pessoa escolhe, numa bifurcação dela, um lance que não é o 1º que falta (T01a).
- Com 2 lances da pessoa faltando na mesma posição, vale qualquer um; o outro é pedido quando o treino voltar ali. Lance guardado que não falta mais (ou fora dos alvos) não é erro, não conta, e a pergunta continua (T01a).
- Lance legal que não está guardado é erro: a linha não anda e a pergunta continua. Lance ilegal, ou promoção sem a peça, não muda nada (T01a).
- Resultado, um por pergunta, pelo que aconteceu primeiro: certo (de primeira, sem ajuda), errado (errou antes de pedir ajuda), com dica (pediu a dica antes de errar) ou resposta (viu a resposta sem ter errado antes, com ou sem dica). Vários erros contam um; vai para o lance que a pessoa acabou jogando, com o 1º lance errado guardado (T01a).
- A dica e a resposta são do 1º lance que falta na posição, na ordem de gravação (T01a).
- Placar: "a rever" soma o que não é certo e já inclui a pergunta aberta com erro ou ajuda; "faltam" só diminui quando o lance é respondido. Quem para no meio não leva a pergunta aberta para as respostas (T01a).
- Sem nenhum lance a pedir (repertório vazio, só com lances do adversário ou sem alvos), o treino nasce terminado, com tudo em 0 (T01a).
- Tela cheia, por cima do estudo; o tabuleiro tem a cor do repertório embaixo e só aceita lance na vez da pessoa, só das peças dela. Desenho em docs/mockups/T01b.md (T01b).
- Acertou: ✓ na casa, uma pausa, e o app joga. Lance com comentário: ele aparece e o treino espera o "Seguir"; depois dele, o app joga sem pausa. Só o comentário do lance da pessoa aparece (T01b, T14).
- Errou: a peça volta, ✗ na casa e a mensagem com o lance; ficam até o próximo lance, "Dica" ou "Ver resposta". Errar não tira a marca da dica nem a seta da resposta (T01b, T04).
- "Dica" marca a peça e vira "Ver resposta", que mostra a seta e fica apagado até a próxima pergunta; a pessoa ainda joga o lance. Os dois só valem na vez dela (T04).
- O ícone do motor, à direita das fichas, abre o Stockfish. Aberto na vez da pessoa, o lance conta como "com dica" já no toque, e a mensagem diz isso; fechar não desfaz. No comentário e no fim da linha, abrir não conta. Ele se fecha sozinho antes da pergunta seguinte (ver "Stockfish") (E01b).
- Velocidade: 1x (pausa de 600 ms, animação de 400), 2x (300 e 200) e 3x (200 e 133); tocar passa para a próxima, e a 3x volta a 1x. Vale do próximo lance em diante e fica guardada no aparelho (T03). Na repetição do "Do começo", 300, 150 e 100 ms por lance, com a peça andando em dois terços disso (T20).
- Vários lances seguidos do app: uma pausa só, e entram um a cada 120 ms, sem animação, em qualquer velocidade; o último antes da pergunta entra animado (T01b).
- "Rever a linha" repete os lances da posição inicial até a atual e termina como estava; tocar de novo para na hora. Vale na vez da pessoa, com o comentário na tela e no fim da linha (T01b).
- "Próxima linha", na folha: "Da bifurcação" (de fábrica) ou "Do começo"; vale para todos os repertórios e tipos de treino e fica guardada no aparelho. No fim da linha, "Mudar para o começo" / "Mudar para a bifurcação" troca a mesma escolha, sem começar a linha (T20).
- "Do começo": a próxima linha começa na posição do começo do treino, e o app joga sozinho os dois lados até a bifurcação ("Repetindo até 5. Nxf6+."), com "Dica" apagada; dali, tudo como sempre. Só a tela repete: placar, "faltam", "Linha N de M", respostas e banco não mudam. ↺ pula para a bifurcação; ✕ abre o fim em pausa, e "Continuar" não repete de novo. A espera de um plano não gasta tempo. Se a próxima linha já sairia do começo, nada disso aparece (T20).
- Fim da linha: espera o "Próxima linha" e diz de que lance ela sai (ou "A próxima sai do começo.", T20). Depois do último lance, o fim do treino abre sozinho; se o último tem comentário, depois do "Seguir" (T01b).
- Fim do treino: porcentagem de certos nos lances respondidos, cortada (nunca 100% com um erro), e os 4 contadores. Título: 100% "Perfeito!"; 80% ou mais "Muito bom!"; 50% ou mais "Bom treino!"; menos "Continue treinando"; interrompido, "Treino em pausa"; acabar pelo tamanho não é pausa (T15, T16). Embaixo, os dias seguidos e o gráfico (ver "Treinos guardados") (T13, T17).
- ✕ e o voltar do Android fazem o mesmo: sem nenhuma resposta, volta ao estudo; com alguma, abre o fim com o que foi feito, e "Continuar" volta à mesma pergunta, com o placar e o erro dela. No fim, ✕, voltar e "Concluir" voltam ao estudo, na posição em que ele estava (T01b).
- "Repetir os N" pede só os lances que não foram certos, do mesmo começo; se não se chega mais a nenhum por ele, da posição inicial. O fim da repetição só tem os números dela. Sair dela sem nenhuma resposta volta ao fim de onde ela saiu. Ignora o tamanho (T15, T16).
- "Lances para rever": errados, com dica e resposta, nesta ordem, com o nome da abertura; ao lado do repertório, a data do treino ("hoje, 14:32") (T18). Tocar abre o estudo na posição da pergunta. Lance apagado lá sai da lista e do N, e os contadores não mudam; sem nenhum, a lista fecha (T15).

## Planos (R08a)
- Plano: o adversário espera (a vez dele, sem lance) e a pessoa joga; espera, passo, espera, passo… Só a cor que não é a do repertório espera, e toda espera guardada tem um lance depois dela. A posição da espera é a mesma, com a vez trocada e sem en passant; conta em "N posições".
- "Anotar plano" é a última linha de "LANCES GUARDADOS", na vez do adversário. Não aparece na inicial, em xeque, no fim da partida, se a pessoa não teria lance depois da espera, nem se já sai um plano dali (para aumentá-lo, vá ao último passo).
- No modo plano, o tabuleiro aceita só os lances da pessoa. Cada passo é gravado na hora, a espera e o lance juntos; o já guardado só anda; o que repete uma posição não grava, com o aviso de sempre. Tocar em "Anotar plano" tira o aviso que estiver na tela, com o DESFAZER.
- Depois de um passo que dá xeque ou acaba a partida: "O plano termina aqui: as brancas não podem esperar.", e o tabuleiro não aceita mais lance.
- "Desfazer" tira o último passo jogado no modo: tudo o que ele gravou (a espera, o lance ou os dois, também se a posição depois da espera já existia por outro caminho) e nada além disso (R08c). "Concluir", ← e o voltar do Android voltam à posição em que se tocou "Anotar plano"; com um passo gravando, esperam ele acabar. Falha: "Não foi possível salvar. Tente de novo.", com o erro no Diagnóstico, e o modo continua. Se a árvore não abre com um passo gravando, dá para sair do modo como sempre, e quem já tinha pedido sai na hora; o passo que foi ao banco fica gravado (R08c).
- No modo, "Treinar", "⋮", fichas, "↔", balão e navegação não valem; ⇅ vale. Ao entrar e ao sair, o painel não recebe toque por 300 ms.
- O plano é o 1º item de "LANCES GUARDADOS" ("Ba7 → h6 → Re8 → Be6", "4 passos"), com setas roxas numeradas a partir da posição mostrada; os outros lances vêm depois, com seta verde. Com 2 lances depois de uma espera, vale o 1º guardado. Dois passos na mesma casa: o menor número.
- Tocar no plano vai até depois do 1º passo ou, se da espera saem 2 ou mais lances, para nela. A espera não tem comentário; o tabuleiro marca o último lance de verdade.
- 🗑 do plano: "Apagar este plano e tudo o que vem depois dele?"; depois, "O plano saiu do repertório", com DESFAZER. Apagar o único lance que sai de uma espera leva a espera junto, sem contá-la na pergunta.
- Treino: o app joga a espera com a pausa de sempre e pergunta "Plano, passo 2 de 4. As brancas esperam. Qual é o seu lance?"; o passo conta para trás na linha, e o total segue o 1º lance que ainda falta. Cada passo é um lance da pessoa como os outros, em todas as contas. "Rever a linha": a espera não gasta tempo.
- Onde o lance aparece em texto ("↔", "Desde …", "A próxima sai de …"), a espera é "—"; nas fichas, "8." com a bandeira. Desenho em docs/mockups/R08.md.

## Escolher o que treinar (T08, T11, T16, T19)
- "Revisão do dia" (no lugar de "A rever"): ver a seção dela. "Novos": os nunca respondidos. Com 0, apagadas: "Nada para revisar hoje.", com a volta dos próximos, e "Você já treinou todos os seus lances."; sem nenhum lance da pessoa, "Nenhum lance seu para treinar." (T08, T11, T07).
- A situação é lida ao tocar em "Treinar"; vale a posição de depois da leitura, e a folha não abre por cima de um menu ou de outra tela. Leitura que falhou: a folha abre com as duas apagadas ("Não foi possível abrir os treinos."), e o erro vai ao Diagnóstico (T08).
- Na "Revisão do dia", em "Novos" e no ramo, o app joga sozinho, da posição inicial, até o primeiro lance que vai pedir (T08, T11, T19).
- "Tamanho": 20, 50 ou Tudo, em lances da pessoa; vale para as 4 opções e para o ramo e fica guardado no aparelho; sem escolha, 50. O treino acaba no fim da linha em que chega ao tamanho (com 50, pode ter 53). "faltam N lances", "Linha N de M" e "Parou em 12 de 53" já contam assim, e o total muda se a pessoa escolhe outra linha (T16).
- "Continuar" depois do tamanho começa outro treino, do mesmo tipo e com o tamanho guardado, só com os que faltaram: "Faltam N lances do repertório" no repertório inteiro, "Faltam N lances" nos outros. O N conta só os que ainda se alcançam na árvore; lance gravado nesse meio-tempo não entra; sem nenhum, a opção some. Se do começo do treino não se chega mais a todos, parte da posição inicial, com o mesmo tipo e "Desde". ✕ sem resposta volta ao fim de onde saiu (T16).
- No fim completo de uma repetição ou do ramo mais fraco, "Continuar" é o do 1º treino, dali para trás, em que ainda falta algo que nenhum treino depois dele respondeu: em pausa, volta a ele; acabado pelo tamanho, começa o outro treino. Os lances já respondidos não são pedidos de novo, e o N já os desconta. Fim em pausa segue o próprio; o aberto por um treino antigo não oferece o dele (decisões do Daniel, 24/12) (T16, T16b).
- Voltar a um treino em pausa: a pergunta aberta continua a mesma, com o erro que já tinha, se ainda há o que pedir nela; a dica e a resposta vista só continuam se o lance que elas mostraram ainda falta (quem errou depois da dica volta com erro) (T16c); se foi respondida no ramo ou o lance foi apagado, começa direto a próxima linha, sem eles (T16b).
- Treino em pausa com o repertório mudado (posição, lance, ordem ou comentário): segue o mesmo treino, no mesmo registro, com o placar que tinha. Lance apagado sai da conta; lance gravado nesse meio-tempo não é pedido, mas jogá-lo dá "também está no repertório". Se não sobrou nenhum, o treino está completo. Se a linha foi cortada e o treino já tinha chegado ao tamanho, ele acaba ali, com o placar que tinha (T16c). Vale já no fim que está na tela; os números no banco só mudam na próxima resposta. O treino que acabou, também pelo tamanho, não muda (T16b).
- Nos primeiros 300 ms depois de sair de um fim, tocar em "Dica" não faz nada: ela fica onde estava o "Continuar" (T16b).
- "Continuar" é o botão cheio quando não há nada para rever (T01b, T16).
- "Treinar o ramo mais fraco": dos lances para rever naquele treino, o grupo com mais lances, pelo nome da abertura até a 1ª vírgula; empate, o primeiro da lista; lance sem nome não entra. Só com 2 ou mais no ramo; nunca no fim de uma repetição ou de um treino de ramo. Pede todos os lances da pessoa no ramo, na árvore de agora, e conta como treino (número, gráfico e lista) (T19).

## Revisão do dia (T07)
- Degraus, em dias: 1, 3, 7, 14, 30, 60 e 120. O degrau de cada lance é refeito a cada leitura, com todas as respostas dele na ordem em que foram gravadas, também as das repetições, as dos outros tipos de treino e as anteriores à T07; nada disso é gravado no banco.
- Resposta que não foi certa (errada, com dica ou viu a resposta): o lance perde o degrau e fica na revisão até ser acertado. Certa sem degrau (a 1ª vez ou depois de um erro): 1º degrau, volta no dia seguinte. Certa no dia de voltar ou depois: sobe um degrau (o último é o de 120), e a volta conta do dia da resposta, não do previsto. Certa antes do dia: nada muda, mas a volta nunca fica mais longe do que o dia dessa resposta + o degrau (só acontece se o relógio do aparelho esteve adiantado).
- Está na revisão quem tem resposta e não tem degrau, quem tem a volta para hoje ou antes e quem tem a volta mais longe, contada de hoje, do que o próprio degrau (relógio adiantado). Lance nunca respondido fica só em "Novos" (decisão do Daniel, 26/12).
- O dia de uma resposta é o da última resposta do treino dela, no fuso do aparelho, contado pelo calendário: um treino que passa da meia-noite vale pelo dia em que acabou.
- Faixa em Meus treinos: soma os repertórios. Com lances, "31 lances em 2 repertórios" e "Treinar", que abre direto o repertório ativo com mais lances na revisão (empate, o primeiro da lista), sem a folha, com o tamanho guardado. Sem lances, "Revisão em dia" e quantos voltam no dia mais próximo. Sem resposta em nenhuma árvore, ou com a leitura não feita ou com falha, não aparece. Repertório na lixeira não conta.
- Folha: o total e os dois grupos, "8 com erro ou ajuda" (última resposta não certa) e "15 para não esquecer". O tamanho vale para o treino, na ordem da árvore; a faixa, o cartão e a folha mostram sempre o total.
- Fim da revisão, também em pausa: "Quando estes lances voltam", com os lances respondidos naquele treino, em até 5 colunas (a 5ª junta o resto). Não aparece em outro tipo de treino, na repetição, em treino antigo, nem se o treino não foi guardado ou a leitura falhou.
- "Próximo: <repertório>", no fim completo da revisão e da repetição dela: outro repertório com lances na revisão, o que tem mais. ✕, voltar e "Concluir" do próximo voltam para onde a 1ª revisão foi aberta, já com os números novos. Treino antigo não o oferece.
- "Repetir os N" acertado tira o lance da revisão de hoje: volta amanhã. Lance apagado sai da conta, e o DESFAZER o devolve com o prazo; gravado de novo à mão, é novo.
- Falha ao ler no toque da faixa ou do "Próximo": "Não foi possível abrir os treinos.", com o erro no Diagnóstico, e nada abre. Sem lance a pedir na hora do toque, nada abre: os cartões são relidos e, no fim, a opção some. O fim continua utilizável nos dois casos.
- O "?" da faixa e da folha abre "Como funciona a Revisão do dia", também com a opção apagada. Dois toques abrem uma coisa só. Desenho em docs/mockups/T07.md.

## Treinos guardados (T06, T13, T17, T18)
- Cada resposta é gravada na hora, com o resultado e o 1º lance errado; a 1ª cria o treino. Treino sem resposta não existe, e a pergunta aberta com erro ou dica não conta. "Continuar" segue no mesmo treino; fechar o app no meio não perde o que foi respondido (T06).
- Resposta que não gravou é tentada de novo antes de gravar a próxima, de qualquer treino, e ao abrir um fim, na ordem em que foram dadas; se a de um treino falha, as seguintes dele esperam e as dos outros seguem. Se ainda faltar, o fim diz "Não foi possível guardar este treino." e o erro vai ao Diagnóstico, em Repertórios. O aviso sai na volta de outro treino que a gravou (T16b). Ela só se perde ao fechar o app. O treino nunca para por isso (T06, T06b).
- Certos e a rever do cartão: a última resposta de cada lance da cor do repertório que ainda está na árvore; a rever é o que não foi certo. A barra é sobre todos esses lances; os não treinados ficam no fundo (T06). Abaixo dela, a linha da revisão: "23 na revisão do dia" ou "9 voltam amanhã" (T07).
- Repetição ("Repetir os N") muda os certos e a rever do cartão e vale para os dias seguidos, mas não é treino: fica fora do número, do último, do gráfico e da lista (decisão do Daniel, 24/12).
- Lance apagado sai da conta; o DESFAZER o devolve com as respostas; gravado de novo à mão, é um lance novo, não treinado. A lixeira não muda os treinos; apagar o repertório de vez apaga os treinos dele. Treinar não muda o atualizado_em (T06).
- Datas pela 1ª resposta, em 24 horas: "Hoje, 14:32", "Ontem, 21:10", "21/12, 13:05"; de outro ano, com o ano. No cartão, "último hoje", "último ontem", "último em 16/12", que muda ao voltar ao app em outro dia. A ordem é a de gravação, mesmo com o relógio mudado (T06, T18, T06b).
- Dias seguidos: somam todos os repertórios, também os da lixeira; valem o dia da 1ª e o da última resposta; contam para trás a partir de hoje ou de ontem. Aparecem no fim a partir de 2 (T17).
- Gráfico no fim, a partir de 2 treinos: os 10 últimos do repertório, com o número de cada um. Tocar numa coluna abre aquele treino por cima; na do treino da tela, nada acontece (T17).
- "Treinos anteriores": do mais novo ao mais antigo, com porcentagem, data, tipo ("Repertório inteiro", "Desde <lance>", "Revisão do dia", "Novos", "Ramo: <nome>" ou, nos treinos anteriores à T07, "A rever"), respondidos e a rever; tocar abre o treino (T18, T08, T19).
- Treino antigo: o fim daquele treino, com a data, sem dias, gráfico nem "Continuar"; parado no meio, "Treino interrompido". Os números não mudam; a lista e o "Repetir os N" usam a árvore de agora, sem os lances apagados. A repetição parte do mesmo começo; ela e o ramo mais fraco, ao sair, voltam ao treino antigo (T18, T19).
- Falha ao ler: no cartão somem só as linhas do treino; no fim, os dias e o gráfico; a lista e o treino antigo mostram "Não foi possível abrir os treinos.". O erro vai ao Diagnóstico, em Repertórios (T06, T18).
- Desenho em docs/mockups/T06.md. Os treinos entram no backup automático do Android, com o banco.

## Stockfish (E01, E02, E05, E01b)
- Um ícone no canto direito do alto do painel, no Tabuleiro livre e no estudo, liga e desliga o motor. De fábrica, desligado; a escolha fica guardada no aparelho e é a mesma nas duas telas. O treino é a terceira tela com o ícone, mas não usa essa escolha (E01b). O motor roda no aparelho, sem internet. Desenho em docs/mockups/E01.md.
- Ligado: barra de avaliação à esquerda do tabuleiro, bloco "STOCKFISH" com os melhores lances e a continuação de cada um (até 8 meios-lances) e uma seta azul no melhor lance, no lugar da verde se ele já está guardado. Os números sobem durante o cálculo e param no tempo escolhido ("calculando · profundidade 9", "profundidade 22").
- A avaliação é sempre do ponto de vista das brancas ("+0.2", "−0.1", "M3", "−M3"). A parte branca da barra fica do lado das brancas, também com o tabuleiro virado; no mate, a barra inteira é de quem o dá.
- Tabuleiro livre: tocar numa linha joga o 1º lance dela. Estudo: ✓ se o lance já está guardado na posição (tocar só anda), + se é novo (tocar grava, com o aviso e o DESFAZER) e sem marca se ele repete uma posição anterior (tocar mostra o aviso). Promoção e roque do motor jogam direto, sem perguntar a peça. Dois toques jogam um lance só; enquanto um lance grava, as linhas não aceitam toque.
- Ao trocar de posição, as linhas e a seta velhas somem na hora, o espaço das linhas fica reservado e a barra fica onde estava até o 1º resultado novo. Um resultado de outra posição nunca aparece.
- O motor para com outra aba, com outra tela por cima e com o app em segundo plano, e volta a calcular quando a tela volta. Uma janela, um menu ou uma folha por cima não o param. Com um estudo sobre o outro, só o da frente calcula.
- Modo plano: o motor fica como desligado, com o ícone apagado, e volta ao sair do modo. Árvore carregando ou que não abriu: sem ícone e sem cálculo.
- Fim de partida: "Xeque-mate. Não há o que calcular." ou "Empate. Não há o que calcular.". Posição com peças que o Stockfish não aceita (mais de 16 de um lado, por exemplo): "O Stockfish não analisa esta posição.", sem erro no Diagnóstico.
- O motor não abre, morre, não responde em 5 s ou termina sem nenhuma linha: "O Stockfish não respondeu.", com "Tentar de novo", e o erro vai ao Diagnóstico, em Stockfish. O tempo em segundo plano não conta; se a abertura falha e o app passou pelo segundo plano, ele tenta mais uma vez na volta, sem mostrar a falha.
- No treino, ele começa sempre desligado e não muda a escolha guardada. Mostra a barra e até 3 linhas, sem seta, e tocar numa linha não faz nada. "Rever a linha" o põe em pausa. Se o motor falhar com ele aberto na pergunta, o lance conta como "com dica" do mesmo jeito. Desenho em docs/mockups/E01b.md (E01b).

## Conferir o repertório (E06)
- Compara cada lance da pessoa com o melhor do Stockfish e lista os que perdem vantagem. Entram os lances da cor do repertório que se alcançam da posição inicial, uma vez cada; ficam de fora os do adversário, a espera e os passos de plano (o lance que sai de uma posição aonde só chegam esperas). Ordem: o caminho mais curto primeiro e, no empate, a de gravação. Desenho em docs/mockups/E06.md.
- Perda: a queda da chance de ganhar da pessoa, de 0 a 100 pontos, entre a posição antes do lance e a de depois, com 0,2 s em cada uma. O lance que o motor também escolhe não perde nada. Com 2,5 pontos ou mais, as duas são refeitas com 3 s, e só esse resultado vale.
- 15 pontos ou mais, erro grave ("??"); 10, erro ("?"); 5, imprecisão ("?!"). Abaixo disso, o lance não aparece. A tela mostra a perda em peões ("perde 1.5"); com mate no meio, "leva mate" ou "perde o mate".
- Mate dado pela pessoa não perde nada; empate depois do lance vale 0.0; posição que o Stockfish não aceita conta como conferida e não aparece.
- Abrir a tela não começa nada. Ela diz quantos lances há e quanto demora (0,9 s por lance no começo, ajustado com os já conferidos). Enquanto calcula, a tela do aparelho não apaga.
- "Parar", voltar ou fechar o app não perde nada: continua de onde parou. O lance que estava em cálculo é refeito. Lance gravado depois é conferido à parte ("1 lance novo"); lance apagado sai da conta e da lista e, se voltar, volta conferido. Se só faltavam lances que foram apagados, a conferência conta como terminada naquela hora.
- A conferência segue com uma janela, a explicação ou a tela de um lance por cima. Para com o estudo aberto por ela ou o app em segundo plano, e continua sozinha na volta. Um gesto de voltar cancelado no meio não a para.
- Tela do lance: seta vermelha no da pessoa e azul no do Stockfish; ‹ e › andam pela lista. Ela continua no mesmo lance enquanto a lista cresce, e fecha se ele sair do repertório.
- "Manter" tira o lance da lista e da conta, passa ao próximo (no último, ao anterior; sem nenhum, volta) e o põe em "MANTIDOS POR VOCÊ"; "Desfazer" o devolve ao grupo dele.
- "Abrir no estudo" abre a posição antes do lance com o motor ligado, sem mudar a escolha guardada; o toque no ícone vale como nos outros estudos.
- O Stockfish falhou: a conferência para, com "Tentar de novo", e o que já foi conferido fica. Falha ao guardar ou ao manter a tela acesa vai ao Diagnóstico, e ela segue.
- Os resultados ficam em `conferencias/<id>.json`, na pasta de suporte (no backup automático do Android); arquivo ausente, corrompido ou de outra versão: começa do zero. Ao sair, o motor é desligado, a não ser que a escolha guardada seja ligado.

## Montar com ajuda (R09b)
- "＋ Criar" → "Montar com ajuda". O app joga as respostas que os adversários mais jogam e sugere lances de gente, conferidos pelo Stockfish. Desenho em docs/mockups/R09.md. A base de lances abre na primeira vez; falhou: "Não foi possível abrir a base de lances.", o erro vai ao Diagnóstico, em Aberturas, e a próxima abertura tenta de novo.
- A lista de aberturas é fixa, com o estilo de cada uma (o da linha principal). Em cada seção, da que tem mais partidas na faixa para a que tem menos; a porcentagem é a do último lance da linha. Sem faixa escolhida, vale a de 1400 a 1699. Começa em brancas e, depois, no último lado escolhido desde que o app abriu. A busca não liga para acento nem maiúscula.
- O rating dos adversários é perguntado só na primeira vez (vem marcado 1400–1700) e gravado em "Começar". Muda em Configurações.
- Chance de uma posição: na vez do adversário, a parte de cada resposta multiplica; na vez da pessoa, não muda. Etapa 1: 1 em 20 ou mais; 2: 1 em 50; 3: 1 em 100. Pergunta é a posição da vez da pessoa, dentro da etapa, sem lance dela no repertório; onde já há lances, a conta segue por todos.
- A próxima pergunta é a de maior chance entre as que vêm depois do lance guardado; sem nenhuma, a de maior chance entre todas; empate, ordem do UCI. A mesma posição por dois caminhos conta uma vez, com a chance maior. Menos de 20 partidas na faixa, mate, empate ou lance que repete encerram o ramo.
- "uns N": os lances já guardados mais os que faltam na etapa, se ela aceitar sempre a primeira sugestão. Os da linha da abertura e os pulados não contam.
- Sugestões: lances de teoria (com a linha inteira na teoria) e lances com 5% ou mais. Primeiro a teoria, depois os outros, cada grupo do mais jogado para o menos. À vista, até 4; o mais jogado sempre aparece; teoria com menos de 1% fica no "Mais N"; no máximo 8.
- Ícones: livrinho, teoria; pessoas, o mais jogado; chip, o melhor do Stockfish. O chip aparece quando as linhas à vista acabam de ser conferidas, e o "Mais N" não o muda de lugar. Se o melhor do Stockfish não está à vista, entra por último.
- A conferência usa a régua da E06, com 0,2 s e, com perda de 2,5 pontos ou mais, 1 s. O "+" acende quando o lance foi conferido. Lance com perda de 5 pontos ou mais sai da lista, salvo se já foi guardado; se saírem todos, fica o do Stockfish.
- O Stockfish falhou: "Sem o Stockfish agora: as sugestões não foram conferidas.", sem avaliação nem chip e com os "+" acesos; lance jogado no tabuleiro é gravado sem conferência. O erro vai ao Diagnóstico.
- "+" ou o lance no tabuleiro grava e segue. Lance de fora da lista é conferido antes: com perda de 5 pontos ou mais, nada é gravado até "Guardar mesmo assim". Enquanto ele espera, "Voltar", "Pular este", "Parar aqui" e o X valem. Lance que repete posição mostra o aviso e não é gravado.
- O repertório nasce com o primeiro lance guardado, com o nome da abertura (nome repetido vale). Sair antes não cria nada. Cada resposta grava de uma vez os lances do adversário no caminho, o da pessoa e as respostas do adversário dentro da etapa que caem numa posição já respondida: ou tudo, ou nada.
- "Voltar" mostra a pergunta anterior desta sessão, com ✓ no lance guardado. Escolher outro abre "Você já guardou …": "Guardar os dois" segue pelo novo; "Trocar por …" grava o novo e apaga o ramo do antigo, sem tirar a continuação que serve aos dois. Com dois já guardados, a janela fala do último, e só ele é trocado.
- "Pular este" vale até sair da tela. O X e o voltar do Android vão para Meus treinos; "Parar aqui", para o estudo (sem nada guardado, para Meus treinos). O que foi guardado fica.
- Fim da etapa: "Treinar agora" abre o estudo com a folha "Treinar"; "Continuar" vai para a próxima etapa e some depois da 3 ou se ela não acrescenta nada. Quem pulou tudo não vê "Treinar agora" nem "Ver no estudo".
- Em segundo plano a busca para, e a conferência da posição recomeça na volta. Ao sair, o motor desliga, salvo se a pessoa o deixou ligado.
- Tela baixa ou letra grande: o tabuleiro diminui e as sugestões rolam. Deitado, elas ficam ao lado do tabuleiro.

## Teoria (R09a, R09b)
- Aparece no livrinho das sugestões de "Montar com ajuda".
- Uma posição é teoria se está na lista de aberturas do Scid (qualquer posição do caminho de uma linha dela) ou se aparece em 1 de cada 28.000 partidas de mestres ou mais. A posição inicial é teoria. A lista do Lichess dá os nomes, mas não conta aqui.
- A teoria de uma linha vai do 1º lance até o último antes do primeiro que sai dela, da pessoa ou do adversário. Se a linha volta depois a uma posição conhecida, isso não conta.
- É o mesmo conceito do "Livro" da Revisão do Chess.com, com base própria.

## Configurações
- Seção "Stockfish", a primeira: "Tempo de análise" por posição (5, 15 ou 30 s; de fábrica, 15) e "Linhas" (1 a 5; de fábrica, 3; no treino, até 3). Vale na hora: a tela com o motor ligado analisa de novo ao voltar (E05).
- Seção "Montar com ajuda", depois de "Stockfish": "Rating dos adversários", com a faixa embaixo ("1400–1700, no Lichess"; sem escolha, "Ainda não escolhido"); abre uma janela com as quatro faixas (R09b).
- Seção "Ajuda", acima de "Sobre", com o item "Diagnóstico"; o subtítulo diz "Nenhum erro registrado", "1 erro registrado" ou "N erros registrados" (N = áreas com erro) e muda sozinho (TEC-03).
- Seção "Sobre" com "Política de privacidade" (POL-04), "Licenças" e "Versão" (POL-01), nesta ordem.
- "Política de privacidade" ("Seus dados ficam no seu aparelho") abre https://anghebendaniel-arch.github.io/icheckmate/privacidade.html no navegador do aparelho; o voltar do Android devolve o app como ele estava. Dois toques seguidos abrem uma página só. Não abriu: "Não foi possível abrir a página.", e o erro vai ao Diagnóstico, em Outros; se a tela já saiu, só o erro. Sem internet, quem avisa é o navegador (POL-04).
- "Licenças" abre a tela de licenças do Flutter com "iCheckmate", a versão, o texto da GPL-3 com o endereço do código-fonte, todos os pacotes e a base de aberturas do Lichess (CC0) (POL-01), as peças cburnett do ícone (GPLv2+) (POL-02) os textos dos repertórios prontos (CC BY-SA 4.0) (R05) e a base de lances (partidas do Lichess, CC0; transmissões do Lichess, CC BY-SA 4.0; lista do Scid, GPL) (R09b).
- "Versão" mostra "<versão> (build <número>)" lida do app instalado; sem leitura, fica sem subtítulo e o erro vai ao Diagnóstico, em Outros (POL-01, TEC-03).

## Diagnóstico (TEC-03)
- Abre por Configurações → Diagnóstico, por cima da barra de baixo, com ←. A tela inteira rola. Desenho em docs/mockups/TEC-03.md.
- 5 áreas, sempre nesta ordem: Repertórios, Cópia antes de atualizar, Aberturas, Stockfish (E01), Outros. Cada uma guarda só o último erro (dois seguidos: fica o último): data e hora do aparelho ("22/12/2026 às 14:05"), o que o app fazia ("Ao gravar um repertório") e a mensagem técnica, em inglês, inteira. Sem erro: "Nenhum erro registrado".
- Outros: falha ao ler a versão do app e todo erro não previsto ("Durante o uso do app").
- A mensagem técnica nunca leva nome ou descrição de repertório, comentário nem posição: do erro do SQLite, só o código e a mensagem; dos tipos que o app conhece, os campos sem dados da pessoa, até 300 caracteres; do canal de arquivos, só o código (`nao_abriu`, `nao_gravou`, `ocupado`, `interrompido`); de qualquer outro tipo, só o tipo (P01c). Também sem o endereço nem o caminho de arquivo, que trazem o nome dele (P01b). A pilha não é gravada.
- O log do Android recebe a mesma mensagem técnica, com a pilha, de todo erro relatado com ação e de todo erro do banco; outro erro sem ação (de layout, por exemplo) vai inteiro (P03c).
- Ações dos arquivos: "Abrir arquivo" (P01b) e "Exportar PGN" (P04), em Outros, e "Importar repertório", em Repertórios (P01b).
- Ação da política: "Ao abrir a política de privacidade", em Outros. A mensagem é só um código (`endereco_recusado`, `sem_navegador`, `nao_abriu`) (POL-04).
- Ações dos repertórios prontos: "Ao abrir os repertórios prontos" e "Ao adicionar um repertório pronto", em Repertórios (R05).
- Ações dos treinos: "Ao gravar um treino" e "Ao abrir os treinos", em Repertórios (T06).
- Ação da base de lances: "Ao abrir a base de lances", em Aberturas (R09b).
- Ação do motor: "Ao analisar uma posição", em Stockfish. A mensagem é só um código (`motor_nao_abriu`, `motor_morreu`, `motor_nao_recebeu`, `motor_nao_respondeu`, `motor_sem_linhas`, `motor_posicao_recusada`), nunca a posição (E01).
- Ações da conferência: "Ao ler a conferência do repertório", "Ao gravar a conferência do repertório" e "Ao manter a tela acesa", em Outros; a da tela acesa só leva um código (`sem_valor`, `nao_mudou`), e a falha do motor nela é "Ao analisar uma posição" (E06).
- Ações das preferências: "Ao ler as preferências" e "Ao guardar uma preferência", em Outros. A velocidade, o tamanho e a próxima linha do treino e as escolhas do motor (ligado, tempo e linhas) ficam no `preferencias.json`, na pasta de suporte (no backup automático do Android); ausente, corrompido ou com valor desconhecido, valem 1x, 50, "Da bifurcação", motor desligado, 15 s e 3 linhas; se não der para guardar, a escolha vale até fechar o app (T03, T16, T20, E05).
- Seção "Este app": "Versão" (como em Configurações) e "Banco de dados" / "Versão 4".
- "Copiar tudo" copia a versão do app ("não lida" se a leitura falhou), a do banco e as 5 áreas, com erro ou sem, e mostra "Copiado.". "Limpar" apaga os registros na hora, sem confirmação, e nunca mexe nos repertórios; sem erros, fica apagado.
- Com a tela aberta, um erro novo aparece sozinho. Os registros continuam depois de fechar e abrir o app (arquivo `diagnostico.json` na pasta de suporte do app, fora do banco, no backup automático do Android). Arquivo ausente: sem erros; corrompido, ou com área ou ação de uma versão mais nova: ignora só o que não entende. Falha ao ler ou gravar o arquivo nunca impede o app de abrir: o registro fica em memória até fechar o app.
- Nada é enviado: o texto só sai do aparelho se a pessoa copiar e colar.

## Ícone do app (POL-02)
- Na tela inicial, ícone adaptável (Android 8+): tabuleiro 2x2 com dama e duas torres brancas dando mate no rei preto e três setas verdes; fundo marrom. Ícones temáticos (Android 13+): versão de uma cor só. O APK de teste tem o mesmo desenho no tema azul. Desenho em docs/mockups/POL-02.md.

## Tabuleiro livre e nome da abertura
- O Tabuleiro livre (barra de baixo), título "Tabuleiro livre", mostra de cima para baixo: o nome da abertura em 2 linhas, igual ao do estudo ("Posição inicial" antes do 1º lance), o tabuleiro (brancas embaixo), os 5 botões do estudo (⇅ ⏮ ◀ ▶ ⏭, sem « e ») e o painel com as fichas da linha jogada, com a ficha da posição mostrada destacada; na posição inicial o painel tem só o ícone do motor. No alto do painel, à direita, o ícone do motor; com ele ligado, o bloco "STOCKFISH" fica embaixo das fichas (ver "Stockfish") (E01). Os lances não são gravados em repertório (TEC-02, R01, A03).
- ◀ e ⏮ voltam na linha sem apagá-la; ▶ e ⏭ avançam de novo; tocar numa ficha vai para aquela posição. Botão sem efeito fica apagado (A03).
- Jogar a partir de uma posição do meio: se o lance é o mesmo que já vem depois na linha, só avança; se é outro, a linha passa a ser a nova a partir dali e o resto da antiga some, sem aviso. ⏮ e um lance novo começam outra linha (A03).
- ⇅ põe as pretas embaixo; tocar de novo volta. Trocar de aba e voltar mantém a linha, a posição mostrada e o lado do tabuleiro (A03).
- "Colar", à direita do título, abre a janela "Colar FEN ou PGN", com o texto da área de transferência já no campo (só é lida nesse toque). "Abrir" troca a linha sem perguntar; nada é gravado (P05).
- O lápis, à esquerda de "Colar", abre "Montar posição" com a posição mostrada (E03).
- FEN: abre a posição, com o lado que joga embaixo e sem fichas; só as peças bastam (brancas a jogar, sem roque). PGN: abre no fim da linha principal do 1º jogo, sem mudar o lado; as variantes e os outros jogos ficam de fora, com aviso, mesmo com erro neles. PGN só com cabeçalho FEN vale como um FEN (P05).
- Numa linha colada, ⏮ volta à posição de partida e as fichas seguem o número do lance dela ("12… Bg7", "13. Nf3"). Sem nome na base até a posição mostrada (ou com a base carregando), o nome é "Posição colada" (P05).
- Texto que não serve (lance ilegal, FEN impossível, outra variante do xadrez, Chess960 incluído, ou mais de 20.000 caracteres): a janela fica aberta, com o texto e a mensagem (P05).
- O tabuleiro aceita lances legais dos dois lados, tocando a peça e a casa ou arrastando; promoção com a peça que a pessoa escolher (TEC-02).
- A cada lance ou navegação, o nome mostra "<ECO> <nome>" (em 2 linhas) da última posição, até a mostrada, da linha que está na base do Lichess (busca pela posição, então vale por transposição); se a linha sair da base, continua o último nome achado; antes do 1º nome, "Posição inicial" (TEC-02).
- Enquanto a base carrega, o texto fica "Posição inicial" e o tabuleiro já aceita lances; ao terminar, o nome é calculado para a linha já jogada (TEC-02).
- Xeque-mate, afogamento ou material insuficiente: o tabuleiro para de aceitar lances naquela posição e o nome continua com o último achado; ◀ volta e, de uma posição anterior, dá para jogar outro lance (TEC-02, A03).

## Montar posição (E03)
- Tela cheia, aberta pelo lápis do Tabuleiro livre, com a posição mostrada e o mesmo lado embaixo. Nada é gravado, e nada muda no Tabuleiro livre até o "Abrir". Desenho em docs/mockups/E03.md.
- Começa com a mão: arrastar leva a peça para outra casa, e soltar fora do tabuleiro a tira. Se o Android interromper o arraste (o gesto de voltar, por exemplo), a peça fica onde estava.
- Com uma peça escolhida, tocar numa casa a põe ali, no lugar da que houver; arrastar o dedo a põe em cada casa por onde passa. A lixeira faz o mesmo tirando. Há um rei por cor: pôr outro tira o primeiro.
- Roque: só liga com o rei e a torre nas casas de onde saem; se um deles sai e volta, a escolha é lembrada.
- "Virar" troca o lado do tabuleiro e as faixas; "Posição inicial" volta às 32 peças; "Limpar" tira todas.
- Posição que não vale: "Abrir" apagado e o motivo embaixo do tabuleiro (falta rei, reis lado a lado, peão na 1ª ou na 8ª fileira, em xeque quem não joga, xeque impossível). Com peças demais para o Stockfish, há um aviso, e ela abre assim mesmo.
- "Abrir" troca a linha do Tabuleiro livre pela posição, sem fichas, com o nome "Posição montada" até um lance chegar a uma posição da base. Sem mudança nas peças, na vez e nos roques, a linha que estava lá continua.
- Voltar com mudança pergunta "Descartar a posição?": "Continuar editando" fica; "Descartar" volta ao Tabuleiro livre como ele estava.
