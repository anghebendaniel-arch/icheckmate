import 'package:material_ui/material_ui.dart';

import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'cartao_de_repertorio.dart';
import 'titulo_da_barra.dart';
import 'treino_controle.dart';
import 'treino_tipo.dart';

/// A barra de cima do treino (saiu de treino.dart na R14c): o ✕, o nome do
/// repertório com o tipo do treino ou, em Aprender, o nome da variante embaixo,
/// e "Rever a linha".
AppBar barraDoTreino(
  BuildContext context,
  ControleDoTreino controle,
  Repertorio repertorio, {
  required VoidCallback aoFechar,
}) {
  final textos = AppLocalizations.of(context);
  final noFim = controle.noFim;
  final rodada = controle.rodada;
  return AppBar(
    // No treino, o que rola é o painel, longe da barra: ela não muda de cor.
    notificationPredicate: (rolagem) =>
        noFim && defaultScrollNotificationPredicate(rolagem),
    leading: IconButton(
      key: const Key('treino-fechar'),
      tooltip: textos.fecharOTreino,
      onPressed: aoFechar,
      icon: const Icon(Icons.close),
    ),
    titleSpacing: 0,
    title: Row(
      children: [
        BolinhaDaCor(cor: repertorio.cor),
        const SizedBox(width: 8),
        Expanded(
          child: TituloDaBarra(
            repertorio.nome,
            embaixo:
                rodada.nomeDaVariante ??
                textos.treinoETipo(
                  textoDoTipoDeTreino(textos, rodada.tipo, rodada.rotulo),
                ),
            chaveDeBaixo: const Key('treino-tipo'),
          ),
        ),
      ],
    ),
    actions: [
      if (!noFim)
        IconButton(
          key: const Key('treino-rever-linha'),
          tooltip: textos.reverALinha,
          onPressed: controle.podeRever ? controle.reverOuParar : null,
          icon: const Icon(Icons.replay),
        ),
    ],
  );
}
