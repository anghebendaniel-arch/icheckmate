import 'package:flutter/foundation.dart';

import '../dominio/arvore.dart';
import '../dominio/arvore_em_ensaio.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/lente_do_livro.dart';
import '../dominio/linha_do_estudo.dart' show lanceNumerado;
import '../dominio/montagem_do_repertorio.dart';
import '../dominio/ordem_das_sugestoes.dart';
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

  /// A conta da duração já acabou (R14c).
  bool get duracaoPronta;

  SugestoesDaPosicao _daBase = const (aVista: [], mais: []);

  /// A [arvore] com o caminho da pergunta: por ele também se fecha um círculo.
  /// Montada uma vez por pergunta.
  ArvoreDoRepertorio _comOCaminho = ArvoreDoRepertorio.vazia;

  bool get semStockfish => conferencia.falhou;

  /// No Livro (R17): a parte é a das partidas de mestres, e só a teoria a tem.
  bool get deMestres => montagem.consulta is LenteDoLivro;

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
    _daBase = sugestoesDaBase(
      montagem.consulta,
      aqui,
      _comOCaminho,
      duracao: _duracao,
    );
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

  DuracaoDoLance? get _duracao =>
      duracaoPronta ? montagem.consulta.duracao.doLance : null;

  /// A ordem de cada pergunta (R14c), pelo UCI das linhas à vista: decidida uma
  /// vez, só ganha linhas no fim.
  final Map<String, List<String>> _ordens = {};
  bool get ordemDecidida => _ordens.containsKey(aqui.chave);

  /// Decide a ordem da pergunta quando já se sabe o que falta: o melhor do
  /// Stockfish e o resultado de todas as linhas à vista, ou que ele não vem.
  /// [comOQueHa]: não espera mais. Depois de decidida, quem chega vai para o fim.
  void cuidarDaOrdem({bool comOQueHa = false}) {
    final linhas = _semOrdem;
    final aVista = [for (final s in linhas.aVista) s.lance.uci];
    if (_ordens[aqui.chave] case final ordem?) {
      ordem.addAll(aVista.where((uci) => !ordem.contains(uci)));
    } else if (semStockfish) {
      _ordens[aqui.chave] = aVista;
    } else if (comOQueHa ||
        linhas.reserva == null &&
            linhas.aVista.every((s) => _temResultado(s.lance))) {
      _ordens[aqui.chave] = ordemDasSugestoes(
        linhas,
        cor: montagem.cor,
        avaliacaoDe: avaliacaoDe,
        duracao: _duracao,
      );
    }
  }

  /// A pergunta em [chave] foi respondida: sem ordem ainda, fica a da tela.
  void congelarAOrdem(String chave, LinhasNaTela naTela) => _ordens.putIfAbsent(
    chave,
    () => [for (final s in naTela.aVista) s.lance.uci],
  );

  /// As linhas de agora, com o que o Stockfish já disse, na ordem delas.
  LinhasNaTela get sugestoes => switch (_ordens[aqui.chave]) {
    null => _semOrdem,
    final ordem => naOrdem(_semOrdem, ordem),
  };

  LinhasNaTela get _semOrdem => linhasNaTela(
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
    final LinhasNaTela(:aVista, :mais) = sugestoes;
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
        sugeridas: linhas.sugeridas + 1,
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

  /// O "+" aceso: a ordem já saiu, e o lance foi conferido; ou não há Stockfish.
  bool podeGuardar(LanceDaMontagem lance) =>
      semStockfish || ordemDecidida && _temResultado(lance);

  /// Um lance que acaba o jogo pode ter resultado sem avaliação.
  bool _temResultado(LanceDaMontagem lance) =>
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
          // E não a divisão das chances: entre mestres, as duas podem ser 0.
          : montagem.consulta
                .lugar(anterior.chave)
                .respostas
                .where((r) => r.uci == lance.uci)
                .firstOrNull
                ?.parte,
    );
  }

  String numerado(LanceDaMontagem lance) =>
      lanceNumerado(aqui.caminho.length, lance.san);
}
