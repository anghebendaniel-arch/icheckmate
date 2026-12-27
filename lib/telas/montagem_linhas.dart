import 'package:flutter/foundation.dart';

import '../dominio/arvore.dart';
import '../dominio/arvore_em_ensaio.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/linha_do_estudo.dart' show lanceNumerado;
import '../dominio/montagem_do_repertorio.dart';
import '../dominio/saida_do_motor.dart';
import '../dominio/sugestoes_da_montagem.dart';
import 'montagem_conferencia.dart';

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
