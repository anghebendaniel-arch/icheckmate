import 'package:material_ui/material_ui.dart';

/// Botões ligados, na largura toda, com ✓ no escolhido (E05, TEC-07).
class OpcoesDeConfiguracao<T extends Object> extends StatelessWidget {
  const OpcoesDeConfiguracao({
    super.key,
    required this.opcoes,
    required this.escolhida,
    required this.aoEscolher,
  });

  final Map<T, String> opcoes;
  final T escolhida;
  final ValueChanged<T> aoEscolher;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: SegmentedButton<T>(
      expandedInsets: EdgeInsets.zero,
      // O ✓ vai no texto: o do botão tem margens que não encolhem, e "Escuro"
      // e "Igual ao celular" não caberiam num celular estreito.
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 2),
      ),
      segments: [
        for (final MapEntry(:key, :value) in opcoes.entries)
          ButtonSegment(
            value: key,
            label: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                if (key == escolhida) const Icon(Icons.check, size: 18),
                Flexible(
                  child: Text(value, maxLines: 2, textAlign: TextAlign.center),
                ),
              ],
            ),
          ),
      ],
      selected: {escolhida},
      onSelectionChanged: (escolha) => aoEscolher(escolha.single),
    ),
  );
}
