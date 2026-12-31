import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../dominio/andamento_da_abertura.dart';
import '../dominio/niveis_da_abertura.dart';
import '../l10n/app_localizations.dart';
import 'aprender_bolinha.dart';
import 'aprender_pecas.dart';
import 'medalha.dart';
import 'medida_do_texto.dart';

const _porFileira = 4;

/// Dos dois lados do caminho, sem texto nenhum: por ali passa a curva.
const _calha = 14.0;
const _raio = 12.0;
const _entreFileiras = 14.0;

const _alturaDaMedalha = 80.0;

/// O que a fileira da medalha ganha em cima: a fita sobe mais que uma bolinha.
const _daFita = 26.0;

/// O centro do disco da medalha fica na altura do centro das bolinhas.
const _acimaDaMedalha =
    _daFita + alturaDoAnel / 2 - _alturaDaMedalha * Medalha.centro;

const _daProva = TextStyle(
  fontSize: 11.4,
  height: 1.2,
  letterSpacing: 0,
  fontWeight: FontWeight.w600,
);

/// As variantes de um nível em serpentina (R14): a 1ª fileira da esquerda para a
/// direita, a 2ª ao contrário, até a medalha do nível, que é a prova (R12b).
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
  final EscolhaDaAbertura escolhida;
  final GlobalKey chaveDaEscolhida;
  final ValueChanged<EscolhaDaAbertura> aoEscolher;

  NivelDaAbertura get _nivel => variantes.first.nivel;

  /// Quantas cabem numa fileira sem partir nenhuma palavra.
  int _quantasCabem(BuildContext context, double largura) {
    final textos = AppLocalizations.of(context);
    var maior = tamanhoDaBolinha;
    for (final v in variantes) {
      maior = max(maior, larguraMinimaDaBolinha(context, textos, v));
    }
    for (final palavra in textos.provaFeita.split(' ')) {
      final texto = TextSpan(text: palavra, style: _daProva);
      maior = max(maior, medirTexto(context, texto).width);
    }
    return min(_porFileira, max(1, largura ~/ (maior + entreBolinhas)));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, espaco) {
      final largura = espaco.maxWidth - 2 * _calha;
      final porFileira = _quantasCabem(context, largura);
      final daCelula = largura / porFileira;
      // As variantes e a prova.
      final quantos = variantes.length + 1;
      final fileiras = (quantos / porFileira).ceil();
      bool feito(int i) => i == variantes.length
          ? andamento.temMedalha(_nivel)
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
    // Sozinha na última fileira, a medalha fica no meio.
    final soAMedalha = primeiro == variantes.length;
    double centro(int i) => soAMedalha
        ? _calha + daCelula * porFileira / 2
        : _calha + daCelula * ((aoContrario ? porFileira - 1 - i : i) + 0.5);
    bool cheia(int i) => feito(i) && feito(i + 1);
    final vazios = SizedBox(width: daCelula * (porFileira - itens));
    final celulas = [
      for (var i = primeiro; i < primeiro + itens; i++)
        SizedBox(
          width: daCelula,
          child: i == variantes.length
              ? _prova(context)
              : Padding(
                  padding: EdgeInsets.only(top: ultima ? _daFita : 0),
                  child: _bolinha(context, i),
                ),
        ),
    ];
    return CustomPaint(
      painter: _Linhas(
        altura: (ultima ? _daFita : 0) + alturaDoAnel / 2,
        centros: [for (var i = 0; i < itens; i++) centro(i)],
        cheias: [
          for (var i = primeiro; i < primeiro + itens - 1; i++) cheia(i),
        ],
        aoContrario: aoContrario,
        chega: primeiro == 0 ? null : cheia(primeiro - 1),
        sai: ultima ? null : cheia(primeiro + itens - 1),
        cor: linhaPorFazer(context),
        corDoFeito: Theme.of(context).colorScheme.primary,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          _calha,
          0,
          _calha,
          ultima ? 4 : _entreFileiras,
        ),
        child: soAMedalha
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
    final ehEscolhida = switch (escolhida) {
      VarianteEscolhida(:final variante) =>
        v.nivel == variante.nivel && v.nome == variante.nome,
      ProvaEscolhida() => false,
    };
    final bolinha = BolinhaDaVariante(
      v,
      key: Key('variante-${v.nivel.name}-$i'),
      feita: andamento.feita(v),
      jaSabida: v.jaSabida(andamento.treinados),
      aVez: switch (andamento.aVez) {
        VarianteEscolhida(:final variante) => identical(v, variante),
        ProvaEscolhida() || null => false,
      },
      escolhida: ehEscolhida,
      aoTocar: () => aoEscolher(VarianteEscolhida(v)),
    );
    return ehEscolhida
        ? KeyedSubtree(key: chaveDaEscolhida, child: bolinha)
        : bolinha;
  }

  Widget _prova(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final ganha = andamento.temMedalha(_nivel);
    final ehEscolhida =
        escolhida is ProvaEscolhida && escolhida.nivel == _nivel;
    void tocar() => aoEscolher(ProvaEscolhida(_nivel));
    final prova = Semantics(
      button: true,
      selected: ehEscolhida,
      child: GestureDetector(
        key: Key('prova-${_nivel.name}'),
        behavior: HitTestBehavior.opaque,
        onTap: tocar,
        child: Column(
          children: [
            const SizedBox(height: _acimaDaMedalha),
            Medalha(
              _nivel,
              altura: _alturaDaMedalha,
              ganha: ganha,
              escolhida: ehEscolhida,
            ),
            Text(
              ganha ? textos.provaFeita : textos.provaCurta,
              textAlign: TextAlign.center,
              style: _daProva.copyWith(
                color: ganha ? corDoFeito(context) : null,
              ),
            ),
          ],
        ),
      ),
    );
    return MergeSemantics(
      child: ehEscolhida
          ? KeyedSubtree(key: chaveDaEscolhida, child: prova)
          : prova,
    );
  }
}

