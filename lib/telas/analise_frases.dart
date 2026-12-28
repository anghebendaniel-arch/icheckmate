import 'package:material_ui/material_ui.dart';

import 'analise_textos.dart';

/// Uma frase da análise completa (C02b2), no bloco colorido.
class FraseEmBloco extends StatelessWidget {
  const FraseEmBloco(this.frase, {super.key});

  final FraseDaAnalise frase;

  @override
  Widget build(BuildContext context) {
    final (:fundo, :circulo, :icone, :trecho) = coresDaFrase(
      context,
      frase.tom,
    );
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: circulo, shape: BoxShape.circle),
            child: Icon(frase.icone, size: 21, color: icone),
          ),
          const SizedBox(width: 12),
          Expanded(child: _Texto(frase.texto, corDoTrecho: trecho)),
        ],
      ),
    );
  }
}

/// A mesma frase no cartão do resumo, sem fundo.
class FraseEmLinha extends StatelessWidget {
  const FraseEmLinha(this.frase, {super.key});

  final FraseDaAnalise frase;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          frase.icone,
          size: 20,
          color: coresDaFrase(context, frase.tom).circulo,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _Texto(
            frase.texto,
            corDoTrecho: coresDaFrase(context, frase.tom).trecho,
          ),
        ),
      ],
    ),
  );
}

/// O que está entre ** vai em negrito e na cor.
class _Texto extends StatelessWidget {
  const _Texto(this.texto, {required this.corDoTrecho});

  final String texto;
  final Color corDoTrecho;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        for (final (i, parte) in texto.split('**').indexed)
          TextSpan(
            text: parte,
            style: i.isOdd
                ? TextStyle(fontWeight: FontWeight.w700, color: corDoTrecho)
                : null,
          ),
      ],
    ),
    style: TextStyle(
      fontSize: 14,
      height: 1.3,
      color: Theme.of(context).colorScheme.onSurface,
    ),
  );
}
