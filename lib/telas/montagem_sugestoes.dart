import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/repertorio.dart';
import '../dominio/sugestoes_da_montagem.dart';
import '../dominio/variante_do_lance.dart';
import '../l10n/app_localizations.dart';
import 'montagem_controle.dart';
import 'montagem_etiquetas.dart';
import 'montagem_textos.dart';
import 'motor_bloco.dart';

/// Da frase da pergunta e de cada sugestão, com a letra comum.
const _alturaDaPergunta = 28.0;
const _alturaDaLinha = 44.0;

/// À esquerda de tudo; entre a caixa da avaliação e o lance; o "+" e a margem
/// dele.
const _margem = 14.0;
const _entre = 10.0;
const _aDireita = 44.0;

/// Embaixo do tabuleiro: o lance do adversário com o "Mais N" ao lado, e as
/// sugestões. Rola.
class SugestoesDaMontagem extends StatelessWidget {
  const SugestoesDaMontagem({
    super.key,
    required this.controle,
    required this.base,
    required this.comTodas,
    required this.aoVerMais,
  });

  final ControleDaMontagem controle;

  /// Nula: sem o nome das variantes.
  final BaseDeAberturas? base;

  /// O "Mais N" está aberto nesta pergunta.
  final bool comTodas;
  final VoidCallback aoVerMais;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final (:aVista, :reserva, :mais) = controle.sugestoes;
    return ListView(
      key: ValueKey(controle.aqui.chave),
      padding: const EdgeInsets.only(bottom: 4),
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: comAFonte(context, _alturaDaPergunta),
          ),
          child: Padding(
            padding: const EdgeInsets.only(left: _margem, right: 6),
            // Com a letra grande, o "Mais N" desce.
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text.rich(
                  _frase(context, controle),
                  key: const Key('montagem-pergunta'),
                ),
                if (mais.isNotEmpty && !comTodas)
                  TextButton(
                    key: const Key('montagem-mais'),
                    style: TextButton.styleFrom(
                      minimumSize: Size(0, comAFonte(context, 28)),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.standard,
                    ),
                    onPressed: aoVerMais,
                    child: Text(textos.maisSugestoes(mais.length)),
                  ),
              ],
            ),
          ),
        ),
        if (controle.semStockfish)
          Padding(
            padding: const EdgeInsets.fromLTRB(_margem, 0, _margem, 4),
            child: Text.rich(
              _semStockfish(context),
              key: const Key('montagem-sem-stockfish'),
            ),
          ),
        for (final (i, s) in aVista.indexed) ...[
          if (i == reserva) const _LinhaReservada(),
          _Linha(s, controle: controle, base: base),
        ],
        if (reserva == aVista.length) const _LinhaReservada(),
        if (comTodas)
          for (final s in mais) _Linha(s, controle: controle, base: base),
      ],
    );
  }
}

/// A altura da pergunta e das 4 linhas inteiras em [largura] (R09c), com a
/// letra de [context]: é o que o tabuleiro deixa livre.
double alturaDasSugestoes(
  BuildContext context,
  ControleDaMontagem controle, {
  required double largura,
}) {
  final textos = AppLocalizations.of(context);
  Size medir(InlineSpan texto, double maximo) {
    final pintor = TextPainter(
      text: TextSpan(
        style: DefaultTextStyle.of(context).style,
        children: [texto],
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: maximo);
    final tamanho = pintor.size;
    pintor.dispose();
    return tamanho;
  }

  final cabe = largura - _margem - 6;
  final frase = medir(_frase(context, controle), cabe);
  // O botão conta mesmo quando não aparece: os lances reprovados mudam o N, e o
  // tabuleiro não pode dançar.
  final botao = medir(
    TextSpan(
      text: textos.maisSugestoes(maximoDeSugestoes),
      style: Theme.of(context).textTheme.labelLarge,
    ),
    cabe,
  );
  final linha = comAFonte(context, _alturaDaPergunta);
  final pergunta = frase.width + botao.width + 16 <= cabe
      ? linha
      : frase.height + linha;
  final aviso = controle.semStockfish
      ? medir(_semStockfish(context), largura - 2 * _margem).height + 4
      : 0;
  // Um lance pode ter as três etiquetas; se não cabem, uma linha fica maior.
  final etiquetas = IconeDaSugestao.values.fold(
    8.0,
    (soma, tipo) => soma + EtiquetaDaSugestao.largura(context, tipo),
  );
  final daLinha =
      largura - _margem - comAFonte(context, 42) - _entre - _aDireita;
  final quebra = etiquetas <= daLinha
      ? 0
      : comAFonte(context, EtiquetaDaSugestao.altura) + 2;
  return pergunta +
      aviso +
      (linhasDaBase + 1) * comAFonte(context, _alturaDaLinha) +
      quebra +
      4;
}

/// "As brancas jogaram 2. Bf4 (21%). Sua vez.", com o lance em negrito.
TextSpan _frase(BuildContext context, ControleDaMontagem controle) {
  final textos = AppLocalizations.of(context);
  final brancas = controle.comeco.cor == CorDoRepertorio.pretas;
  final lance = controle.lanceDoAdversario;
  final frase = switch (lance) {
    null => textos.suaVezSo,
    (:final numerado, parte: null) =>
      brancas
          ? textos.asBrancasJogaramSo(numerado)
          : textos.asPretasJogaramSo(numerado),
    (:final numerado, :final parte?) =>
      brancas
          ? textos.asBrancasJogaram(numerado, textoDaParte(textos, parte))
          : textos.asPretasJogaram(numerado, textoDaParte(textos, parte)),
  };
  return comNegrito(
    frase,
    lance?.numerado ?? '',
    TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface),
  );
}

