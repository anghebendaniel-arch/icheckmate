import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/lances_a_conferir.dart';
import '../dominio/lances_conferidos.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/regua_da_perda.dart';
import '../l10n/app_localizations.dart';
import 'conferir_selos.dart';

/// Os lances que perdem vantagem, em grupos, e os mantidos no fim. Grupo vazio
/// não aparece.
class ListaDosQuePerdem extends StatelessWidget {
  const ListaDosQuePerdem({
    super.key,
    required this.retrato,
    required this.arvore,
    required this.base,
    required this.aoAbrir,
    required this.aoDesfazer,
  });

  final RetratoDaConferencia retrato;
  final ArvoreDoRepertorio arvore;

  /// Nula enquanto não chega ou se não abriu: os itens ficam sem a abertura.
  final BaseDeAberturas? base;
  final ValueChanged<ChaveDoLance> aoAbrir;
  final ValueChanged<ChaveDoLance> aoDesfazer;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final linhas = <Widget Function()>[];
    void juntar(
      List<LanceQuePerde> itens,
      String Function(int) titulo,
      Widget Function(LanceQuePerde) item,
    ) {
      if (itens.isEmpty) return;
      linhas.add(() => _Titulo(titulo(itens.length)));
      for (final (i, l) in itens.indexed) {
        linhas.add(
          () => Column(
            children: [
              if (i > 0)
                Divider(
                  height: 1,
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              item(l),
            ],
          ),
        );
      }
    }

    for (final MapEntry(key: gravidade, value: itens)
        in retrato.grupos.entries) {
      juntar(
        itens,
        switch (gravidade) {
          Gravidade.erroGrave => textos.errosGraves,
          Gravidade.erro => textos.erros,
          Gravidade.imprecisao => textos.imprecisoes,
        },
        (l) =>
            _Item(l, abertura: _abertura(l), aoTocar: () => aoAbrir(l.chave)),
      );
    }
    juntar(
      retrato.mantidos,
      textos.mantidosPorVoce,
      (l) => _Item(l, aoDesfazer: () => aoDesfazer(l.chave)),
    );
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: linhas.length,
      itemBuilder: (_, i) => linhas[i](),
    );
  }

  /// A ramificação; sem ela, a família; sem nome (ou sem a base), nada.
  String? _abertura(LanceQuePerde item) {
    final abertura = base?.daLinhaDeChaves(item.lance.chaves(arvore));
    if (abertura == null) return null;
    final ramificacao = abertura.ramificacao;
    return ramificacao.isEmpty ? abertura.familia : ramificacao;
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    child: Text(
      texto,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );
}

/// Com [aoTocar], um lance que perde vantagem; com [aoDesfazer], um mantido, em
/// que só o botão aceita toque.
class _Item extends StatelessWidget {
  const _Item(this.item, {this.abertura, this.aoTocar, this.aoDesfazer});

  final LanceQuePerde item;
  final String? abertura;
  final VoidCallback? aoTocar;
  final VoidCallback? aoDesfazer;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final id = item.lance.lance.id;
    return InkWell(
      key: Key('conferir-item-$id'),
      onTap: aoTocar,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 9, aoDesfazer == null ? 16 : 8, 9),
        child: Row(
          children: [
            SeloDaGravidade(aoDesfazer == null ? item.gravidade : null),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: item.lance.numerado,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (abertura case final nome?)
                          TextSpan(
                            text: '  $nome',
                            style: const TextStyle(fontSize: 13),
                          ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: cores.onSurface),
                  ),
                  Text(
                    textos.perdaEMelhor(
                      textoDaPerda(textos, item.naTela),
                      item.melhor.numerado,
                    ),
                    style: TextStyle(
                      fontSize: 12.5,
                      color: cores.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (aoDesfazer case final desfazer?)
              TextButton(
                key: Key('conferir-desfazer-$id'),
                onPressed: desfazer,
                child: Text(textos.desfazerOManter),
              )
            else
              Icon(Icons.chevron_right, color: cores.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
