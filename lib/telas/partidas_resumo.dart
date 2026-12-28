import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/minhas_partidas.dart';
import '../dominio/analise_das_partidas.dart';
import '../dominio/busca_de_partidas.dart';
import '../dominio/partida_online.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'partidas_avisos.dart';
import 'partidas_fluxo.dart';
import 'partidas_pecas.dart';
import 'partidas_resumo_aberturas.dart';
import 'partidas_resumo_relogio.dart';
import 'partidas_textos.dart';
import 'saidas_cartao.dart';
import 'saidas_fluxo.dart';

/// O resumo das partidas (C02a): resultado, aberturas, relógio e como a pessoa
/// perdeu.
class ResumoDasPartidas extends StatefulWidget {
  const ResumoDasPartidas({super.key, required this.fluxo});

  final FluxoDasPartidas fluxo;

  @override
  State<ResumoDasPartidas> createState() => _ResumoDasPartidasState();
}

class _ResumoDasPartidasState extends State<ResumoDasPartidas> {
  MinhasPartidas get _partidas => widget.fluxo.partidas;

  @override
  void initState() {
    super.initState();
    unawaited(_partidas.pedirAnalise());
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([_partidas, widget.fluxo.comparacao]),
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text(textos.minhasPartidas),
          actions: [
            IconButton(
              key: const Key('atualizar-partidas'),
              tooltip: textos.atualizarPartidas,
              icon: const Icon(Icons.refresh),
              onPressed: _partidas.buscando || _partidas.contas.isEmpty
                  ? null
                  : () => unawaited(_partidas.atualizar()),
            ),
            IconButton(
              key: const Key('contas-das-partidas'),
              tooltip: textos.suasContas,
              icon: const Icon(Icons.manage_accounts),
              onPressed: () => widget.fluxo.abrirContas(context),
            ),
          ],
        ),
        body: ListView(
          key: const Key('resumo-das-partidas'),
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
          children: [
            switch (_partidas.andamento) {
              null => _periodo(textos),
              final andamento => _atualizando(textos, andamento),
            },
            const SizedBox(height: 8),
            if (!_partidas.buscando)
              AvisosDaBuscaNaTela(
                partidas: _partidas,
                avisos: _partidas.avisos,
              ),
            ...switch (_partidas.analise) {
              null => [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    textos.preparandoOResumo,
                    textAlign: TextAlign.center,
                    style: estiloMiudo(context),
                  ),
                ),
              ],
              final analise => _cartoes(analise),
            },
          ],
        ),
      ),
    );
  }

  List<Widget> _cartoes(AnaliseDasPartidas analise) => [
    _Resultado(analise),
    if (!widget.fluxo.comparacao.falhou)
      CartaoDoRepertorioNasPartidas(
        retrato: widget.fluxo.comparacao.retrato,
        aoVerPosicoes: () => widget.fluxo.abrirSaidas(context),
        aoVerDemoras: () => widget.fluxo.abrirDemoras(context),
        aoVerAberturas: analise.aberturas == null
            ? null
            : () => widget.fluxo.abrirAberturas(context),
      ),
    if (analise.aberturas case final aberturas?)
      CartaoDasAberturas(
        aberturas: aberturas,
        aoVerTodas: () => widget.fluxo.abrirAberturas(context),
      ),
    CartaoDoRelogio(analise.relogio),
    if (analise.comoPerdeu.isNotEmpty) CartaoDasDerrotas(analise.comoPerdeu),
  ];

  /// Vazio só entre "Apagar" e a tela sair.
  Widget _periodo(AppLocalizations textos) {
    final List<PartidaOnline> lista = _partidas.partidas;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        lista.isEmpty
            ? ''
            : periodoDasPartidas(textos, lista, _partidas.agora()),
        key: const Key('periodo-das-partidas'),
        style: estiloMiudo(context),
      ),
    );
  }

  Widget _atualizando(AppLocalizations textos, AndamentoDaBusca andamento) {
    final buscando = textos.buscandoNo(nomeDoSite(textos, andamento.site));
    final detalhe = detalheDoAndamento(textos, andamento);
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              detalhe == null ? buscando : textos.juntos(buscando, detalhe),
              key: const Key('atualizando-partidas'),
              style: estiloMiudo(context),
            ),
          ),
          TextButton(
            key: const Key('cancelar-busca'),
            onPressed: _partidas.cancelar,
            child: Text(textos.cancelar),
          ),
        ],
      ),
    );
  }
}

class _Resultado extends StatelessWidget {
  const _Resultado(this.analise);

  final AnaliseDasPartidas analise;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final placar = analise.geral;
    return CartaoDasPartidas(
      key: const Key('cartao-do-resultado'),
      titulo: textos.partidasResultado,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(
              textoDosPontos(textos, placar.pontos),
              key: const Key('pontos-gerais'),
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w500),
            ),
            Text(textos.dosPontos, style: estiloMiudo(context)),
          ],
        ),
        const SizedBox(height: 8),
        BarraDoPlacar(placar),
        const SizedBox(height: 8),
        Wrap(
          spacing: 14,
          runSpacing: 4,
          children: [
            for (final (texto, cor) in [
              (
                textos.contagemDeVitorias(placar.vitorias),
                corDaVitoria(context),
              ),
              (textos.contagemDeEmpates(placar.empates), corDoEmpate(context)),
              (
                textos.contagemDeDerrotas(placar.derrotas),
                corDaDerrota(context),
              ),
            ])
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  QuadradinhoDaCor(cor),
                  const SizedBox(width: 6),
                  Text(texto, style: estiloMiudo(context)),
                ],
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final cor in CorDoRepertorio.values) ...[
              if (cor != CorDoRepertorio.values.first) const SizedBox(width: 8),
              Expanded(child: _daCor(context, textos, cor)),
            ],
          ],
        ),
      ],
    );
  }

  Widget _daCor(
    BuildContext context,
    AppLocalizations textos,
    CorDoRepertorio cor,
  ) {
    final placar = analise.porCor[cor]!;
    return Container(
      key: Key('pontos-${cor.name}'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: const BorderRadius.all(Radius.circular(10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(nomeDaCor(textos, cor), style: estiloMiudo(context)),
          Text(
            textoDosPontos(textos, placar.pontos),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          Text(
            textos.contagemDePartidas(placar.partidas),
            style: estiloMiudo(context),
          ),
        ],
      ),
    );
  }
}