TextSpan _semStockfish(BuildContext context) => TextSpan(
  text: AppLocalizations.of(context).semOStockfishAgora,
  style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.error),
);

/// O lugar da 4ª linha, enquanto o melhor lance do Stockfish não se sabe.
class _LinhaReservada extends StatelessWidget {
  const _LinhaReservada();

  @override
  Widget build(BuildContext context) => const _Moldura(
    key: Key('montagem-reserva'),
    caixa: CaixaDaAvaliacao(null),
    child: Align(
      alignment: Alignment.centerLeft,
      child: EtiquetaDaSugestao(IconeDaSugestao.maquina, apagada: true),
    ),
  );
}

/// 44 de altura, com a [caixa] à esquerda e o [botao] à direita.
class _Moldura extends StatelessWidget {
  const _Moldura({
    super.key,
    required this.caixa,
    required this.child,
    this.botao,
  });

  final Widget? caixa;
  final Widget child;
  final Widget? botao;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: comAFonte(context, _alturaDaLinha)),
    child: Padding(
      padding: const EdgeInsets.only(left: _margem),
      child: Row(
        children: [
          if (caixa case final caixa?) ...[
            caixa,
            const SizedBox(width: _entre),
          ],
          Expanded(child: child),
          SizedBox(width: _aDireita, child: botao),
        ],
      ),
    ),
  );
}

class _Linha extends StatelessWidget {
  _Linha(this.sugestao, {required this.controle, required this.base})
    : super(key: Key('sugestao-${sugestao.lance.uci}'));

  final Sugestao sugestao;
  final ControleDaMontagem controle;
  final BaseDeAberturas? base;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final lance = sugestao.lance;
    final numerado = controle.numerado(lance);
    final guardado = controle.estaGuardado(lance);
    final livre = !controle.ocupado && controle.jogado == null;
    final etiquetas = [
      if (sugestao.ehTeoria) IconeDaSugestao.teoria,
      if (sugestao.ehMaisJogado) IconeDaSugestao.maisJogado,
      if (sugestao.ehDaMaquina) IconeDaSugestao.maquina,
    ];
    return _Moldura(
      // Com a falha do motor não há o que esperar: fica sem a caixa.
      caixa: controle.semStockfish
          ? null
          : CaixaDaAvaliacao(controle.avaliacaoDe(lance)),
      botao: IconButton(
        key: Key('guardar-${lance.uci}'),
        visualDensity: VisualDensity.compact,
        tooltip: guardado
            ? textos.lanceJaGuardado(numerado)
            : textos.guardarOLance(numerado),
        color: guardado ? const Color(0xFF15781B) : cores.primary,
        onPressed: livre && (guardado || controle.podeGuardar(lance))
            ? () => controle.escolher(lance)
            : null,
        icon: Icon(guardado ? Icons.check : Icons.add),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                numerado,
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  color: cores.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _variante(lance) ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.25,
                    color: cores.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                textoDaParte(textos, sugestao.parte),
                style: TextStyle(
                  fontSize: 13,
                  height: 1.25,
                  color: cores.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (etiquetas.isNotEmpty) ...[
            const SizedBox(height: 2),
            Wrap(
              spacing: 4,
              runSpacing: 2,
              children: [for (final e in etiquetas) EtiquetaDaSugestao(e)],
            ),
          ],
        ],
      ),
    );
  }

  /// Só quando o lance muda de variante.
  String? _variante(LanceDaMontagem lance) {
    final base = this.base;
    if (base == null) return null;
    final variante = varianteDoLance(base, controle.aqui.chaves, lance.destino);
    return variante == null || variante.segue ? null : variante.nome;
  }
}
