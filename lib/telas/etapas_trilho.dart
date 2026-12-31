import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../dominio/etapas_da_sessao.dart';
import '../l10n/app_localizations.dart';
import 'etapas_pecas.dart';
import 'medida_do_texto.dart';
import 'relevo.dart';

const _contorno = 1.6;
const _icone = 15.0;

/// Entre o ícone e o nome de uma etapa.
const _entre = 4.0;
const _daAtual = EdgeInsets.fromLTRB(8, 5, 11, 5);

/// O traço entre duas etapas: o menor comprimento e o que fica dos lados dele.
const _menorTraco = 6.0;
const _ladoDoTraco = 3.0;

const _letra = TextStyle(fontSize: 12, height: 1.4);
const _peso = (
  feita: FontWeight.w600,
  atual: FontWeight.w700,
  aSeguir: FontWeight.w400,
);

EdgeInsets _fora({required bool justo}) =>
    EdgeInsets.fromLTRB(8, 1, 8, justo ? 4 : 9);

const _dentro = EdgeInsets.symmetric(
  horizontal: 6 + _contorno,
  vertical: 5 + _contorno,
);

/// Quanto o trilho ocupa, com o que fica em volta dele. [justo]: falta altura na
/// tela, e a margem de baixo é a menor.
double alturaDoTrilho(BuildContext context, {bool justo = false}) =>
    _fora(justo: justo).vertical + _dentro.vertical + _conteudo(context);

double _conteudo(BuildContext context) =>
    _daAtual.vertical +
    math.max(
      _icone,
      medirTexto(context, const TextSpan(text: 'T', style: _letra)).height,
    );

/// Em que etapa a sessão de uma variante está (R14c): as feitas, a de agora e as
/// que faltam, num cartão. Se os nomes não cabem, só a de agora tem o dela.
class TrilhoDasEtapas extends StatelessWidget {
  const TrilhoDasEtapas(
    this.etapas, {
    super.key,
    required this.atual,
    this.justo = false,
  });

  final List<EtapaDaSessao> etapas;
  final EtapaDaSessao atual;
  final bool justo;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final claro = Theme.of(context).brightness == Brightness.light;
    final agora = etapas.indexOf(atual);
    return Semantics(
      container: true,
      label: textos.etapaFalada(
        agora + 1,
        etapas.length,
        nomeDaEtapa(textos, atual),
      ),
      excludeSemantics: true,
      child: Padding(
        padding: _fora(justo: justo),
        child: DecoratedBox(
          key: const Key('trilho'),
          decoration: BoxDecoration(
            color: corDoCartao(context),
            border: Border.all(
              color: claro ? const Color(0xFFB9A7E0) : const Color(0xFF7A68A6),
              width: _contorno,
            ),
            borderRadius: const BorderRadius.all(Radius.circular(9)),
            boxShadow: sombrasDoCartao(Theme.of(context).brightness),
          ),
          child: Padding(
            padding: _dentro,
            child: SizedBox(
              height: _conteudo(context),
              child: LayoutBuilder(
                builder: (context, espaco) {
                  final comNomes = _cabe(
                    context,
                    textos,
                    espaco.maxWidth,
                    etapas,
                  );
                  final encolhe =
                      !comNomes &&
                      !_cabe(context, textos, espaco.maxWidth, [atual]);
                  return Row(
                    children: [
                      for (final (i, etapa) in etapas.indexed) ...[
                        if (i > 0) _traco(context, feito: i <= agora),
                        if (i == agora)
                          _daVez(context, etapa, encolhe: encolhe)
                        else
                          _outra(
                            context,
                            etapa,
                            feita: i < agora,
                            comNome: comNomes,
                          ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Se os nomes das [comNome] cabem, com o ícone de todas.
  bool _cabe(
    BuildContext context,
    AppLocalizations textos,
    double largura,
    List<EtapaDaSessao> comNome,
  ) {
    final agora = etapas.indexOf(atual);
    var soma =
        _daAtual.horizontal +
        (etapas.length - 1) * (_menorTraco + 2 * _ladoDoTraco);
    for (final (i, etapa) in etapas.indexed) {
      soma += _icone;
      if (!comNome.contains(etapa)) continue;
      final peso = i < agora
          ? _peso.feita
          : i == agora
          ? _peso.atual
          : _peso.aSeguir;
      final nome = TextSpan(
        text: nomeDaEtapa(textos, etapa),
        style: _letra.copyWith(fontWeight: peso),
      );
      soma += _entre + medirTexto(context, nome).width.ceil();
    }
    return soma <= largura;
  }

  Widget _traco(BuildContext context, {required bool feito}) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: _ladoDoTraco),
      child: SizedBox(
        height: 2,
        child: ColoredBox(
          color: feito
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).brightness == Brightness.light
              ? const Color(0xFFDAD2E4)
              : const Color(0xFF5B5070),
        ),
      ),
    ),
  );

  /// [encolhe]: com a letra enorme, o nome dela diminui antes de estourar.
  Widget _daVez(
    BuildContext context,
    EtapaDaSessao etapa, {
    required bool encolhe,
  }) {
    final cores = Theme.of(context).colorScheme;
    final caixa = DecoratedBox(
      key: Key('etapa-${etapa.name}'),
      decoration: BoxDecoration(
        color: cores.primary,
        borderRadius: const BorderRadius.all(Radius.circular(6)),
      ),
      child: Padding(
        padding: _daAtual,
        child: _iconeENome(
          context,
          etapa,
          iconeDaEtapa(etapa),
          cores.onPrimary,
          _peso.atual,
        ),
      ),
    );
    return encolhe
        ? Flexible(
            flex: 1000,
            child: FittedBox(fit: BoxFit.scaleDown, child: caixa),
          )
        : caixa;
  }

  Widget _outra(
    BuildContext context,
    EtapaDaSessao etapa, {
    required bool feita,
    required bool comNome,
  }) {
    final claro = Theme.of(context).brightness == Brightness.light;
    final cor = feita
        ? claro
              ? const Color(0xFF1B5E20)
              : const Color(0xFFA5D6A7)
        : claro
        ? const Color(0xFF49454F)
        : const Color(0xFFCAC4D0);
    final icone = feita ? Icons.check_circle : iconeDaEtapa(etapa);
    return KeyedSubtree(
      key: Key('etapa-${etapa.name}'),
      child: comNome
          ? _iconeENome(
              context,
              etapa,
              icone,
              cor,
              feita ? _peso.feita : _peso.aSeguir,
            )
          : Icon(icone, size: _icone, color: cor),
    );
  }

  Widget _iconeENome(
    BuildContext context,
    EtapaDaSessao etapa,
    IconData icone,
    Color cor,
    FontWeight peso,
  ) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icone, size: _icone, color: cor),
      const SizedBox(width: _entre),
      Text(
        nomeDaEtapa(AppLocalizations.of(context), etapa),
        maxLines: 1,
        style: _letra.copyWith(color: cor, fontWeight: peso),
      ),
    ],
  );
}
