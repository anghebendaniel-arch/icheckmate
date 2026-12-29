import 'package:material_ui/material_ui.dart';

import '../dominio/leitura_da_analise.dart';
import '../dominio/medidas_da_partida.dart';
import '../l10n/app_localizations.dart';
import 'analise_linha.dart';
import 'analise_regua.dart';
import 'partidas_pecas.dart';

/// VOCÊ E GENTE DO SEU RATING, na análise completa (C02b5): as oito medidas, em
/// dois grupos e com a mesma régua. Sem a tabela por rating, SEUS NÚMEROS.
class CartaoDasMedidas extends StatelessWidget {
  const CartaoDasMedidas({
    super.key,
    required this.leitura,
    required this.aoAbrir,
  });

  final LeituraDaAnalise leitura;
  final void Function(MedidaDaPartida) aoAbrir;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final comTabela = leitura.tabela != null;
    final RatingDaPessoa(:valor, :estimado) = leitura.rating;
    return CartaoDasPartidas(
      key: const Key('cartao-das-medidas'),
      titulo: comTabela
          ? textos.voceESeuRatingTitulo
          : textos.seusNumerosTitulo,
      children: [
        if (comTabela) ...[
          Text(
            estimado
                ? textos.comparadoComEstimado(valor)
                : textos.comparadoCom(valor),
            key: const Key('comparado-com'),
            style: estiloMiudo(context),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(
              LinhaDaMedida.antesDaRegua,
              10,
              LinhaDaMedida.depoisDaRegua,
              8,
            ),
            child: LegendaDaRegua(),
          ),
        ],
        ..._grupo(context, 'fases', textos.fasesDoJogo, const [
          MedidaDaPartida.abertura,
          MedidaDaPartida.meioJogo,
          MedidaDaPartida.finalDaPartida,
        ]),
        ..._grupo(context, 'momentos', textos.momentosQueDecidem, const [
          MedidaDaPartida.errosGraves,
          MedidaDaPartida.punir,
          MedidaDaPartida.converter,
          MedidaDaPartida.salvar,
          MedidaDaPartida.relogio,
        ]),
      ],
    );
  }

  List<Widget> _grupo(
    BuildContext context,
    String chave,
    String titulo,
    List<MedidaDaPartida> medidas,
  ) => [
    Divider(
      height: 1,
      thickness: 1,
      color: Theme.of(context).colorScheme.outlineVariant,
    ),
    Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 2),
      child: Text(
        titulo,
        key: Key('grupo-$chave'),
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    for (final medida in medidas)
      LinhaDaMedida(
        key: Key('medida-${medida.name}'),
        lida: leitura.medidas[medida]!,
        rating: leitura.rating.valor,
        aoTocar: () => aoAbrir(medida),
      ),
    const SizedBox(height: 4),
  ];
}
