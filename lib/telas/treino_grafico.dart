import 'package:material_ui/material_ui.dart';

import '../dominio/grafico_dos_treinos.dart';
import '../dominio/treino_antigo.dart';
import '../l10n/app_localizations.dart';
import 'icone_do_treino.dart';

/// A chama e "5 dias seguidos", no fim do treino (T17).
class EtiquetaDosDias extends StatelessWidget {
  const EtiquetaDosDias({super.key, required this.dias});

  final int dias;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 4, 10, 4),
      decoration: BoxDecoration(
        color: cores.secondaryContainer,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconeDoTreino.fogo.comLado(18),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              AppLocalizations.of(context).contagemDeDiasSeguidos(dias),
              key: const Key('fim-dias'),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: cores.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Os últimos treinos do repertório, do mais antigo ao mais novo (T17). Um
/// toque em qualquer ponto da coluna abre o treino.
class GraficoDosTreinos extends StatelessWidget {
  const GraficoDosTreinos({
    super.key,
    required this.treinos,
    required this.aoTocar,
  });

  /// Todos os do repertório, do mais novo ao mais antigo.
  final List<TreinoGuardado> treinos;
  final ValueChanged<TreinoGuardado> aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    return Material(
      color: cores.surfaceContainer,
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    textos.ultimosTreinos,
                    key: const Key('fim-grafico'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: cores.primary,
                    ),
                  ),
                ),
                _legenda(cores, cores.primary, textos.legendaDosCertos),
                const SizedBox(width: 10),
                _legenda(cores, corDeARever(context), textos.legendaARever),
              ],
            ),
            const SizedBox(height: 10),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final coluna in colunasDoGrafico(treinos))
                    Expanded(child: _coluna(context, coluna)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _legenda(ColorScheme cores, Color cor, String nome) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 9, height: 9, color: cor),
      const SizedBox(width: 4),
      Text(nome, style: TextStyle(fontSize: 12, color: cores.onSurfaceVariant)),
    ],
  );

  Widget _coluna(BuildContext context, ColunaDoGrafico coluna) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final (:numero, :treino, :certos, :aRever) = coluna;
    void tocar() => aoTocar(treino);
    return Semantics(
      button: true,
      excludeSemantics: true,
      onTap: tocar,
      label: textos.colunaDoGrafico(
        numero,
        textos.contagemDeCertos(treino.numeros.certos),
        textos.contagemARever(treino.numeros.aRever),
      ),
      child: InkWell(
        key: Key('barra-$numero'),
        onTap: tocar,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (aRever > 0)
              Container(
                width: 14,
                height: aRever,
                decoration: BoxDecoration(
                  color: corDeARever(context),
                  borderRadius: _cantosDeCima,
                ),
              ),
            if (aRever > 0 && certos > 0) const SizedBox(height: 2),
            if (certos > 0)
              Container(
                width: 14,
                height: certos,
                decoration: BoxDecoration(
                  color: cores.primary,
                  borderRadius: aRever > 0 ? null : _cantosDeCima,
                ),
              ),
            const SizedBox(height: 4),
            Text(
              numero.toString(),
              maxLines: 1,
              softWrap: false,
              style: TextStyle(fontSize: 11, color: cores.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  static const _cantosDeCima = BorderRadius.vertical(top: Radius.circular(4));
}
