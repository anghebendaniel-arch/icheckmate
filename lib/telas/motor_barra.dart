import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show NormalMove;
import 'package:material_ui/material_ui.dart';

import '../dominio/posicao_no_motor.dart';
import '../l10n/app_localizations.dart';
import 'motor_controle.dart';

/// Cor da seta do melhor lance (#1565C0, 0,80).
const corDaSetaDoMotor = Color(0xCC1565C0);

/// As cores do tabuleiro do motor, iguais nos dois temas: não há papel no
/// ColorScheme.
const brancoDoMotor = Color(0xFFFFFFFF);
const escuroDoMotor = Color(0xFF403D39);
const contornoDoMotor = Color(0xFF79747E);
const _marcaDoMeio = Color(0xFFD84315);

const _larguraDaBarra = 12.0;
const _espacoDaBarra = 2.0;

/// O que a barra tira do tabuleiro.
const larguraDaBarraDoMotor = _larguraDaBarra + _espacoDaBarra;

/// As [setas] com a do [melhor] lance do motor, azul: se ele já está guardado,
/// ela fica no lugar da seta dele, de cor [corDosGuardados].
Set<Shape> comASetaDoMotor(
  Set<Shape> setas,
  NormalMove? melhor, {
  Color? corDosGuardados,
}) => melhor == null
    ? setas
    : {
        for (final seta in setas)
          if (!(seta is Arrow &&
              seta.color == corDosGuardados &&
              seta.orig == melhor.from &&
              seta.dest == melhor.to))
            seta,
        Arrow(color: corDaSetaDoMotor, orig: melhor.from, dest: melhor.to),
      };

/// O tabuleiro de uma tela num quadrado de [lado], com a barra do motor à
/// esquerda quando ele está ligado: o tabuleiro perde então a largura dela, nos
/// dois lados do quadrado. O tabuleiro fica sempre no mesmo lugar da árvore de
/// widgets: ligar o motor não perde a seleção nem a animação.
class TabuleiroComMotor extends StatelessWidget {
  const TabuleiroComMotor({
    super.key,
    required this.motor,
    required this.lado,
    required this.pretasEmbaixo,
    required this.tabuleiro,
  });

  final ControleDoMotor motor;
  final double lado;
  final bool pretasEmbaixo;

  /// Monta o tabuleiro com o lado e a seta do motor.
  final Widget Function(double lado, NormalMove? melhor) tabuleiro;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: motor.noTabuleiro,
    builder: (context, noTabuleiro, _) {
      final ladoDele = noTabuleiro.mostra ? lado - larguraDaBarraDoMotor : lado;
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (noTabuleiro.mostra) ...[
            _Barra(
              motor: motor,
              altura: ladoDele,
              pretasEmbaixo: pretasEmbaixo,
            ),
            const SizedBox(width: _espacoDaBarra),
          ],
          KeyedSubtree(
            key: const ValueKey('tabuleiro-com-motor'),
            child: tabuleiro(ladoDele, noTabuleiro.melhor),
          ),
        ],
      );
    },
  );
}

class _Barra extends StatelessWidget {
  const _Barra({
    required this.motor,
    required this.altura,
    required this.pretasEmbaixo,
  });

  final ControleDoMotor motor;
  final double altura;
  final bool pretasEmbaixo;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: motor,
    builder: (context, _) {
      final textos = AppLocalizations.of(context);
      return Semantics(
        label: textos.motorAvaliacao(
          motor.avaliacao?.texto ?? _semAvaliacao(textos),
        ),
        child: CustomPaint(
          key: const Key('motor-barra'),
          size: Size(_larguraDaBarra, altura),
          painter: PinturaDaBarra(
            parteBranca: motor.parteBranca,
            pretasEmbaixo: pretasEmbaixo,
          ),
        ),
      );
    },
  );

  String _semAvaliacao(AppLocalizations textos) => motor.falhou
      ? textos.motorNaoRespondeu
      : textoSemCalculo(textos, motor.situacao) ?? textos.motorCalculando;
}

/// O que o painel diz quando não há o que calcular; nulo se há.
String? textoSemCalculo(AppLocalizations textos, SituacaoNoMotor situacao) =>
    switch (situacao) {
      SituacaoNoMotor.analisa => null,
      SituacaoNoMotor.xequeMate => textos.motorXequeMate,
      SituacaoNoMotor.empate => textos.motorEmpate,
      SituacaoNoMotor.naoAceita => textos.motorPosicaoRecusada,
    };

/// A barra: a parte branca do lado das brancas no tabuleiro, com uma marca no
/// meio.
class PinturaDaBarra extends CustomPainter {
  const PinturaDaBarra({
    required this.parteBranca,
    required this.pretasEmbaixo,
  });

  /// De 0 a 1.
  final double parteBranca;
  final bool pretasEmbaixo;

  @override
  void paint(Canvas canvas, Size size) {
    final tudo = Offset.zero & size;
    final altura = size.height * parteBranca;
    canvas
      ..drawRect(tudo, Paint()..color = escuroDoMotor)
      ..drawRect(
        Rect.fromLTWH(
          0,
          pretasEmbaixo ? 0 : size.height - altura,
          size.width,
          altura,
        ),
        Paint()..color = brancoDoMotor,
      )
      ..drawRect(
        Rect.fromCenter(center: tudo.center, width: size.width, height: 1.5),
        Paint()..color = _marcaDoMeio,
      )
      ..drawRect(
        tudo.deflate(0.3),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6
          ..color = contornoDoMotor,
      );
  }

  @override
  bool shouldRepaint(PinturaDaBarra antes) =>
      antes.parteBranca != parteBranca || antes.pretasEmbaixo != pretasEmbaixo;
}
