import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../dominio/consulta_da_base.dart';
import '../dominio/regua_da_perda.dart';
import '../l10n/app_localizations.dart';
import 'conferir_selos.dart';
import 'medida_do_texto.dart';
import 'montagem_etiquetas.dart';
import 'motor_bloco.dart';
import 'treino_controle.dart';
import 'treino_selos.dart';

const _alturaDoBotao = 36.0;
const _ladosDoBotao = 12.0;
const _iconeDoBotao = 18.0;
const _entre = 8.0;
const _entreLinhas = 4.0;

/// Embaixo da mensagem do lance errado (T22): a avaliação de depois dele e, se
/// também é bom, "Rever no fim"; se não, quanto perde. Enquanto calcula, só a
/// caixa "…", já com a altura de tudo. Sem avaliação, nada.
class LinhaDoAviso extends StatelessWidget {
  const LinhaDoAviso({
    super.key,
    required this.controle,
    required this.avaliado,
  });

  final ControleDoTreino controle;
  final LanceDaMontagem avaliado;

  @override
  Widget build(BuildContext context) {
    final lance = (origem: avaliado.origem, uci: avaliado.uci);
    return ValueListenableBuilder(
      valueListenable: controle.avaliacoes.de(lance),
      builder: (context, r, _) {
        if (r != null && r.avaliacao == null) return const SizedBox.shrink();
        return LayoutBuilder(
          builder: (context, limites) => Container(
            key: const Key('treino-avaliacao'),
            width: limites.maxWidth,
            constraints: BoxConstraints(
              minHeight: alturaDaLinhaDoAviso(context, limites.maxWidth),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: _entre,
              runSpacing: _entreLinhas,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: _alturaDoBotao),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: _entre,
                      runSpacing: _entreLinhas,
                      children: [
                        CaixaDaAvaliacao(r?.avaliacao),
                        if (r != null) SeloDoLance(lance, r),
                      ],
                    ),
                  ),
                ),
                if (ehBom(lance, r)) _ReverNoFim(controle),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Quanto a linha ocupa em [largura]: com "Também é bom" e o botão, ou com o
/// selo da perda, mais comprido (R09d).
double alturaDaLinhaDoAviso(BuildContext context, double largura) {
  final textos = AppLocalizations.of(context);
  final caixa = Size(comAFonte(context, 42), comAFonte(context, 20));
  Size medirSelo(String texto) {
    final tamanho = medirTexto(
      context,
      TextSpan(text: texto, style: letraDoSelo),
      largura: largura - respiroDoSelo.horizontal,
    );
    return Size(
      tamanho.width + respiroDoSelo.horizontal,
      tamanho.height + respiroDoSelo.vertical,
    );
  }

  // A caixa e o selo, lado a lado ou um embaixo do outro.
  double daCaixaCom(Size selo) => math.max(
    _alturaDoBotao,
    caixa.width + _entre + selo.width <= largura
        ? math.max(caixa.height, selo.height)
        : caixa.height + _entreLinhas + selo.height,
  );
  final daPerda = [
    for (final gravidade in Gravidade.values)
      daCaixaCom(
        medirSelo(
          textos.gravidadeEPerda(
            nomeDaGravidade(textos, gravidade),
            textos.antesEDepois(_avaliacaoComprida, _avaliacaoComprida),
          ),
        ),
      ),
  ].reduce(math.max);
  final selo = medirSelo(textos.tambemEBom);
  final doBotao = medirTexto(
    context,
    TextSpan(
      text: textos.reverNoFim,
      style: Theme.of(context).textTheme.labelLarge,
    ),
  );
  final botao = Size(
    doBotao.width + _iconeDoBotao + _entre + 2 * _ladosDoBotao,
    math.max(_alturaDoBotao, doBotao.height),
  );
  final juntos = caixa.width + _entre + selo.width;
  final altura = daCaixaCom(selo);
  final doBom = juntos + _entre + botao.width <= largura
      ? math.max(altura, botao.height)
      : altura + _entreLinhas + botao.height;
  return math.max(doBom, daPerda);
}

const _avaliacaoComprida = '−10.0';

/// "Rever no fim", de contorno; depois do toque, "Marcado", cheio.
class _ReverNoFim extends StatelessWidget {
  const _ReverNoFim(this.controle);

  final ControleDoTreino controle;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    const chave = Key('treino-marcar');
    final aoTocar = controle.revendo ? null : controle.marcarOuDesmarcar;
    const tamanho = Size(0, _alturaDoBotao);
    const lados = EdgeInsets.symmetric(horizontal: _ladosDoBotao);
    const alvo = MaterialTapTargetSize.shrinkWrap;
    return controle.marcado
        ? FilledButton.icon(
            key: chave,
            onPressed: aoTocar,
            style: FilledButton.styleFrom(
              minimumSize: tamanho,
              padding: lados,
              tapTargetSize: alvo,
            ),
            icon: const Icon(Icons.bookmark, size: _iconeDoBotao),
            label: Text(textos.marcado),
          )
        : OutlinedButton.icon(
            key: chave,
            onPressed: aoTocar,
            style: OutlinedButton.styleFrom(
              minimumSize: tamanho,
              padding: lados,
              tapTargetSize: alvo,
            ),
            icon: const Icon(Icons.bookmark_border, size: _iconeDoBotao),
            label: Text(textos.reverNoFim),
          );
  }
}
