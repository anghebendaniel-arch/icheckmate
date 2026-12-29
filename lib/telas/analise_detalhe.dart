import 'package:material_ui/material_ui.dart';

import '../dominio/leitura_da_analise.dart';
import '../dominio/medidas_da_partida.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'analise_comparacao.dart';
import 'analise_na_frente.dart';
import 'analise_regua.dart';
import 'analise_textos.dart';
import 'partidas_fluxo.dart';
import 'partidas_pecas.dart';
import 'partidas_textos.dart';
import 'treino_fim.dart' show BotoesDeBaixo;

/// Uma medida da análise completa (C02b2): o número, a comparação e o que
/// conta. Atualiza-se com a análise rodando.
class TelaDaMedida extends StatelessWidget {
  const TelaDaMedida({super.key, required this.fluxo, required this.medida});

  final FluxoDasPartidas fluxo;
  final MedidaDaPartida medida;

  @override
  Widget build(BuildContext context) => AnaliseNaFrente(
    analise: fluxo.analise,
    child: ListenableBuilder(
      listenable: Listenable.merge([fluxo.analise, fluxo.partidas]),
      builder: (context, _) {
        final textos = AppLocalizations.of(context);
        final leitura = fluxo.analise.leitura;
        return Scaffold(
          appBar: AppBar(title: Text(nomeDaMedida(textos, medida))),
          bottomNavigationBar: medida == MedidaDaPartida.abertura
              ? SafeArea(
                  top: false,
                  child: BotoesDeBaixo(
                    children: [
                      OutlinedButton(
                        key: const Key('medida-ver-aberturas'),
                        onPressed: fluxo.partidas.analise?.aberturas == null
                            ? null
                            : () => fluxo.abrirAberturas(context),
                        child: Text(textos.verAsAberturas),
                      ),
                    ],
                  ),
                )
              : null,
          body: Builder(
            builder: (context) => ListView(
              key: const Key('uma-medida'),
              padding: margemDasListas(context),
              children: [
                // Nula só entre "Apagar" ou outra conta e a tela sair.
                if (leitura != null) ..._cartoes(textos, leitura),
              ],
            ),
          ),
        );
      },
    ),
  );

  List<Widget> _cartoes(AppLocalizations textos, LeituraDaAnalise leitura) {
    final lida = leitura.medidas[medida]!;
    return [
      _CartaoDoNumero(lida: lida, rating: leitura.rating),
      if (lida.normal != null && !lida.poucas)
        CartaoDaComparacao(leitura: leitura, lida: lida),
      CartaoDasPartidas(
        titulo: textos.oQueConta,
        children: [
          Text(
            oQueContaNaMedida(textos, lida),
            key: const Key('o-que-conta'),
            style: const TextStyle(fontSize: 14, height: 1.35),
          ),
        ],
      ),
    ];
  }
}

class _CartaoDoNumero extends StatelessWidget {
  const _CartaoDoNumero({required this.lida, required this.rating});

  final MedidaLida lida;
  final RatingDaPessoa rating;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final MedidaLida(:medida, :total) = lida;
    final naRegua = lida.lugarNaRegua != null;
    return CartaoDasPartidas(
      key: const Key('cartao-do-numero'),
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: soONumero(textos, medida, total.taxa),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(
                    text: ' ${unidadeDaMedida(textos, medida)}',
                    style: estiloMiudo(context).copyWith(fontSize: 13.5),
                  ),
                ],
              ),
              key: const Key('medida-numero'),
            ),
            if (etiquetaDaMedida(textos, lida.comparacao) case final etiqueta?)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: corDaComparacao(context, lida.comparacao),
                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      iconeDaComparacao(lida.comparacao!),
                      size: 16,
                      color: corNaEtiqueta(context),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        etiqueta,
                        key: const Key('medida-etiqueta'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: corNaEtiqueta(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (naRegua) ...[
          const SizedBox(height: 12),
          const LegendaDaRegua(),
          const SizedBox(height: 4),
          ReguaDaComparacao(lida),
        ],
        if (explicacaoDaMedida(textos, lida, rating) case final texto?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              texto,
              key: const Key('medida-explicacao'),
              style: const TextStyle(fontSize: 14, height: 1.35),
            ),
          ),
        if (naRegua)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              textos.margemNaRegua,
              key: const Key('medida-margem'),
              style: estiloMiudo(context),
            ),
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final cor in CorDoRepertorio.values) ...[
              if (cor != CorDoRepertorio.values.first) const SizedBox(width: 8),
              Expanded(
                child: CaixaDaCor(
                  key: Key('medida-${cor.name}'),
                  nome: nomeDaCor(textos, cor),
                  numero: soONumero(textos, medida, lida.porCor[cor]!.taxa),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
