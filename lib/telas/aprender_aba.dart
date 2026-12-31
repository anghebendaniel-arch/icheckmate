import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'aprender_cartao.dart';
import 'aprender_contas.dart';
import 'aprender_fluxo.dart';
import 'cartao_de_repertorio.dart' show BolinhaDaCor;
import 'meus_treinos_estados.dart' show TextoNoCentro;
import 'tela_a_vista.dart';
import 'titulo_da_barra.dart';

/// O aviso de uma [falha].
String textoDaFalha(AppLocalizations textos, FalhaDeAprender falha) =>
    switch (falha) {
      FalhaDeAprender.base => textos.naoFoiPossivelAbrirABaseDeLances,
      FalhaDeAprender.repertorio => textos.naoFoiPossivelAbrirORepertorio,
      FalhaDeAprender.treinos => textos.naoFoiPossivelAbrirOsTreinos,
    };

/// A aba Aprender (R14): as aberturas que a pessoa aprende sem curso, uma
/// variante por vez. A lista aparece logo; a base de lances só é carregada, e os
/// níveis contados, se houver alguma (R14e).
class AbaDeAprender extends StatefulWidget {
  const AbaDeAprender({
    super.key,
    required this.fluxo,
    required this.escolhida,
  });

  final FluxoDeAprender fluxo;

  /// A aba está na tela.
  final bool escolhida;

  @override
  State<AbaDeAprender> createState() => _AbaDeAprenderState();
}

class _AbaDeAprenderState extends State<AbaDeAprender> {
  FluxoDeAprender get _fluxo => widget.fluxo;

  @override
  void initState() {
    super.initState();
    _fluxo.contas.comecar();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fluxo.contas.mudarAVista(this, aVista: telaAVista(context));
  }

  @override
  void didUpdateWidget(AbaDeAprender antiga) {
    super.didUpdateWidget(antiga);
    if (widget.escolhida && !antiga.escolhida) {
      unawaited(_fluxo.contas.atualizar());
    }
  }

  @override
  void dispose() {
    _fluxo.contas
      ..mudarAVista(this, aVista: false)
      ..parar();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: TituloDaAba(textos.tituloDeAprender),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            // A letra do botão cresce até onde cresce a do título.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.34,
              child: FilledButton.tonalIcon(
                key: const Key('aprender-nova'),
                onPressed: () => unawaited(_fluxo.nova(context)),
                icon: const Icon(Icons.add),
                label: Text(textos.novaAbertura),
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _fluxo.contas,
        builder: (context, _) {
          if (_fluxo.contas.semLista) {
            return TextoNoCentro(textos.naoFoiPossivelAbrir);
          }
          return switch (_fluxo.contas.aberturas) {
            null => const SizedBox.shrink(),
            [] => _SemAberturas(aoEscolher: () => _fluxo.nova(context)),
            final aberturas => _lista(context, aberturas),
          };
        },
      ),
    );
  }

  Widget _lista(BuildContext context, List<AberturaEmAprender> aberturas) {
    final textos = AppLocalizations.of(context);
    List<Widget> secao(CorDoRepertorio cor, String titulo) {
      final desta = aberturas.where((a) => a.repertorio.cor == cor);
      return [
        if (desta.isNotEmpty) _Cabecalho(cor, titulo),
        for (final a in desta)
          Padding(
            key: ValueKey(a.repertorio.id),
            padding: const EdgeInsets.only(bottom: 8),
            child: CartaoDeAprender(
              a,
              acoes: _fluxo.acoesDe(a.repertorio),
              aoTocar: () => unawaited(_fluxo.abrir(context, a)),
            ),
          ),
      ];
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
      children: [
        if (_fluxo.contas.falha case final falha?)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
            child: Text(textoDaFalha(textos, falha)),
          ),
        ...secao(CorDoRepertorio.brancas, textos.aprenderDeBrancas),
        ...secao(CorDoRepertorio.pretas, textos.aprenderDePretas),
      ],
    );
  }
}

class _Cabecalho extends StatelessWidget {
  const _Cabecalho(this.cor, this.titulo);

  final CorDoRepertorio cor;
  final String titulo;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
    child: Row(
      children: [
        BolinhaDaCor(cor: cor),
        const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(titulo, style: Theme.of(context).textTheme.titleSmall),
          ),
        ),
      ],
    ),
  );
}

class _SemAberturas extends StatelessWidget {
  const _SemAberturas({required this.aoEscolher});

  final VoidCallback aoEscolher;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final tema = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.school_outlined,
              size: 44,
              color: tema.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              textos.oQueVoceQuerAprender,
              textAlign: TextAlign.center,
              style: tema.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              textos.escolhaEAprenda,
              textAlign: TextAlign.center,
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const Key('aprender-primeira'),
              onPressed: aoEscolher,
              icon: const Icon(Icons.add),
              label: Text(textos.novaAbertura),
            ),
          ],
        ),
      ),
    );
  }
}
