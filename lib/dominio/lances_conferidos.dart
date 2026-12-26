/// O que o Stockfish já conferiu de um repertório (E06), gravado num arquivo
/// JSON, e o que a tela mostra disso com a árvore de agora.
library;

import 'dart:convert';

import 'arvore.dart';
import 'lances_a_conferir.dart';
import 'posicao_no_motor.dart';
import 'regua_da_perda.dart';
import 'repertorio.dart';
import 'saida_do_motor.dart';

/// As avaliações de antes e de depois de um lance, das brancas, e a linha do
/// motor na posição de antes, em uci.
class PerdaDoLance {
  PerdaDoLance({
    required this.antes,
    required this.depois,
    required Iterable<String> linha,
  }) : linha = List.unmodifiable(linha.take(_maximoDaLinha));

  /// O melhor lance e a continuação que a tela mostra.
  static const _maximoDaLinha = 9;

  final Avaliacao antes;
  final Avaliacao depois;
  final List<String> linha;

  double pontos(ChaveDoLance lance) =>
      pontosPerdidos(antes, depois, lado: ladoDoLance(lance));

  /// O melhor lance do motor na posição de [origem], com [antes] meios-lances
  /// jogados até ela; nulo se a linha não vale ali. Guarda o último: a lista é
  /// refeita a cada lance conferido.
  LanceDoMotor? melhor(String origem, {required int antes}) {
    if (_melhor case (:final para, :final lance) when para == antes) {
      return lance;
    }
    final linhaDoMotor = LinhaDoMotor(
      ordem: 1,
      profundidade: 0,
      avaliacao: this.antes,
      lances: linha,
    );
    final lance = lancesDoMotor(origem, [
      linhaDoMotor,
    ], antes: antes).firstOrNull;
    _melhor = (para: antes, lance: lance);
    return lance;
  }

  ({int para, LanceDoMotor? lance})? _melhor;
}

/// O `Move.parse` lança com um texto curto demais.
final _lancesEmUci = RegExp(
  r'^[a-h][1-8][a-h][1-8][nbrq]?(?: [a-h][1-8][a-h][1-8][nbrq]?)*$',
);

/// Muda só quando o formato mudar: arquivo de outra versão começa do zero.
const _versao = 1;

/// Os lances já conferidos, pela posição e pelo uci. Um lance que saiu do
/// repertório continua aqui: o DESFAZER do estudo pode devolvê-lo.
class LancesConferidos {
  LancesConferidos();

  /// Corrompido ou de outra versão: vazio. Um item que não se entende é
  /// ignorado, e o lance dele é conferido de novo.
  factory LancesConferidos.doJson(String texto) {
    final lidos = LancesConferidos();
    final Object? dados;
    try {
      dados = jsonDecode(texto);
    } on FormatException {
      return lidos;
    }
    if (dados is! Map || dados['versao'] != _versao) return lidos;
    if (dados['terminou_em'] case final String quando) {
      lidos.terminouEm = DateTime.tryParse(quando)?.toLocal();
    }
    if (dados['lances'] case final List<Object?> itens) {
      itens.forEach(lidos._lerItem);
    }
    return lidos;
  }

  /// A perda de cada um; nula se ele não aparece na lista.
  final Map<ChaveDoLance, PerdaDoLance?> _perdas = {};
  final Set<ChaveDoLance> _mantidos = {};

  /// Quando a conferência chegou ao fim pela última vez; nulo, nunca.
  DateTime? terminouEm;

  bool contem(ChaveDoLance lance) => _perdas.containsKey(lance);
  PerdaDoLance? perdaDe(ChaveDoLance lance) => _perdas[lance];
  bool foiMantido(ChaveDoLance lance) => _mantidos.contains(lance);

  /// [perda] abaixo do menor corte, ou nula: o lance fica só como conferido.
  void marcar(ChaveDoLance lance, PerdaDoLance? perda) => _perdas[lance] =
      perda == null || Gravidade.de(perda.pontos(lance)) == null ? null : perda;

  void manter(ChaveDoLance lance) => _mantidos.add(lance);
  void desfazerManter(ChaveDoLance lance) => _mantidos.remove(lance);

  String paraJson() => jsonEncode({
    'versao': _versao,
    'terminou_em': ?terminouEm?.toUtc().toIso8601String(),
    'lances': [
      for (final MapEntry(key: lance, value: perda) in _perdas.entries)
        {
          'de': lance.origem,
          'uci': lance.uci,
          if (perda != null) ...{
            'antes': _daAvaliacao(perda.antes),
            'depois': _daAvaliacao(perda.depois),
            'linha': perda.linha.join(' '),
          },
          if (_mantidos.contains(lance)) 'mantido': true,
        },
    ],
  });

