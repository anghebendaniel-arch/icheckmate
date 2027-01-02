import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../dominio/andamento_da_abertura.dart';
import '../dominio/niveis_da_abertura.dart';
import '../dominio/nome_da_variante.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'aprender_ajuda.dart';
import 'aprender_aba.dart' show textoDaFalha;
import 'aprender_busca.dart';
import 'aprender_contas.dart';
import 'aprender_fluxo.dart';
import 'aprender_legenda.dart';
import 'aprender_nivel.dart';
import 'aprender_prova.dart';
import 'aprender_variante.dart';
import 'folha_de_ajuda.dart' show BotaoDeAjuda;
import 'livro_aba.dart';
import 'meus_treinos_estados.dart' show TextoNoCentro;
import 'tela_a_vista.dart';
import 'titulo_da_barra.dart';

/// Uma abertura de Aprender (R14): um cartão por nível, com as variantes num
/// caminho até a prova (R12b), e embaixo a variante ou a prova escolhida. Ninguém
/// tocou em nenhuma: a escolhida é a da vez.
class TelaDaAbertura extends StatefulWidget {
  const TelaDaAbertura({super.key, required this.id, required this.fluxo});

  final int id;
  final FluxoDeAprender fluxo;

  @override
  State<TelaDaAbertura> createState() => _TelaDaAberturaState();
}

class _TelaDaAberturaState extends State<TelaDaAbertura> {
  ContasDeAprender get _contas => widget.fluxo.contas;

  /// A que a pessoa tocou, até um treino ou o estudo; sem nome, a prova.
  ({NivelDaAbertura nivel, NomeDaVariante? nome})? _tocada;

  /// Os níveis que ela descobriu, enquanto a tela estiver aberta.
  final Set<NivelDaAbertura> _descobertos = {};

  /// Um treino, uma montagem ou o estudo abrindo: um toque só.
  bool _ocupada = false;

  final _busca = BuscaDaEscolhida();

  /// A aba escolhida (R17): começa sempre em Medalhas.
  bool _noLivro = false;
  TocadaNoLivro? _tocadaNoLivro;
  final _buscaNoLivro = BuscaDaEscolhida();

  /// A pessoa já foi ao Livro, com esta tela aberta.
  bool _pediuOLivro = false;
  bool _aVista = false;

  @override
  void initState() {
    super.initState();
    _contas.addListener(_aoMudar);
    _contas.livro.addListener(_redesenhar);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _aVista = telaAVista(context);
    _contas.mudarAVista(this, aVista: _aVista);
    _cuidarDoLivro();
  }

  @override
  void dispose() {
    _contas
      ..mudarAVista(this, aVista: false)
      ..removeListener(_aoMudar);
    _contas.livro
      ..largar(this)
      ..removeListener(_redesenhar);
    super.dispose();
  }

  void _aoMudar() {
    _cuidarDoLivro();
    _redesenhar();
  }

  void _redesenhar() => setState(() {});

  static ({NivelDaAbertura nivel, NomeDaVariante? nome}) _qual(
    EscolhaDaAbertura escolha,
  ) => (
    nivel: escolha.nivel,
    nome: switch (escolha) {
      VarianteEscolhida(:final variante) => variante.nome,
      ProvaEscolhida() => null,
    },
  );

  EscolhaDaAbertura _escolhida(AndamentoDaAbertura andamento) {
    final mapa = andamento.mapa;
    return switch (_tocada) {
          (:final nivel, nome: null) when mapa.variantes[nivel]!.isNotEmpty =>
            ProvaEscolhida(nivel),
          (:final nivel, :final nome?) => switch (mapa.variante(nivel, nome)) {
            final v? => VarianteEscolhida(v),
            null => null,
          },
          _ => null,
        } ??
        andamento.aVez!;
  }

