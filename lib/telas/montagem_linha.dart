import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas.dart';
import '../dominio/saida_do_motor.dart';
import '../dominio/sugestoes_da_montagem.dart';
import '../dominio/variante_do_lance.dart';
import '../l10n/app_localizations.dart';
import 'medida_do_texto.dart';
import 'montagem_controle.dart';
import 'montagem_etiquetas.dart';
import 'montagem_textos.dart';
import 'motor_bloco.dart';

/// De uma linha, com a letra comum.
const alturaDaLinha = 44.0;

/// À esquerda de tudo; entre a caixa da avaliação e o lance; o "+" e a margem
/// dele.
const margemDaLinha = 14.0;
const entreACaixaEOLance = 10.0;
const aDireitaDaLinha = 44.0;

/// O ✓ e a linha de um lance guardado.
const corDoGuardado = Color(0xFF15781B);

/// Entre o lance, a variante e a parte.
const _entre = 8.0;

/// Das linhas que não são a do lance guardado, na espera (R09d).
const _opacidadeDasOutras = 0.32;

/// O lugar da 4ª linha, enquanto o melhor lance do Stockfish não se sabe.
class LinhaReservada extends StatelessWidget {
  const LinhaReservada({super.key, this.apagada = false});

  /// Na espera (R09d).
  final bool apagada;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: apagada ? _opacidadeDasOutras : 1,
    child: const _Moldura(
      key: Key('montagem-reserva'),
      caixa: CaixaDaAvaliacao(null),
      child: Align(
        alignment: Alignment.centerLeft,
        child: EtiquetaDaSugestao(IconeDaSugestao.maquina, apagada: true),
      ),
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
    constraints: BoxConstraints(minHeight: comAFonte(context, alturaDaLinha)),
    child: Padding(
      padding: const EdgeInsets.only(left: margemDaLinha),
      child: Row(
        children: [
          if (caixa case final caixa?) ...[
            caixa,
            const SizedBox(width: entreACaixaEOLance),
          ],
          Expanded(child: child),
          SizedBox(width: aDireitaDaLinha, child: botao),
        ],
      ),
    ),
  );
}

/// Como a linha está na espera (R09d).
enum _Marca { nenhuma, guardada, apagada }

/// Uma sugestão: a avaliação, o lance, a variante, a parte nas partidas, as
/// etiquetas e o "+", ou o ✓ se já está guardado.
class LinhaDaSugestao extends StatelessWidget {
  LinhaDaSugestao._(
    this.sugestao, {
    required this.numerado,
    required this.avaliacao,
    required this.semCaixa,
    required this.guardado,
    required this.variante,
    required this.aoTocar,
    required this.deMestres,
    this._marca = _Marca.nenhuma,
  }) : super(key: Key('sugestao-${sugestao.lance.uci}'));

  /// Na pergunta de agora.
  factory LinhaDaSugestao.daPergunta(
    Sugestao sugestao, {
    required ControleDaMontagem controle,
    required BaseDeAberturas? base,
  }) {
    final lance = sugestao.lance;
    final guardado = controle.estaGuardado(lance);
    final livre = controle.perguntando && controle.jogado == null;
    return LinhaDaSugestao._(
      sugestao,
      numerado: controle.numerado(lance),
      avaliacao: controle.avaliacaoDe(lance),
      semCaixa: controle.semStockfish,
      guardado: guardado,
      variante: _variante(base, controle.aqui.chaves, sugestao),
      aoTocar: livre && (guardado || controle.podeGuardar(lance))
          ? () => controle.escolher(lance)
          : null,
      deMestres: controle.deMestres,
    );
  }

  /// Na espera, como estava na tela (R09d).
  factory LinhaDaSugestao.respondida(
    Sugestao sugestao, {
    required PerguntaRespondida respondida,
    required BaseDeAberturas? base,
    required bool deMestres,
  }) {
    final lance = sugestao.lance;
    final ehOGuardado = lance.uci == respondida.guardado.uci;
    return LinhaDaSugestao._(
      sugestao,
      numerado: respondida.numerar(lance),
      avaliacao: respondida.avaliacoes[lance.uci],
      semCaixa: respondida.semStockfish,
      guardado: ehOGuardado || respondida.jaGuardados.contains(lance.uci),
      variante: _variante(base, respondida.aqui.chaves, sugestao),
      aoTocar: null,
      deMestres: deMestres,
      marca: ehOGuardado ? _Marca.guardada : _Marca.apagada,
    );
  }

  final Sugestao sugestao;
  final String numerado;
  final Avaliacao? avaliacao;

  /// Com a falha do motor não há o que esperar.
  final bool semCaixa;
  final bool guardado;
  final String? variante;
  final VoidCallback? aoTocar;

  /// No Livro (R17): a parte é a dos mestres, e só um lance de teoria a tem.
  final bool deMestres;
  final _Marca _marca;

