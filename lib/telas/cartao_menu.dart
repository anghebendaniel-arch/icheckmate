import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// O que o "⋮" de um cartão faz, em Treinar e em Aprender (R14).
typedef AcoesDoCartao = ({
  VoidCallback verTreinos,
  VoidCallback montar,
  VoidCallback conferir,
  VoidCallback editar,
  VoidCallback exportar,

  /// Para a outra aba.
  VoidCallback passar,
  VoidCallback moverParaALixeira,
});

/// O "⋮" do cartão de um repertório. Em Aprender, sem "Montar com ajuda", que tem
/// outra conta. "Treinos anteriores" fica apagado sem treinos; montar, conferir e
/// passar para Aprender, sem posições.
class MenuDoRepertorio extends StatelessWidget {
  const MenuDoRepertorio({
    super.key,
    required this.id,
    required this.acoes,
    required this.temTreinos,
    required this.temPosicoes,
    this.emAprender = false,
  });

  final int id;
  final AcoesDoCartao acoes;
  final bool temTreinos;
  final bool temPosicoes;
  final bool emAprender;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    PopupMenuItem<VoidCallback> item(
      String chave,
      VoidCallback acao,
      String texto, {
      bool vale = true,
    }) => PopupMenuItem(
      key: Key('$chave-$id'),
      value: acao,
      enabled: vale,
      child: Text(texto),
    );
    return PopupMenuButton<VoidCallback>(
      key: Key('menu-$id'),
      tooltip: textos.maisOpcoes,
      icon: const Icon(Icons.more_vert),
      onSelected: (acao) => acao(),
      itemBuilder: (context) => [
        item(
          'treinos',
          acoes.verTreinos,
          textos.treinosAnteriores,
          vale: temTreinos,
        ),
        if (!emAprender)
          item(
            'montar',
            acoes.montar,
            textos.montarComAjuda,
            vale: temPosicoes,
          ),
        item(
          'conferir',
          acoes.conferir,
          textos.conferirComOStockfish,
          vale: temPosicoes,
        ),
        item('editar', acoes.editar, textos.editarNomeEDescricao),
        item('exportar', acoes.exportar, textos.exportarPgn),
        if (emAprender)
          item('passar', acoes.passar, textos.passarParaTreinar)
        else
          item(
            'passar',
            acoes.passar,
            textos.passarParaAprender,
            vale: temPosicoes,
          ),
        item('lixeira', acoes.moverParaALixeira, textos.moverParaALixeira),
      ],
    );
  }
}
