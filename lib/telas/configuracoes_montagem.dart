import 'package:material_ui/material_ui.dart';

import '../app/minhas_partidas.dart';
import '../app/preferencias.dart';
import '../dominio/base_de_lances.dart';
import '../dominio/leitura_da_analise.dart' show faixaDaPessoa;
import '../dominio/partida_online.dart';
import '../l10n/app_localizations.dart';
import 'montagem_textos.dart';
import 'partidas_textos.dart' show nomeDoSite;
import 'tabela_do_rating.dart';

/// A seção "Montar com ajuda" de Configurações (R09b): o rating dos
/// adversários. As outras telas também o mudam: a leitura é a cada quadro.
class ConfiguracoesDaMontagem extends StatefulWidget {
  const ConfiguracoesDaMontagem({
    super.key,
    required this.preferencias,
    required this.partidas,
  });

  final Preferencias preferencias;

  /// Para a etiqueta "a sua" (R12).
  final MinhasPartidas partidas;

  @override
  State<ConfiguracoesDaMontagem> createState() =>
      _ConfiguracoesDaMontagemState();
}

class _ConfiguracoesDaMontagemState extends State<ConfiguracoesDaMontagem> {
  Future<void> _escolher() async {
    final textos = AppLocalizations.of(context);
    final escolhida = await showDialog<FaixaDeRating>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('janela-do-rating'),
        scrollable: true,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        contentPadding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
        title: Text(textos.ratingDosAdversarios),
        content: SizedBox(
          width: 320,
          child: TabelaDoRating(
            marcada: widget.preferencias.ratingDosAdversarios,
            daPessoa: faixaDaPessoa(widget.partidas.partidas),
            aoEscolher: (faixa) => Navigator.of(context).pop(faixa),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(textos.cancelar),
          ),
        ],
      ),
    );
    if (escolhida == null || !mounted) return;
    setState(() => widget.preferencias.ratingDosAdversarios = escolhida);
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: widget.preferencias.aoMudarORating,
      builder: (context, _) => ListTile(
        key: const Key('rating-dos-adversarios'),
        leading: const Icon(Icons.group_outlined),
        title: Text(textos.ratingDosAdversarios),
        subtitle: Text(switch (widget.preferencias.ratingDosAdversarios) {
          null => textos.aindaNaoEscolhido,
          final faixa => [
            for (final site in SiteDePartidas.values)
              textos.faixaNoSite(
                nomeDaFaixa(textos, faixa, site),
                nomeDoSite(textos, site),
              ),
          ].join('\n'),
        }),
        trailing: const Icon(Icons.chevron_right),
        onTap: _escolher,
      ),
    );
  }
}
