// O relevo dos cartões da análise (C02d): o fundo, o contorno e as sombras.
import 'package:material_ui/material_ui.dart';

bool _claro(BuildContext context) =>
    Theme.of(context).brightness == Brightness.light;

Color corDoCartao(BuildContext context) =>
    _claro(context) ? const Color(0xFFFFFBFF) : const Color(0xFF211F26);

Border _contorno(BuildContext context) => Border.all(
  color: _claro(context) ? const Color(0xFFE1D9EA) : const Color(0xFF49454F),
);

/// A de perto e a de longe.
List<BoxShadow> sombrasDoCartao(Brightness tema) => switch (tema) {
  Brightness.light => const [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      color: Color.fromRGBO(60, 40, 90, 0.16),
    ),
    BoxShadow(
      offset: Offset(0, 3),
      blurRadius: 7,
      color: Color.fromRGBO(60, 40, 90, 0.12),
    ),
  ],
  Brightness.dark => const [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      color: Color.fromRGBO(0, 0, 0, 0.5),
    ),
    BoxShadow(
      offset: Offset(0, 3),
      blurRadius: 7,
      color: Color.fromRGBO(0, 0, 0, 0.35),
    ),
  ],
};

const cantosDoCartao = BorderRadius.all(Radius.circular(16));

/// Um cartão. Num [DecoratedBox]: um [Container] somaria o contorno à margem de
/// dentro.
BoxDecoration relevoDoCartao(BuildContext context) => BoxDecoration(
  color: corDoCartao(context),
  border: _contorno(context),
  borderRadius: cantosDoCartao,
  boxShadow: sombrasDoCartao(Theme.of(context).brightness),
);

/// Um quadro dentro de um cartão ou um aviso: mais baixo que o cartão.
BoxDecoration relevoDoQuadro(BuildContext context) => BoxDecoration(
  color: Theme.of(context).colorScheme.surfaceContainerHigh,
  border: _contorno(context),
  borderRadius: const BorderRadius.all(Radius.circular(12)),
  boxShadow: [sombrasDoCartao(Theme.of(context).brightness).first],
);
