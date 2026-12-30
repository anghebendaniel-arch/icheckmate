import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../dominio/niveis_da_abertura.dart';
import '../dominio/nome_da_variante.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'aprender_aba.dart' show textoDaFalha;
import 'aprender_contas.dart';
import 'aprender_fluxo.dart';
import 'aprender_nivel.dart';
import 'aprender_variante.dart';
import 'meus_treinos_estados.dart' show TextoNoCentro;
import 'titulo_da_barra.dart';

/// Uma abertura de Aprender (R14): um cartão por nível, com as variantes num
/// caminho, e embaixo a variante escolhida. Ninguém tocou em nenhuma: a escolhida
/// é a primeira por fazer.
class TelaDaAbertura extends StatefulWidget {
  const TelaDaAbertura({super.key, required this.id, required this.fluxo});

  final int id;
  final FluxoDeAprender fluxo;

  @override
  State<TelaDaAbertura> createState() => _TelaDaAberturaState();
}

class _TelaDaAberturaState extends State<TelaDaAbertura> {
  ContasDeAprender get _contas => widget.fluxo.contas;

  /// A que a pessoa tocou, até um treino ou o estudo.
  ({NivelDaAbertura nivel, NomeDaVariante nome})? _tocada;

  /// Os níveis que ela descobriu, enquanto a tela estiver aberta.
  final Set<NivelDaAbertura> _descobertos = {};

  /// Um treino, uma montagem ou o estudo abrindo: um toque só.
  bool _ocupada = false;

  final _daEscolhida = GlobalKey();

  /// A última que a rolagem foi buscar.
  (NivelDaAbertura, NomeDaVariante)? _buscada;

  @override
  void initState() {
    super.initState();
    _contas.addListener(_aoMudar);
  }

  @override
  void dispose() {
    _contas.removeListener(_aoMudar);
    super.dispose();
  }

  void _aoMudar() => setState(() {});

  VarianteDoNivel? _escolhida(AndamentoDaAbertura andamento) {
    final tocada = _tocada;
    final mapa = andamento.mapa;
    return (tocada == null ? null : mapa.variante(tocada.nivel, tocada.nome)) ??
        andamento.porFazer ??
        mapa.todas.lastOrNull;
  }

  /// Leva a escolhida para a tela, quando ela muda sem um toque.
  void _buscar(VarianteDoNivel escolhida) {
    final esta = (escolhida.nivel, escolhida.nome);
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
    final escolhida = _escolhida(andamento)!;
    // Escolhida num nível que voltou a ficar coberto: ele fica aberto.
    bool aberto(NivelDaAbertura n) =>
        n == andamento.atual ||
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
                  _Legenda(Icons.group_outlined, textos.legendaDaChance),
                  const SizedBox(height: 2),
                  _Legenda(Icons.arrow_downward, textos.legendaDaVolta),
                  for (final (i, nivel) in niveis.indexed) ...[
                    const SizedBox(height: 10),
                    if (aberto(nivel))
                      CartaoDoNivel(
                        nivel,
                        andamento: andamento,
                        escolhida: escolhida,
                        chaveDaEscolhida: _daEscolhida,
                        aoEscolher: (v) => setState(
                          () => _tocada = (nivel: v.nivel, nome: v.nome),
                        ),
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
            child: CartaoDaVariante(
              escolhida,
              andamento: andamento,
              aoTreinar: () => unawaited(
                _fazer(
                  () => widget.fluxo.treinar(context, widget.id, escolhida),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Legenda extends StatelessWidget {
  const _Legenda(this.icone, this.texto);

  final IconData icone;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      children: [
        const SizedBox(width: 4),
        Icon(icone, size: 15, color: cor),
        const SizedBox(width: 6),
        Expanded(
          child: Text(texto, style: TextStyle(fontSize: 11.8, color: cor)),
        ),
      ],
    );
  }
}
