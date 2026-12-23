import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/widgets.dart';

import '../app/preferencias.dart';
import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/repertorio.dart';
import '../dominio/rodada_do_treino.dart';
import '../dominio/treino.dart';
import '../dominio/velocidade_do_treino.dart';
import 'estudo_vista.dart';
import 'treino_mensagem.dart';

/// Em que ponto a tela do treino está.
enum FaseDoTreino {
  /// O app joga, ou a pausa depois da resposta: a pessoa só olha.
  vezDoApp,

  /// A pessoa joga: a única em que o tabuleiro aceita lance.
  suaVez,

  /// Acertou um lance com comentário: espera o "Seguir".
  comentario,

  /// Espera o "Próxima linha".
  fimDaLinha,

  /// O fim do treino, completo ou em pausa.
  fim,
}

/// A ajuda já pedida na pergunta aberta.
enum AjudaDoTreino { nenhuma, dica, resposta }

/// Conduz o treino na tela (T01b): decide o próximo passo pela vez da sessão,
/// guarda o que a tela mostra e faz as esperas. Uma espera por vez
/// ([_espera]): marcar outra, sair, abrir o fim ou o [dispose] cancelam a que
/// está em curso.
class ControleDoTreino extends ChangeNotifier {
  ControleDoTreino(this._rodada, this._preferencias) {
    _decidir(pausa: true);
  }

  final Preferencias _preferencias;
  RodadaDoTreino _rodada;
  RodadaDoTreino get rodada => _rodada;
  SessaoDeTreino get sessao => _rodada.sessao;

  FaseDoTreino _fase = FaseDoTreino.vezDoApp;
  FaseDoTreino get fase => _fase;
  bool get noFim => _fase == FaseDoTreino.fim;

  MensagemDoTreino _mensagem = const SemMensagem();
  MensagemDoTreino get mensagem => _mensagem;

  /// O comentário do lance que a pessoa acabou de acertar (T14).
  String? _comentario;
  String? get comentario => _comentario;

  AjudaDoTreino _ajuda = AjudaDoTreino.nenhuma;
  AjudaDoTreino get ajuda => _ajuda;
  Move? _lanceDaAjuda;

  /// ✓ ou ✗ numa casa.
  ({Square casa, bool certo})? _marca;
  ({Square casa, bool certo})? get marca => revendo ? null : _marca;

  /// "Rever a linha": quantos lances dela estão no tabuleiro; nulo fora dele.
  int? _revistos;
  bool get revendo => _revistos != null;

  Timer? _espera;

  BaseDeAberturas? _base;
  set base(BaseDeAberturas base) {
    _base = base;
    _recalcular();
    notifyListeners();
  }

  /// O que a posição mostrada diz: a do treino ou, revendo, a do meio dela.
  String _chave = chaveInicial;
  Abertura? _abertura;
  Abertura? get abertura => _abertura;
  bool get posicaoInicial => _mostrada.naInicial || _base == null;
  List<String> _fichas = const [];
  List<String> get fichas => _fichas;
  int get fichaAtual => _mostrada.lances.length - 1;

  LinhaDoEstudo get _mostrada => switch (_revistos) {
    final n? => sessao.linha.ateAFicha(n - 1),
    null => sessao.linha,
  };

  late final ChessboardController tabuleiro = ChessboardController(
    game: _dados(),
  );

  /// A dica: um círculo na casa da peça; a resposta: a seta.
  Set<Shape> get formas {
    final lance = _lanceDaAjuda;
    if (lance is! NormalMove || revendo) return const {};
    return switch (_ajuda) {
      AjudaDoTreino.nenhuma => const {},
      AjudaDoTreino.dica => {Circle(color: _corDaDica, orig: lance.from)},
      AjudaDoTreino.resposta => {
        Arrow(color: corDasSetas, orig: lance.from, dest: lance.to),
      },
    };
  }

  VelocidadeDoTreino get velocidade => _preferencias.velocidade;

  /// Vale do próximo lance em diante.
  void trocarVelocidade() {
    _preferencias.velocidade = velocidade.proxima;
    notifyListeners();
  }

  // ---- O treino ----

