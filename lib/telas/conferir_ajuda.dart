import 'package:material_ui/material_ui.dart';

import '../dominio/regua_da_perda.dart';
import '../l10n/app_localizations.dart';
import 'conferir_selos.dart';
import 'folha_de_ajuda.dart';

/// O "?" de "Conferir lances" (E06): abre a explicação da régua.
class BotaoDeAjudaDaConferencia extends StatelessWidget {
  const BotaoDeAjudaDaConferencia({super.key});

  @override
  Widget build(BuildContext context) => BotaoDeAjuda(
    key: const Key('conferir-ajuda'),
    dica: AppLocalizations.of(context).comoFuncionaAConferencia,
    folha: (_) => const _ComoFunciona(),
  );
}

class _ComoFunciona extends StatelessWidget {
  const _ComoFunciona();

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return FolhaDeAjuda(
      titulo: textos.comoFuncionaAConferencia,
      texto: textos.comoFuncionaAConferenciaTexto,
      chaveDoEntendi: const Key('conferir-entendi'),
      children: [
        for (final (gravidade, texto) in [
          (Gravidade.imprecisao, textos.imprecisaoTexto),
          (Gravidade.erro, textos.erroTexto),
          (Gravidade.erroGrave, textos.erroGraveTexto),
        ])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SeloDaGravidade(gravidade),
                const SizedBox(width: 12),
                Expanded(
                  child: ItemDaAjuda(
                    nome: nomeDaGravidade(textos, gravidade),
                    texto: texto,
                  ),
                ),
              ],
            ),
          ),
        Divider(
          height: 20,
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
        Text(textos.conferenciaComVantagem, style: estiloDaAjuda(context)),
        const SizedBox(height: 8),
        Text(textos.conferenciaNumGambito, style: estiloDaAjuda(context)),
      ],
    );
  }
}
