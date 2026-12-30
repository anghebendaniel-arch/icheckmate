import 'package:material_ui/material_ui.dart';

import 'relevo.dart';

/// O cartão de baixo de uma abertura (R14): o [corpo] e o [botao] que ocupa a
/// largura. Com pouca altura, o corpo rola, e o botão fica à vista. [chave]:
/// outra escolha começa do alto.
class MolduraDeBaixo extends StatelessWidget {
  const MolduraDeBaixo({
    super.key,
    required this.chave,
    required this.corpo,
    required this.botao,
  });

  final Object chave;
  final Widget corpo;
  final Widget botao;

  @override
  Widget build(BuildContext context) {
    final relevo = relevoDoCartao(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: relevo.color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: [
          for (final s in relevo.boxShadow!)
            BoxShadow(
              color: s.color,
              blurRadius: s.blurRadius,
              offset: -s.offset,
            ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  key: ValueKey(chave),
                  child: corpo,
                ),
              ),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: 46,
                  minWidth: double.infinity,
                ),
                child: botao,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// O nome, no alto do cartão de baixo.
const nomeNoCartaoDeBaixo = TextStyle(
  fontSize: 16.5,
  height: 1.2,
  fontWeight: FontWeight.w600,
);

/// O resto.
const textoNoCartaoDeBaixo = TextStyle(fontSize: 12.4, height: 1.3);
