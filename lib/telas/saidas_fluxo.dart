// O que o repertório nas partidas (C03) abre, dentro de "Minhas partidas": as
// listas, e o que elas e as posições dividem.
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/comparacao_das_partidas.dart';
import '../app/relatar_erro.dart';
import '../dominio/aberturas.dart';
import '../dominio/aberturas_das_partidas.dart';
import '../dominio/arvore.dart';
import '../dominio/diagnostico.dart';
import '../dominio/grupos_das_saidas.dart';
import '../dominio/posicao_da_saida.dart';
import '../dominio/uso_do_motor.dart';
import 'avaliacoes_do_treino.dart';
import 'partidas_fluxo.dart';
import 'saidas_demoras.dart';
import 'saidas_lista.dart';
import 'saidas_posicao.dart';

extension SaidasDoFluxo on FluxoDasPartidas {
  /// "Fora do repertório"; com [abertura], só as partidas dela.
  Future<void> abrirSaidas(
    BuildContext context, {
    AberturaJogada? abertura,
  }) async {
    if (comparacao.retrato case final retrato?) {
      await abrirTela(
        context,
        TelaDasSaidas(fluxo: this, inicial: retrato, abertura: abertura),
      );
    }
  }

  /// "Onde você demorou".
  Future<void> abrirDemoras(BuildContext context) async {
    if (comparacao.retrato case final retrato?) {
      await abrirTela(context, TelaDasDemoras(fluxo: this, inicial: retrato));
    }
  }
}

/// O que uma lista e as posições abertas dela dividem: as avaliações do
/// Stockfish e os nomes. Quem a cria e a acaba é a tela da lista.
class MesaDasSaidas {
  MesaDasSaidas(this.fluxo)
    : avaliacoes = AvaliacoesDoTreino(
        fluxo.motor,
        fluxo.preferencias,
        uso: UsoDoMotor.analise,
      ) {
    unawaited(_carregarBase());
  }

  final FluxoDasPartidas fluxo;
  final AvaliacoesDoTreino avaliacoes;

  /// Nula até abrir, ou se não abriu: sem os nomes.
  final ValueNotifier<BaseDeAberturas?> base = ValueNotifier(null);
  bool _acabou = false;

  Future<void> _carregarBase() async {
    try {
      final aberta = await fluxo.carregarAberturas();
      if (!_acabou) base.value = aberta;
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.carregarAberturas);
    }
  }

  /// As árvores relidas depois de uma ação, mais novas que as da comparação da
  /// lista.
  final Map<int, ArvoreDoRepertorio> _lidas = {};

  void lida(int repertorio, ArvoreDoRepertorio arvore) =>
      _lidas[repertorio] = arvore;

  /// A lista passou a uma comparação feita depois delas.
  void esquecerAsLidas() => _lidas.clear();

  ArvoreDoRepertorio arvoreDe(int repertorio, RetratoDaComparacao retrato) =>
      _lidas[repertorio] ?? retrato.repertorios[repertorio]!.arvore;

  /// A [posicao] na árvore de agora; nula se já não é do caso dela.
  PosicaoDaSaida? naArvore(
    PosicaoDasPartidas posicao,
    RetratoDaComparacao retrato,
  ) => PosicaoDaSaida.de(posicao, arvoreDe(posicao.repertorioId, retrato));

  /// A última ação de uma posição, até a árvore relida: a pessoa pode voltar à
  /// lista antes de ela acabar.
  Future<void>? emCurso;

  void dispose() {
    _acabou = true;
    avaliacoes.dispose();
    base.dispose();
  }
}

/// Uma lista de posições e a troca dela por uma comparação nova: só depois que a
/// pessoa volta de uma posição, com a conta pronta e sem outra tela por cima. Se
/// ela volta antes, vê a cópia antiga, e a troca vem logo depois, no lugar.
mixin ListaDaComparacao<T extends StatefulWidget> on State<T> {
  FluxoDasPartidas get fluxo;
  RetratoDaComparacao get inicial;

  late final MesaDasSaidas mesa = MesaDasSaidas(fluxo);
  late RetratoDaComparacao retrato = inicial;

  /// Os itens na tela, na ordem.
  List<PosicaoDaSaida> get itens;

  List<PosicaoDaSaida> nasArvores(Iterable<PosicaoDasPartidas> posicoes) => [
    for (final p in posicoes) ?mesa.naArvore(p, retrato),
  ];

  /// O [retrato] é outro: refaz os [itens].
  void aoTrocar();

  bool _voltou = false;
  bool _abrindo = false;

  @override
  void initState() {
    super.initState();
    fluxo.comparacao.addListener(_trocarSeDer);
  }

  @override
  void dispose() {
    fluxo.comparacao.removeListener(_trocarSeDer);
    mesa.dispose();
    super.dispose();
  }

  void _trocarSeDer() {
    final comparacao = fluxo.comparacao;
    if (!_voltou || comparacao.refazendo) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    _voltou = false;
    final novo = comparacao.retrato;
    if (comparacao.falhou || novo == null || identical(novo, retrato)) return;
    setState(() {
      retrato = novo;
      mesa.esquecerAsLidas();
      aoTrocar();
    });
  }

  /// O item em que a pessoa tocou; se ele saiu da lista, nada.
  Future<void> abrir(String id) async {
    // Na árvore de agora: a lista ainda pode ser a de antes de uma ação.
    final abertas = nasArvores([for (final i in itens) i.posicao]);
    final lugar = abertas.indexWhere((i) => i.posicao.id == id);
    if (_abrindo || lugar < 0) return;
    _abrindo = true;
    try {
      await fluxo.abrirTela(
        context,
        TelaDaPosicaoDaSaida(
          mesa: mesa,
          retrato: retrato,
          posicoes: [for (final i in abertas) i.posicao],
          lugar: lugar,
        ),
      );
      await mesa.emCurso;
    } finally {
      _abrindo = false;
    }
    if (!mounted) return;
    _voltou = true;
    _trocarSeDer();
  }
}
