import 'package:material_ui/material_ui.dart';

import '../app/preferencias.dart';
import '../dominio/base_de_lances.dart';
import '../dominio/rating_dos_adversarios.dart';
import '../l10n/app_localizations.dart';
import 'montagem_textos.dart';

/// A seção "Montar com ajuda" de Configurações (R09b): o rating dos
/// adversários. As outras telas também o mudam: a leitura é a cada quadro.
class ConfiguracoesDaMontagem extends StatefulWidget {
  const ConfiguracoesDaMontagem({super.key, required this.preferencias});

  final Preferencias preferencias;

  @override
  State<ConfiguracoesDaMontagem> createState() =>
      _ConfiguracoesDaMontagemState();
}

class _ConfiguracoesDaMontagemState extends State<ConfiguracoesDaMontagem> {
  Future<void> _escolher() async {
    final textos = AppLocalizations.of(context);
    final atual = widget.preferencias.ratingDosAdversarios;
    final escolhida = await showDialog<FaixaDeRating>(
      context: context,
      builder: (context) => SimpleDialog(
        key: const Key('janela-do-rating'),
        title: Text(textos.ratingDosAdversarios),
        children: [
          for (final faixa in FaixaDeRating.values)
            ListTile(
              key: Key('rating-${faixa.texto}'),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              leading: Icon(
                faixa == atual
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
              ),
              selected: faixa == atual,
              title: Text(nomeDaFaixa(textos, faixa)),
              onTap: () => Navigator.of(context).pop(faixa),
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
          final faixa => textos.ratingNoLichess(nomeDaFaixa(textos, faixa)),
        }),
        trailing: const Icon(Icons.chevron_right),
        onTap: _escolher,
      ),
    );
  }
}
