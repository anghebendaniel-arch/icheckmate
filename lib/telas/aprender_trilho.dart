import 'dart:math';

import 'package:dartchess/dartchess.dart' show Role;
import 'package:material_ui/material_ui.dart';

import '../dominio/niveis_da_abertura.dart';
import 'aprender_pecas.dart';

const _circulo = 28.0;
const _linha = 5.0;

/// Quanto a linha anda antes do 1º círculo: a parte feita do latão.
const _antesDoPrimeiro = 12.0;

/// Os níveis de uma abertura em círculos (R14), ligados por uma linha que se
/// enche de verde até o último completo mais a parte feita do atual. Sem
/// [andamento], a conta não chegou. O leitor de tela lê a contagem ao lado.
class TrilhoDosNiveis extends StatelessWidget {
  const TrilhoDosNiveis(this.andamento, {super.key});

  final AndamentoDaAbertura? andamento;

  static const _papeis = <Role>[
    Role.pawn,
    Role.knight,
    Role.bishop,
    Role.rook,
    Role.queen,
    pecaDoDiamante,
  ];

  /// Quantos níveis estão cheios, com a parte feita do atual: 0 a 5.
  static double cheios(AndamentoDaAbertura andamento) {
    if (andamento.total == 0) return 0;
    final atual = andamento.atual;
    if (atual == null) return NivelDaAbertura.values.length.toDouble();
    return atual.index +
        andamento.feitasEm(atual) / andamento.mapa.variantes[atual]!.length;
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, espaco) {
        final lado = min(
          _circulo,
          (espaco.maxWidth - _antesDoPrimeiro) / _papeis.length,
        );
        final passo =
            (espaco.maxWidth - _antesDoPrimeiro - lado) / (_papeis.length - 1);
        double centro(int i) => _antesDoPrimeiro + lado / 2 + passo * i;
        final andamento = this.andamento;
        final quanto = andamento == null ? 0.0 : cheios(andamento);
        final inteiros = quanto.floor();
        // O 1º trecho vai do começo da linha ao 1º círculo.
        double ate(int i) => i == 0 ? 0 : centro(i - 1);
        final fim =
            ate(inteiros) +
            (centro(inteiros) - ate(inteiros)) * (quanto - inteiros);
        Widget trecho(double largura, Color cor) => Positioned(
          left: 0,
          top: (lado - _linha) / 2,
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
          height: lado,
          child: Stack(
            children: [
              trecho(
                centro(_papeis.length - 1),
                linhaPorFazer(context, noTrilho: true),
              ),
              if (fim > 0) trecho(fim, corDoFeito(context)),
              for (final (i, papel) in _papeis.indexed)
                Positioned(
                  left: centro(i) - lado / 2,
                  child: CirculoDoNivel(
                    papel,
                    lado: lado,
                    completo:
                        andamento != null &&
                        andamento.total > 0 &&
                        i < NivelDaAbertura.values.length &&
                        andamento.completo(NivelDaAbertura.values[i]),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}
