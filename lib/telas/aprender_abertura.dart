import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../dominio/andamento_da_abertura.dart';
import '../dominio/niveis_da_abertura.dart';
import '../dominio/nome_da_variante.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'aprender_ajuda.dart';
import 'aprender_aba.dart' show textoDaFalha;
import 'aprender_bolinha.dart' show LivrinhoDaLegenda;
import 'aprender_contas.dart';
import 'aprender_fluxo.dart';
import 'aprender_nivel.dart';
import 'aprender_prova.dart';
import 'aprender_variante.dart';
import 'folha_de_ajuda.dart' show BotaoDeAjuda;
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

  final _daEscolhida = GlobalKey();

  /// A última que a rolagem foi buscar.
  ({NivelDaAbertura nivel, NomeDaVariante? nome})? _buscada;

  @override
  void initState() {
    super.initState();
    _contas.addListener(_aoMudar);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _contas.mudarAVista(this, aVista: telaAVista(context));
  }

  @override
  void dispose() {
    _contas
      ..mudarAVista(this, aVista: false)
      ..removeListener(_aoMudar);
    super.dispose();
  }

  void _aoMudar() => setState(() {});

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

  /// Leva a escolhida para a tela, quando ela muda sem um toque.
  void _buscar(EscolhaDaAbertura escolhida) {
    final esta = _qual(escolhida);
    if (_buscada == esta) return;
    _buscada = esta;
    final tocada = _tocada != null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final onde = _daEscolhida.currentContext;
      if (onde == null || !onde.mounted) return;
      unawaited(
        Scrollable.ensureVisible(
          onde,
          alignment: tocada ? 1 : 0.5,
          alignmentPolicy: tocada
              // O cartão de baixo pode ter crescido por cima dela.
              ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
              : ScrollPositionAlignmentPolicy.explicit,
          duration: const Duration(milliseconds: 250),
        ),
      );
    });
  }

  Future<void> _fazer(Future<void> Function() abrir) async {
    if (_ocupada) return;
    _ocupada = true;
    try {
      await abrir();
    } finally {
      _ocupada = false;
    }
    if (mounted) setState(() => _tocada = null);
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
            icon: const Icon(Icons.menu_book_outlined),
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
        final a when a.total == 0 => TextoNoCentro(
          textos.poucasPartidasParaAprender,
        ),
        final a => _niveis(context, a),
      },
    );
  }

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
    _buscar(escolhida);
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
                  _Legenda(
                    const _IconeDaLegenda(Icons.group_outlined),
                    textos.legendaDaChance,
                  ),
                  const SizedBox(height: 2),
                  _Legenda(
                    const _IconeDaLegenda(Icons.arrow_downward),
                    textos.legendaDaVolta,
                  ),
                  const SizedBox(height: 2),
                  _Legenda(const LivrinhoDaLegenda(), textos.legendaDoLivro),
                  for (final (i, nivel) in niveis.indexed) ...[
                    const SizedBox(height: 10),
                    if (aberto(nivel))
                      CartaoDoNivel(
                        nivel,
                        andamento: andamento,
                        escolhida: escolhida,
                        chaveDaEscolhida: _daEscolhida,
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
                    () => widget.fluxo.fazerAProva(context, widget.id, nivel),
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

class _Legenda extends StatelessWidget {
  const _Legenda(this.icone, this.texto);

  final Widget icone;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      children: [
        const SizedBox(width: 2),
        SizedBox(width: LivrinhoDaLegenda.lado, child: icone),
        const SizedBox(width: 4),
        Expanded(
          child: Text(texto, style: TextStyle(fontSize: 11.8, color: cor)),
        ),
      ],
    );
  }
}

class _IconeDaLegenda extends StatelessWidget {
  const _IconeDaLegenda(this.icone);

  final IconData icone;

  @override
  Widget build(BuildContext context) => Icon(
    icone,
    size: 15,
    color: Theme.of(context).colorScheme.onSurfaceVariant,
  );
}