  void _lerItem(Object? item) {
    if (item case {'de': final String origem, 'uci': final String uci}) {
      final lance = (origem: origem, uci: uci);
      if (item.containsKey('antes')) {
        final perda = _lerPerda(item, origem);
        if (perda == null) return;
        marcar(lance, perda);
      } else {
        marcar(lance, null);
      }
      if (item['mantido'] == true) manter(lance);
    }
  }

  static PerdaDoLance? _lerPerda(Map<Object?, Object?> item, String origem) {
    final antes = _paraAvaliacao(item['antes']);
    final depois = _paraAvaliacao(item['depois']);
    final linha = item['linha'];
    if (antes == null || depois == null) return null;
    if (linha is! String || !_lancesEmUci.hasMatch(linha)) return null;
    // Daqui em diante, a origem é uma posição de verdade.
    if (posicaoNoMotor(origem).situacao != SituacaoNoMotor.analisa) return null;
    final perda = PerdaDoLance(
      antes: antes,
      depois: depois,
      linha: linha.split(' '),
    );
    return perda.melhor(origem, antes: 0) == null ? null : perda;
  }

  static Map<String, int> _daAvaliacao(Avaliacao a) => {
    'cp': ?a.centipeoes,
    'mate': ?a.mateEm,
  };

  static Avaliacao? _paraAvaliacao(Object? dados) => switch (dados) {
    {'cp': final int cp} => Avaliacao.centipeoes(cp),
    {'mate': final int n} when n != 0 => Avaliacao.mate(n),
    _ => null,
  };
}

/// Um lance da pessoa que perde vantagem, como a tela o mostra.
class LanceQuePerde {
  const LanceQuePerde._(this.lance, this.perda, this.gravidade, this.melhor);

  final LanceAConferir lance;
  final PerdaDoLance perda;
  final Gravidade gravidade;
  final LanceDoMotor melhor;

  ChaveDoLance get chave => lance.chave;

  ({TipoDaPerda tipo, String peoes}) get naTela =>
      perdaNaTela(perda.antes, perda.depois, lado: ladoDoLance(chave));
}

/// A conferência de um repertório com a árvore de agora. O que saiu dela não
/// conta nem aparece.
class RetratoDaConferencia {
  factory RetratoDaConferencia(
    ArvoreDoRepertorio arvore,
    CorDoRepertorio cor,
    LancesConferidos conferidos,
  ) => RetratoDaConferencia.dosLances(lancesAConferir(arvore, cor), conferidos);

  /// O mesmo, com os [lances] de antes: a árvore não mudou.
  factory RetratoDaConferencia.dosLances(
    List<LanceAConferir> lances,
    LancesConferidos conferidos,
  ) {
    final faltam = <LanceAConferir>[];
    final perdem = {for (final g in Gravidade.values) g: <LanceQuePerde>[]};
    final mantidos = <LanceQuePerde>[];
    for (final l in lances) {
      if (!conferidos.contem(l.chave)) {
        faltam.add(l);
        continue;
      }
      final perda = conferidos.perdaDe(l.chave);
      if (perda == null) continue;
      final gravidade = Gravidade.de(perda.pontos(l.chave));
      final melhor = perda.melhor(l.chave.origem, antes: l.antes.lances.length);
      if (gravidade == null || melhor == null) continue;
      final item = LanceQuePerde._(l, perda, gravidade, melhor);
      (conferidos.foiMantido(l.chave) ? mantidos : perdem[gravidade]!).add(
        item,
      );
    }
    return RetratoDaConferencia._(lances, faltam, perdem, mantidos);
  }

  RetratoDaConferencia._(this.lances, this.faltam, this.grupos, this.mantidos);

  /// Todos os lances a conferir, na ordem.
  final List<LanceAConferir> lances;
  final List<LanceAConferir> faltam;

  /// Os que perdem vantagem, sem os mantidos; no grupo, na ordem da
  /// conferência.
  final Map<Gravidade, List<LanceQuePerde>> grupos;
  final List<LanceQuePerde> mantidos;

  int get total => lances.length;
  int get conferidos => total - faltam.length;

  /// Os da lista, de cima para baixo, sem os mantidos.
  late final List<LanceQuePerde> perdem = [
    for (final grupo in grupos.values) ...grupo,
  ];
}