  /// O próximo passo, pela vez da sessão. [pausa]: espera antes do lance do
  /// app ou do fim (depois da resposta ou no começo da linha).
  void _decidir({required bool pausa, bool animar = true}) {
    _espera?.cancel();
    switch (sessao.vez) {
      case FimDoTreino():
        _fase = FaseDoTreino.vezDoApp;
        pausa ? _esperar(velocidade.pausa, abrirOFim) : abrirOFim();
      case FimDaLinha(:final comecoDaProxima):
        _fase = FaseDoTreino.fimDaLinha;
        _mensagem = LinhaCompleta(_lanceDaLinha(comecoDaProxima - 1));
      case SuaVez():
        _fase = FaseDoTreino.suaVez;
        final ultimo = sessao.linha.lances.length - 1;
        _mensagem = Pergunta(
          _lanceDaLinha(ultimo),
          ultimo.isEven ? CorDoRepertorio.brancas : CorDoRepertorio.pretas,
        );
      case VezDoApp():
        _fase = FaseDoTreino.vezDoApp;
        _mensagem = const SemMensagem();
        if (!pausa) return _jogarDoApp();
        _esperar(velocidade.pausa, _jogarDoApp);
    }
    if (!noFim) _mostrar(animar: animar);
  }

  /// "5… exf6"; nulo antes do 1º lance.
  String? _lanceDaLinha(int i) =>
      i < 0 ? null : lanceNumerado(i, sessao.linha.lances[i].san);

  /// Só o último lance antes da pergunta entra animado, na velocidade
  /// escolhida; os outros, um a cada 120 ms (no "Repetir os N" eles podem
  /// passar de 100).
  void _jogarDoApp() {
    sessao.jogarDoApp();
    _marca = null;
    _comentario = null;
    if (sessao.vez is! VezDoApp) return _decidir(pausa: true);
    _esperar(entreLancesSeguidosDoApp, _jogarDoApp);
    _mostrar(animar: false);
  }

  void aoMover(Move lance, {bool? viaDragAndDrop}) {
    if (_fase != FaseDoTreino.suaVez || revendo) return;
    final antes = sessao.linha;
    String numerado(String san) => lanceNumerado(antes.lances.length, san);
    switch (_rodada.responder(lance)) {
      case LanceIlegal():
        _devolverAPeca();
      case ForaDoRepertorio(:final san):
        // A sessão só diz o SAN: a casa sai do lance já normalizado (no
        // roque, a final do rei).
        final arvore = sessao.arvore;
        final jogada = arvore.oQueAconteceAoJogar(
          antes.chaveAtual(arvore),
          lance,
        );
        _marca = (casa: Move.parse(jogada.uci!)!.to, certo: false);
        _mensagem = NaoEstaNoRepertorio(numerado(san));
        _devolverAPeca();
      case JaTreinado(:final lance):
        _marca = null;
        _mensagem = TambemEsta(numerado(lance.san));
        _devolverAPeca();
      case LanceRespondido(:final resposta):
        _limparPergunta();
        final jogado = resposta.lance;
        _marca = (casa: Move.parse(jogado.uci)!.to, certo: true);
        _comentario = jogado.comentario;
        if (_comentario == null || sessao.vez is FimDaLinha) {
          return _decidir(pausa: true);
        }
        _fase = FaseDoTreino.comentario;
        _mostrar();
    }
  }

  /// Sem animação: com ela e a posição igual, o chessground guardaria o
  /// arraste e poderia tirar a animação do lance seguinte.
  void _devolverAPeca() => _mostrar(animar: false);

  /// "Seguir", depois do comentário: o app joga na hora, sem outra pausa.
  void seguir() {
    if (_fase != FaseDoTreino.comentario || revendo) return;
    _limparPergunta();
    _decidir(pausa: false);
  }

  void proximaLinha() {
    if (_fase != FaseDoTreino.fimDaLinha || revendo) return;
    sessao.proximaLinha();
    _limparPergunta();
    _decidir(pausa: true, animar: false);
  }

  bool get podePedirAjuda =>
      _fase == FaseDoTreino.suaVez &&
      !revendo &&
      _ajuda != AjudaDoTreino.resposta;

  /// O 1º toque dá a dica; o 2º, a resposta. A pessoa ainda joga o lance.
  void pedirAjuda() {
    if (!podePedirAjuda) return;
    final LanceDaArvore lance;
    if (_ajuda == AjudaDoTreino.nenhuma) {
      lance = sessao.dica();
      _ajuda = AjudaDoTreino.dica;
      _mensagem = const DicaPedida();
    } else {
      lance = sessao.verResposta();
      _ajuda = AjudaDoTreino.resposta;
      _mensagem = RespostaVista(
        lanceNumerado(sessao.linha.lances.length, lance.san),
      );
    }
    _lanceDaAjuda = Move.parse(lance.uci);
    _marca = null;
    notifyListeners();
  }

