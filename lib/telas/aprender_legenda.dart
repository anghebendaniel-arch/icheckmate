import 'package:material_ui/material_ui.dart';

import 'montagem_etiquetas.dart';

/// Uma linha da legenda de uma abertura de Aprender: o [icone] e o que ele diz.
class LinhaDaLegenda extends StatelessWidget {
  const LinhaDaLegenda(this.icone, this.texto, {super.key});

  final Widget icone;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      children: [
        const SizedBox(width: 2),
        SizedBox(width: LivrinhoDaLegenda.lado, child: icone),
        const SizedBox(width: 4),
        Expanded(
          child: Text(texto, style: TextStyle(fontSize: 11.8, color: cor)),
        ),
      ],
    );
  }
}

class IconeDaLegenda extends StatelessWidget {
  const IconeDaLegenda(this.icone, {super.key});

  final IconData icone;

  @override
  Widget build(BuildContext context) => Icon(
    icone,
    size: 15,
    color: Theme.of(context).colorScheme.onSurfaceVariant,
  );
}

const contornoDoLivrinho = Color(0xFFE9C39F);

/// O livrinho das variantes do livro na legenda (R14e): o da bolinha, num
/// quadrado.
class LivrinhoDaLegenda extends StatelessWidget {
  const LivrinhoDaLegenda({super.key});

  static const lado = 19.0;

  @override
  Widget build(BuildContext context) => Container(
    width: lado,
    height: lado,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: IconeDaSugestao.teoria.fundo,
      border: Border.all(color: contornoDoLivrinho),
      borderRadius: const BorderRadius.all(Radius.circular(5)),
    ),
    child: Icon(
      IconeDaSugestao.teoria.icone,
      size: 13,
      color: IconeDaSugestao.teoria.cor,
    ),
  );
}
