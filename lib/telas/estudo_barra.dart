import 'package:material_ui/material_ui.dart';

import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'cartao_de_repertorio.dart';

/// Barra de cima do estudo: ←, a bolinha da cor, o nome do repertório (uma
/// linha, reticências), "Treinar" apagado (Bloco 3) e "⋮" com "Usar esta
/// posição como capa" (apagado sem lances), "Editar nome e descrição" e
/// "Exportar PGN" apagado (Bloco 2). Sem [repertorio] (carregando): só ←.
AppBar barraDoEstudo(
  BuildContext context, {
  required Repertorio? repertorio,
  required bool temLances,
  required VoidCallback aoUsarComoCapa,
  required VoidCallback aoEditar,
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
        FilledButton.tonalIcon(
          onPressed: null, // Treinar chega no Bloco 3.
          style: FilledButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          icon: const Icon(Icons.keyboard_double_arrow_right),
          label: Text(textos.treinar),
        ),
        PopupMenuButton<_Opcao>(
          key: const Key('estudo-menu'),
          tooltip: textos.maisOpcoes,
          icon: const Icon(Icons.more_vert),
          onSelected: (opcao) => switch (opcao) {
            _Opcao.capa => aoUsarComoCapa(),
            _Opcao.editar => aoEditar(),
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              key: const Key('estudo-capa'),
              value: _Opcao.capa,
              enabled: temLances,
              child: Text(textos.usarEstaPosicaoComoCapa),
            ),
            PopupMenuItem(
              value: _Opcao.editar,
              child: Text(textos.editarNomeEDescricao),
            ),
            PopupMenuItem<_Opcao>(
              enabled: false, // Exportar PGN chega no Bloco 2.
              child: Text(textos.exportarPgn),
            ),
          ],
        ),
      ],
    ],
  );
}

enum _Opcao { capa, editar }
