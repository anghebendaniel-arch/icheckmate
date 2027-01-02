import 'package:material_ui/material_ui.dart';

import '../dominio/andamento_da_abertura.dart';
import '../dominio/niveis_da_abertura.dart';
import '../dominio/prova.dart';
import '../l10n/app_localizations.dart';
import 'efeito_do_resultado.dart';
import 'medalha.dart';
import 'medida_do_texto.dart';
import 'relevo.dart';
import 'treino_fim.dart' show AvisoDeNaoGuardado, BotoesDeBaixo;

/// A altura da medalha no resultado: ganha agora ou não.
const medalhaQuePassou = 242.0;
const medalhaQueNaoPassou = 160.0;

const _titulo = TextStyle(fontSize: 28, fontWeight: FontWeight.w500);
const _doNome = TextStyle(fontSize: 11.4, height: 1.25, letterSpacing: 0);

/// O resultado de uma prova (R12b). [andamento]: o de antes dela.
class ResultadoDaProva extends StatelessWidget {
  const ResultadoDaProva({
    super.key,
    required this.prova,
    required this.andamento,
    required this.nomeDoRepertorio,
    required this.naoGuardado,
    required this.aoConcluir,
    required this.aoRepetir,
    required this.aoFazerDeNovo,
    this.oLivroAbriu,
  });

  final Prova prova;
  final AndamentoDaAbertura andamento;
  final String nomeDoRepertorio;

  /// Alguma resposta não foi gravada.
  final bool naoGuardado;

  /// Também "Começar o nível Prata": na tela da abertura, a vez já é a dele.
  final VoidCallback aoConcluir;
  final VoidCallback aoRepetir;
  final VoidCallback aoFazerDeNovo;

