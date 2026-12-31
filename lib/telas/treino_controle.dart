import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/widgets.dart';

import '../app/preferencias.dart';
import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/etapas_da_sessao.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/plano.dart';
import '../dominio/proxima_linha.dart';
import '../dominio/repertorio.dart';
import '../dominio/rodada_do_treino.dart';
import '../dominio/treino.dart';
import '../dominio/velocidade_do_treino.dart';
import 'avaliacoes_do_treino.dart';
import 'efeito_do_resultado.dart';
import 'estudo_vista.dart';
import 'motor_controle.dart';
import 'treino_ajuda.dart';
import 'treino_corrida.dart';
import 'treino_lance_errado.dart';
import 'treino_mensagem.dart';
import 'treino_rever.dart';

/// Em que ponto a tela do treino está.
enum FaseDoTreino {
  /// "Agora, testar", por cima da posição inicial (R14c): espera o "Começar".
  cartao,

  /// O app joga, ou a pausa depois da resposta: a pessoa só olha.
  vezDoApp,

  /// A pessoa joga: a única em que o tabuleiro aceita lance.
  suaVez,

  /// Acertou um lance com comentário: espera o "Seguir".
  comentario,

  /// Espera o "Próxima linha".
  fimDaLinha,

  /// Tudo respondido: o tabuleiro parado, com o ✓, antes do resultado (R14b).
  parada,

  /// O fim do treino, completo ou em pausa.
  fim,
}