/// As linhas de uma fileira, com a curva que chega da de cima e a que sai para a
/// de baixo, junto às bordas do cartão. A de cada fileira se encontra com a
/// vizinha na divisa das duas, sem medir altura nenhuma.
class _Linhas extends CustomPainter {
  const _Linhas({
    required this.altura,
    required this.centros,
    required this.cheias,
    required this.aoContrario,
    required this.chega,
    required this.sai,
    required this.cor,
    required this.corDoFeito,
  });

  /// A dos centros, contada do alto da fileira.
  final double altura;

  /// Na ordem do caminho.
  final List<double> centros;

  /// Entre cada centro e o seguinte.
  final List<bool> cheias;
  final bool aoContrario;

  /// Feita ou não; nulos na 1ª e na última fileira.
  final bool? chega;
  final bool? sai;
  final Color cor;
  final Color corDoFeito;

  static const _largura = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final y = altura;
    Paint pincel(bool cheia) => Paint()
      ..color = cheia ? corDoFeito : cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = _largura;
    // A borda por onde o caminho entra na fileira e a por onde ele sai.
    const esquerda = _largura / 2;
    final direita = size.width - esquerda;
    void curva(bool cheia, {required bool naDireita, required bool desce}) {
      final borda = naDireita ? direita : esquerda;
      final dentro = naDireita ? borda - _raio : borda + _raio;
      final centro = desce ? centros.last : centros.first;
      final caminho = Path()
        ..moveTo(centro, y)
        ..lineTo(dentro, y)
        ..quadraticBezierTo(borda, y, borda, desce ? y + _raio : y - _raio)
        ..lineTo(borda, desce ? size.height : 0);
      canvas.drawPath(caminho, pincel(cheia));
    }

    if (chega case final chega?) {
      curva(chega, naDireita: aoContrario, desce: false);
    }
    for (final (i, cheia) in cheias.indexed) {
      canvas.drawLine(
        Offset(centros[i], y),
        Offset(centros[i + 1], y),
        pincel(cheia),
      );
    }
    if (sai case final sai?) curva(sai, naDireita: !aoContrario, desce: true);
  }

  @override
  bool shouldRepaint(_Linhas antigo) => true;
}
