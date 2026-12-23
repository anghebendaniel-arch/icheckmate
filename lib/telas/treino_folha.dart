import 'package:material_ui/material_ui.dart';

import '../dominio/linha_do_estudo.dart';
import '../dominio/treino.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'icone_do_treino.dart';

/// A folha "Treinar" (T01b, T02): devolve a sessão escolhida, nula se a pessoa
/// a fechou. Os números são os das próprias sessões. [daqui]: a que parte da
/// posição do estudo; nula na posição inicial.
Future<SessaoDeTreino?> mostrarFolhaDeTreinar(
  BuildContext context, {
  required SessaoDeTreino tudo,
  required SessaoDeTreino? daqui,
}) => showModalBottomSheet<SessaoDeTreino>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
  ),
  builder: (context) => _Folha(tudo: tudo, daqui: daqui),
);

class _Folha extends StatelessWidget {
  const _Folha({required this.tudo, required this.daqui});

  final SessaoDeTreino tudo;
  final SessaoDeTreino? daqui;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final daqui = this.daqui;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                textos.treinar,
                key: const Key('folha-titulo'),
                style: TextStyle(
                  fontSize: 20,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            _Opcao(
              key: const Key('treinar-tudo'),
              icone: IconeDoTreino.repertorio,
              nome: textos.repertorioInteiro,
              embaixo: tudo.total == 0
                  ? textos.nenhumLanceSeuParaTreinar
                  : textos.linhasELances(
                      textos.contagemDeLinhas(tudo.totalDeLinhas),
                      textos.contagemDeLancesSeus(tudo.total),
                    ),
              sessao: tudo.total == 0 ? null : tudo,
            ),
            _Opcao(
              key: const Key('treinar-daqui'),
              icone: IconeDoTreino.ramo,
              nome: textos.daquiParaAFrente,
              embaixo: switch (daqui) {
                null => textos.andeAteUmaPosicao,
                _ when daqui.total == 0 => textos.nenhumLanceSeuParaTreinar,
                _ => textos.deOnde(
                  _ultimoLance(daqui.linha),
                  textos.linhasELances(
                    textos.contagemDeLinhas(daqui.totalDeLinhas),
                    textos.contagemDeLances(daqui.total),
                  ),
                ),
              },
              sessao: (daqui?.total ?? 0) == 0 ? null : daqui,
            ),
          ],
        ),
      ),
    );
  }

  String _ultimoLance(LinhaDoEstudo linha) =>
      lanceNumerado(linha.lances.length - 1, linha.lances.last.san);
}

class _Opcao extends StatelessWidget {
  const _Opcao({
    super.key,
    required this.icone,
    required this.nome,
    required this.embaixo,
    required this.sessao,
  });

  final IconeDoTreino icone;
  final String nome;
  final String embaixo;

  /// Nula: apagada.
  final SessaoDeTreino? sessao;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final sessao = this.sessao;
    return Semantics(
      button: true,
      enabled: sessao != null,
      child: InkWell(
        onTap: sessao == null ? null : () => fecharRota(context, sessao),
        child: Opacity(
          opacity: sessao == null ? 0.38 : 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
            child: Row(
              children: [
                icone.comLado(46),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nome,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: cores.onSurface,
                        ),
                      ),
                      Text(
                        embaixo,
                        style: TextStyle(
                          fontSize: 13,
                          color: cores.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
