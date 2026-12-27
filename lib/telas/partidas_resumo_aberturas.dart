import 'package:dartchess/dartchess.dart' show Move;
import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas_das_partidas.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'cartao_de_repertorio.dart';
import 'partidas_pecas.dart';
import 'partidas_textos.dart';

/// SUAS ABERTURAS, no resumo (C02a): a mais jogada de cada cor.
class CartaoDasAberturas extends StatelessWidget {
  const CartaoDasAberturas({
    super.key,
    required this.aberturas,
    required this.aoVerTodas,
  });

  final Map<CorDoRepertorio, AberturasDaCor> aberturas;
  final VoidCallback aoVerTodas;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final maisJogadas = [
      for (final cor in CorDoRepertorio.values)
        ?aberturas[cor]!.aberturas.firstOrNull,
    ];
    return CartaoDasPartidas(
      key: const Key('cartao-das-aberturas'),
      titulo: textos.suasAberturasTitulo,
      children: [
        if (maisJogadas.isEmpty)
          Text(textos.semAberturaPropria, style: estiloMiudo(context)),
        for (final abertura in maisJogadas) _linha(context, textos, abertura),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            key: const Key('ver-todas-aberturas'),
            onPressed: aoVerTodas,
            child: Text(textos.verTodas),
          ),
        ),
      ],
    );
  }

  Widget _linha(
    BuildContext context,
    AppLocalizations textos,
    AberturaJogada abertura,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        TabuleiroDaAbertura(abertura, lado: 46),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                abertura.nome,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Row(
                children: [
                  BolinhaDaCor(cor: abertura.cor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      textos.juntos(
                        textos.juntos(
                          textos.contagemDePartidas(abertura.placar.partidas),
                          textoDosPontos(textos, abertura.placar.pontos),
                        ),
                        vereditoCurto(textos, abertura.veredito),
                      ),
                      style: estiloMiudo(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// A posição da abertura, do lado da pessoa.
class TabuleiroDaAbertura extends StatelessWidget {
  const TabuleiroDaAbertura(this.abertura, {super.key, required this.lado});

  final AberturaJogada abertura;
  final double lado;

  @override
  Widget build(BuildContext context) => MiniTabuleiro(
    lado: lado,
    cor: abertura.cor,
    fen: abertura.chave,
    ultimoLance: switch (abertura.linha?.lastOrNull) {
      null => null,
      final ultimo => Move.parse(ultimo.uci),
    },
  );
}
