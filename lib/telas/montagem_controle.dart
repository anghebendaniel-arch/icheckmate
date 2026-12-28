import 'dart:async';

import 'package:dartchess/dartchess.dart' show Move;
import 'package:flutter/foundation.dart';

import '../app/motor_de_analise.dart';
import '../app/preferencias.dart';
import '../app/relatar_erro.dart';
import '../dados/gravacao_da_montagem.dart';
import '../dominio/arvore.dart';
import '../dominio/arvore_em_ensaio.dart';
import '../dominio/base_de_lances.dart';
import '../dominio/comeco_da_montagem.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/diagnostico.dart';
import '../dominio/linha_do_estudo.dart' show lanceNumerado;
import '../dominio/montagem_do_repertorio.dart';
import 'avaliar_lance.dart';
import 'montagem_conferencia.dart';
import 'montagem_espera.dart';
import 'montagem_linhas.dart';
import 'montagem_tipos.dart';

export 'montagem_espera.dart';
export 'montagem_tipos.dart';

/// O andamento de "Montar com ajuda" (R09b): a pergunta na tela, as sugestões,
/// o que é gravado e o caminho de volta. As regras são do domínio
/// ([MontagemDoRepertorio]); aqui, a ordem das coisas. Num repertório que já
/// existe (R09c), só acrescenta: uma posição que já tem lance da pessoa nunca
/// vira pergunta, e a troca só vale para o que foi guardado aqui. Depois de
/// gravar, tudo aqui já é da próxima pergunta, e a tela lê a [espera] (R09d).
class ControleDaMontagem extends ChangeNotifier with LinhasDaMontagem {
  ControleDaMontagem({
    required this.comeco,
    required BaseDeLances base,
    required this.faixa,
    required this.gravacao,
    required this.motor,
    required this.preferencias,
    required this.decidirTroca,
    required this.aoAvisar,
  }) : montagem = MontagemDoRepertorio(
         consulta: ConsultaDaBase(base, faixa),
         linha: comeco.lances,
         cor: comeco.cor,
         antes: comeco.existente?.arvore,
       );

  final ComecoDaMontagem comeco;
  final FaixaDeRating faixa;
  final GravacaoDaMontagem gravacao;
  final MotorDeAnalise motor;
  final Preferencias preferencias;

  /// Nulo: cancelou.
  final Future<EscolhaDaTroca?> Function(DecisaoDeTroca) decidirTroca;
  final void Function(AvisoDaMontagem) aoAvisar;

  @override
  final MontagemDoRepertorio montagem;
  @override
  late final ConferenciaDaMontagem conferencia = ConferenciaDaMontagem(
    motor,
    aoMudar: _avisar,
  );

  late final EsperaDaMontagem _espera = EsperaDaMontagem(aoMudar: _avisar);

  /// Não nulo: um lance acabou de ser guardado, e a pergunta ainda não vale.
  MomentoDaEspera? get espera => _espera.agora;
  Duration get animacao => _espera.ritmo.andar;
  void pularEspera() {
    if (!_saiu) _espera.pular();
  }

  /// Nulo até o 1º lance guardado, num repertório novo.
  int? get repertorioId => _repertorioId;
  late int? _repertorioId = comeco.existente?.id;

  @override
  ArvoreDoRepertorio get arvore => _arvore;
  late ArvoreDoRepertorio _arvore =
      comeco.existente?.arvore ?? ArvoreDoRepertorio.vazia;

  EtapaDaMontagem get etapa => _etapa;
  EtapaDaMontagem _etapa = EtapaDaMontagem.primeira;
  late PercursoDaMontagem _percurso;

  /// Os lances da pessoa guardados nesta montagem.
  int get guardados => _guardados;
  int _guardados = 0;

  /// Quantos faltam na etapa; nulo até a 1ª conta.
  int? get faltam => _faltam;
  int? _faltam;

  final Set<String> _puladas = {};

  /// As posições das perguntas desta sessão, na ordem em que foram respondidas
  /// ou puladas; a última pode ser a que espera resposta.
  final List<String> _caminho = [];
  int _indice = 0;
  bool get podeVoltar => _indice > 0;

  /// O destino do último lance guardado.
  String? _ultimo;

  /// A posição na tela: a da pergunta ou, antes da conta, a de partida.
  @override
  PosicaoDaMontagem get aqui => _aqui;
  late PosicaoDaMontagem _aqui = montagem.comeco;
  bool get calculando => _faltam == null;