  void _limparPergunta() {
    _ajuda = AjudaDoTreino.nenhuma;
    _lanceDaAjuda = null;
    _marca = null;
    _comentario = null;
    _mensagem = const SemMensagem();
  }

  // ---- "Rever a linha" ----

  bool get podeRever =>
      revendo ||
      (!sessao.linha.naInicial &&
          switch (_fase) {
            FaseDoTreino.suaVez ||
            FaseDoTreino.comentario ||
            FaseDoTreino.fimDaLinha => true,
            FaseDoTreino.vezDoApp || FaseDoTreino.fim => false,
          });

  /// Repete os lances da posição inicial até a atual; revendo, para na hora.
  /// No fim, tudo volta como estava: a dica, o erro e a mensagem não mudam.
  void reverOuParar() {
    if (!podeRever) return;
    if (revendo) return _pararDeRever();
    _revistos = 0;
    tabuleiro.pendingPromotion = null;
    _esperar(velocidade.passoDoRever, _reverMaisUm);
    _mostrar(animar: false);
  }

  void _reverMaisUm() {
    final n = _revistos!;
    if (n == sessao.linha.lances.length) return _pararDeRever();
    _revistos = n + 1;
    _esperar(velocidade.passoDoRever, _reverMaisUm);
    _mostrar();
  }

  void _pararDeRever() {
    _espera?.cancel();
    _revistos = null;
    _mostrar(animar: false);
  }

  // ---- O fim e as rodadas ----

  /// O fim do treino: completo, ou em pausa se ainda falta algum lance.
  void abrirOFim() {
    parar();
    _limparPergunta();
    _fase = FaseDoTreino.fim;
    // O ✕ do fim fica no lugar do ✕ do treino: o 2º de dois toques rápidos
    // não pode fechar o fim que o 1º abriu.
    _esperar(const Duration(milliseconds: 300), () {});
    notifyListeners();
  }

  /// O fim acabou de abrir: o ✕ ainda não vale.
  bool get fimRecente => noFim && (_espera?.isActive ?? false);

  /// Volta ao treino em pausa, na mesma posição.
  void continuar() => _comecar(_rodada);

  /// Começa [rodada] ("Repetir os N").
  void repetir(RodadaDoTreino rodada) => _comecar(rodada);

  void _comecar(RodadaDoTreino rodada) {
    if (!noFim) return;
    _rodada = rodada;
    _limparPergunta();
    _decidir(pausa: true, animar: false);
  }

  /// Sair de uma repetição sem nenhuma resposta: o fim de onde ela saiu.
  void voltarAoFimAnterior() {
    _rodada = _rodada.anterior!;
    abrirOFim();
  }

  /// Nenhuma espera continua (ao sair da tela).
  void parar() {
    _espera?.cancel();
    _revistos = null;
    // O tabuleiro sai da tela com a escolha da promoção aberta, e o
    // controlador a guardaria.
    tabuleiro.pendingPromotion = null;
  }

  // ---- A tela ----

  void _esperar(Duration tempo, VoidCallback acao) {
    _espera?.cancel();
    _espera = Timer(tempo, acao);
  }

  void _mostrar({bool animar = true}) {
    _recalcular();
    tabuleiro.updatePosition(_dados(), animate: animar);
    notifyListeners();
  }

  void _recalcular() {
    final linha = sessao.linha;
    final chaves = _mostrada.chaves(sessao.arvore);
    _chave = chaves.last;
    _abertura = _base?.daLinha(posicoesDasChaves(chaves));
    _fichas = [
      for (final (i, l) in linha.lances.indexed) textoDaFicha(i, l.san),
    ];
  }

  GameData _dados() {
    final linha = _mostrada;
    return dadosDoTabuleiro(
      _chave,
      linha.naInicial ? null : Move.parse(linha.lances.last.uci),
      aceita: _fase == FaseDoTreino.suaVez && !revendo,
      lado: sessao.cor == CorDoRepertorio.brancas
          ? PlayerSide.white
          : PlayerSide.black,
    );
  }

  @override
  void dispose() {
    _espera?.cancel();
    tabuleiro.dispose();
    super.dispose();
  }
}

const _corDaDica = Color(0xFF216FDB);
