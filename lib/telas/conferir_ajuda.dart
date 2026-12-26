import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../dominio/regua_da_perda.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'conferir_selos.dart';

/// O "?" de "Conferir lances" (E06): abre a explicação da régua.
class BotaoDeAjudaDaConferencia extends StatelessWidget {
  const BotaoDeAjudaDaConferencia({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    key: const Key('conferir-ajuda'),
    tooltip: AppLocalizations.of(context).comoFuncionaAConferencia,
    color: Theme.of(context).colorScheme.primary,
    iconSize: 22,
    onPressed: () {
      // Já há algo por cima, como a explicação do 1º de dois toques.
      if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
      unawaited(_mostrar(context));
    },
    icon: const Icon(Icons.help_outline),
  );
}

/// Com o desenho de "Como funciona a Revisão do dia".
Future<void> _mostrar(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
  ),
  builder: (_) => const _ComoFunciona(),
);

class _ComoFunciona extends StatelessWidget {
  const _ComoFunciona();

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final comum = TextStyle(
      fontSize: 13.5,
      height: 1.35,
      color: cores.onSurfaceVariant,
    );
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              textos.comoFuncionaAConferencia,
              style: TextStyle(fontSize: 18.5, color: cores.onSurface),
            ),
            const SizedBox(height: 6),
            Text(textos.comoFuncionaAConferenciaTexto, style: comum),
            const SizedBox(height: 6),
            for (final (gravidade, texto) in [
              (Gravidade.imprecisao, textos.imprecisaoTexto),
              (Gravidade.erro, textos.erroTexto),
              (Gravidade.erroGrave, textos.erroGraveTexto),
            ])
              _Regra(gravidade: gravidade, texto: texto),
            Divider(height: 20, color: cores.outlineVariant),
            Text(textos.conferenciaComVantagem, style: comum),
            const SizedBox(height: 8),
            Text(textos.conferenciaNumGambito, style: comum),
            const SizedBox(height: 14),
            FilledButton(
              key: const Key('conferir-entendi'),
              onPressed: () => fecharRota<void>(context),
              child: Text(textos.entendi),
            ),
          ],
        ),
      ),
    );
  }
}

class _Regra extends StatelessWidget {
  const _Regra({required this.gravidade, required this.texto});

  final Gravidade gravidade;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SeloDaGravidade(gravidade),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nomeDaGravidade(AppLocalizations.of(context), gravidade),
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
            ),
          ),
        ],
      ),
    );
  }
}
