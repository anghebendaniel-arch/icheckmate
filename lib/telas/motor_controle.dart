import 'dart:async';
import 'dart:math' as math;

import 'package:dartchess/dartchess.dart' show NormalMove, Side;
import 'package:flutter/foundation.dart';

import '../app/motor_de_analise.dart';
import '../app/preferencias.dart';
import '../app/relatar_erro.dart';
import '../dominio/diagnostico.dart';
import '../dominio/escolhas_do_motor.dart';
import '../dominio/posicao_no_motor.dart';
import '../dominio/saida_do_motor.dart';

/// Uma posição na tela: a chave dela e quantos meios-lances há antes (para
/// numerar os lances do motor).
typedef PosicaoNaTela = ({String chave, int antes});

/// O que muda o tabuleiro: a barra ao lado e a seta do melhor lance.
typedef MotorNoTabuleiro = ({bool mostra, NormalMove? melhor});

/// O motor de uma tela (E01, E02): liga e desliga, pede a análise da posição
/// que o tabuleiro mostra e guarda o que a barra, o bloco e a seta mostram. A
/// tela diz a posição ([mostrar]) e quando está à vista ([aVista]). Um
/// resultado de outra posição nunca entra.
class ControleDoMotor extends ChangeNotifier {
  ControleDoMotor(this._motor, this._preferencias, {required this.uso})
    : _noTreino = false,
      _ligado = _preferencias.motorLigado;

  /// O do estudo aberto pela conferência (E06): começa ligado, sem ler nem
  /// gravar a escolha das outras telas, até a pessoa tocar no ícone. Ao fechar,
  /// não desliga o motor: a conferência de baixo já voltou a pedir.
  ControleDoMotor.jaLigado(this._motor, this._preferencias)
    : _noTreino = false,
      uso = UsoDoMotor.estudo,
      _semEscolha = true,
      _ligado = true;

  /// O do treino (E01b): começa desligado, não lê nem grava a escolha das
  /// outras telas e mostra até [linhasDoMotorNoTreino] linhas. Fechado, só para
  /// o cálculo: a próxima pergunta não espera o motor abrir de novo.
  ControleDoMotor.doTreino(this._motor, this._preferencias, {required this.uso})
    : _noTreino = true,
      _ligado = false;

  /// Entre um resultado e o próximo na tela.
  static const intervalo = Duration(milliseconds: 200);

  final MotorDeAnalise _motor;
  final Preferencias _preferencias;
  final bool _noTreino;

  /// A tela de onde vem o pedido.
  final UsoDoMotor uso;

  /// [ControleDoMotor.jaLigado], antes do 1º toque no ícone.
  bool _semEscolha = false;

  /// No treino: já ligou alguma vez.
  bool _foiAberto = false;

  /// Logo depois de cada pedido de análise: quem também usa o motor da tela
  /// (T22) sabe que ficou atrás.
  VoidCallback? aoPedir;

  StreamSubscription<ResultadoDoMotor>? _assinatura;
  Timer? _espera;
  ResultadoDoMotor? _guardado;

  bool _ligado;
  bool get ligado => _ligado;

  /// A que o tabuleiro mostra; nula quando o motor não vale na tela (árvore
  /// que não abriu, modo plano).
  PosicaoNaTela? get posicao => _posicao;
  PosicaoNaTela? _posicao;
  bool get disponivel => _posicao != null;

  /// A barra, o bloco e a seta aparecem.
  bool get mostra => _ligado && disponivel;

  SituacaoNoMotor get situacao => _situacao;
  SituacaoNoMotor _situacao = SituacaoNoMotor.analisa;

  /// As linhas da posição na tela; vazia antes do 1º resultado.
  List<LanceDoMotor> get lances => _lances;
  List<LanceDoMotor> _lances = const [];

  /// O espaço reservado, em linhas: as escolhidas ou, se há menos, os lances
  /// legais.
  int get linhasReservadas => _reservadas;
  int _reservadas = 0;
  late int _linhasPedidas = linhasEscolhidas;

  /// As de Configurações; no treino, até 3.
  int get linhasEscolhidas => _noTreino
      ? math.min(_preferencias.linhasDoMotor, linhasDoMotorNoTreino)
      : _preferencias.linhasDoMotor;

  /// Nula antes do 1º resultado.
  int? get profundidade => _profundidade;
  int? _profundidade;
  bool get terminou => _terminou;
  bool _terminou = false;
  bool get falhou => _falhou;
  bool _falhou = false;

  /// A avaliação da posição na tela; nula antes do 1º resultado.
  Avaliacao? get avaliacao => _avaliacao;
  Avaliacao? _avaliacao;

  /// A parte branca da barra: ao trocar de posição, fica onde estava até o 1º
  /// resultado novo.
  double get parteBranca => _parteBranca;
  double _parteBranca = 0.5;

  /// Só muda quando o tabuleiro muda.
  ValueListenable<MotorNoTabuleiro> get noTabuleiro => _noTabuleiro;
  late final ValueNotifier<MotorNoTabuleiro> _noTabuleiro = ValueNotifier((
    mostra: mostra,
    melhor: null,
  ));