  /// Não nulo: a etapa acabou, e não há pergunta. Só depois da [espera].
  FimDaEtapa? get fim => espera == null ? _fim : null;
  FimDaEtapa? _fim;

  /// O lance no tabuleiro que espera o Stockfish.
  LanceDaMontagem? get jogado => _jogado;
  LanceDaMontagem? _jogado;
  LanceADecidir? get aDecidir => _aDecidir;
  LanceADecidir? _aDecidir;

  /// Uma gravação, ou a janela da troca, está em curso: nenhum toque vale.
  bool get ocupado => _ocupado;
  bool _ocupado = false;

  bool _saiu = false;
  bool _descartado = false;

  /// Com a tela já desenhada: a conta da etapa lê a base. Começa na 1ª que tem
  /// alguma pergunta.
  void comecar() {
    if (_saiu || !calculando) return;
    _etapa = montagem.primeiraEtapa(_arvore) ?? _etapa;
    _refazerAConta();
    _irParaAProxima();
  }

  void _refazerAConta() {
    _percurso = montagem.percorrer(_arvore, _etapa);
    _guardados = montagem.guardados(_arvore);
    _faltam = montagem.faltam(_arvore, _etapa, puladas: _puladas);
  }

  /// A próxima da fila; sem nenhuma, o fim da etapa. Com [respondida], a tela
  /// chega lá depois da espera.
  void _irParaAProxima({PerguntaRespondida? respondida}) {
    final proxima = _percurso.proxima(depoisDe: _ultimo, puladas: _puladas);
    if (respondida != null) _espera.comecar(respondida, proxima);
    if (proxima == null) {
      conferencia.parar();
      _jogado = null;
      _aDecidir = null;
      _indice = _caminho.length;
      final depois = _etapa.proxima;
      _fim = (
        guardados: _guardados,
        pulados: _puladas.where((c) => _percurso.posicao(c) != null).length,
        acrescenta: depois == null
            ? 0
            : montagem.faltam(_arvore, depois, puladas: _puladas),
      );
      return _avisar();
    }
    _caminho.add(proxima.chave);
    _mostrar(_caminho.length - 1);
  }

  void _mostrar(int indice) {
    _indice = indice;
    _aqui = _percurso.posicao(_caminho[indice])!;
    _fim = null;
    _jogado = null;
    _aDecidir = null;
    mostrarLinhas();
    _avisar();
  }

  /// A pergunta está na tela e aceita resposta.
  bool get perguntando =>
      !_ocupado && !calculando && espera == null && _fim == null;
  bool get _perguntando => perguntando && !_saiu;

  /// O "+" ou o ✓ de uma linha.
  void escolher(LanceDaMontagem lance) {
    if (!_perguntando || _jogado != null || lance.origem != _aqui.chave) return;
    if (estaGuardado(lance)) return _seguirEmFrente();
    if (!podeGuardar(lance)) return;
    _aDecidir = null;
    unawaited(_guardar(lance));
  }

  /// Um lance no tabuleiro. O que estava à vista e não perde vantagem grava,
  /// também sem o Stockfish: o aviso já está na tela. Os outros esperam a pessoa
  /// decidir (R09d).
  void jogar(Move move, {bool arrastado = false}) {
    if (!_perguntando || _jogado != null || _aDecidir != null) return _avisar();
    final lance = lanceDaMontagem(_aqui.chave, move);
    if (lance == null) return _avisar();
    if (estaGuardado(lance)) return _seguirEmFrente();
    if (repete(lance)) {
      aoAvisar(AvisoDaMontagem.repete);
      return _avisar();
    }
    // O Stockfish pode mudar a lista enquanto confere.
    final aVista = estaAVista(lance);
    _jogado = lance;
    if (!arrastado) _espera.andar();
    conferencia.conferirJogado(
      lance,
      (r) => _aoConferir(lance, r, aVista: aVista),
    );
    _avisar();
  }

  void _aoConferir(
    LanceDaMontagem lance,
    LanceAvaliado? r, {
    required bool aVista,
  }) {
    final gravidade = r == null
        ? null
        : gravidadeDe((origem: lance.origem, uci: lance.uci), r);
    if (aVista && gravidade == null) {
      unawaited(_guardar(lance));
      return;
    }
    // A peça volta.
    _espera.parar();
    _jogado = null;
    _aDecidir = (
      jogado: sugestaoDe(lance),
      avaliacao: r?.avaliacao,
      perda: r?.perda,
      gravidade: gravidade,
    );
    _avisar();
  }

