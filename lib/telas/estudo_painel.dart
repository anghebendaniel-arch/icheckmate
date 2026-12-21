import 'package:material_ui/material_ui.dart';

import '../dominio/arvore.dart';
import '../dominio/linha_do_estudo.dart';
import '../l10n/app_localizations.dart';

/// Um lance guardado da posição, já com o que o painel mostra (calculado uma
/// vez por árvore ou posição nova, não a cada build).
class ItemDoLance {
  const ItemDoLance({
    required this.lance,
    required this.numerado,
    required this.nome,
    required this.posicoesDepois,
  });

  final LanceDaArvore lance;

  /// "4. c3", "5… exf6".
  final String numerado;

  /// O rótulo da base pela linha atual mais este lance; nulo sem nome.
  final String? nome;
  final int posicoesDepois;
}

/// O painel embaixo do tabuleiro do estudo: as fichas da linha atual, o "↔"
/// do outro caminho e os lances guardados da posição. Rola se não couber.
/// Ações nulas: nada acontece ao tocar (um lance está gravando).
class PainelDoEstudo extends StatelessWidget {
  const PainelDoEstudo({
    super.key,
    required this.falhou,
    required this.fichas,
    required this.outroCaminho,
    required this.itens,
    required this.aoTocarFicha,
    required this.aoTocarOutroCaminho,
    required this.aoTocarItem,
    required this.aoApagar,
  });

  /// A árvore não abriu: só o aviso.
  final bool falhou;
  final List<String> fichas;

  /// O texto do outro caminho ("1. e4 c6 2. Nc3 …"); nulo sem "↔".
  final String? outroCaminho;
  final List<ItemDoLance> itens;
  final ValueChanged<int>? aoTocarFicha;
  final VoidCallback? aoTocarOutroCaminho;
  final ValueChanged<LanceDaArvore>? aoTocarItem;
  final ValueChanged<ItemDoLance>? aoApagar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final secundario = TextStyle(fontSize: 12, color: cores.onSurfaceVariant);
    final List<Widget> conteudo;
    if (falhou) {
      conteudo = [
        Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            textos.naoFoiPossivelAbrirORepertorio,
            textAlign: TextAlign.center,
            style: tema.textTheme.bodyLarge,
          ),
        ),
      ];
    } else {
      conteudo = [
        if (fichas.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
            child: Wrap(
              spacing: 3,
              runSpacing: 3,
              children: [
                for (var i = 0; i < fichas.length; i++)
                  _Ficha(
                    key: Key('ficha-$i'),
                    texto: fichas[i],
                    atual: i == fichas.length - 1,
                    aoTocar: aoTocarFicha == null
                        ? null
                        : () => aoTocarFicha!(i),
                  ),
              ],
            ),
          ),
        if (outroCaminho != null)
          InkWell(
            key: const Key('outro-caminho'),
            onTap: aoTocarOutroCaminho,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Text(
                textos.tambemSeChegaAquiPor(outroCaminho!),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: secundario,
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
          child: Text(
            textos.lancesGuardados,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
              color: cores.primary,
            ),
          ),
        ),
        if (itens.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
            child: Text(
              textos.nenhumLanceGuardadoDaqui,
              style: tema.textTheme.bodyMedium?.copyWith(
                color: cores.onSurfaceVariant,
              ),
            ),
          ),
        for (final item in itens) _item(context, item, secundario),
      ];
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cores.surfaceContainer,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 12, bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: conteudo,
        ),
      ),
    );
  }

  Widget _item(BuildContext context, ItemDoLance item, TextStyle secundario) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final id = item.lance.id;
    return InkWell(
      key: Key('lance-$id'),
      onTap: aoTocarItem == null ? null : () => aoTocarItem!(item.lance),
      child: Padding(
        padding: const EdgeInsets.only(left: 14),
        child: Row(
          children: [
            SizedBox(
              width: 58,
              child: Text(
                item.numerado,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (item.nome != null)
                    Text(
                      item.nome!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: secundario,
                    ),
                  Text(
                    textos.posicoesDepois(item.posicoesDepois),
                    style: secundario.copyWith(fontSize: 11.5),
                  ),
                ],
              ),
            ),
            IconButton(
              key: Key('apagar-$id'),
              tooltip: textos.apagar,
              icon: Icon(Icons.delete_outline, color: cores.onSurfaceVariant),
              onPressed: aoApagar == null ? null : () => aoApagar!(item),
            ),
          ],
        ),
      ),
    );
  }
}

class _Ficha extends StatelessWidget {
  const _Ficha({
    super.key,
    required this.texto,
    required this.atual,
    required this.aoTocar,
  });

  final String texto;
  final bool atual;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return InkWell(
      onTap: aoTocar,
      borderRadius: const BorderRadius.all(Radius.circular(6)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        decoration: BoxDecoration(
          color: atual ? cores.secondaryContainer : null,
          borderRadius: const BorderRadius.all(Radius.circular(6)),
        ),
        child: Text(
          texto,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: atual ? FontWeight.w600 : null,
            color: atual ? cores.onSecondaryContainer : cores.onSurface,
          ),
        ),
      ),
    );
  }
}

/// Pergunta antes de apagar o lance [numerado]; true = "Apagar". [r]: as
/// posições que saem (`planoDeApagar(lance).quantidadeDePosicoes`).
Future<bool> confirmarApagar(
  BuildContext context,
  String numerado,
  int r,
) async {
  final textos = AppLocalizations.of(context);
  final depois = posicoesDepoisDoLanceApagado(r);
  final pergunta = depois == null
      ? textos.apagarSoOLance(numerado)
      : textos.apagarLanceEDepois(numerado, depois);
  final resposta = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(pergunta),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(textos.cancelar),
        ),
        FilledButton(
          key: const Key('confirmar-apagar'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(textos.apagar),
        ),
      ],
    ),
  );
  return resposta ?? false;
}
