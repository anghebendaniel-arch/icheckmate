import 'package:material_ui/material_ui.dart';

import '../dominio/leitura_da_analise.dart';
import '../l10n/app_localizations.dart';
import 'analise_textos.dart';
import 'partidas_pecas.dart';

const _larguraDaSeta = 24.0;

/// A largura da coluna do nome numa linha de [largura]: 164, mais com a fonte
/// grande, sem deixar a barra com menos de [_menorBarra].
double larguraDoNome(BuildContext context, double largura) {
  final nome = MediaQuery.textScalerOf(context).scale(164);
  final cabe = largura - _larguraDaSeta - _menorBarra;
  return nome < cabe ? nome : cabe;
}

const _menorBarra = 72.0;

/// A da barra, à direita do nome.
double larguraDaBarra(BuildContext context, double largura) =>
    largura - larguraDoNome(context, largura) - _larguraDaSeta;

/// Uma medida num dos dois cartões da análise (C02b2): o nome e o número, a
/// barra e a seta. Com poucos casos, "poucas partidas" no lugar da barra.
class LinhaDaMedida extends StatelessWidget {
  const LinhaDaMedida({
    super.key,
    required this.lida,
    required this.altura,
    required this.barra,
    required this.aoTocar,
    this.comoEsta,
  });

  final MedidaLida lida;

  /// A menor: cresce com a fonte.
  final double altura;

  /// Nula: nada no lugar dela.
  final Widget? barra;
  final VoidCallback aoTocar;

  /// Embaixo do número, na cor da comparação.
  final String? comoEsta;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: linhaParaOLeitor(textos, lida),
      onTap: aoTocar,
      excludeSemantics: true,
      child: InkWell(
        onTap: aoTocar,
        child: LayoutBuilder(
          builder: (context, espaco) => ConstrainedBox(
            constraints: BoxConstraints(minHeight: altura),
            child: Row(
              children: [
                SizedBox(
                  width: larguraDoNome(context, espaco.maxWidth),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 2, 8, 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          nomeDaMedida(textos, lida.medida),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          numeroDaMedida(textos, lida),
                          key: Key('numero-${lida.medida.name}'),
                          style: TextStyle(
                            fontSize: 11.5,
                            color: cores.onSurfaceVariant,
                          ),
                        ),
                        if (comoEsta case final como?)
                          Text(
                            como,
                            key: Key('como-${lida.medida.name}'),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: corDaComparacao(context, lida.comparacao),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: lida.poucas
                      ? Text(
                          textos.poucasPartidas,
                          key: Key('poucas-${lida.medida.name}'),
                          style: estiloMiudo(context),
                        )
                      : barra ?? const SizedBox.shrink(),
                ),
                SizedBox(
                  width: _larguraDaSeta,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: cores.onSurfaceVariant,
                    ),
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

/// Um sinal e o que ele quer dizer.
class ItemDaLegenda extends StatelessWidget {
  const ItemDaLegenda({super.key, required this.sinal, required this.texto});

  final Widget sinal;
  final String texto;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        WidgetSpan(alignment: PlaceholderAlignment.middle, child: sinal),
        const WidgetSpan(child: SizedBox(width: 6)),
        TextSpan(text: texto),
      ],
    ),
    style: estiloMiudo(context),
  );
}
