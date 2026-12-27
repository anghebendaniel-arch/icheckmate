import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// O que o menu do botão "Criar" de Meus treinos oferece (P01b, R05, R09b), na ordem
/// dele.
enum OpcaoDeCriar { novoRepertorio, montarComAjuda, prontos, importarPgn }

/// Abre o menu logo abaixo do botão de contexto [botao]; nulo se a pessoa o
/// fechou sem escolher.
Future<OpcaoDeCriar?> mostrarMenuDeCriar(BuildContext botao) {
  final textos = AppLocalizations.of(botao);
  final caixa = botao.findRenderObject()! as RenderBox;
  final tela =
      Navigator.of(botao).overlay!.context.findRenderObject()! as RenderBox;
  final lugar = caixa.localToGlobal(Offset.zero, ancestor: tela) & caixa.size;
  return showMenu<OpcaoDeCriar>(
    context: botao,
    position: RelativeRect.fromRect(
      lugar.bottomLeft & Size(lugar.width, 0),
      Offset.zero & tela.size,
    ),
    color: Theme.of(botao).colorScheme.surfaceContainer,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(4)),
    ),
    menuPadding: const EdgeInsets.symmetric(vertical: 8),
    items: [
      PopupMenuItem(
        key: const Key('menu-novo-repertorio'),
        value: OpcaoDeCriar.novoRepertorio,
        height: 56,
        child: _Item(icone: Icons.edit_note, texto: textos.novoRepertorio),
      ),
      PopupMenuItem(
        key: const Key('menu-montar-com-ajuda'),
        value: OpcaoDeCriar.montarComAjuda,
        height: 56,
        child: _Item(
          icone: Icons.auto_fix_high,
          texto: textos.montarComAjuda,
          ajuda: textos.menuMontarAjuda,
        ),
      ),
      PopupMenuItem(
        key: const Key('menu-prontos'),
        value: OpcaoDeCriar.prontos,
        height: 56,
        child: _Item(
          icone: Icons.auto_stories_outlined,
          texto: textos.repertoriosProntos,
          ajuda: textos.menuProntosAjuda,
        ),
      ),
      PopupMenuItem(
        key: const Key('menu-importar-pgn'),
        value: OpcaoDeCriar.importarPgn,
        height: 56,
        child: _Item(
          icone: Icons.file_open_outlined,
          texto: textos.menuImportarPgn,
          ajuda: textos.menuImportarPgnAjuda,
        ),
      ),
    ],
  );
}

class _Item extends StatelessWidget {
  const _Item({required this.icone, required this.texto, this.ajuda});

  final IconData icone;
  final String texto;
  final String? ajuda;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icone, size: 24, color: cores.onSurfaceVariant),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                texto,
                style: TextStyle(fontSize: 14, color: cores.onSurface),
              ),
              if (ajuda case final ajuda?)
                Text(
                  ajuda,
                  style: TextStyle(fontSize: 12, color: cores.onSurfaceVariant),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