  /// Só quando o lance muda de variante.
  static String? _variante(
    BaseDeAberturas? base,
    List<String> chaves,
    Sugestao s,
  ) {
    if (base == null) return null;
    final variante = varianteDoLance(base, chaves, s.lance.destino);
    return variante == null || variante.segue ? null : variante.nome;
  }

  @override
  Widget build(BuildContext context) => switch (_marca) {
    _Marca.nenhuma => _linha(context),
    _Marca.apagada => Opacity(
      opacity: _opacidadeDasOutras,
      child: _linha(context),
    ),
    _Marca.guardada => Stack(
      children: [
        Positioned.fill(
          left: 6,
          right: 6,
          child: DecoratedBox(
            key: const Key('montagem-marca'),
            decoration: BoxDecoration(
              color: corDoGuardado.withValues(alpha: 0.14),
              borderRadius: const BorderRadius.all(Radius.circular(8)),
            ),
          ),
        ),
        _linha(context),
      ],
    ),
  };

  /// O lance, a variante e a parte. Com a letra enorme, o lance diminui antes de
  /// estourar.
  Widget _lance(BuildContext context, AppLocalizations textos) {
    final cores = Theme.of(context).colorScheme;
    final parte = TextSpan(
      text: deMestres && !sugestao.ehTeoria
          ? ''
          : textoDaParte(textos, sugestao.parte),
      style: TextStyle(
        fontSize: 13,
        height: 1.25,
        fontWeight: deMestres ? FontWeight.w600 : null,
        color: deMestres ? corDeTeoria(context) : cores.onSurfaceVariant,
      ),
    );
    return LayoutBuilder(
      builder: (context, espaco) => Row(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: math.max(
                0,
                espaco.maxWidth -
                    2 * _entre -
                    medirTexto(context, parte).width.ceil(),
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                numerado,
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  color: cores.onSurface,
                ),
              ),
            ),
          ),
          const SizedBox(width: _entre),
          Expanded(
            child: Text(
              variante ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                height: 1.25,
                color: cores.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: _entre),
          Text(parte.text!, style: parte.style),
        ],
      ),
    );
  }

  Widget _linha(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final etiquetas = [
      if (sugestao.ehTeoria) IconeDaSugestao.teoria,
      if (sugestao.ehMaisJogado) IconeDaSugestao.maisJogado,
      if (sugestao.ehDaMaquina) IconeDaSugestao.maquina,
    ];
    return _Moldura(
      caixa: semCaixa ? null : CaixaDaAvaliacao(avaliacao),
      botao: IconButton(
        key: Key('guardar-${sugestao.lance.uci}'),
        visualDensity: VisualDensity.compact,
        tooltip: guardado
            ? textos.lanceJaGuardado(numerado)
            : textos.guardarOLance(numerado),
        color: guardado ? corDoGuardado : cores.primary,
        // O ✓ do lance que acabou de ser guardado não se apaga.
        disabledColor: _marca == _Marca.guardada ? corDoGuardado : null,
        onPressed: aoTocar,
        icon: Icon(guardado ? Icons.check : Icons.add),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _lance(context, textos),
          if (etiquetas.isNotEmpty) ...[
            const SizedBox(height: 2),
            if (deMestres && sugestao.ehTeoria)
              _EtiquetasDoLivro(etiquetas)
            else
              _Etiquetas(etiquetas),
          ],
        ],
      ),
    );
  }
}

const _entreEtiquetas = 4.0;

class _Etiquetas extends StatelessWidget {
  const _Etiquetas(this.etiquetas);

  final List<IconeDaSugestao> etiquetas;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: _entreEtiquetas,
    runSpacing: 2,
    children: [for (final e in etiquetas) EtiquetaDaSugestao(e)],
  );
}

/// No Livro (R17), com "dos mestres" à direita, embaixo da parte; some se não cabe
/// ao lado das etiquetas.
class _EtiquetasDoLivro extends StatelessWidget {
  const _EtiquetasDoLivro(this.etiquetas);

  final List<IconeDaSugestao> etiquetas;

  @override
  Widget build(BuildContext context) {
    final dosMestres = TextSpan(
      text: AppLocalizations.of(context).dosMestres,
      style: TextStyle(
        fontSize: 10.5,
        height: 1.2,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
    final ocupam = etiquetas.fold(
      _entre + medirTexto(context, dosMestres).width.ceil(),
      (soma, e) =>
          soma + EtiquetaDaSugestao.largura(context, e) + _entreEtiquetas,
    );
    return LayoutBuilder(
      builder: (context, espaco) => ocupam > espaco.maxWidth
          ? _Etiquetas(etiquetas)
          : Row(
              children: [
                _Etiquetas(etiquetas),
                const Spacer(),
                Text.rich(dosMestres),
              ],
            ),
    );
  }
}
