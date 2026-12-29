import 'package:material_ui/material_ui.dart';

import '../app/analise_completa.dart';
import '../l10n/app_localizations.dart';
import 'analise_na_frente.dart';
import 'folha_de_ajuda.dart';

/// O "?" da análise completa (C02b2).
class BotaoDeAjudaDaAnalise extends StatelessWidget {
  const BotaoDeAjudaDaAnalise({super.key, required this.analise});

  final AnaliseCompleta analise;

  @override
  Widget build(BuildContext context) => BotaoDeAjuda(
    key: const Key('analise-ajuda'),
    dica: AppLocalizations.of(context).comoFuncionaAAnalise,
    folha: (_) => AnaliseNaFrente(analise: analise, child: const _Folha()),
  );
}

class _Folha extends StatelessWidget {
  const _Folha();

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return FolhaDeAjuda(
      titulo: textos.comoFuncionaAAnalise,
      texto: textos.comoFuncionaAAnaliseTexto,
      chaveDoEntendi: const Key('analise-entendi'),
      children: [
        for (final (nome, texto) in [
          (textos.ajudaDaRegua, textos.ajudaDaReguaTexto),
          (textos.ajudaDoNivel, textos.ajudaDoNivelTexto),
          (textos.ajudaDasPartes, textos.ajudaDasPartesTexto),
          (textos.ajudaDosErrosGraves, textos.ajudaDosErrosGravesTexto),
          (textos.ajudaDeConverter, textos.ajudaDeConverterTexto),
          (textos.medidaRelogio, textos.ajudaDoRelogioTexto),
        ])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: ItemDaAjuda(nome: nome, texto: texto),
          ),
        Divider(
          height: 20,
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
        Text(textos.ajudaDaEscala, style: estiloDaAjuda(context)),
      ],
    );
  }
}