  void guardarMesmoAssim() {
    final lance = _aDecidir?.jogado.lance;
    if (lance != null && _perguntando) unawaited(_guardar(lance));
  }

  void escolherOutro() {
    if (!_perguntando) return;
    _aDecidir = null;
    _avisar();
  }

  void pular() {
    if (!_perguntando) return;
    if (_arvore.guardadosEm(_aqui.chave).isEmpty && _puladas.add(_aqui.chave)) {
      _refazerAConta();
    }
    _seguirEmFrente();
  }

  void voltar() {
    if (_perguntando && podeVoltar) _mostrar(_indice - 1);
  }

  /// A seguinte do caminho de volta; no fim dele, a próxima da fila.
  void _seguirEmFrente() =>
      _indice + 1 < _caminho.length ? _mostrar(_indice + 1) : _irParaAProxima();

  void continuar() {
    final proxima = _etapa.proxima;
    if (_fim == null || _saiu || proxima == null) return;
    _etapa = proxima;
    _ultimo = null;
    _refazerAConta();
    _irParaAProxima();
  }

  /// Grava [novo] na posição da tela e vai para a próxima pergunta, com a
  /// espera. Se ela já
  /// tem um lance, pergunta antes; com dois, vale o último guardado.
  Future<void> _guardar(LanceDaMontagem novo) async {
    if (_ocupado) return;
    _ocupado = true;
    conferencia.pausar();
    _avisar();
    final aqui = _aqui;
    final respondida = respondidaCom(novo, jaAndou: _jogado != null);
    try {
      final plano = montagem.planejar(_arvore, _etapa, aqui, novo);
      final antigo = _arvore.guardadosEm(aqui.chave).lastOrNull;
      EscolhaDaTroca? escolha;
      if (antigo != null) {
        escolha = await decidirTroca((
          antigo: lanceNumerado(aqui.caminho.length, antigo.san),
          novo: numerado(novo),
          saem: montagem.seusDepoisDe(plano.depois, antigo),
        ));
        if (_saiu) return;
        if (escolha == null) return _ficarNaPergunta();
      }
      final id = _repertorioId;
      final gravado = id == null
          ? await gravacao.comecar(
              nome: comeco.nome,
              cor: comeco.cor,
              lances: plano.lances,
            )
          : escolha == EscolhaDaTroca.trocar
          ? await gravacao.trocar(id, plano.lances, antigo: antigo!.id)
          : await gravacao.guardar(id, plano.lances);
      _repertorioId = gravado.id;
      if (id == null) {
        preferencias.guardarComecoDaMontagem(gravado.id, [
          for (final l in comeco.lances) l.uci,
        ]);
      }
      _arvore = gravado.arvore;
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.gravarLance);
      if (_saiu) return;
      aoAvisar(AvisoDaMontagem.naoSalvou);
      return _ficarNaPergunta(comOAviso: true);
    }
    if (_saiu) return;
    _ocupado = false;
    _puladas.remove(aqui.chave);
    _ultimo = novo.destino;
    _refazerAConta();
    _arrumarOCaminho(aqui.chave);
    _irParaAProxima(respondida: respondida);
  }

  void _ficarNaPergunta({bool comOAviso = false}) {
    _espera.parar();
    _ocupado = false;
    _jogado = null;
    if (!comOAviso) _aDecidir = null;
    conferirLinhas();
    _avisar();
  }

  /// A respondida agora fica por último. Saem a que esperava resposta, que volta
  /// pela fila, e as que já não estão no repertório.
  void _arrumarOCaminho(String respondida) {
    _caminho
      ..removeWhere(
        (c) =>
            c == respondida ||
            _percurso.posicao(c) == null ||
            _arvore.guardadosEm(c).isEmpty && !_puladas.contains(c),
      )
      ..add(respondida);
  }

  /// No começo da saída (o X, "Parar aqui", o estudo ou o voltar do Android):
  /// para e desliga o motor, se ele não é das outras telas. Aqui, e não no
  /// [dispose], que só chega no fim da animação: a tela de baixo já pode ter
  /// pedido uma análise.
  void sair() {
    if (_saiu) return;
    _saiu = true;
    _espera.parar();
    conferencia.pausar();
    if (!preferencias.motorLigado) unawaited(motor.desligar());
  }

  void _avisar() {
    if (!_descartado) notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    _saiu = true;
    _espera.parar();
    conferencia.dispose();
    super.dispose();
  }
}
