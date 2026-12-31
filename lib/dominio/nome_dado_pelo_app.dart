/// O nome que o app dá à variante que a base do Lichess não nomeia (R14e): o de
/// uma lista escrita à mão ou, fora dela, o que o lance do adversário faz. Só
/// qual é: os textos são da tela.
library;

import 'package:dartchess/dartchess.dart' show Move, NormalMove, Role, Side;

import 'arvore.dart' show posicaoDaChave;
import 'consulta_da_base.dart';
import 'nome_da_variante.dart';
import 'repertorio.dart';

/// Os nomes da lista e, de [xeque] em diante, as descrições.
enum TipoDoNome {
  linhaPrincipal,
  estiloChigorin,
  simetrica,
  estiloEslava,
  englishDefense,
  estiloCatala,
  estiloLondon,
  estiloColle,
  xeque,
  roque,
  roqueGrande,
  captura,
  avanco,
  cavalo,
  bispo,
  torre,
  dama,
  rei,
  peao;

  bool get daLista => index < xeque.index;
}

/// "Cavalo em d2": o [tipo] e a [casa] aonde a peça chega, vazia nos nomes da
/// lista. [lance]: "Nbd2", só quando outra variante tem o mesmo nome.
typedef NomeDadoPeloApp = ({TipoDoNome tipo, String casa, String? lance});

/// Pela linha inteira, do lance 1 até o do adversário que dá nome à variante. Na
/// Francesa, 2. d4 já se chama Normal Variation: só as posições de depois, sem
/// nome próprio, caem em "Linha principal".
const nomesEscritos = {
  'e4 Nf6 e5': TipoDoNome.linhaPrincipal,
  'e4 e6 d4': TipoDoNome.linhaPrincipal,
  'd4 Nf6 c4 g6 Nc3': TipoDoNome.linhaPrincipal,
  'd4 d5 Bf4 Nf6': TipoDoNome.linhaPrincipal,
  'e4 g6 d4': TipoDoNome.linhaPrincipal,
  'e4 d6 d4': TipoDoNome.linhaPrincipal,
  'e4 e5 Nf3 Nc6 d4 exd4': TipoDoNome.linhaPrincipal,
  'd4 d5 Bf4 Nc6': TipoDoNome.estiloChigorin,
  'd4 d5 Bf4 Bf5': TipoDoNome.simetrica,
  'd4 d5 Bf4 c6': TipoDoNome.estiloEslava,
  'c4 b6': TipoDoNome.englishDefense,
  'd4 d5 c4 e6 g3': TipoDoNome.estiloCatala,
  'd4 d5 c4 c6 g3': TipoDoNome.estiloCatala,
  'd4 f5 Bf4': TipoDoNome.estiloLondon,
  'd4 Nf6 c4 g6 Bf4': TipoDoNome.estiloLondon,
  'd4 d5 e3': TipoDoNome.estiloColle,
};

/// O da variante sem nome próprio a que o [caminho] leva, com os primeiros
/// [daPartida] lances da posição de partida. Nulo: o adversário ainda não jogou.
NomeDadoPeloApp? nomeDadoPeloApp(
  List<LanceDaMontagem> caminho,
  int daPartida,
  CorDoRepertorio cor,
) {
  final i = lanceDoNome(caminho, daPartida, cor);
  if (i == null) return null;
  final escrito =
      nomesEscritos[caminho.take(i + 1).map((l) => l.san).join(' ')];
  return escrito == null
      ? descricaoDoLance(caminho[i])
      : (tipo: escrito, casa: '', lance: null);
}

/// A 1ª que servir: xeque, roque, captura, peão que passa do meio do tabuleiro,
/// a peça ou o peão.
NomeDadoPeloApp descricaoDoLance(LanceDaMontagem lance) {
  final posicao = posicaoDaChave(lance.origem);
  final NormalMove(:from, :to) = Move.parse(lance.uci)! as NormalMove;
  final san = lance.san;
  final fileira = to.rank.value + 1;
  final tipo = switch (posicao.board.roleAt(from)!) {
    _ when san.endsWith('+') || san.endsWith('#') => TipoDoNome.xeque,
    _ when san.startsWith('O-O-O') => TipoDoNome.roqueGrande,
    _ when san.startsWith('O-O') => TipoDoNome.roque,
    _ when san.contains('x') => TipoDoNome.captura,
    Role.pawn when posicao.turn == Side.white ? fileira >= 5 : fileira <= 4 =>
      TipoDoNome.avanco,
    Role.pawn => TipoDoNome.peao,
    Role.knight => TipoDoNome.cavalo,
    Role.bishop => TipoDoNome.bispo,
    Role.rook => TipoDoNome.torre,
    Role.queen => TipoDoNome.dama,
    Role.king => TipoDoNome.rei,
  };
  return (tipo: tipo, casa: to.name, lance: null);
}

/// Os das variantes de uma abertura, a que cada caminho leva: quem tem o mesmo
/// nome que outra leva o lance junto, "Cavalo em d2 (Nbd2)".
Map<NomeDaVariante, NomeDadoPeloApp> nomesDadosPeloApp(
  Map<NomeDaVariante, List<LanceDaMontagem>> caminhos,
  int daPartida,
  CorDoRepertorio cor,
) {
  final nomes = {
    for (final MapEntry(key: nome, value: caminho) in caminhos.entries)
      nome: ?nomeDadoPeloApp(caminho, daPartida, cor),
  };
  final quantas = <NomeDadoPeloApp, int>{};
  for (final n in nomes.values) {
    quantas[n] = (quantas[n] ?? 0) + 1;
  }
  return {
    for (final MapEntry(key: nome, value: n) in nomes.entries)
      nome: quantas[n] == 1
          ? n
          : (
              tipo: n.tipo,
              casa: n.casa,
              lance:
                  caminhos[nome]![lanceDoNome(caminhos[nome]!, daPartida, cor)!]
                      .san,
            ),
  };
}
