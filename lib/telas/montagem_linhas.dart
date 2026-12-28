import 'package:flutter/foundation.dart';

import '../dominio/arvore.dart';
import '../dominio/arvore_em_ensaio.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/linha_do_estudo.dart' show lanceNumerado;
import '../dominio/montagem_do_repertorio.dart';
import '../dominio/saida_do_motor.dart';
import '../dominio/sugestoes_da_montagem.dart';
import 'montagem_conferencia.dart';
import 'montagem_espera.dart';

/// As linhas da pergunta na tela (saiu do ControleDaMontagem na R09c): o que a
/// base sugere, o que o Stockfish já disse e o que está guardado.
mixin LinhasDaMontagem on ChangeNotifier {
  MontagemDoRepertorio get montagem;
  ConferenciaDaMontagem get conferencia;
  ArvoreDoRepertorio get arvore;

  /// A posição na tela.
  PosicaoDaMontagem get aqui;

  SugestoesDaPosicao _daBase = const (aVista: [], mais: []);

  /// A [arvore] com o caminho da pergunta: por ele também se fecha um círculo.
  /// Montada uma vez por pergunta.
  ArvoreDoRepertorio _comOCaminho = ArvoreDoRepertorio.vazia;

  bool get semStockfish => conferencia.falhou;

  /// O "Mais N" está aberto nesta pergunta.
  bool get comTodas => _comTodas == aqui.chave;
  String? _comTodas;
  void verMais() {
    _comTodas = aqui.chave;
    notifyListeners();
  }

  /// Lê da base as linhas de [aqui] e começa a conferi-las.
  void mostrarLinhas() {
    _comOCaminho = arvore.comLances(aqui.caminho);
    _daBase = sugestoesDaBase(montagem.consulta, aqui, _comOCaminho);
    conferirLinhas();
  }

  void conferirLinhas() {
    final guardados = [for (final s in _guardados) s.lance];
    conferencia.mostrar(
      aqui.chave,
      aVista: [for (final s in _daBase.aVista) s.lance, ...guardados],
      mais: [for (final s in _daBase.mais) s.lance],
    );
  }

  List<Sugestao> get _guardados => [
    for (final l in arvore.guardadosEm(aqui.chave))
      sugestaoDe(montagem.consulta.lugar(aqui.chave).lance(l.uci)!),
  ];

  /// As linhas de agora, com o que o Stockfish já disse.
  LinhasNaTela get sugestoes => linhasNaTela(
    _daBase,
    conferencia.conferidos,
    melhor: !conferencia.melhorSabido
        ? melhorPorSaber
        : switch (conferencia.melhor?.lance) {
            final lance? when !repete(lance) => (
              sabido: true,
              lance: sugestaoDe(lance),
            ),
            _ => semMelhor,
          },
    guardados: _guardados,
  );

  /// As linhas que a pessoa vê, com as do "Mais N" se ele está aberto.
  bool estaAVista(LanceDaMontagem lance) {
    final (:aVista, reserva: _, :mais) = sugestoes;
    return [
      ...aVista,
      if (comTodas) ...mais,
    ].any((s) => s.lance.uci == lance.uci);
  }

  /// As 3 primeiras à vista, sem [jogado] e sem um lance já guardado que perde
  /// vantagem (R09d).
  List<Sugestao> melhoresAlemDe(LanceDaMontagem jogado) {
    final conferidos = conferencia.conferidos;
    return sugestoes.aVista
        .where(
          (s) =>
              s.lance.uci != jogado.uci &&
              conferidos[s.lance.uci]?.gravidade == null,
        )
        .take(3)
        .toList();
  }

  /// A pergunta como está na tela, antes de gravar [novo]. Se ele não estava à
  /// vista, entra em cima, para se ver a marca (R09d).
  PerguntaRespondida respondidaCom(
    LanceDaMontagem novo, {
    required bool jaAndou,
  }) {
    var linhas = sugestoes;
    if (!estaAVista(novo)) {
      linhas = (
        aVista: [sugestaoDe(novo), ...linhas.aVista],
        reserva: switch (linhas.reserva) {
          final i? => i + 1,
          null => null,
        },
        mais: linhas.mais,
      );
    }
    return PerguntaRespondida(
      aqui: aqui,
      guardado: novo,
      jaGuardados: {for (final s in _guardados) s.lance.uci},
      linhas: linhas,
      comTodas: comTodas,
      semStockfish: semStockfish,
      avaliacoes: {
        for (final s in [...linhas.aVista, ...linhas.mais])
          s.lance.uci: ?avaliacaoDe(s.lance),
      },
      jaAndou: jaAndou,
    );
  }

  /// A avaliação de depois de [lance]; nula enquanto não chega.
  Avaliacao? avaliacaoDe(LanceDaMontagem lance) {
    if (conferencia.resultadoDe(lance) case final feito?) {
      return feito.avaliacao;
    }
    final melhor = conferencia.melhor;
    return melhor?.lance.uci == lance.uci ? melhor?.avaliacao : null;
  }

  bool estaGuardado(LanceDaMontagem lance) =>
      arvore.lanceGuardado(lance.origem, lance.uci) != null;

  /// O "+" aceso: o lance já foi conferido, ou não há Stockfish.
  bool podeGuardar(LanceDaMontagem lance) =>
      semStockfish ||
      conferencia.resultadoDe(lance) != null ||
      conferencia.melhor?.lance.uci == lance.uci;

  Sugestao sugestaoDe(LanceDaMontagem lance) =>
      sugestaoDoLance(montagem.consulta, aqui, _comOCaminho, lance);

  /// Guardar [lance] faria a árvore andar em círculo.
  bool repete(LanceDaMontagem lance) =>
      !estaGuardado(lance) &&
      (aqui.passouPor(lance.destino) ||
          _comOCaminho.fechaCirculo(lance.origem, lance.destino));

  /// O que o adversário acabou de jogar, com a parte dele nas partidas; sem ela
  /// na posição de partida, que não veio de uma resposta da base (R09c).
  ({String numerado, double? parte})? get lanceDoAdversario {
    final PosicaoDaMontagem(:lance, :anterior) = aqui;
    if (lance == null || anterior == null) return null;
    return (
      numerado: lanceNumerado(anterior.caminho.length, lance.san),
      parte: aqui.chave == montagem.comeco.chave
          ? null
          : aqui.chance / anterior.chance,
    );
  }

  String numerado(LanceDaMontagem lance) =>
      lanceNumerado(aqui.caminho.length, lance.san);
}
