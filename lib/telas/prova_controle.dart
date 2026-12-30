import 'dart:async';

import 'package:dartchess/dartchess.dart' show Move, Square;
import 'package:flutter/foundation.dart';

import '../dominio/linha_do_estudo.dart' show lanceNumerado, textoDaFicha;
import '../dominio/niveis_da_abertura.dart';
import '../dominio/prova.dart';
import '../dominio/treino.dart' show LanceTreinado, ResultadoDoLance;
import '../dominio/velocidade_do_treino.dart';
import 'efeito_do_resultado.dart';

enum FaseDaProva {
  pergunta,

  /// O lance certo no tabuleiro, com o ✓.
  certo,

  /// A peça voltou, e a seta mostra o lance guardado. Um toque segue.
  errado,

  /// Tudo respondido: o tabuleiro parado, antes do resultado.
  parada,
  fim,
}

/// Conduz uma prova na tela (R12b): as esperas entre uma pergunta e outra e o que
/// o tabuleiro mostra. [aoResponder]: a cada resposta; [aoAcabar]: na parada.
class ControleDaProva extends ChangeNotifier {
  ControleDaProva(
    this.prova, {
    required this.velocidade,
    required this.aoResponder,
    required this.aoAcabar,
  });

  final Prova prova;
  final VelocidadeDoTreino velocidade;
  final ValueChanged<LanceTreinado> aoResponder;
  final VoidCallback aoAcabar;

  Timer? _espera;

  FaseDaProva get fase => _fase;
  FaseDaProva _fase = FaseDaProva.pergunta;
  bool get noFim => _fase == FaseDaProva.fim;

  /// O fim acabou de abrir: o ✕ dele ainda não vale, por causa do 2º de dois
  /// toques rápidos.
  bool get fimRecente => noFim && (_espera?.isActive ?? false);

  /// A da pergunta na tela: a respondida, até a próxima abrir.
  int get numero =>
      prova.respostas.length + (_fase == FaseDaProva.pergunta ? 1 : 0);

  PosicaoDaVariante get pergunta => prova.perguntas[numero - 1];

  /// A resposta da pergunta na tela; nula enquanto ela está aberta.
  LanceTreinado? get resposta =>
      _fase == FaseDaProva.pergunta ? null : prova.respostas.last;

  bool get acertou => resposta?.resultado == ResultadoDoLance.certo;

  /// ✓ no lance certo ou ✗ na casa do lance errado; nula com "Não sei".
  ({Square casa, bool certo})? get marca => _marca;
  ({Square casa, bool certo})? _marca;

  List<String> get fichas => [
    for (final (i, l) in pergunta.posicao.caminho.indexed)
      textoDaFicha(i, l.san),
  ];

  /// "4. Nxe4", o lance que trouxe até a pergunta; nulo na posição inicial.
  String? get ultimoNumerado => switch (pergunta.posicao.lance) {
    null => null,
    final l => lanceNumerado(pergunta.indice - 1, l.san),
  };

  /// "4… Bf5", o que era para jogar.
  String get era => lanceNumerado(pergunta.indice, resposta!.lance.san);

  void jogar(Move lance) {
    if (_fase != FaseDaProva.pergunta) return;
    final resposta = prova.responder(lance);
    if (resposta == null) return notifyListeners();
    final certo = resposta.resultado == ResultadoDoLance.certo;
    _marca = (
      casa: certo ? Move.parse(resposta.lance.uci)!.to : lance.to,
      certo: certo,
    );
    _respondeu(resposta, certo ? FaseDaProva.certo : FaseDaProva.errado);
  }

  void naoSei() {
    if (_fase != FaseDaProva.pergunta) return;
    _marca = null;
    _respondeu(prova.naoSei(), FaseDaProva.errado);
  }

  void _respondeu(LanceTreinado resposta, FaseDaProva fase) {
    _fase = fase;
    aoResponder(resposta);
    fase == FaseDaProva.certo && prova.acabou
        ? _parar()
        : _esperar(
            fase == FaseDaProva.certo
                ? velocidade.pausa
                : velocidade.esperaDoErro,
            _seguir,
          );
    notifyListeners();
  }

  void _seguir() {
    prova.acabou ? _parar() : _abrirPergunta();
    notifyListeners();
  }

  void _abrirPergunta() {
    _fase = FaseDaProva.pergunta;
    _marca = null;
  }

  void _parar() {
    _fase = FaseDaProva.parada;
    aoAcabar();
    final parada = RitmoDoResultado.atual.parada;
    if (parada == Duration.zero) return _abrirOFim();
    _esperar(parada, () {
      _abrirOFim();
      notifyListeners();
    });
  }

  void _abrirOFim() {
    _fase = FaseDaProva.fim;
    _esperar(const Duration(milliseconds: 300), () {});
  }

  /// Depois de um erro ou na parada, não espera o tempo dela.
  void tocar() {
    switch (_fase) {
      case FaseDaProva.errado:
        _espera?.cancel();
        _seguir();
      case FaseDaProva.parada:
        _abrirOFim();
        notifyListeners();
      case FaseDaProva.pergunta || FaseDaProva.certo || FaseDaProva.fim:
        break;
    }
  }

  void _esperar(Duration tempo, VoidCallback acao) {
    _espera?.cancel();
    _espera = Timer(tempo, acao);
  }

  /// A pessoa saiu.
  void parar() => _espera?.cancel();

  @override
  void dispose() {
    parar();
    super.dispose();
  }
}
