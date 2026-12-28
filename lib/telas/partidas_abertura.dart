import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas_das_partidas.dart';
import '../dominio/partida_online.dart';
import '../l10n/app_localizations.dart';
import 'partidas_fluxo.dart';
import 'partidas_pecas.dart';
import 'partidas_resumo_aberturas.dart';
import 'partidas_teoria.dart';
import 'partidas_textos.dart';
import 'saidas_fluxo.dart';
import 'treino_fim.dart' show BotoesDeBaixo;

/// Uma abertura das partidas (C02a): os pontos, a teoria, as variantes e o botão
/// que treina ou monta o repertório dela.
class TelaDaAbertura extends StatefulWidget {
  const TelaDaAbertura({
    super.key,
    required this.fluxo,
    required this.abertura,
    required this.media,
  });

  final FluxoDasPartidas fluxo;
  final AberturaJogada abertura;

  /// Os pontos da pessoa com a cor da abertura.
  final double media;

  @override
  State<TelaDaAbertura> createState() => _TelaDaAberturaState();
}

class _TelaDaAberturaState extends State<TelaDaAbertura> {
  /// Nulo enquanto as árvores são lidas.
  BotaoDaAbertura? _botao;

  @override
  void initState() {
    super.initState();
    unawaited(_decidir());
  }

  Future<void> _decidir() async {
    final botao = await widget.fluxo.decidir(widget.abertura);
    if (mounted) setState(() => _botao = botao);
  }

  /// Quem volta do estudo ou da montagem encontra o botão refeito.
  Future<void> _tocar(Future<void> Function(BuildContext) abrir) async {
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    await abrir(context);
    unawaited(widget.fluxo.comparacao.refazer());
    if (!mounted) return;
    setState(() => _botao = null);
    await _decidir();
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final abertura = widget.abertura;
    return Scaffold(
      appBar: AppBar(title: Text(abertura.nome)),
      bottomNavigationBar: SafeArea(top: false, child: _embaixo(textos)),
      body: ListView(
        key: const Key('uma-abertura'),
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
        children: [
          Row(
            children: [
              TabuleiroDaAbertura(abertura, lado: 84),
              const SizedBox(width: 14),
              Expanded(child: _cabecalho(textos)),
            ],
          ),
          const SizedBox(height: 14),
          if (abertura.teoria case final teoria?) CartaoDaTeoria(teoria),
          if (abertura.variantes.isNotEmpty) _variantes(textos),
        ],
      ),
    );
  }

  Widget _cabecalho(AppLocalizations textos) {
    final abertura = widget.abertura;
    final contra = {
      for (final MapEntry(key: site, value: rating)
          in abertura.adversarios.entries)
        site: '${rating.round()}',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          textos.juntos(
            nomeDaCor(textos, abertura.cor),
            textos.contagemDePartidas(abertura.placar.partidas),
          ),
          style: estiloMiudo(context),
        ),
        Text(
          textos.quantoDosPontos(
            textoDosPontos(textos, abertura.placar.pontos),
          ),
          key: const Key('pontos-da-abertura'),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
        ),
        Text(
          vereditoComAMedia(
            textos,
            abertura.veredito,
            abertura.cor,
            widget.media,
          ),
          key: const Key('veredito-da-abertura'),
          style: estiloMiudo(context),
        ),
        Text(
          contra.length == 1
              ? textos.contraAdversarios(contra.values.single)
              : textos.contraNosDois(
                  contra[SiteDePartidas.chessCom]!,
                  contra[SiteDePartidas.lichess]!,
                ),
          key: const Key('adversarios-da-abertura'),
          style: estiloMiudo(context),
        ),
      ],
    );
  }

  Widget _variantes(AppLocalizations textos) => CartaoDasPartidas(
    key: const Key('cartao-das-variantes'),
    titulo: textos.partidasVariantes,
    children: [
      for (final variante in widget.abertura.variantes)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(variante.nome, style: const TextStyle(fontSize: 15)),
                    Text(
                      textos.juntos(
                        textos.contagemDePartidas(variante.placar.partidas),
                        vereditoDaPessoa(textos, variante.veredito),
                      ),
                      style: estiloMiudo(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                textoDosPontos(textos, variante.placar.pontos),
                style: const TextStyle(fontSize: 15),
              ),
            ],
          ),
        ),
      if (widget.abertura.emOutrasVariantes case final outras when outras > 0)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            textos.maisEmOutrasVariantes(outras),
            style: estiloMiudo(context),
          ),
        ),
    ],
  );

  Widget _embaixo(AppLocalizations textos) {
    final botao = _botao;
    return ListenableBuilder(
      listenable: widget.fluxo.comparacao,
      builder: (context, _) => BotoesDeBaixo(
        children: [
          if (_foraDoRepertorio case final quantas when quantas > 0)
            OutlinedButton(
              key: const Key('fora-do-repertorio'),
              onPressed: () => unawaited(
                _tocar(
                  (context) => widget.fluxo.abrirSaidas(
                    context,
                    abertura: widget.abertura,
                  ),
                ),
              ),
              child: Text(textos.foraDoRepertorioTantas(quantas)),
            ),
          FilledButton(
            key: const Key('botao-da-abertura'),
            onPressed: switch (botao?.abrir) {
              null => null,
              final abrir => () => unawaited(_tocar(abrir)),
            },
            child: Text(
              botao == null || botao.treina
                  ? textos.treinar
                  : textos.montarComAjuda,
            ),
          ),
        ],
      ),
    );
  }

  int get _foraDoRepertorio {
    final comparacao = widget.fluxo.comparacao;
    return comparacao.falhou
        ? 0
        : comparacao.retrato?.posicoesDe(widget.abertura.enderecos) ?? 0;
  }
}
