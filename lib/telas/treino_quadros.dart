import 'package:material_ui/material_ui.dart';

import '../dominio/treino_feito.dart';
import '../l10n/app_localizations.dart';
import 'efeito_do_resultado.dart';
import 'icone_do_treino.dart';

/// Certos, errados, com dica e viu a resposta, lado a lado.
class QuadrosDoFim extends StatelessWidget {
  const QuadrosDoFim({super.key, required this.numeros});

  final NumerosDoFim numeros;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final quadros = [
      (
        IconeDoTreino.certo,
        numeros.certos,
        textos.legendaCertos(numeros.certos),
        corDeCertos(context),
      ),
      (
        IconeDoTreino.errado,
        numeros.errados,
        textos.legendaErrados(numeros.errados),
        corDeErrados(context),
      ),
      (
        IconeDoTreino.dica,
        numeros.comDica,
        textos.comDica,
        corDeComDica(context),
      ),
      (
        IconeDoTreino.resposta,
        numeros.viuAResposta,
        textos.legendaViuAResposta,
        corDeViuAResposta(context),
      ),
    ];
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (icone, n, legenda, cor)) in quadros.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: Subindo(
                EfeitoDoResultado.quadro(context, i),
                de: 12,
                child: _quadro(context, icone, n, legenda, cor),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _quadro(
    BuildContext context,
    IconeDoTreino icone,
    int n,
    String legenda,
    Color cor,
  ) {
    final cores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      decoration: BoxDecoration(
        color: cores.surfaceContainer,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: Column(
        children: [
          icone.comLado(34),
          Text(
            n.toString(),
            key: Key('fim-${icone.name}'),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: cor,
            ),
          ),
          Text(
            legenda,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: cores.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
