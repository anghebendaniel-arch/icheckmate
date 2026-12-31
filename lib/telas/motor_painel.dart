import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'motor_controle.dart';

/// Espaço acima das fichas, no alto do painel do Tabuleiro livre e do estudo.
const respiroDoPainel = 12.0;

/// O alto de um ícone de 40 dp ao lado das fichas, na altura da 1ª linha
/// delas.
double topoDoIconeDoPainel(BuildContext context) {
  // A altura de uma ficha (fichas_da_linha.dart): texto de 13,5 sp e 1 dp
  // acima e abaixo; cresce com a fonte do sistema. O centro fica 1,75 dp
  // acima do centro dela, para o ícone não passar do fim do bloco e empurrar
  // o que vem embaixo.
  final ficha =
      MediaQuery.textScalerOf(context).scale(13.5) *
          (DefaultTextStyle.of(context).style.height ?? 1.43) +
      2;
  return math.max(0, respiroDoPainel + ficha / 2 - 1.75 - 20);
}

/// Do alto do painel até o fim do ícone.
double fimDoIconeDoPainel(BuildContext context) =>
    topoDoIconeDoPainel(context) + _ladoDoIcone;

const _ladoDoIcone = 40.0;

/// O alto do painel: as [fichas] com o respiro e os [icones] à direita. O
/// respiro fica aqui, e não no padding da rolagem, porque os ícones sobem por
/// ele: fora do bloco, essa parte apareceria sem receber toque.
class AltoDoPainel extends StatelessWidget {
  const AltoDoPainel({super.key, required this.fichas, required this.icones});

  final Widget fichas;
  final List<Widget> icones;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(top: respiroDoPainel),
          child: fichas,
        ),
      ),
      ...icones,
    ],
  );
}

/// O ícone que liga e desliga o motor: uma pílula de 36 × 30 dp numa área de
/// toque de 40 × 40, a 4 dp da borda. Com o motor indisponível (modo plano),
/// apagado.
class IconeDoMotor extends StatelessWidget {
  const IconeDoMotor({
    super.key,
    required this.motor,
    this.aoTocar,
    this.ligavel = true,
  });

  final ControleDoMotor motor;

  /// Nula: liga e desliga o [motor]. No treino, quem decide é o controle dele.
  final VoidCallback? aoTocar;

  /// Apagado também com o motor disponível (R14c).
  final bool ligavel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: motor,
    builder: (context, _) {
      final disponivel = ligavel && motor.disponivel;
      final textos = AppLocalizations.of(context);
      final tema = Theme.of(context);
      final cores = tema.colorScheme;
      final ligado = motor.mostra;
      final corDesligado = disponivel
          ? cores.onSurfaceVariant
          : tema.disabledColor;
      return Padding(
        padding: EdgeInsets.only(top: topoDoIconeDoPainel(context), right: 4),
        child: IconButton(
          key: const Key('motor'),
          tooltip: ligado ? textos.desligarOStockfish : textos.ligarOStockfish,
          onPressed: disponivel ? aoTocar ?? motor.ligarOuDesligar : null,
          style: IconButton.styleFrom(
            fixedSize: const Size.square(_ladoDoIcone),
            minimumSize: const Size.square(_ladoDoIcone),
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: Container(
            width: 36,
            height: 30,
            decoration: BoxDecoration(
              color: ligado ? cores.primary : null,
              border: ligado ? null : Border.all(color: corDesligado),
              borderRadius: const BorderRadius.all(Radius.circular(15)),
            ),
            child: Icon(
              Icons.memory,
              size: 20,
              color: ligado ? cores.onPrimary : corDesligado,
            ),
          ),
        ),
      );
    },
  );
}
