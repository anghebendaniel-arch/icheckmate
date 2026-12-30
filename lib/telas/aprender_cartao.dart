import 'package:dartchess/dartchess.dart' show Move;
import 'package:material_ui/material_ui.dart';

import '../dominio/arvore.dart' show chaveInicial;
import '../l10n/app_localizations.dart';
import 'aprender_contas.dart';
import 'aprender_trilho.dart';
import 'cartao_de_repertorio.dart';
import 'cartao_menu.dart';
import 'relevo.dart';

/// Uma abertura na aba Aprender (R14): a posição de partida, o trilho dos níveis
/// e quanto dela já foi feito.
class CartaoDeAprender extends StatelessWidget {
  const CartaoDeAprender(
    this.abertura, {
    super.key,
    required this.acoes,
    required this.aoTocar,
  });

  final AberturaEmAprender abertura;
  final AcoesDoCartao acoes;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final r = abertura.repertorio;
    final andamento = abertura.andamento;
    final ultimo = abertura.partida.lastOrNull;
    return DecoratedBox(
      decoration: relevoDoCartao(context),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: cantosDoCartao,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('aprender-${r.id}'),
          onTap: aoTocar,
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MiniTabuleiro(
                  lado: 84,
                  cor: r.cor,
                  fen: ultimo?.destino ?? chaveInicial,
                  ultimoLance: ultimo == null ? null : Move.parse(ultimo.uci),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              r.nome,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15.5,
                                height: 1.25,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 40,
                            height: 32,
                            child: MenuDoRepertorio(
                              id: r.id,
                              acoes: acoes,
                              temTreinos: abertura.temTreinos,
                              temPosicoes:
                                  abertura.partida.isNotEmpty ||
                                  (andamento?.mapa.arvore.lances.isNotEmpty ??
                                      false),
                              emAprender: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TrilhoDosNiveis(andamento),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              switch (andamento) {
                                null => '',
                                final a when a.feitas == 0 => textos.porComecar,
                                final a => textos.variantesFeitas(
                                  a.feitas,
                                  a.total,
                                ),
                              },
                              style: TextStyle(
                                fontSize: 12.2,
                                color: cores.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Text(
                            andamento == null
                                ? textos.contandoVariantes
                                : textos.porCento(andamento.porCento),
                            key: Key('aprender-quanto-${r.id}'),
                            style: TextStyle(
                              fontSize: 18,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                              color: (andamento?.porCento ?? 0) == 0
                                  ? cores.onSurfaceVariant
                                  : cores.primary,
                            ),
                          ),
                        ],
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
