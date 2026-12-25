import 'package:material_ui/material_ui.dart';

import '../dominio/arvore.dart';
import '../dominio/linha_do_estudo.dart';
import '../l10n/app_localizations.dart';
import 'estudo_comentario.dart';
import 'estudo_plano_painel.dart';
import 'estudo_vista.dart';
import 'fichas_da_linha.dart';

/// Um lance guardado da posição, já com o que o painel mostra (calculado uma
/// vez por árvore ou posição nova, não a cada build).
class ItemDoLance {
  const ItemDoLance({
    required this.lance,
    required this.numerado,
    required this.nome,
    required this.posicoesDepois,
    required this.comentario,
  });

  final LanceDaArvore lance;

  /// "4. c3", "5… exf6".
  final String numerado;

  /// O rótulo da base pela linha atual mais este lance; nulo sem nome.
  final String? nome;
  final int posicoesDepois;

  /// O comentário do lance numa linha só (P03); nulo sem comentário.
  final String? comentario;
}

/// O painel embaixo do tabuleiro do estudo: as fichas da linha atual, o
/// comentário do último lance (ou o ícone para comentar), o "↔" do outro
/// caminho e os lances guardados da posição. Rola se não couber.
/// Ações nulas: nada acontece ao tocar. Com [faixa] (o modo plano, R08a), ela
/// fica no lugar da lista.
class PainelDoEstudo extends StatelessWidget {
  const PainelDoEstudo({
    super.key,
    required this.falhou,
    required this.fichas,
    required this.esperas,
    required this.ultimoLance,
    required this.outroCaminho,
    required this.plano,
    required this.itens,
    required this.faixa,
    required this.aoTocarFicha,
    required this.aoComentar,
    required this.aoTocarOutroCaminho,
    required this.aoTocarItem,
    required this.aoApagar,
    required this.aoTocarPlano,
    required this.aoApagarPlano,
    required this.aoAnotarPlano,
  });

  /// A árvore não abriu: só o aviso.
  final bool falhou;
  final List<String> fichas;
  final Set<int> esperas;

  /// O último lance da linha, para o comentário; nulo na inicial.
  final LanceAComentar? ultimoLance;

  /// O texto do outro caminho ("1. e4 c6 2. Nc3 …"); nulo sem "↔".
  final String? outroCaminho;
  final PlanoNaLista? plano;
  final List<ItemDoLance> itens;
  final Widget? faixa;
  final ValueChanged<int>? aoTocarFicha;
  final VoidCallback? aoComentar;
  final VoidCallback? aoTocarOutroCaminho;
  final ValueChanged<LanceDaArvore>? aoTocarItem;
  final ValueChanged<ItemDoLance>? aoApagar;
  final VoidCallback? aoTocarPlano;
  final VoidCallback? aoApagarPlano;

  /// Nula: sem "Anotar plano".
  final VoidCallback? aoAnotarPlano;

  /// Espaço acima das fichas (e do aviso).
  static const _respiro = 12.0;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final secundario = TextStyle(fontSize: 12, color: cores.onSurfaceVariant);
    final corDoOutro = aoTocarOutroCaminho == null
        ? tema.disabledColor
        : cores.onSurfaceVariant;
    final List<Widget> conteudo;
    if (falhou) {
      conteudo = [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, _respiro + 24, 24, 24),
          child: Text(
            textos.naoFoiPossivelAbrirORepertorio,
            textAlign: TextAlign.center,
            style: tema.textTheme.bodyLarge,
          ),
        ),
        // Do modo plano tem de dar para sair também aqui (R08c).
        ?faixa,
      ];
    } else {
      conteudo = [
        _fichasEIcone(),
        if (ultimoLance?.comentario case final texto?)
          QuadroDoComentario(texto: texto, aoTocar: aoComentar),
        if (outroCaminho != null)
          InkWell(
            key: const Key('outro-caminho'),
            onTap: aoTocarOutroCaminho,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Row(
                children: [
                  Icon(Icons.swap_horiz, size: 14, color: corDoOutro),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      textos.tambemSeChegaAquiPor(outroCaminho!),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: secundario.copyWith(color: corDoOutro),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (faixa case final faixa?) faixa else ..._lista(context, secundario),
      ];
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cores.surfaceContainer,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: conteudo,
        ),
      ),
    );
  }

  /// "LANCES GUARDADOS": o plano, os outros lances e "Anotar plano".
  List<Widget> _lista(BuildContext context, TextStyle secundario) {
    final textos = AppLocalizations.of(context);
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return [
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
      if (plano case final plano?)
        ItemDoPlano(
          plano: plano,
          secundario: secundario,
          aoTocar: aoTocarPlano,
          aoApagar: aoApagarPlano,
        )
      else if (itens.isEmpty)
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
      if (aoAnotarPlano case final aoTocar?) AnotarPlano(aoTocar: aoTocar),
    ];
  }

  /// As fichas com o respiro do alto e, se o último lance não tem
  /// comentário, o ícone à direita delas. O respiro fica aqui, e não no
  /// padding da rolagem, porque o ícone sobe por ele: fora do bloco, essa
  /// parte apareceria sem receber toque.
  Widget _fichasEIcone() {
    final lance = ultimoLance;
    final linha = Padding(
      padding: const EdgeInsets.only(top: _respiro),
      child: FichasDaLinha(
        fichas: fichas,
        esperas: esperas,
        atual: fichas.length - 1,
        aoTocar: aoTocarFicha,
      ),
    );
    if (lance == null || lance.comentario != null) return linha;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: linha),
        IconeDeComentar(
          numerado: lance.numerado,
          respiro: _respiro,
          aoTocar: aoComentar,
        ),
      ],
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
            // Ao menos 58 dp; cresce com o lance ("3… dxe4"), 8 dp até o nome.
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 58),
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  item.numerado,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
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
                  if (item.comentario case final texto?)
                    ComentarioNaLista(key: Key('comentario-$id'), texto: texto),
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

/// A pergunta antes de apagar o lance [numerado]. [r]: as posições que saem
/// (`planoDeApagar(lance).quantidadeDePosicoes`).
String perguntaDoApagar(AppLocalizations textos, String numerado, int r) =>
    switch (posicoesDepoisDoLanceApagado(r)) {
      null => textos.apagarSoOLance(numerado),
      final depois => textos.apagarLanceEDepois(numerado, depois),
    };

/// Faz a [pergunta]; true = "Apagar".
Future<bool> confirmarApagar(BuildContext context, String pergunta) async {
  final textos = AppLocalizations.of(context);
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
