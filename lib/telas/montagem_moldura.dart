import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'cartao_de_repertorio.dart';
import 'montagem_controle.dart';
import 'montagem_legenda.dart';

/// A barra de cima: o X, o nome do repertório com "etapa 1 · faltam uns 11"
/// embaixo, o "?" e a bolinha da cor (R09c).
AppBar barraDaMontagem(
  BuildContext context,
  ControleDaMontagem controle, {
  required VoidCallback aoSair,
}) {
  final textos = AppLocalizations.of(context);
  final faltam = controle.faltam;
  return AppBar(
    toolbarHeight: 48,
    leading: IconButton(
      key: const Key('montagem-sair'),
      tooltip: textos.sairDaMontagem,
      onPressed: aoSair,
      icon: const Icon(Icons.close),
    ),
    titleSpacing: 0,
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          controle.comeco.nome,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 17, height: 1.2),
        ),
        // No fim da etapa, a tela já diz qual é.
        if (faltam != null && controle.fim == null)
          Text(
            textos.etapaEFaltam(faltam, controle.etapa.numero),
            key: const Key('montagem-etapa'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              height: 1.2,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    ),
    actions: [
      const BotaoDaLegenda(),
      BolinhaDaCor(cor: controle.comeco.cor),
      const SizedBox(width: 16),
    ],
  );
}

/// Quanto da montagem já foi: os lances guardados nela sobre esses mais os que
/// faltam na etapa.
class AndamentoDaMontagem extends StatelessWidget {
  const AndamentoDaMontagem(this.controle, {super.key});

  final ControleDaMontagem controle;

  @override
  Widget build(BuildContext context) {
    final guardados = controle.guardados;
    final total = guardados + (controle.faltam ?? 0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 2),
      child: LinearProgressIndicator(
        key: const Key('montagem-barra'),
        minHeight: 4,
        value: total == 0 ? 0 : guardados / total,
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
