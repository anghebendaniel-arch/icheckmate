import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../dominio/revisao_do_dia.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'icone_do_treino.dart';

/// O "?" da faixa e da folha "Treinar" (T07): abre a explicação do método.
class BotaoDeAjudaDaRevisao extends StatelessWidget {
  const BotaoDeAjudaDaRevisao({super.key, required this.lado});

  /// O da área de toque; o desenho tem sempre 20.
  final double lado;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context).comoFuncionaARevisao,
    color: Theme.of(context).colorScheme.primary,
    iconSize: 20,
    padding: EdgeInsets.zero,
    constraints: BoxConstraints.tightFor(width: lado, height: lado),
    style: const ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
    onPressed: () {
      // Já há algo por cima, como a explicação do 1º de dois toques.
      if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
      unawaited(mostrarComoFuncionaARevisao(context));
    },
    icon: const Icon(Icons.help_outline),
  );
}

/// "Como funciona a Revisão do dia", com o desenho da folha "Treinar".
Future<void> mostrarComoFuncionaARevisao(BuildContext context) =>
    showModalBottomSheet<void>(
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
              textos.comoFuncionaARevisao,
              style: TextStyle(fontSize: 18.5, color: cores.onSurface),
            ),
            const SizedBox(height: 6),
            Text(textos.comoFuncionaResumo, style: comum),
            const SizedBox(height: 12),
            const _Degraus(),
            const SizedBox(height: 6),
            _Regra(
              icone: IconeDoTreino.certo,
              nome: textos.revisaoAcertou,
              texto: textos.revisaoAcertouTexto,
            ),
            _Regra(
              icone: IconeDoTreino.errado,
              nome: textos.revisaoErrou,
              texto: textos.revisaoErrouTexto,
            ),
            _Regra(
              icone: IconeDoTreino.novos,
              nome: textos.revisaoLancesNovos,
              texto: textos.revisaoLancesNovosTexto,
            ),
            Divider(height: 20, color: cores.outlineVariant),
            Text(
              textos.oQueDizACiencia,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
                color: cores.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(textos.oQueDizACienciaTexto, style: comum),
            const SizedBox(height: 6),
            Text(
              textos.fontesDaCiencia,
              style: TextStyle(fontSize: 11.5, color: cores.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            FilledButton(
              key: const Key('revisao-entendi'),
              onPressed: () => fecharRota<void>(context),
              child: Text(textos.entendi),
            ),
          ],
        ),
      ),
    );
  }
}

/// As barras, uma por degrau da regra.
class _Degraus extends StatelessWidget {
  const _Degraus();

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final ultimo = degrausDaRevisao.length - 1;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cores.surfaceContainerHigh,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, dias) in degrausDaRevisao.indexed)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      children: [
                        Container(
                          height: 12 + 36 * i / ultimo,
                          decoration: BoxDecoration(
                            color: cores.primary.withValues(
                              alpha: 0.45 + 0.55 * i / ultimo,
                            ),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(5),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dias.toString(),
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: cores.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            AppLocalizations.of(context).diasAteOLanceVoltar,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: cores.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _Regra extends StatelessWidget {
  const _Regra({required this.icone, required this.nome, required this.texto});

  final IconeDoTreino icone;
  final String nome;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          icone.comLado(34),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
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
            ),
          ),
        ],
      ),
    );
  }
}