  /// Abre uma tela por cima. [doLivro]: a variante do Livro que ela treina.
  Future<void> _fazer(
    Future<void> Function() abrir, {
    NomeDaVariante? doLivro,
  }) async {
    if (_ocupada) return;
    _ocupada = true;
    try {
      await abrir();
    } finally {
      _ocupada = false;
    }
    if (!mounted) return;
    setState(() {
      _tocada = null;
      if (doLivro != null) _tocadaNoLivro = (nome: doLivro, daVolta: true);
    });
  }

  void _irPara({required bool oLivro}) {
    setState(() => _noLivro = oLivro);
    _cuidarDoLivro();
  }

  /// A conta do Livro anda com esta tela à vista, depois de a pessoa o abrir, nas
  /// duas abas. A que já foi feita só se refaz.
  void _cuidarDoLivro() {
    final mapa = _contas.abertura(widget.id)?.andamento?.mapa;
    final bases = _contas.bases;
    _pediuOLivro = _pediuOLivro || _noLivro;
    if (_aVista &&
        mapa != null &&
        bases != null &&
        (_pediuOLivro || _contas.livro.livro(widget.id) != null)) {
      _contas.livro.pedir(this, widget.id, mapa, bases.aberturas);
    } else {
      _contas.livro.largar(this);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final abertura = _contas.abertura(widget.id);
    final andamento = abertura?.andamento;
    return Scaffold(
      appBar: AppBar(
        title: abertura == null
            ? null
            : TituloDaBarra(
                abertura.repertorio.nome,
                embaixo: abertura.repertorio.cor == CorDoRepertorio.brancas
                    ? textos.brancas
                    : textos.pretas,
                chaveDeBaixo: const Key('aprender-cor'),
              ),
        actions: [
          BotaoDeAjuda(
            key: const Key('aprender-ajuda'),
            dica: textos.comoFuncionamAsMedalhas,
            folha: (_) => const AjudaDasMedalhas(),
          ),
          IconButton(
            key: const Key('aprender-estudo'),
            tooltip: textos.verNoEstudo,
            icon: const Icon(Icons.account_tree_outlined),
            onPressed: abertura == null
                ? null
                : () => unawaited(
                    _fazer(() => widget.fluxo.abrirEstudo(context, widget.id)),
                  ),
          ),
        ],
      ),
      body: switch (andamento) {
        null => TextoNoCentro(switch (_contas.falha) {
          null => textos.contandoVariantes,
          final falha => textoDaFalha(textos, falha),
        }),
        final a => Column(
          children: [
            _seletor(textos),
            Expanded(
              child: _noLivro
                  ? _livro(textos, a)
                  : a.total == 0
                  ? Center(
                      child: SingleChildScrollView(
                        child: TextoNoCentro(textos.poucasPartidasParaAprender),
                      ),
                    )
                  : _niveis(context, a),
            ),
          ],
        ),
      },
    );
  }

  Widget _seletor(AppLocalizations textos) => Padding(
    padding: const EdgeInsets.fromLTRB(10, 2, 10, 6),
    child: SegmentedButton<bool>(
      expandedInsets: EdgeInsets.zero,
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(visualDensity: VisualDensity.compact),
      segments: [
        for (final (oLivro, nome) in [
          (false, textos.abaMedalhas),
          (true, textos.abaLivro),
        ])
          ButtonSegment(
            value: oLivro,
            label: Text(
              nome,
              key: Key(oLivro ? 'aba-livro' : 'aba-medalhas'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      selected: {_noLivro},
      onSelectionChanged: (escolha) => _irPara(oLivro: escolha.single),
    ),
  );

  /// Com qualquer medalha, sem nenhum nível a ganhar ou porque a pessoa quis.
  bool _livroAberto(AndamentoDaAbertura andamento) =>
      andamento.medalhas.isNotEmpty ||
      andamento.total == 0 ||
      _contas.livro.abertoMesmoAssim(widget.id);

  Widget _livro(AppLocalizations textos, AndamentoDaAbertura andamento) =>
      AbaDoLivro(
        livro: _contas.livro.livro(widget.id),
        falha: _contas.livro.falhou
            ? textoDaFalha(textos, FalhaDeAprender.base)
            : null,
        andamento: andamento,
        aberto: _livroAberto(andamento),
        tocada: _tocadaNoLivro,
        busca: _buscaNoLivro,
        aoTocar: (v) =>
            setState(() => _tocadaNoLivro = (nome: v.nome, daVolta: false)),
        aoAprender: (v) => unawaited(
          _fazer(
            () => widget.fluxo.aprenderDoLivro(context, widget.id, v),
            doLivro: v.nome,
          ),
        ),
        aoAbrirMesmoAssim: () => _contas.livro.abrirMesmoAssim(widget.id),
        aoContinuar: () {
          _tocada = null;
          _irPara(oLivro: false);
        },
      );

  /// Quantos lances de [v] faltam aprender no Livro já aberto e contado.
  int _faltamNoLivro(AndamentoDaAbertura andamento, VarianteDoNivel v) =>
      !_livroAberto(andamento)
      ? 0
      : _contas.livro
                .livro(widget.id)
                ?.variante(v.nome)
                ?.faltam(andamento.treinados) ??
            0;

  Widget _niveis(BuildContext context, AndamentoDaAbertura andamento) {
    final textos = AppLocalizations.of(context);
    final escolhida = _escolhida(andamento);
    // Escolhida num nível que voltou a ficar coberto: ele fica aberto.
    bool aberto(NivelDaAbertura n) =>
        n == andamento.atual ||
        andamento.temMedalha(n) ||
        n == escolhida.nivel ||
        andamento.completo(n) ||
        _descobertos.contains(n);
    final niveis = andamento.mapa.niveis;
    _busca.levar(
      _qual(escolhida),
      regras: [
        _tocada == null
            ? ScrollPositionAlignmentPolicy.explicit
            // O cartão de baixo pode ter crescido por cima dela.
            : ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ],
    );
    return LayoutBuilder(
      builder: (context, espaco) => Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              key: const Key('aprender-niveis'),
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LinhaDaLegenda(
                    const IconeDaLegenda(Icons.group_outlined),
                    textos.legendaDaChance,
                  ),
                  const SizedBox(height: 2),
                  LinhaDaLegenda(
                    const IconeDaLegenda(Icons.arrow_downward),
                    textos.legendaDaVolta,
                  ),
                  const SizedBox(height: 2),
                  LinhaDaLegenda(
                    const LivrinhoDaLegenda(),
                    textos.legendaDoLivro,
                  ),
                  for (final (i, nivel) in niveis.indexed) ...[
                    const SizedBox(height: 10),
                    if (aberto(nivel))
                      CartaoDoNivel(
                        nivel,
                        andamento: andamento,
                        escolhida: escolhida,
                        chaveDaEscolhida: _busca.chave,
                        aoEscolher: (e) => setState(() => _tocada = _qual(e)),
                      )
                    else
                      NivelCoberto(
                        nivel,
                        // Os sem nenhuma variante não aparecem.
                        depoisDe: niveis[i - 1],
                        aoTocar: () => setState(() => _descobertos.add(nivel)),
                      ),
                  ],
                ],
              ),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: espaco.maxHeight / 2),
            child: switch (escolhida) {
              VarianteEscolhida(:final variante) => CartaoDaVariante(
                variante,
                andamento: andamento,
                noLivro: _faltamNoLivro(andamento, variante),
                aoTreinar: () => unawaited(
                  _fazer(
                    () => widget.fluxo.treinar(context, widget.id, variante),
                  ),
                ),
              ),
              ProvaEscolhida(:final nivel) => CartaoDaProva(
                nivel,
                andamento: andamento,
                aoFazer: () => unawaited(
                  _fazer(
                    () => widget.fluxo.fazerAProva(
                      context,
                      widget.id,
                      nivel,
                      aoAbrirOLivro: () => _irPara(oLivro: true),
                    ),
                  ),
                ),
              ),
            },
          ),
        ],
      ),
    );
  }
}
