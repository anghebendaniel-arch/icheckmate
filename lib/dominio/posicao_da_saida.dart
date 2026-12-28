/// Uma posição das partidas na árvore de agora (C03): o que as telas mostram e
/// de onde o estudo, o treino e a montagem partem.
library;

import 'arvore.dart';
import 'arvore_em_ensaio.dart';
import 'caminhos_sem_espera.dart';
import 'comeco_da_montagem.dart';
import 'consulta_da_base.dart';
import 'grupos_das_saidas.dart';
import 'lances_a_conferir.dart';
import 'linha_do_estudo.dart';

class PosicaoDaSaida {
  PosicaoDaSaida._(
    this.posicao,
    this._arvore, {
    required this.linha,
    required this.guardados,
  });

  /// Nula se a [posicao] já não é das listas: saiu do repertório, não tem mais
  /// lance da pessoa ou, na do adversário, já tem resposta.
  static PosicaoDaSaida? de(
    PosicaoDasPartidas posicao,
    ArvoreDoRepertorio arvore,
  ) {
    final guardadosAte = guardadosDaLinha(arvore, posicao.linha);
    // Só quando a linha mudou: passa pela árvore inteira.
    late final caminhos = CaminhosSemEspera(arvore);
    if (posicao is AdversarioSaiu) {
      final lance = posicao.lance;
      if (arvore.guardadosEm(lance.destino).isNotEmpty &&
          caminhos.alcanca(lance.destino)) {
        return null;
      }
      final linha = switch (guardadosAte.length >= posicao.linha.length - 1) {
        true => posicao.linha,
        false => switch (caminhos.ate(lance.origem)) {
          final antes? => [...antes, lance],
          null => caminhos.ate(lance.destino),
        },
      };
      return linha == null
          ? null
          : PosicaoDaSaida._(
              posicao,
              arvore,
              linha: linha,
              guardados: const [],
            );
    }
    final chave = switch (posicao) {
      VoceSaiu(:final jogado) => jogado.origem,
      Demorou(:final chave) => chave,
      AdversarioSaiu() => throw StateError('já tratada'),
    };
    final guardados = arvore.guardadosEm(chave);
    final linha = guardadosAte.length == posicao.linha.length
        ? posicao.linha
        : caminhos.ate(chave);
    return guardados.isEmpty || linha == null
        ? null
        : PosicaoDaSaida._(
            posicao,
            arvore,
            linha: linha,
            guardados: List.unmodifiable(guardados),
          );
  }

  final PosicaoDasPartidas posicao;
  final ArvoreDoRepertorio _arvore;

  /// Da posição inicial até a que a tela mostra.
  final List<LanceDaMontagem> linha;

  /// Os lances da pessoa guardados ali, na ordem de gravação; vazia na do
  /// adversário.
  final List<LanceDaArvore> guardados;

  /// A posição que a tela mostra.
  String get chave => linha.lastOrNull?.destino ?? chaveInicial;

  /// A linha no estudo; na do adversário, até antes do lance dele, se ele não
  /// está guardado.
  late final LinhaDoEstudo noEstudo = LinhaDoEstudo(
    guardadosDaLinha(_arvore, linha),
  );

  /// O que a pessoa jogou fora do repertório.
  LanceDaMontagem? get jogado => switch (posicao) {
    VoceSaiu(:final jogado) => jogado,
    AdversarioSaiu() || Demorou() => null,
  };

  /// O [jogado] na árvore, se a pessoa já o guardou.
  late final LanceDaArvore? jogadoGuardado = switch (jogado) {
    final lance? => _arvore.lanceGuardado(lance.origem, lance.uci),
    null => null,
  };

  /// Os guardados sem o [jogado].
  late final List<LanceDaArvore> doRepertorio = [
    for (final l in guardados)
      if (l.id != jogadoGuardado?.id) l,
  ];

  /// O que o Stockfish avalia.
  ChaveDoLance? get paraAvaliar => switch (jogado) {
    final lance? => (origem: lance.origem, uci: lance.uci),
    null => null,
  };

  /// O [jogado] repete uma posição e não pode ser guardado.
  late final bool repete =
      jogadoGuardado == null &&
      switch (jogado) {
        final lance? => _arvore.fechaCirculo(lance.origem, lance.destino),
        null => false,
      };

  /// De onde "Montar daqui com ajuda" parte: depois do lance do adversário ou do
  /// [jogado] já guardado. Nula sem isso, ou se o lance do adversário repete uma
  /// posição.
  late final List<LanceDaMontagem>? paraMontar = switch (posicao) {
    AdversarioSaiu(:final lance) =>
      _arvore.lanceGuardado(lance.origem, lance.uci) == null &&
              _arvore.fechaCirculo(lance.origem, lance.destino)
          ? null
          : linha,
    VoceSaiu() => switch (jogadoGuardado) {
      final lance? => [
        ...linha,
        ...linhaDaArvore(_arvore, [lance]),
      ],
      null => null,
    },
    Demorou() => null,
  };

  /// As posições para o nome da abertura: com um lance só no repertório, até
  /// depois dele, como na lista do treino.
  List<String> get chaves => [
    chaveInicial,
    for (final l in linha) l.destino,
    if (doRepertorio.length == 1)
      _arvore.posicaoPorId(doRepertorio.single.paraPosicaoId)!.chave,
  ];

  /// "3… c5": [san] jogado na posição da tela.
  String numerado(String san) => numeradoDepoisDe(linha, san);
}
