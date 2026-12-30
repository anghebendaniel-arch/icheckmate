import 'package:material_ui/material_ui.dart';

/// Uma barra com um pedaço por lance ou por pergunta (R14b): as [cores] deles,
/// da esquerda para a direita. Sem nenhum, só guarda o lugar.
class BarraDePedacos extends StatelessWidget {
  const BarraDePedacos(this.cores, {super.key, required this.altura});

  final List<Color> cores;
  final double altura;

  static const _entre = 4.0;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: altura,
      child: Row(
        children: [
          for (final (i, cor) in cores.indexed) ...[
            if (i > 0) const SizedBox(width: _entre),
            Expanded(
              child: DecoratedBox(
                key: Key('pedaco-$i'),
                decoration: BoxDecoration(
                  color: cor,
                  borderRadius: BorderRadius.all(Radius.circular(altura / 2)),
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