/// Conduz o treino na tela (T01b): decide o próximo passo pela vez da sessão,
/// guarda o que a tela mostra e faz as esperas. Uma espera por vez
/// ([_espera]): marcar outra, sair, abrir o fim ou o [dispose] cancelam a que
/// está em curso. Só a folga da "Dica" ([comecarFolga]) corre ao lado dela.
class ControleDoTreino extends ChangeNotifier
    with ReverALinha, AjudaNoTreino, CorridaAteAPergunta, LanceErradoNoTreino {
  /// [aoResponder]: a cada resposta, já na sessão; [aoAcabar]: na parada antes
  /// do resultado ou, sem ela, quando o fim abre, também na volta a um anterior.
  /// [deAprender]: o treino é de Aprender (R14c).
  ControleDoTreino(
    this._rodada,
    this.preferencias,
    this.motor,
    this.avaliacoes, {
    required this.aoResponder,
    required this.aoAcabar,
    this.deAprender,
  }) {
    motor.aoPedir = avaliacoes.refazer;
    if (deAprender?.guardados == null) {
      decidir(pausa: true);
    } else {
      _fase = FaseDoTreino.cartao;
      mostrar(animar: false);
    }
  }

  @override
  final Preferencias preferencias;
  @override
  final ControleDoMotor motor;
  @override
  final AvaliacoesDoTreino avaliacoes;
  final ValueChanged<LanceTreinado> aoResponder;
  final VoidCallback aoAcabar;
  final TreinoDeAprender? deAprender;
  RodadaDoTreino _rodada;
  @override
  RodadaDoTreino get rodada => _rodada;
  @override
  SessaoDeTreino get sessao => _rodada.sessao;

  /// A do trilho e das faixas; nula fora de uma sessão de variante.
  EtapaDaSessao? get etapa => deAprender?.etapas.isEmpty ?? true
      ? null
      : EtapaDaSessao.doTreino(rodada.tipo);

  FaseDoTreino _fase = FaseDoTreino.vezDoApp;
  @override
  FaseDoTreino get fase => _fase;
  bool get noFim => _fase == FaseDoTreino.fim;
  bool get naParada => _fase == FaseDoTreino.parada;

  /// Como o fim aberto aparece.
  EfeitoDoFim get efeito => _efeito;
  EfeitoDoFim _efeito = EfeitoDoFim.nenhum;

  /// Muda a cada fim aberto.
  int get fimAberto => _fimAberto;
  int _fimAberto = 0;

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
  bool get posicaoInicial => linhaMostrada.naInicial || _base == null;
  List<String> _fichas = const [];
  List<String> get fichas => _fichas;
  Set<int> get esperas => sessao.linha.esperas;
  int get fichaAtual => linhaMostrada.lances.length - 1;

  @override
  late final ChessboardController tabuleiro = ChessboardController(
    game: _dados(),
  );

  @override
  VelocidadeDoTreino get velocidade => deAprender == null
      ? preferencias.velocidade
      : preferencias.velocidadeDeAprender;

  /// Vale do próximo lance em diante.
  void trocarVelocidade() {
    final nova = velocidade.proxima;
    deAprender == null
        ? preferencias.velocidade = nova
        : preferencias.velocidadeDeAprender = nova;
    notifyListeners();
  }

  // ---- O treino ----

  /// O próximo passo, pela vez da sessão. [pausa]: espera antes do lance do
  /// app (depois da resposta ou no começo da linha). Só o fim da
  /// linha não fecha o motor (E01b).
  @override
  void decidir({required bool pausa, bool animar = true}) {
    pararEspera();
    pararACorrida();
    if (sessao.vez is! FimDaLinha) motor.fecharNoTreino();
    switch (sessao.vez) {
      case FimDoTreino():
        return _parar();
      case FimDaLinha():
        _fase = FaseDoTreino.fimDaLinha;
        mensagem = _linhaCompleta();
      case SuaVez():
        _fase = FaseDoTreino.suaVez;
        final ultimo = sessao.linha.lances.length - 1;
        final outro = ultimo.isEven
            ? CorDoRepertorio.brancas
            : CorDoRepertorio.pretas;
        mensagem = switch (sessao.passoDoPlano) {
          (:final passo, :final de) => PerguntaDoPlano(passo, de, outro),
          null => Pergunta(_lanceDaLinha(ultimo), outro),
        };
      case VezDoApp():
        _fase = FaseDoTreino.vezDoApp;
        comecarACorrida();
        if (!pausa) return jogarDoApp();
        esperar(velocidade.pausa, jogarDoApp);
    }
    if (!noFim) mostrar(animar: animar);
  }

  /// O "Começar" do cartão "Agora, testar" (R14c).
  void comecarDoCartao() {
    if (_fase == FaseDoTreino.cartao) decidir(pausa: true);
  }

  /// A parada com o ✓ (R14b). O que o fim lê do banco começa aqui, para nada
  /// entrar no meio do movimento dele.
  void _parar() {
    _fase = FaseDoTreino.parada;
    mensagem = const TreinoAcabou();
    aoAcabar();
    final parada = RitmoDoResultado.atual.parada;
    if (parada == Duration.zero) return _abrirOFim(EfeitoDoFim.inteiro);
    esperar(parada, pularAParada);
    mostrar();
  }

  /// Um toque, o ✕ ou o voltar do Android; também o fim do tempo dela.
  void pularAParada() {
    if (naParada) _abrirOFim(EfeitoDoFim.inteiro);
  }

  LinhaCompleta _linhaCompleta() => LinhaCompleta(
    _lanceDaLinha((sessao.vez as FimDaLinha).comecoDaProxima - 1),
    doComeco: proximaLinhaSai == ProximaLinha.comeco,
  );

  /// "5… exf6"; nulo antes do 1º lance.
  String? _lanceDaLinha(int i) =>
      i < 0 ? null : lanceNumerado(i, sessao.linha.lances[i].san);

  void aoMover(Move lance, {bool? viaDragAndDrop}) {
    if (_fase != FaseDoTreino.suaVez || revendo || fora != null) return;
    final antes = sessao.linha;
    String numerado(String san) => lanceNumerado(antes.lances.length, san);
    switch (_rodada.responder(lance)) {
      case LanceIlegal():
        _devolverAPeca();
      case ForaDoRepertorio():
        // A sessão só diz o SAN: a casa sai do lance já normalizado (no
        // roque, a final do rei).
        errar(
          lanceDaMontagem(antes.chaveAtual(sessao.arvore), lance)!,
          arrastada: viaDragAndDrop ?? false,
        );
      case JaTreinado(:final lance):
        marca = null;
        mensagem = TambemEsta(numerado(lance.san));
        _devolverAPeca();
      case LanceRespondido(:final resposta):
        aoResponder(resposta);
        limparPergunta();
        final jogado = resposta.lance;
        marca = (casa: Move.parse(jogado.uci)!.to, certo: true);
        comentario = jogado.comentario;
        if (comentario == null || sessao.vez is FimDaLinha) {
          return decidir(pausa: true);
        }
        _fase = FaseDoTreino.comentario;
        mostrar();
    }
  }

  /// Sem animação: com ela e a posição igual, o chessground guardaria o
  /// arraste e poderia tirar a animação do lance seguinte.
  void _devolverAPeca() => mostrar(animar: false);

  /// "Seguir", depois do comentário: o app joga na hora, sem outra pausa.
  void seguir() {
    if (_fase != FaseDoTreino.comentario || revendo) return;
    final acertou = marca;
    limparPergunta();
    if (sessao.vez is FimDoTreino) marca = acertou;
    decidir(pausa: false);
  }

  /// Troca a escolha guardada, sem começar a linha.
  void mudarAProximaLinha() {
    final agora = proximaLinhaSai;
    if (agora == null || revendo) return;
    preferencias.proximaLinha = agora.outra;
    mensagem = _linhaCompleta();
    notifyListeners();
  }

  /// A sessão vai para a bifurcação; "do começo", só a tela repete a linha até
  /// ela.
  void proximaLinha() {
    if (_fase != FaseDoTreino.fimDaLinha || revendo) return;
    final repete = proximaLinhaSai == ProximaLinha.comeco;
    sessao.proximaLinha();
    motor.fecharNoTreino();
    limparPergunta();
    if (!repete) return decidir(pausa: true, animar: false);
    _fase = FaseDoTreino.vezDoApp;
    mensagem = Repetindo(_lanceDaLinha(sessao.linha.lances.length - 1)!);
    repetirDoComeco(() => decidir(pausa: true, animar: false));
  }

  // ---- O fim e as rodadas ----

  /// A saída no meio: o fim em pausa, sem a parada.
  void sairNoMeio() {
    aoAcabar();
    _abrirOFim(EfeitoDoFim.semQuadros);
  }

  void _abrirOFim(EfeitoDoFim efeito) {
    _efeito = efeito;
    _fimAberto++;
    parar();
    limparPergunta();
    _fase = FaseDoTreino.fim;
    motor.fecharNoTreino();
    mostrarNoMotor();
    // O ✕ do fim fica no lugar do ✕ do treino: o 2º de dois toques rápidos
    // não pode fechar o fim que o 1º abriu.
    esperar(const Duration(milliseconds: 300), () {});
    notifyListeners();
  }

  /// O fim acabou de abrir: o ✕ ainda não vale.
  bool get fimRecente => noFim && (_espera?.isActive ?? false);

  /// Do fim, começa [rodada] ou volta a ela, na mesma posição, se está em
  /// pausa.
  void comecar(RodadaDoTreino rodada) {
    if (!noFim) return;
    _rodada = rodada;
    comecarFolga();
    limparPergunta();
    decidir(pausa: true, animar: false);
  }

  /// Sair sem nenhuma resposta de uma rodada que saiu de um fim: volta a ele.
  void voltarAoFimAnterior() {
    _rodada = _rodada.anterior!;
    aoAcabar();
    _abrirOFim(EfeitoDoFim.nenhum);
  }

  /// Nenhuma espera continua (ao sair da tela).
  void parar() {
    recolherAPeca();
    pararEspera();
    pararFolga();
    pararACorrida();
    esquecerORever();
    // O tabuleiro sai da tela com a escolha da promoção aberta, e o
    // controlador a guardaria.
    tabuleiro.pendingPromotion = null;
  }

  // ---- A tela ----

  @override
  void esperar(Duration tempo, VoidCallback acao) {
    pararEspera();
    _espera = Timer(tempo, acao);
  }

  @override
  void pararEspera() => _espera?.cancel();

  @override
  void mostrar({bool animar = true}) {
    _recalcular();
    tabuleiro.updatePosition(_dados(), animate: animar);
    mostrarNoMotor();
    notifyListeners();
  }

  void _recalcular() {
    final chaves = linhaMostrada.chaves(sessao.arvore);
    _chave = chaves.last;
    _abertura = _base?.daLinha(posicoesDasChaves(chaves));
    _fichas = sessao.linha.fichas;
  }

  GameData _dados() {
    final fora = this.fora;
    final ultimo = fora?.uci ?? ultimoLanceJogado(linhaMostrada.lances)?.uci;
    return dadosDoTabuleiro(
      fora?.destino ?? _chave,
      ultimo == null ? null : Move.parse(ultimo),
      aceita: _fase == FaseDoTreino.suaVez && !revendo && fora == null,
      lado: sessao.cor == CorDoRepertorio.brancas
          ? PlayerSide.white
          : PlayerSide.black,
    );
  }

  @override
  void dispose() {
    pararEspera();
    pararFolga();
    tabuleiro.dispose();
    super.dispose();
  }
}
