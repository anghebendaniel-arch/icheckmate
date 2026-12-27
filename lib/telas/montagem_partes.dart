// O que as telas de antes da montagem (R09b, R09c) têm em comum.
import 'package:dartchess/dartchess.dart' show Move;
import 'package:material_ui/material_ui.dart';

import '../dominio/comeco_da_montagem.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'cartao_de_repertorio.dart';

/// "Jogo de brancas" e "Jogo de pretas".
class EscolhaDoLado extends StatelessWidget {
  const EscolhaDoLado({
    super.key,
    required this.lado,
    required this.aoEscolher,
  });

  final CorDoRepertorio lado;
  final ValueChanged<CorDoRepertorio> aoEscolher;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      child: SegmentedButton<CorDoRepertorio>(
        showSelectedIcon: false,
        segments: [
          for (final cor in CorDoRepertorio.values)
            ButtonSegment(
              value: cor,
              label: Text(
                cor == CorDoRepertorio.brancas
                    ? textos.jogoDeBrancas
                    : textos.jogoDePretas,
                key: Key('montagem-${cor.name}'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        selected: {lado},
        onSelectionChanged: (escolha) => aoEscolher(escolha.single),
      ),
    );
  }
}

/// O mini tabuleiro da posição de partida, o nome do repertório e os [textos]
/// embaixo dele.
class CabecalhoDaMontagem extends StatelessWidget {
  const CabecalhoDaMontagem(this.comeco, {super.key, required this.textos});

  final ComecoDaMontagem comeco;
  final List<String> textos;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Row(
      children: [
        TabuleiroDaPartida(comeco, lado: 84),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                comeco.nome,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: cores.onSurface,
                ),
              ),
              for (final texto in textos)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    texto,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: cores.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A posição de onde a montagem parte.
class TabuleiroDaPartida extends StatelessWidget {
  const TabuleiroDaPartida(this.comeco, {super.key, required this.lado});

  final ComecoDaMontagem comeco;
  final double lado;

  @override
  Widget build(BuildContext context) => MiniTabuleiro(
    lado: lado,
    cor: comeco.cor,
    fen: comeco.chave,
    ultimoLance: switch (comeco.lances.lastOrNull) {
      null => null,
      final ultimo => Move.parse(ultimo.uci),
    },
  );
}
