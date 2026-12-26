import 'package:material_ui/material_ui.dart';

/// Os ícones do treino, desenhados para o app
/// (ferramentas/icones_do_treino/gerar.py).
enum IconeDoTreino {
  repertorio,
  ramo,
  certo,
  errado,
  dica,
  resposta,
  continuar,
  lista,

  /// "Novos" (T08) e o ramo mais fraco (T19).
  novos,
  alvo,

  /// A Revisão do dia (T07).
  revisao,

  /// Os dias seguidos (T17): sem o círculo dos outros.
  fogo;

  AssetImage get imagem => AssetImage('assets/icones/$name.png');

  /// Fora da leitura de tela: o texto ao lado já diz.
  Widget comLado(double lado) => Image(
    image: imagem,
    width: lado,
    height: lado,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );
}

/// Verde dos certos e vermelho dos errados: não há papel no ColorScheme.
Color corDeCertos(BuildContext context) => _doTema(
  context,
  claro: const Color(0xFF2E7D32),
  escuro: const Color(0xFFA5D6A7),
);
Color corDeErrados(BuildContext context) => _doTema(
  context,
  claro: const Color(0xFFB3261E),
  escuro: const Color(0xFFF2B8B5),
);
Color corDeComDica(BuildContext context) => _doTema(
  context,
  claro: const Color(0xFF8A5100),
  escuro: const Color(0xFFFFB86E),
);
Color corDeViuAResposta(BuildContext context) => _doTema(
  context,
  claro: const Color(0xFF00639B),
  escuro: const Color(0xFF93CCFF),
);

/// Âmbar dos lances a rever, no cartão e no gráfico.
Color corDeARever(BuildContext context) => _doTema(
  context,
  claro: const Color(0xFFB26A00),
  escuro: const Color(0xFFFFB86E),
);

Color _doTema(
  BuildContext context, {
  required Color claro,
  required Color escuro,
}) => Theme.of(context).brightness == Brightness.dark ? escuro : claro;
