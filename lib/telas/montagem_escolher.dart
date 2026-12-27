import 'package:dartchess/dartchess.dart' show Move;
import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dominio/aberturas_para_montar.dart';
import '../dominio/base_de_lances.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/diagnostico.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'cartao_de_repertorio.dart';
import 'meus_treinos_estados.dart';
import 'montagem_textos.dart';

/// "Escolha a abertura" (R09b): a lista fixa de um lado, com a parte de cada uma
/// na [faixa]. A base de lances é carregada aqui, na 1ª vez.
class TelaDeEscolherAbertura extends StatefulWidget {
  const TelaDeEscolherAbertura({
    super.key,
    required this.carregarBase,
    required this.faixa,
    required this.lado,
    required this.aoMudarDeLado,
    required this.aoEscolher,
  });

  final Future<BaseDeLances> Function() carregarBase;
  final FaixaDeRating faixa;
  final CorDoRepertorio lado;
  final ValueChanged<CorDoRepertorio> aoMudarDeLado;
  final void Function(AberturaParaMontar, BaseDeLances) aoEscolher;

  @override
  State<TelaDeEscolherAbertura> createState() => _TelaDeEscolherAberturaState();
}

class _TelaDeEscolherAberturaState extends State<TelaDeEscolherAbertura> {
  final TextEditingController _pesquisa = TextEditingController();
  late CorDoRepertorio _lado = widget.lado;
  BaseDeLances? _base;
  ConsultaDaBase? _consulta;
  bool _falhou = false;

  @override
  void initState() {
    super.initState();
    widget.carregarBase().then(
      (base) {
        if (!mounted) return;
        setState(() {
          _base = base;
          _consulta = ConsultaDaBase(base, widget.faixa);
        });
      },
      onError: (Object erro, StackTrace pilha) {
        relatarErro(erro, pilha, AcaoDoApp.abrirBaseDeLances);
        if (mounted) setState(() => _falhou = true);
      },
    );
  }

  @override
  void dispose() {
    _pesquisa.dispose();
    super.dispose();
  }

  void _escolherLado(CorDoRepertorio lado) {
    setState(() => _lado = lado);
    widget.aoMudarDeLado(lado);
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => fecharRota<void>(context)),
        titleSpacing: 0,
        title: Text(textos.escolhaAAbertura),
      ),
      body: SafeArea(top: false, child: _corpo(textos)),
    );
  }

  Widget _corpo(AppLocalizations textos) {
    if (_falhou) return TextoNoCentro(textos.naoFoiPossivelAbrirABaseDeLances);
    final consulta = _consulta;
    if (consulta == null) return const SizedBox.shrink();
    final secoes = aberturasNaLista(consulta, _lado, pesquisa: _pesquisa.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
          child: SegmentedButton<CorDoRepertorio>(
            showSelectedIcon: false,
            segments: [
              for (final cor in CorDoRepertorio.values)
                ButtonSegment(
                  value: cor,
                  label: Text(
                    cor == CorDoRepertorio.brancas
                        ? textos.jogoDeBrancas
                        : textos.jogoDePretas,
                    key: Key('montagem-${cor.name}'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            selected: {_lado},
            onSelectionChanged: (escolha) => _escolherLado(escolha.single),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
          child: SearchBar(
            key: const Key('montagem-busca'),
            controller: _pesquisa,
            hintText: textos.buscarAbertura,
            leading: const Icon(Icons.search),
            elevation: const WidgetStatePropertyAll(0),
            constraints: const BoxConstraints(minHeight: 48, maxHeight: 48),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Expanded(
          child: secoes.isEmpty
              ? TextoNoCentro(textos.nenhumaAberturaComEsseNome)
              : ListView(
                  key: ValueKey(_lado),
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    for (final (grupo, aberturas) in secoes) ...[
                      _TituloDoGrupo(nomeDoGrupo(textos, grupo)),
                      for (final a in aberturas)
                        _Linha(a, aoTocar: () => _escolher(a.abertura)),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  void _escolher(AberturaParaMontar abertura) {
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    FocusManager.instance.primaryFocus?.unfocus();
    widget.aoEscolher(abertura, _base!);
  }
}

class _TituloDoGrupo extends StatelessWidget {
  const _TituloDoGrupo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    child: Text(
      texto,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

class _Linha extends StatelessWidget {
  const _Linha(this.item, {required this.aoTocar});

  final AberturaNaLista item;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final abertura = item.abertura;
    return InkWell(
      key: Key('abertura-${abertura.linha}'),
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
        child: Row(
          children: [
            MiniTabuleiro(
              lado: 52,
              cor: abertura.cor,
              fen: abertura.chave,
              ultimoLance: Move.parse(abertura.lances.last.uci),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    abertura.nome,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: cores.onSurface,
                    ),
                  ),
                  Text(
                    textos.lancesEParte(
                      abertura.numerada,
                      textoDaParte(textos, item.parte),
                    ),
                    style: TextStyle(
                      fontSize: 13,
                      color: cores.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: cores.surfaceContainerHigh,
                borderRadius: const BorderRadius.all(Radius.circular(8)),
              ),
              child: Text(
                nomeDoEstilo(textos, abertura.estilo),
                style: TextStyle(fontSize: 12, color: cores.onSurfaceVariant),
              ),
            ),
            Icon(Icons.chevron_right, color: cores.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
