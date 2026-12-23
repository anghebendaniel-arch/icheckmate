# P01b + P02 + P03c: importar PGN, cor sugerida e correções do comentário

## O que foi feito
**P01b.** Menu no "＋ Criar", seletor do Android (`file_selector`), leitura em `compute`, tela "Importar repertório", limites de 2 MB e 10.000 lances, símbolos de avaliação ignorados. Gravação em `importacao_de_repertorio.dart`; depois, abre o estudo.
**P02.** Cor sugerida marcada e a linha que a explica; no empate, a pessoa escolhe.
**P03c.** Os 7 itens. A janela só fecha com a árvore nova na tela.

## Decisões
- A cópia que o seletor deixa no cache é apagada logo após a leitura; se falhar, vai ao Diagnóstico e a importação segue.
- `mensagemTecnica` tira o endereço `content://` e o caminho do arquivo, que trazem o nome dele.
- `fecharRota` só fecha a rota de cima: dois toques no mesmo quadro não levam a tela de trás.
- Durante a leitura, a tela fica coberta (transparente até 1 s).
- `abrirArquivo` e `importarRepertorio` usam os textos do prompt, sem o "Ao …" das outras ações.

## Banco
Continua na versão 3. Importar: uma transação, 4 comandos (repertório, posições em lote, ids, lances em lote).

## Casos de teste
- CT-046 · emulador · "＋ Criar" · menu com os 2 itens (29)
- CT-047 · emulador · importar a Albin · 49 posições, Pretas; o estudo abre; ← mostra o cartão (30, 31)
- CT-048 · emulador · importar o empate, escuro · nenhuma cor, Importar desligado, 2 avisos (32)
- CT-049 · emulador · arquivo com "3. Cf3" · erro com jogo e lance; nada gravado (33)
- CT-050 · celular · os 4 arquivos reais · Índia do Rei 918 posições, Pretas (78 e 4), 4 transposições; Inglesa 646, Brancas (2 e 47), sem e com 3 comentários; nenhum aviso
- CT-051 · celular · voltar do seletor; escolher uma foto · sem aviso; "Não foi possível importar"
- CT-052 · ambos · falha ao salvar com o teclado aberto · erro dentro do diálogo, acima dos botões (34)
- CT-053 · ambos · voltar com e sem texto mudado · só pergunta com texto mudado (35)
No emulador: capturas 29 a 35; as outras iguais (05 e 06 passam pelo menu).

## O que os testes não cobrem
- Arquivo muito grande (centenas de MB) pode fechar o app: o pacote lê tudo para a memória antes de o Dart saber o tamanho. Nada gravado se perde.
- A extensão pode aparecer trocada na linha do arquivo (`.pgn` por `.bin`).
- Seletor real, arquivos reais e o teclado na 34 (se não abrir, ela sai sem ele).

## Política e loja
Nenhuma permissão nova; nada sai do aparelho. Licença nova: `file_selector` (BSD-3).

## Post-mortem
- Custou mais: os testes de tela.
- Cada teste da P03c foi visto falhar sem a correção (o do `onUpgrade`, sem a transação); dois passavam à toa e mudaram.
- Evitaria: guardar o `FlutterError.onError` dentro do `testWidgets`, não no `setUp`.
