// O repertório dos testes da tela do treino, o mesmo dos cenários do
// emulador: 8 lances das pretas em 2 linhas, sem bifurcação do adversário.
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/leitor_de_pgn.dart';

import 'arvore_do_pgn.dart';

const comentarioDoExf6 =
    'Aceito os peões dobrados em troca de peças ativas e roque rápido.';

/// [comentarioNoFim]: também no 6… Bf5, o último lance do treino.
ArvoreDoRepertorio caroKannDoTreino({
  bool comentarioNoFim = false,
}) => arvoreDoPgn(
  lerPgn(
    '[Event "x"]\n\n1. e4 c6 2. d4 d5 3. Nc3 dxe4 4. Nxe4 Nf6 5. Nxf6+ exf6 '
    '{$comentarioDoExf6} ( 5... gxf6 6. Nf3 Bf5 '
    '${comentarioNoFim ? '{Fim comentado.} ' : ''}) 6. c3 Bd6 *\n',
  ),
);

/// A [arvore] sem o lance [san] (um só na árvore), com os mesmos ids. O que
/// vem depois fica, se outro caminho chega lá.
ArvoreDoRepertorio semOLance(ArvoreDoRepertorio arvore, String san) =>
    ArvoreDoRepertorio(
      [...arvore.posicoes],
      [
        for (final l in arvore.lances)
          if (l.san != san) l,
      ],
    );
