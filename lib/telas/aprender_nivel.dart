import 'package:material_ui/material_ui.dart';

import '../dominio/andamento_da_abertura.dart';
import '../dominio/niveis_da_abertura.dart';
import '../l10n/app_localizations.dart';
import 'aprender_caminho.dart';
import 'aprender_pecas.dart';
import 'relevo.dart';

/// Um nível da abertura (R14): "Bronze · até o lance 4", quantas variantes já
/// foram feitas ou o que falta para a medalha (R12b) e o caminho delas.
class CartaoDoNivel extends StatelessWidget {
  const CartaoDoNivel(
    this.nivel, {
    super.key,
    required this.andamento,
    required this.escolhida,
    required this.chaveDaEscolhida,
    required this.aoEscolher,
  });

  final NivelDaAbertura nivel;
  final AndamentoDaAbertura andamento;
  final EscolhaDaAbertura escolhida;
  final GlobalKey chaveDaEscolhida;
  final ValueChanged<EscolhaDaAbertura> aoEscolher;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final variantes = andamento.mapa.variantes[nivel]!;
    final cores = Theme.of(context).colorScheme;
    final (aDireita, cor) = switch (andamento.completo(nivel)) {
      true when andamento.temMedalha(nivel) => (
        textos.nivelConquistado,
        corDoFeito(context),
      ),
      true => (textos.faltaAProva, cores.primary),
      // Também com a medalha, se um lance trocado o reabriu.
      false => (
        textos.variantesFeitas(andamento.feitasEm(nivel), variantes.length),
        null,
      ),
    };
    return DecoratedBox(
      key: Key('nivel-${nivel.name}'),
      decoration: relevoDoCartao(context),
      child: Padding(
        padding: const EdgeInsets.all(9),
        child: Column(
          children: [
            LayoutBuilder(
              builder: (context, espaco) => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text.rich(
                      _comNomeForte(
                        textos.nivelAteOLance(
                          textos.nomeDoNivel(nivel.name),
                          andamento.ultimoLance(nivel),
                        ),
                        textos.nomeDoNivel(nivel.name),
                      ),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // O título fica com o que sobra; só a letra grande chega à metade.
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: espaco.maxWidth / 2),
                    child: Text(
                      aDireita,
                      key: Key('nivel-direita-${nivel.name}'),
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 12.6,
                        fontWeight: cor == null ? null : FontWeight.w600,
                        color: cor ?? cores.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 3),
                ],
              ),
            ),
            const SizedBox(height: 10),
            CaminhoDasVariantes(
              variantes,
              andamento: andamento,
              escolhida: escolhida,
              chaveDaEscolhida: chaveDaEscolhida,
              aoEscolher: aoEscolher,
            ),
          ],
        ),
      ),
    );
  }

  static TextSpan _comNomeForte(String texto, String nome) => TextSpan(
    children: [
      TextSpan(
        text: nome,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      TextSpan(text: texto.substring(nome.length)),
    ],
  );
}

/// Um nível que ainda não chegou: um toque o descobre.
class NivelCoberto extends StatelessWidget {
  const NivelCoberto(
    this.nivel, {
    super.key,
    required this.depoisDe,
    required this.aoTocar,
  });

  final NivelDaAbertura nivel;
  final NivelDaAbertura depoisDe;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cor = Theme.of(context).colorScheme.onSurfaceVariant;
    return CustomPaint(
      foregroundPainter: _Tracejado(contornoCoberto(context)),
      child: Material(
        color: fundoCoberto(context),
        borderRadius: cantosDoCartao,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('nivel-coberto-${nivel.name}'),
          onTap: aoTocar,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: corDoCartao(context),
                      border: Border.all(
                        width: 1.5,
                        color: contornoCoberto(context),
                      ),
                    ),
                    child: ExcludeSemantics(
                      child: Icon(Icons.question_mark, size: 17, color: cor),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          textos.nomeDoNivel(nivel.name),
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          textos.apareceAoGanhar(
                            textos.nomeDoNivel(depoisDe.name),
                          ),
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.25,
                            color: cor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: cor),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tracejado extends CustomPainter {
  const _Tracejado(this.cor);

  final Color cor;

  static const _largura = 1.5;
  static const _traco = 5.0;
  static const _vao = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = _largura;
    final volta = Path()
      ..addRRect(
        cantosDoCartao.toRRect(Offset.zero & size).deflate(_largura / 2),
      );
    for (final parte in volta.computeMetrics()) {
      for (var d = 0.0; d < parte.length; d += _traco + _vao) {
        canvas.drawPath(parte.extractPath(d, d + _traco), pincel);
      }
    }
  }

  @override
  bool shouldRepaint(_Tracejado antigo) => antigo.cor != cor;
}
