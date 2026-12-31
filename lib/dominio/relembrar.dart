/// A passagem do lance 1 até a primeira pergunta de uma montagem presa a uma
/// variante (R14b): o app joga pelo adversário, e a pessoa, os dela. Os que ela já
/// treinou, de memória; do primeiro que ela ainda não treinou em diante, o app
/// ensina (R14e). Errar não conta, e nada é gravado.
library;

import 'package:dartchess/dartchess.dart' show Move;

import 'arvore.dart';
import 'arvore_em_ensaio.dart';
import 'consulta_da_base.dart';
import 'linha_do_estudo.dart' show lanceNumerado, textoDaFicha;
import 'plano.dart' show vezDaCor;
import 'repertorio.dart';

/// O que um lance da pessoa é no relembrar.
enum LanceRelembrado {
  /// O da linha.
  certo,

  /// Está guardado na posição, mas não é o desta linha.
  tambemGuardado,
  errado,
}

class Relembrar {
  Relembrar({
    required this.linha,
    required this.cor,
    required this.arvore,
    required this.treinados,
  });

  /// Da posição inicial até a pergunta.
  final List<LanceDaMontagem> linha;
  final CorDoRepertorio cor;

  /// A de agora: um lance trocado no estudo já é o novo.
  final ArvoreDoRepertorio arvore;

  /// Os ids dos lances que a pessoa já treinou, os mesmos da bolinha.
  final Set<int> treinados;

  bool _daPessoa(LanceDaMontagem lance) => vezDaCor(lance.origem, cor);

  /// Quantos lances da pessoa há na linha; sem nenhum, não há o que relembrar.
  late final int total = linha.where(_daPessoa).length;

  /// Quantos lances da linha já estão no tabuleiro.
  int get jogados => _jogados;
  int _jogados = 0;

  /// Quantos da pessoa ela já jogou.
  int get feitos => linha.take(_jogados).where(_daPessoa).length;

  /// Onde está, na linha, o 1º lance da pessoa que ela não treinou; -1 se não há.
  late final int _aEnsinar = linha.indexWhere(
    (l) =>
        _daPessoa(l) &&
        !treinados.contains(arvore.lanceGuardado(l.origem, l.uci)?.id),
  );

  /// Há lance a relembrar: o 1º da pessoa já foi treinado.
  bool get relembra => total > 0 && linha.indexWhere(_daPessoa) != _aEnsinar;

  /// O próximo lance da pessoa é ensinado, já durante o do adversário que vem
  /// antes dele. Depois do 1º ensinado, todos são.
  bool get ensinando {
    if (_aEnsinar < 0) return false;
    final proximo = linha.indexWhere(_daPessoa, _jogados);
    return proximo < 0 || proximo >= _aEnsinar;
  }

  bool get acabou => _jogados == linha.length;
  bool get vezDaPessoa => !acabou && _daPessoa(linha[_jogados]);

  LanceDaMontagem? get ultimo => _jogados == 0 ? null : linha[_jogados - 1];
  String get chave => ultimo?.destino ?? chaveInicial;

  /// As das posições até aqui.
  List<String> get chaves => [
    chaveInicial,
    for (final l in linha.take(_jogados)) l.destino,
  ];

  List<String> get fichas => [
    for (final (i, l) in linha.take(_jogados).indexed) textoDaFicha(i, l.san),
  ];

  /// "3. e5", o lance que trouxe até aqui.
  String? get ultimoNumerado => switch (ultimo) {
    null => null,
    final l => lanceNumerado(_jogados - 1, l.san),
  };

  /// "3… Bf5", o lance da vez.
  String get daVezNumerado => lanceNumerado(_jogados, linha[_jogados].san);

  void jogarDoAdversario() {
    assert(!acabou && !vezDaPessoa);
    _jogados++;
  }

  /// Nulo: não é legal. O certo já fica jogado.
  LanceRelembrado? responder(Move lance) {
    final daVez = linha[_jogados];
    final jogado = lanceDaMontagem(daVez.origem, lance);
    if (jogado == null) return null;
    if (jogado.uci == daVez.uci) {
      _jogados++;
      return LanceRelembrado.certo;
    }
    return arvore.guardadosEm(daVez.origem).any((l) => l.uci == jogado.uci)
        ? LanceRelembrado.tambemGuardado
        : LanceRelembrado.errado;
  }
}
