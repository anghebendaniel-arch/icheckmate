import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas_das_partidas.dart';
import '../dominio/analise_das_partidas.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'partidas_fluxo.dart';
import 'partidas_pecas.dart';
import 'partidas_resumo_aberturas.dart';
import 'partidas_textos.dart';

/// "Suas aberturas" (C02a): as de cada cor, da mais jogada à menos.
class TelaDasAberturas extends StatefulWidget {
  const TelaDasAberturas({
    super.key,
    required this.fluxo,
    required this.analise,
  });

  final FluxoDasPartidas fluxo;
  final AnaliseDasPartidas analise;

  @override
  State<TelaDasAberturas> createState() => _TelaDasAberturasState();
}

class _TelaDasAberturasState extends State<TelaDasAberturas> {
  int _partidasDe(CorDoRepertorio cor) => widget.analise.porCor[cor]!.partidas;

  late CorDoRepertorio _cor =
      _partidasDe(CorDoRepertorio.pretas) > _partidasDe(CorDoRepertorio.brancas)
      ? CorDoRepertorio.pretas
      : CorDoRepertorio.brancas;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final placar = widget.analise.porCor[_cor]!;
    final (:aberturas, :emOutras) = switch (widget.analise.aberturas![_cor]!) {
      final a => (aberturas: a.aberturas, emOutras: a.emOutras),
    };
    return Scaffold(
      appBar: AppBar(title: Text(textos.suasAberturas)),
      body: ListView(
        key: Key('aberturas-${_cor.name}'),
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
        children: [
          SegmentedButton<CorDoRepertorio>(
            showSelectedIcon: false,
            segments: [
              for (final cor in CorDoRepertorio.values)
                ButtonSegment(
                  value: cor,
                  enabled: _partidasDe(cor) > 0,
                  label: Text(
                    nomeDaCor(textos, cor),
                    key: Key('ver-${cor.name}'),
                  ),
                ),
            ],
            selected: {_cor},
            onSelectionChanged: (escolha) =>
                setState(() => _cor = escolha.single),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
            child: Text(
              textos.suaMediaDe(
                _cor.name,
                textoDosPontos(textos, placar.pontos),
                textos.contagemDePartidas(placar.partidas),
              ),
              key: const Key('sua-media'),
              style: estiloMiudo(context),
            ),
          ),
          for (final abertura in aberturas)
            _LinhaDaAbertura(
              abertura,
              media: placar.pontos!,
              aoTocar: () =>
                  widget.fluxo.abrirAbertura(context, abertura, placar.pontos!),
            ),
          if (aberturas.isEmpty)
            _nota(textos.semAberturaPropria)
          else if (emOutras > 0)
            _nota(textos.maisEmOutrasAberturas(emOutras)),
        ],
      ),
    );
  }

  Widget _nota(String texto) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
    child: Text(texto, style: estiloMiudo(context)),
  );
}

class _LinhaDaAbertura extends StatelessWidget {
  const _LinhaDaAbertura(
    this.abertura, {
    required this.media,
    required this.aoTocar,
  });

  final AberturaJogada abertura;
  final double media;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final partidas = textos.contagemDePartidas(abertura.placar.partidas);
    // Dos dois sites, as escalas não se juntam.
    final linha = abertura.adversarios.length == 1
        ? textos.contraQuem(
            partidas,
            '${abertura.adversarios.values.single.round()}',
          )
        : partidas;
    return InkWell(
      key: Key('abertura-${abertura.nome}'),
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
        child: Row(
          children: [
            TabuleiroDaAbertura(abertura, lado: 60),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          abertura.nome,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        textoDosPontos(textos, abertura.placar.pontos),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Text(linha, style: estiloMiudo(context)),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: BarraDeParte(
                      parte: abertura.placar.pontos!,
                      altura: 6,
                      marca: media,
                    ),
                  ),
                  Text(
                    vereditoDaPessoa(textos, abertura.veredito),
                    style: estiloMiudo(context),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
