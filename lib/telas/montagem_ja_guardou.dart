import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'montagem_controle.dart';

/// "Você já guardou 3… Bf5" (R09b); nulo se cancelou.
Future<EscolhaDaTroca?> mostrarJaGuardou(
  BuildContext context,
  DecisaoDeTroca decisao,
) => showDialog<EscolhaDaTroca>(
  context: context,
  builder: (context) {
    final textos = AppLocalizations.of(context);
    final (:antigo, :novo, :saem) = decisao;
    return AlertDialog(
      key: const Key('ja-guardou'),
      title: Text(textos.voceJaGuardou(antigo)),
      scrollable: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(textos.querGuardarTambem(novo)),
          const SizedBox(height: 10),
          Text(textos.trocarApaga(saem, antigo)),
          const SizedBox(height: 18),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              FilledButton(
                key: const Key('guardar-os-dois'),
                onPressed: () =>
                    fecharRota(context, EscolhaDaTroca.guardarOsDois),
                child: Text(textos.guardarOsDois),
              ),
              OutlinedButton(
                key: const Key('trocar-por'),
                onPressed: () => fecharRota(context, EscolhaDaTroca.trocar),
                child: Text(textos.trocarPor(novo)),
              ),
              TextButton(
                key: const Key('cancelar-a-troca'),
                onPressed: () => fecharRota<EscolhaDaTroca>(context),
                child: Text(textos.cancelar),
              ),
            ],
          ),
        ],
      ),
    );
  },
);
