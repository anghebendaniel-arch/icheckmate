import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'montagem_controle.dart';

/// "4 lances seus guardados", "etapa 1 · uns 14" e a barra.
class AndamentoDaMontagem extends StatelessWidget {
  const AndamentoDaMontagem(this.controle, {super.key});

  final ControleDaMontagem controle;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final estilo = TextStyle(
      fontSize: 12.5,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final total = controle.total;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            // Com a fonte grande, a etapa desce.
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              children: [
                Text(
                  textos.lancesSeusGuardados(controle.guardados),
                  key: const Key('montagem-guardados'),
                  style: estilo,
                ),
                Text(
                  total == null
                      ? ''
                      : textos.etapaEUns(controle.etapa.numero, total),
                  key: const Key('montagem-etapa'),
                  style: estilo,
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            minHeight: 4,
            value: total == null || total == 0 ? 0 : controle.guardados / total,
          ),
        ],
      ),
    );
  }
}

/// "Voltar", "Pular este" e "Parar aqui".
class RodapeDaMontagem extends StatelessWidget {
  const RodapeDaMontagem({
    super.key,
    required this.controle,
    required this.aoParar,
  });

  final ControleDaMontagem controle;
  final VoidCallback aoParar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final livre = !controle.ocupado && !controle.calculando;
    Widget botao(String chave, String texto, VoidCallback? aoTocar) => Expanded(
      child: OutlinedButton(
        key: Key(chave),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: aoTocar,
        child: FittedBox(fit: BoxFit.scaleDown, child: Text(texto)),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
      child: Row(
        children: [
          botao(
            'montagem-voltar',
            textos.voltarAPergunta,
            livre && controle.podeVoltar ? controle.voltar : null,
          ),
          const SizedBox(width: 8),
          botao(
            'montagem-pular',
            textos.pularEste,
            livre ? controle.pular : null,
          ),
          const SizedBox(width: 8),
          botao('montagem-parar', textos.pararAqui, livre ? aoParar : null),
        ],
      ),
    );
  }
}