  /// Depois do quadro das medalhas, se a prova passou (R17).
  final WidgetBuilder? oLivroAbriu;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final depois = prova.passou ? andamento.comMedalha(prova.nivel) : andamento;
    final proxima = prova.passou ? depois.atual : null;
    const concluir = Key('prova-concluir');
    return SafeArea(
      top: false,
      child: Column(
        children: [
          Expanded(
            // Não é preguiçosa: a conta do Livro começa com o cartão dele, mesmo
            // fora da vista.
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (prova.passou)
                    ..._passou(context, textos, depois, proxima)
                  else
                    ..._naoPassou(context, textos),
                  if (naoGuardado) ...[
                    const SizedBox(height: 10),
                    const Center(child: AvisoDeNaoGuardado()),
                  ],
                ],
              ),
            ),
          ),
          BotoesDeBaixo(
            children: [
              if (prova.passou && proxima == null)
                FilledButton(
                  key: concluir,
                  onPressed: aoConcluir,
                  child: Text(textos.concluir),
                )
              else
                TextButton(
                  key: concluir,
                  onPressed: aoConcluir,
                  child: Text(textos.concluir),
                ),
              if (proxima != null)
                FilledButton(
                  key: const Key('prova-comecar'),
                  onPressed: aoConcluir,
                  child: Text(
                    textos.comecarONivel(textos.nomeDoNivel(proxima.name)),
                  ),
                ),
              if (!prova.passou) ...[
                FilledButton.tonal(
                  key: const Key('prova-de-novo'),
                  onPressed: aoFazerDeNovo,
                  child: Text(textos.fazerAProvaDeNovo),
                ),
                FilledButton(
                  key: const Key('prova-repetir'),
                  onPressed: aoRepetir,
                  child: Text(textos.repetirOsNLances(prova.errados.length)),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _medalha(BuildContext context, double altura, {required bool ganha}) =>
      Center(
        child: ScaleTransition(
          scale: Tween<double>(
            begin: 0.8,
            end: 1,
          ).animate(EfeitoDoResultado.entrada(context)),
          child: Medalha(prova.nivel, altura: altura, ganha: ganha),
        ),
      );

  List<Widget> _passou(
    BuildContext context,
    AppLocalizations textos,
    AndamentoDaAbertura depois,
    NivelDaAbertura? proxima,
  ) => [
    _medalha(context, medalhaQuePassou, ganha: true),
    Text(
      textos.parabens,
      key: const Key('prova-titulo'),
      textAlign: TextAlign.center,
      style: _titulo,
    ),
    Text(
      textos.conquistouAMedalha(textos.nomeDoNivel(prova.nivel.name)),
      key: const Key('prova-conquistou'),
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 18),
    ),
    const SizedBox(height: 2),
    Text(
      textos.notaNaProva(prova.certos, prova.total, nomeDoRepertorio),
      key: const Key('prova-nota'),
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 14,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
    const SizedBox(height: 14),
    DecoratedBox(
      decoration: relevoDoCartao(context),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _asMedalhas(context, textos, depois),
            if (proxima != null) ...[
              const Divider(height: 20),
              Text(
                textos.proximaMedalha(textos.nomeDoNivel(proxima.name)),
                key: const Key('prova-proxima'),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              _daProxima(context, textos, depois, proxima),
            ],
          ],
        ),
      ),
    ),
    if (oLivroAbriu case final oLivroAbriu?) ...[
      const SizedBox(height: 12),
      oLivroAbriu(context),
    ],
  ];

  List<Widget> _naoPassou(BuildContext context, AppLocalizations textos) {
    final jaTinha = andamento.temMedalha(prova.nivel);
    return [
      _medalha(context, medalhaQueNaoPassou, ganha: jaTinha),
      const SizedBox(height: 8),
      Text(
        textos.perguntaNDeM(prova.certos, prova.total),
        key: const Key('prova-titulo'),
        textAlign: TextAlign.center,
        style: _titulo,
      ),
      const SizedBox(height: 6),
      Text(
        jaTinha ? textos.medalhaContinuaSua : textos.passaCom(prova.minimo),
        key: const Key('prova-nota'),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 14,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ];
  }

  /// As dos níveis que esta abertura tem, numa fileira ou, com a letra grande, em
  /// duas.
  Widget _asMedalhas(
    BuildContext context,
    AppLocalizations textos,
    AndamentoDaAbertura depois,
  ) {
    final niveis = depois.mapa.niveis;
    String nome(NivelDaAbertura n) => textos.nomeDoNivel(n.name);
    return LayoutBuilder(
      builder: (context, espaco) {
        final cabem = niveis.every(
          (n) =>
              medirTexto(
                context,
                TextSpan(
                  text: nome(n),
                  style: _doNome.copyWith(fontWeight: FontWeight.w600),
                ),
              ).width <=
              espaco.maxWidth / niveis.length - 2,
        );
        final porFileira = cabem ? niveis.length : 3;
        return Wrap(
          runSpacing: 8,
          children: [
            for (final n in niveis)
              SizedBox(
                key: Key('prova-medalha-${n.name}'),
                width: espaco.maxWidth / porFileira,
                child: Column(
                  children: [
                    Medalha(n, altura: 52, ganha: depois.medalhas.contains(n)),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ExcludeSemantics(
                        child: Text(
                          nome(n),
                          style: n == prova.nivel
                              ? _doNome.copyWith(fontWeight: FontWeight.w600)
                              : _doNome,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  /// Quantas variantes, quantos lances novos e até onde vai a próxima; com a
  /// letra grande, um embaixo do outro.
  Widget _daProxima(
    BuildContext context,
    AppLocalizations textos,
    AndamentoDaAbertura depois,
    NivelDaAbertura proxima,
  ) {
    final variantes = depois.mapa.variantes[proxima]!.length;
    final novos = depois.lancesNovos(proxima);
    final cores = Theme.of(context).colorScheme;
    const doNumero = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
    final daLegenda = TextStyle(fontSize: 11.8, color: cores.onSurfaceVariant);
    final quadros = [
      ('$variantes', textos.legendaVariantes(variantes)),
      ('$novos', textos.legendaLancesNovos(novos)),
      (textos.lanceDeNumero(depois.ultimoLance(proxima)), textos.ateOndeVai),
    ];
    const entre = 8.0;
    const dentro = 6.0;
    Widget quadro((String, String) q) => DecoratedBox(
      decoration: relevoDoQuadro(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: dentro, vertical: 8),
        child: Column(
          children: [
            Text(q.$1, textAlign: TextAlign.center, style: doNumero),
            Text(q.$2, textAlign: TextAlign.center, style: daLegenda),
          ],
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, espaco) {
        final cabe = (espaco.maxWidth - 2 * entre) / 3 - 2 * dentro - 2;
        final aoLado = quadros.every(
          (q) =>
              medirTexto(
                    context,
                    TextSpan(text: q.$1, style: doNumero),
                  ).width <=
                  cabe &&
              medirTexto(
                    context,
                    TextSpan(text: q.$2, style: daLegenda),
                  ).width <=
                  cabe,
        );
        return aoLado
            ? Row(
                children: [
                  for (final (i, q) in quadros.indexed) ...[
                    if (i > 0) const SizedBox(width: entre),
                    Expanded(child: quadro(q)),
                  ],
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, q) in quadros.indexed) ...[
                    if (i > 0) const SizedBox(height: entre),
                    quadro(q),
                  ],
                ],
              );
      },
    );
  }
}
