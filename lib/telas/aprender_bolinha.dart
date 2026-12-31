import 'dart:math';

import 'package:dartchess/dartchess.dart' show Role, Side;
import 'package:material_ui/material_ui.dart';

import '../dominio/niveis_da_abertura.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'aprender_pecas.dart';
import 'medida_do_texto.dart';
import 'montagem_etiquetas.dart' show IconeDaSugestao;
import 'montagem_textos.dart';
import 'relevo.dart';

const tamanhoDaBolinha = 50.0;
const _anel = 4.0;

/// A bolinha e o anel da escolhida, que tem sempre o lugar dele.
const alturaDoAnel = tamanhoDaBolinha + 2 * _anel;

/// O espaço entre os nomes de duas vizinhas.
const entreBolinhas = 6.0;

const _doNome = TextStyle(
  fontSize: 11,
  height: 1.2,
  letterSpacing: 0,
  fontWeight: FontWeight.w600,
);
const _daParte = TextStyle(
  fontSize: 12.6,
  height: 1.25,
  letterSpacing: 0,
  fontWeight: FontWeight.w600,
);
const _dosLances = TextStyle(fontSize: 11.2, height: 1.25, letterSpacing: 0);
const _doIcone = 14.0;

String _lances(AppLocalizations textos, VarianteDoNivel v) =>
    v.primeiroLance == v.ultimoLance
    ? textos.noLance(v.primeiroLance)
    : textos.nosLances(v.primeiroLance, v.ultimoLance);

/// A largura da palavra mais comprida dos textos de [v].
double larguraMinimaDaBolinha(
  BuildContext context,
  AppLocalizations textos,
  VarianteDoNivel v,
) {
  double largura(String texto, TextStyle estilo) =>
      medirTexto(context, TextSpan(text: texto, style: estilo)).width;
  return [
    for (final palavra in nomeDaVariante(textos, v).split(' '))
      largura(palavra, _doNome),
    largura(textoDaParte(textos, v.chance), _daParte) + _doIcone + 3,
    largura(_lances(textos, v), _dosLances),
  ].reduce(max).ceilToDouble();
}

/// Uma variante no caminho (R14): a peça do adversário que leva a ela, o nome
/// inteiro, em quantas partidas ela aparece e os lances da pessoa.
class BolinhaDaVariante extends StatelessWidget {
  const BolinhaDaVariante(
    this.variante, {
    super.key,
    required this.feita,
    required this.jaSabida,
    required this.aVez,
    required this.escolhida,
    required this.aoTocar,
  });

  final VarianteDoNivel variante;
  final bool feita;

  /// Feita nos níveis de antes.
  final bool jaSabida;

  /// A primeira por fazer.
  final bool aVez;
  final bool escolhida;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final v = variante;
    final nome = nomeDaVariante(textos, v);
    final parte = textoDaParte(textos, v.chance);
    final corDaParte = feita ? corDoFeito(context) : cores.primary;
    return Semantics(
      button: true,
      selected: escolhida,
      label: textos.varianteFalada(
        nome,
        parte,
        v.primeiroLance == v.ultimoLance
            ? textos.noLance(v.primeiroLance)
            : textos.nosLancesPorExtenso(v.primeiroLance, v.ultimoLance),
        feita
            ? 'feita'
            : jaSabida
            ? 'volta'
            : 'porFazer',
        '${v.noLivro}',
      ),
      excludeSemantics: true,
      onTap: aoTocar,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: entreBolinhas / 2),
          child: Column(
            children: [
              _desenho(context),
              const SizedBox(height: 3),
              Text(nome, textAlign: TextAlign.center, style: _doNome),
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.group_outlined, size: _doIcone, color: corDaParte),
                  const SizedBox(width: 3),
                  Text(parte, style: _daParte.copyWith(color: corDaParte)),
                ],
              ),
              Text(
                _lances(textos, v),
                textAlign: TextAlign.center,
                style: _dosLances.copyWith(color: cores.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _desenho(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final daPessoa = variante.cor == CorDoRepertorio.brancas
        ? Side.white
        : Side.black;
    final peca = variante.maisProvavel.pecaQueChegou;
    final escuro = cores.brightness == Brightness.dark;
    return Container(
      width: alturaDoAnel,
      height: alturaDoAnel,
      padding: const EdgeInsets.all(_anel),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: escolhida ? cores.primary.withValues(alpha: 0.25) : null,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: feita
                  ? fundoDoFeito(context)
                  : aVez
                  ? fundoDaVez(context)
                  : fundoPorFazer(context),
              border: Border.all(
                width: 3.5,
                color: feita
                    ? corDoFeito(context)
                    : aVez
                    ? cores.primary
                    : contornoPorFazer(context),
              ),
            ),
            child: PecaPequena(
              peca ?? Role.pawn,
              cor: peca == null ? daPessoa : daPessoa.opposite,
              lado: 33,
            ),
          ),
          if (variante.jaApareceu)
            Positioned(
              left: -3,
              top: -3,
              child: _Marca(
                Icons.arrow_downward,
                fundo: escuro ? cores.surface : Colors.white,
                contorno: cores.primary,
                cor: cores.primary,
              ),
            ),
          if (variante.noLivro)
            Positioned(
              right: -3,
              top: -3,
              child: _Marca(
                IconeDaSugestao.teoria.icone,
                fundo: IconeDaSugestao.teoria.fundo,
                contorno: _contornoDoLivro,
                cor: IconeDaSugestao.teoria.cor,
              ),
            ),
          if (feita)
            Positioned(
              right: -3,
              bottom: -3,
              child: _Marca(
                Icons.check,
                fundo: corDoFeito(context),
                contorno: corDoCartao(context),
                cor: corDoCartao(context),
              ),
            ),
        ],
      ),
    );
  }
}

const _contornoDoLivro = Color(0xFFE9C39F);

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
      border: Border.all(color: _contornoDoLivro),
      borderRadius: const BorderRadius.all(Radius.circular(5)),
    ),
    child: Icon(
      IconeDaSugestao.teoria.icone,
      size: 13,
      color: IconeDaSugestao.teoria.cor,
    ),
  );
}

class _Marca extends StatelessWidget {
  const _Marca(
    this.icone, {
    required this.fundo,
    required this.contorno,
    required this.cor,
  });

  final IconData icone;
  final Color fundo;
  final Color contorno;
  final Color cor;

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: fundo,
      border: Border.all(width: 1.5, color: contorno),
    ),
    child: Icon(icone, size: 13, color: cor),
  );
}
