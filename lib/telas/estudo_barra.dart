import 'package:material_ui/material_ui.dart';

import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'cartao_de_repertorio.dart';
import 'estudo_comentario.dart';

/// Barra de cima do estudo: ←, a bolinha da cor, o nome do repertório (uma
/// linha, reticências), "Treinar" (T01b; [aoTreinar] nula, apagado; sem
/// [comTreinar], fora da barra) e "⋮" com o item de
/// comentar (P03), "Treinos anteriores" (T18; apagado sem [temTreinos], fora
/// do menu sem [comTreinar]), "Montar daqui com ajuda" (R09c; fora do menu sem
/// [comMontar], apagado com [aoMontar] nula), "Conferir com o Stockfish" (E06;
/// apagado sem lances, fora do menu sem [comTreinar]), "Usar esta posição como capa",
/// "Editar nome e descrição" e "Exportar PGN" (P04); a capa e o exportar, apagados sem lances. Sem
/// [repertorio] (carregando): só ←. [aComentar]: o último lance da linha; nulo, "Comentar
/// o lance" apagado. Cada item do "⋮" leva a sua ação do momento em que o
/// menu abriu: um lance que acaba de gravar com ele aberto não troca o lance
/// comentado. Sem [comMenu] (no modo plano, R08a), o "⋮" fica apagado.
AppBar barraDoEstudo(
  BuildContext context, {
  required Repertorio? repertorio,
  required bool temLances,
  required bool comTreinar,
  required bool comMenu,
  required VoidCallback? aoTreinar,
  required LanceAComentar? aComentar,
  required ValueChanged<LanceAComentar> aoComentar,
  required bool temTreinos,
  required VoidCallback aoVerTreinos,
  required bool comMontar,
  required VoidCallback? aoMontar,
  required VoidCallback aoConferir,
  required VoidCallback aoUsarComoCapa,
  required VoidCallback aoEditar,
  required VoidCallback aoExportar,
}) {
  final textos = AppLocalizations.of(context);
  final r = repertorio;
  return AppBar(
    leading: const BackButton(),
    titleSpacing: 0,
    title: r == null
        ? null
        : Row(
            children: [
              BolinhaDaCor(cor: r.cor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  r.nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
    actions: [
      if (r != null) ...[
        if (comTreinar)
          FilledButton.tonalIcon(
            key: const Key('treinar'),
            onPressed: aoTreinar,
            style: FilledButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            icon: const Icon(Icons.keyboard_double_arrow_right),
            label: Text(textos.treinar),
          ),
        PopupMenuButton<VoidCallback>(
          key: const Key('estudo-menu'),
          enabled: comMenu,
          tooltip: textos.maisOpcoes,
          icon: const Icon(Icons.more_vert),
          onSelected: (acao) => acao(),
          itemBuilder: (context) => [
            PopupMenuItem(
              key: const Key('estudo-comentar'),
              value: aComentar == null ? null : () => aoComentar(aComentar),
              enabled: aComentar != null,
              child: Text(switch (aComentar) {
                null => textos.comentarOLance,
                (:final numerado, comentario: null, id: _) =>
                  textos.comentarLance(numerado),
                (:final numerado, comentario: _, id: _) =>
                  textos.editarComentarioDoLance(numerado),
              }),
            ),
            if (comTreinar)
              PopupMenuItem(
                key: const Key('estudo-treinos'),
                value: aoVerTreinos,
                enabled: temTreinos,
                child: Text(textos.treinosAnteriores),
              ),
            if (comMontar)
              PopupMenuItem(
                key: const Key('estudo-montar'),
                value: aoMontar,
                enabled: aoMontar != null,
                child: Text(textos.montarDaquiComAjuda),
              ),
            if (comTreinar)
              PopupMenuItem(
                key: const Key('estudo-conferir'),
                value: aoConferir,
                enabled: temLances,
                child: Text(textos.conferirComOStockfish),
              ),
            PopupMenuItem(
              key: const Key('estudo-capa'),
              value: aoUsarComoCapa,
              enabled: temLances,
              child: Text(textos.usarEstaPosicaoComoCapa),
            ),
            PopupMenuItem(
              value: aoEditar,
              child: Text(textos.editarNomeEDescricao),
            ),
            PopupMenuItem(
              key: const Key('estudo-exportar'),
              value: aoExportar,
              enabled: temLances,
              child: Text(textos.exportarPgn),
            ),
          ],
        ),
      ],
    ],
  );
}
