// O repertório dos testes da tela do treino, o mesmo dos cenários do
// emulador: 8 lances das pretas em 2 linhas, sem bifurcação do adversário.
import 'package:icheckmate/dominio/aberturas.dart';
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

/// O repertório dos cenários da T08: 26 lances das pretas em 4 linhas, sem
/// bifurcação do adversário. Os SAN se repetem entre as linhas.
const defesasContraE4 = [
  'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d3 d6 O-O O-O Re1 a6',
  'e4 c5 Nf3 d6 d4 cxd4 Nxd4 Nf6 Nc3 a6 Be3 e5 Nb3 Be6',
  'e4 c6 d4 d5 e5 Bf5 Nf3 e6 Be2 Nd7 O-O Ne7 Nbd2 h6',
  'e4 e6 d4 d5 Nc3 Nf6 Bg5 Be7 e5 Nfd7',
];

ArvoreDoRepertorio defesasDoTreino() => arvoreDasLinhas(defesasContraE4);

/// A árvore de [linhas] em SAN, sem número ("e4 c6 d4").
ArvoreDoRepertorio arvoreDasLinhas(List<String> linhas) => arvoreDoPgn(
  lerPgn([for (final linha in linhas) '[Event "x"]\n\n$linha *\n'].join('\n')),
);

/// Os nomes do "Caro-Kann" do treino como na base do Lichess: 5… exf6 e
/// 6… Bd6 são da Tartakower.
final aberturasDoCaroKann = BaseDeAberturas.deTsv(const [
  'B10\tCaro-Kann Defense\t1. e4 c6\n'
      'B15\tCaro-Kann Defense: Tartakower Variation\t1. e4 c6 2. d4 d5 3. Nc3 '
      'dxe4 4. Nxe4 Nf6 5. Nxf6+ exf6\n'
      'B16\tCaro-Kann Defense: Bronstein-Larsen Variation\t1. e4 c6 2. d4 d5 '
      '3. Nc3 dxe4 4. Nxe4 Nf6 5. Nxf6+ gxf6',
]);
