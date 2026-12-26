/// Os lances que o Stockfish confere num repertório (E06) e quanto isso
/// demora.
library;

import 'dart:collection';

import 'package:dartchess/dartchess.dart' show Side;

import 'arvore.dart';
import 'linha_do_estudo.dart';
import 'plano.dart';
import 'repertorio.dart';

/// Um lance em qualquer árvore: a chave da posição de onde ele sai e o uci.
typedef ChaveDoLance = ({String origem, String uci});

/// Quem joga [lance].
Side ladoDoLance(ChaveDoLance lance) =>
    lance.origem.split(' ')[1] == 'w' ? Side.white : Side.black;

/// Um lance da pessoa, com o caminho mais curto até a posição de onde ele sai.
class LanceAConferir {
  LanceAConferir._(this.lance, this.antes, this.chave);

  final LanceDaArvore lance;

  /// A linha até a posição de antes do lance.
  final LinhaDoEstudo antes;
  final ChaveDoLance chave;

  /// "5… Nfd7".
  String get numerado => lanceNumerado(antes.lances.length, lance.san);

  /// As chaves da inicial até depois do lance, para o nome da abertura.
  List<String> chaves(ArvoreDoRepertorio arvore) =>
      antes.com(lance).chaves(arvore);
}

/// Os lances de [cor] que se alcançam da raiz, sem a espera e sem os passos de
/// plano, do caminho mais curto ao mais longo e, no empate, na ordem de
/// gravação. Cada um aparece uma vez, mesmo que mais de um caminho chegue a ele.
///
/// Passo de plano: sai de uma posição aonde só chegam esperas. À inicial não
/// chega lance nenhum, e os que saem dela contam.
List<LanceAConferir> lancesAConferir(
  ArvoreDoRepertorio arvore,
  CorDoRepertorio cor,
) {
  final raiz = arvore.raiz;
  if (raiz == null) return const [];
  final saida = <LanceAConferir>[];
  final vistas = <int>{raiz.id};
  final fila = Queue<PosicaoDaArvore>.of([raiz]);
  while (fila.isNotEmpty) {
    final posicao = fila.removeFirst();
    final saem = arvore.lancesDe(posicao);
    for (final l in saem) {
      if (vistas.add(l.paraPosicaoId)) {
        fila.add(arvore.posicaoPorId(l.paraPosicaoId)!);
      }
    }
    if (!vezDaCor(posicao.chave, cor)) continue;
    if (posicao.id != raiz.id && _soChegamEsperas(arvore, posicao)) continue;
    final antes = LinhaDoEstudo(arvore.caminhoMaisCurto(posicao)!);
    for (final l in saem) {
      if (l.ehEspera) continue;
      saida.add(
        LanceAConferir._(l, antes, (origem: posicao.chave, uci: l.uci)),
      );
    }
  }
  return List.unmodifiable(saida);
}

/// Um lance que sai de uma posição solta, que não se alcança, não conta.
bool _soChegamEsperas(ArvoreDoRepertorio arvore, PosicaoDaArvore posicao) =>
    arvore
        .lancesQueChegam(posicao)
        .where((l) => arvore.alcanca(arvore.posicaoPorId(l.dePosicaoId)!))
        .every((l) => l.ehEspera);

/// O tempo por lance antes do 1º resultado, e quantos lances ele vale na conta.
const _tempoPorLance = Duration(milliseconds: 900);
const _pesoDoTempoPorLance = 20;

/// O tempo para conferir [faltam] lances: o tempo por lance começa em 0,9 s e
/// se ajusta com os [conferidos] nesta rodada, que levaram [gasto].
Duration tempoQueFalta({
  required int faltam,
  int conferidos = 0,
  Duration gasto = Duration.zero,
}) =>
    (_tempoPorLance * _pesoDoTempoPorLance + gasto) *
    (faltam / (_pesoDoTempoPorLance + conferidos));

/// Os minutos de [tempo] como a tela os diz: para cima, no mínimo 2; nulo com
/// menos de 60 s.
int? minutosNaTela(Duration tempo) {
  if (tempo < const Duration(minutes: 1)) return null;
  final minutos = (tempo.inMicroseconds / Duration.microsecondsPerMinute)
      .ceil();
  return minutos < 2 ? 2 : minutos;
}
