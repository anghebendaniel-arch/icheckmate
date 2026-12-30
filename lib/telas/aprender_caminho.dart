import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../dominio/niveis_da_abertura.dart';
import '../l10n/app_localizations.dart';
import 'aprender_bolinha.dart';
import 'aprender_pecas.dart';

const _porFileira = 4;

/// Dos dois lados do caminho, sem texto nenhum: por ali passa a curva.
const _calha = 14.0;
const _raio = 12.0;
const _entreFileiras = 14.0;

/// As variantes de um nível em serpentina (R14): a 1ª fileira da esquerda para a
/// direita, a 2ª ao contrário, até o círculo com a peça do nível.
class CaminhoDasVariantes extends StatelessWidget {
  const CaminhoDasVariantes(
    this.variantes, {
    super.key,
    required this.andamento,
    required this.escolhida,
    required this.chaveDaEscolhida,
    required this.aoEscolher,
  });

  final List<VarianteDoNivel> variantes;
  final AndamentoDaAbertura andamento;
  final VarianteDoNivel escolhida;
  final GlobalKey chaveDaEscolhida;
  final ValueChanged<VarianteDoNivel> aoEscolher;

  /// Quantas cabem numa fileira sem partir nenhuma palavra.
  int _quantasCabem(BuildContext context, double largura) {
    final textos = AppLocalizations.of(context);
    var maior = tamanhoDaBolinha;
    for (final v in variantes) {
      maior = max(maior, larguraMinimaDaBolinha(context, textos, v));
    }
    return min(_porFileira, max(1, largura ~/ (maior + entreBolinhas)));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, espaco) {
      final largura = espaco.maxWidth - 2 * _calha;
      final porFileira = _quantasCabem(context, largura);
      final daCelula = largura / porFileira;
      final nivel = variantes.first.nivel;
      // As variantes e o círculo do nível.
      final quantos = variantes.length + 1;
      final fileiras = (quantos / porFileira).ceil();
      bool feito(int i) => i == variantes.length
          ? andamento.completo(nivel)
          : andamento.feita(variantes[i]);
      return Column(
        children: [
          for (var f = 0; f < fileiras; f++)
            _fileira(
              context,
              primeiro: f * porFileira,
              // Da esquerda para a direita, os lugares da fileira.
              itens: min(porFileira, quantos - f * porFileira),
              aoContrario: f.isOdd,
              porFileira: porFileira,
              daCelula: daCelula,
              ultima: f == fileiras - 1,
              feito: feito,
            ),
        ],
      );
    },
  );

  Widget _fileira(
    BuildContext context, {
    required int primeiro,
    required int itens,
    required bool aoContrario,
    required int porFileira,
    required double daCelula,
    required bool ultima,
    required bool Function(int) feito,
  }) {
    // Sozinho na última fileira, o círculo do nível fica no meio.
    final soOCirculo = primeiro == variantes.length;
    double centro(int i) => soOCirculo
        ? _calha + daCelula * porFileira / 2
        : _calha + daCelula * ((aoContrario ? porFileira - 1 - i : i) + 0.5);
    bool verde(int i) => feito(i) && feito(i + 1);
    final vazios = SizedBox(width: daCelula * (porFileira - itens));
    final celulas = [
      for (var i = primeiro; i < primeiro + itens; i++)
        SizedBox(
          width: daCelula,
          child: i == variantes.length
              ? _circulo(context)
              : _bolinha(context, i),
        ),
    ];
    return CustomPaint(
      painter: _Linhas(
        centros: [for (var i = 0; i < itens; i++) centro(i)],
        verdes: [
          for (var i = primeiro; i < primeiro + itens - 1; i++) verde(i),
        ],
        aoContrario: aoContrario,
        chega: primeiro == 0 ? null : verde(primeiro - 1),
        sai: ultima ? null : verde(primeiro + itens - 1),
        cor: linhaPorFazer(context),
        corDoFeito: corDoFeito(context),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          _calha,
          0,
          _calha,
          ultima ? 4 : _entreFileiras,
        ),
        child: soOCirculo
            ? Center(child: celulas.single)
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: aoContrario
                    ? [vazios, ...celulas.reversed]
                    : [...celulas, vazios],
              ),
      ),
    );
  }

  Widget _bolinha(BuildContext context, int i) {
    final v = variantes[i];
    final ehEscolhida = v.nivel == escolhida.nivel && v.nome == escolhida.nome;
    final bolinha = BolinhaDaVariante(
      v,
      key: Key('variante-${v.nivel.name}-$i'),
      feita: andamento.feita(v),
      jaSabida: v.jaSabida(andamento.treinados),
      aVez: identical(v, andamento.porFazer),
      escolhida: ehEscolhida,
      aoTocar: () => aoEscolher(v),
    );
    return ehEscolhida
        ? KeyedSubtree(key: chaveDaEscolhida, child: bolinha)
        : bolinha;
  }

  Widget _circulo(BuildContext context) {
    final nivel = variantes.first.nivel;
    return ExcludeSemantics(
      child: SizedBox(
        height: alturaDoAnel,
        child: Center(
          child: CirculoDoNivel(
            pecaDoNivel(nivel),
            completo: andamento.completo(nivel),
            lado: 48,
          ),
        ),
      ),
    );
  }
}

/// As linhas de uma fileira, com a curva que chega da de cima e a que sai para a
/// de baixo, junto às bordas do cartão. A de cada fileira se encontra com a
/// vizinha na divisa das duas, sem medir altura nenhuma.
class _Linhas extends CustomPainter {
  const _Linhas({
    required this.centros,
    required this.verdes,
    required this.aoContrario,
    required this.chega,
    required this.sai,
    required this.cor,
    required this.corDoFeito,
  });

  /// Na ordem do caminho.
  final List<double> centros;

  /// Entre cada centro e o seguinte.
  final List<bool> verdes;
  final bool aoContrario;

  /// Verde ou não; nulos na 1ª e na última fileira.
  final bool? chega;
  final bool? sai;
  final Color cor;
  final Color corDoFeito;

  static const _largura = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    const y = alturaDoAnel / 2;
    Paint pincel(bool verde) => Paint()
      ..color = verde ? corDoFeito : cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = _largura;
    // A borda por onde o caminho entra na fileira e a por onde ele sai.
    const esquerda = _largura / 2;
    final direita = size.width - esquerda;
    void curva(bool verde, {required bool naDireita, required bool desce}) {
      final borda = naDireita ? direita : esquerda;
      final dentro = naDireita ? borda - _raio : borda + _raio;
      final centro = desce ? centros.last : centros.first;
      final caminho = Path()
        ..moveTo(centro, y)
        ..lineTo(dentro, y)
        ..quadraticBezierTo(borda, y, borda, desce ? y + _raio : y - _raio)
        ..lineTo(borda, desce ? size.height : 0);
      canvas.drawPath(caminho, pincel(verde));
    }

    if (chega case final chega?) {
      curva(chega, naDireita: aoContrario, desce: false);
    }
    for (final (i, verde) in verdes.indexed) {
      canvas.drawLine(
        Offset(centros[i], y),
        Offset(centros[i + 1], y),
        pincel(verde),
      );
    }
    if (sai case final sai?) curva(sai, naDireita: !aoContrario, desce: true);
  }

  @override
  bool shouldRepaint(_Linhas antigo) => true;
}