  bool _aVista = false;

  /// A tela está à vista: aba certa, nenhuma tela por cima e o app na frente.
  /// Ao voltar, relê as escolhas (outra tela pode ter mudado) e analisa de
  /// novo; no treino, continua ligado ou desligado como estava.
  set aVista(bool aVista) {
    if (aVista == _aVista) return;
    _aVista = aVista;
    if (!aVista) return _parar();
    if (!_noTreino && !_semEscolha) _ligado = _preferencias.motorLigado;
    _recomecar();
  }

  /// O tabuleiro passou a mostrar [posicao]. Sem efeito se é a mesma.
  void mostrar(PosicaoNaTela? posicao) {
    if (posicao == _posicao) return;
    _posicao = posicao;
    _recomecar();
  }

  void ligarOuDesligar() {
    _ligado = !_ligado;
    _semEscolha = false;
    if (_noTreino) {
      _foiAberto = true;
      return _recomecar();
    }
    _preferencias.motorLigado = _ligado;
    _recomecar();
    if (!_ligado) unawaited(_motor.desligar());
  }

  /// Só no treino: volta a desligado, sem fechar o processo.
  void fecharNoTreino() {
    assert(_noTreino);
    if (!_ligado) return;
    _ligado = false;
    _recomecar();
  }

  /// O serviço já fechou o motor que falhou: um pedido novo abre outro.
  void tentarDeNovo() => _recomecar();

  void _parar() {
    unawaited(_assinatura?.cancel());
    _assinatura = null;
    _espera?.cancel();
    _espera = null;
    _guardado = null;
  }

  void _recomecar() {
    _parar();
    _lances = const [];
    _profundidade = null;
    _terminou = false;
    _falhou = false;
    _avaliacao = null;
    _reservadas = 0;
    _linhasPedidas = linhasEscolhidas;
    final posicao = _posicao;
    if (_ligado && posicao != null) {
      final (:situacao, :vez, :lancesLegais) = posicaoNoMotor(posicao.chave);
      _situacao = situacao;
      switch (situacao) {
        case SituacaoNoMotor.analisa:
          _reservadas = _linhasPedidas < lancesLegais
              ? _linhasPedidas
              : lancesLegais;
          if (_aVista) _pedir(posicao);
        case SituacaoNoMotor.xequeMate:
          // Quem joga levou o mate.
          _parteBranca = vez == Side.white ? 0 : 1;
        case SituacaoNoMotor.empate || SituacaoNoMotor.naoAceita:
          _parteBranca = 0.5;
      }
    } else if (!_ligado) {
      _parteBranca = 0.5;
    }
    _avisar();
  }

  void _pedir(PosicaoNaTela posicao) {
    _assinatura = _motor
        .analisar(
          posicao.chave,
          linhas: _linhasPedidas,
          tempo: _preferencias.tempoDoMotor.duracao,
          uso: uso,
        )
        .listen(_aoChegar, onError: _aoFalhar);
    aoPedir?.call();
  }

  /// O 1º resultado e o último aparecem na hora; no meio, um a cada
  /// [intervalo], sempre o mais novo.
  void _aoChegar(ResultadoDoMotor resultado) {
    if (resultado.chave != _posicao?.chave) return;
    if (_espera != null && !resultado.terminou) {
      _guardado = resultado;
      return;
    }
    _espera?.cancel();
    _espera = null;
    _guardado = null;
    _aplicar(resultado);
    if (!resultado.terminou) _espera = Timer(intervalo, _aoAcabarAEspera);
  }

  void _aoAcabarAEspera() {
    _espera = null;
    if (_guardado case final resultado?) _aoChegar(resultado);
  }

  void _aplicar(ResultadoDoMotor resultado) {
    final melhor = resultado.linhas.first;
    _lances = lancesDoMotor(
      resultado.chave,
      resultado.linhas,
      antes: _posicao!.antes,
    );
    _profundidade = melhor.profundidade;
    _terminou = resultado.terminou;
    _avaliacao = melhor.avaliacao;
    _parteBranca = melhor.avaliacao.parteBranca;
    _avisar();
  }

  void _aoFalhar(Object erro, StackTrace pilha) {
    relatarErro(erro, pilha, AcaoDoApp.analisarPosicao);
    _parar();
    _falhou = true;
    _lances = const [];
    _avaliacao = null;
    _avisar();
  }

  void _avisar() {
    _noTabuleiro.value = (mostra: mostra, melhor: _lances.firstOrNull?.lance);
    notifyListeners();
  }

  @override
  void dispose() {
    _parar();
    // O processo aberto no treino não fica parado. Com a escolha das outras
    // telas ligada, ele é delas: o estudo de baixo já voltou a pedir análise,
    // e desligar acabaria com o pedido dele.
    if (_foiAberto && !_preferencias.motorLigado) unawaited(_motor.desligar());
    _noTabuleiro.dispose();
    super.dispose();
  }
}
