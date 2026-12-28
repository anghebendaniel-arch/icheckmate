// O "?" da barra e a folha que ele abre, com a explicação: da conferência (E06)
// e da análise completa (C02b2).
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';

class BotaoDeAjuda extends StatelessWidget {
  const BotaoDeAjuda({super.key, required this.dica, required this.folha});

  final String dica;
  final WidgetBuilder folha;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: dica,
    color: Theme.of(context).colorScheme.primary,
    iconSize: 22,
    onPressed: () {
      // Já há algo por cima, como a explicação do 1º de dois toques.
      if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
      // Com o desenho de "Como funciona a Revisão do dia".
      unawaited(
        showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          builder: folha,
        ),
      );
    },
    icon: const Icon(Icons.help_outline),
  );
}

/// O texto comum da folha.
TextStyle estiloDaAjuda(BuildContext context) => TextStyle(
  fontSize: 13.5,
  height: 1.35,
  color: Theme.of(context).colorScheme.onSurfaceVariant,
);

class FolhaDeAjuda extends StatelessWidget {
  const FolhaDeAjuda({
    super.key,
    required this.titulo,
    required this.texto,
    required this.chaveDoEntendi,
    required this.children,
  });

  final String titulo;
  final String texto;
  final Key chaveDoEntendi;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            titulo,
            style: TextStyle(
              fontSize: 18.5,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(texto, style: estiloDaAjuda(context)),
          const SizedBox(height: 6),
          ...children,
          const SizedBox(height: 14),
          FilledButton(
            key: chaveDoEntendi,
            onPressed: () => fecharRota<void>(context),
            child: Text(AppLocalizations.of(context).entendi),
          ),
        ],
      ),
    ),
  );
}

/// Um nome e o que ele quer dizer.
class ItemDaAjuda extends StatelessWidget {
  const ItemDaAjuda({super.key, required this.nome, required this.texto});

  final String nome;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          nome,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
            color: cores.onSurface,
          ),
        ),
        Text(
          texto,
          style: TextStyle(fontSize: 13, color: cores.onSurfaceVariant),
        ),
      ],
    );
  }
}
