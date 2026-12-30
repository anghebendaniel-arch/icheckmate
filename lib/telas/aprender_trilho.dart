import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../dominio/andamento_da_abertura.dart';
import '../dominio/niveis_da_abertura.dart';
import 'aprender_pecas.dart';
import 'medalha.dart';

const _altura = 38.0;
const _linha = 5.0;

/// Quanto a linha anda antes da 1ª medalha: a parte feita do latão.
const _antesDaPrimeira = 12.0;

/// As medalhas de uma abertura (R12b), ligadas por uma linha que passa atrás dos
/// discos e se enche de verde até a última ganha, em sequência, mais a parte
/// feita do nível atual. No fim, a de diamante, ainda por ganhar. Nível sem
/// nenhuma variante não tem medalha. Sem [andamento], a conta não chegou.
class TrilhoDosNiveis extends StatelessWidget {
  const TrilhoDosNiveis(this.andamento, {super.key});

  final AndamentoDaAbertura? andamento;

  /// Quantas medalhas a linha já passou, com a parte feita do nível atual: as
  /// variantes feitas sobre as variantes mais a prova.
  static double cheios(AndamentoDaAbertura andamento) {
    final niveis = andamento.mapa.niveis;
    final atual = andamento.atual;
    if (atual == null) return niveis.length.toDouble();
    return niveis.indexOf(atual) +
        andamento.feitasEm(atual) /
            (andamento.mapa.variantes[atual]!.length + 1);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, espaco) {
      final andamento = this.andamento;
      final medalhas = <NivelDaAbertura?>[
        ...andamento == null || andamento.total == 0
            ? NivelDaAbertura.values
            : andamento.mapa.niveis,
        null,
      ];
      final livre = espaco.maxWidth - _antesDaPrimeira;
      final altura = min(
        _altura,
        livre / medalhas.length / Medalha.larguraDe(1),
      );
      final largura = Medalha.larguraDe(altura);
      final passo = (livre - largura) / (medalhas.length - 1);
      double centro(int i) => _antesDaPrimeira + largura / 2 + passo * i;
      final quanto = andamento == null ? 0.0 : cheios(andamento);
      final inteiras = quanto.floor();
      // O 1º trecho vai do começo da linha à 1ª medalha.
      double ate(int i) => i == 0 ? 0 : centro(i - 1);
      final fim =
          ate(inteiras) +
          (centro(inteiras) - ate(inteiras)) * (quanto - inteiras);
      Widget trecho(double largura, Color cor) => Positioned(
        left: 0,
        top: altura * Medalha.centro - _linha / 2,
        width: largura,
        height: _linha,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: cor,
            borderRadius: const BorderRadius.all(Radius.circular(3)),
          ),
        ),
      );
      return SizedBox(
        height: altura,
        child: Stack(
          children: [
            trecho(
              centro(medalhas.length - 1),
              linhaPorFazer(context, noTrilho: true),
            ),
            if (fim > 0) trecho(fim, corDoFeito(context)),
            for (final (i, nivel) in medalhas.indexed)
              Positioned(
                left: centro(i) - largura / 2,
                child: Medalha(
                  nivel,
                  altura: altura,
                  ganha:
                      nivel != null && (andamento?.temMedalha(nivel) ?? false),
                ),
              ),
          ],
        ),
      );
    },
  );
}
