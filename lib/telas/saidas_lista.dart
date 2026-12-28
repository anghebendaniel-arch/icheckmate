import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/comparacao_das_partidas.dart';
import '../dominio/aberturas_das_partidas.dart';
import '../dominio/grupos_das_saidas.dart';
import '../dominio/posicao_da_saida.dart';
import '../dominio/saidas_do_repertorio.dart';
import '../l10n/app_localizations.dart';
import 'partidas_fluxo.dart';
import 'partidas_pecas.dart';
import 'saidas_fluxo.dart';
import 'saidas_item.dart';

const _voce = QuemSaiu.voce;
const _adversario = QuemSaiu.adversario;

/// "Fora do repertório" (C03): onde a pessoa saiu e onde o adversário saiu, do
/// que mais se repete ao que menos.
class TelaDasSaidas extends StatefulWidget {
  const TelaDasSaidas({
    super.key,
    required this.fluxo,
    required this.inicial,
    this.abertura,
  });

  final FluxoDasPartidas fluxo;
  final RetratoDaComparacao inicial;

  /// Só as partidas dela; nula, todas.
  final AberturaJogada? abertura;

  @override
  State<TelaDasSaidas> createState() => _TelaDasSaidasState();
}

class _TelaDasSaidasState extends State<TelaDasSaidas>
    with ListaDaComparacao<TelaDasSaidas> {
  @override
  FluxoDasPartidas get fluxo => widget.fluxo;
  @override
  RetratoDaComparacao get inicial => widget.inicial;

  late Map<QuemSaiu, AbaDasSaidas> _abas;
  late QuemSaiu _aba;

  /// As abas em que "Mostrar as de uma partida só" já foi tocado.
  final Set<QuemSaiu> _todas = {};

  @override
  List<PosicaoDaSaida> get itens => _itens;
  List<PosicaoDaSaida> _itens = const [];

  @override
  void initState() {
    super.initState();
    _separar();
    _aba = _abas[_voce]!.vazia && !_abas[_adversario]!.vazia
        ? _adversario
        : _voce;
    _mostrar();
  }

  void _separar() => _abas = {
    for (final quem in [_voce, _adversario])
      quem: retrato.aba(quem, enderecos: widget.abertura?.enderecos),
  };

  /// O Stockfish passa a avaliar só o que está à mostra.
  void _mostrar() {
    _itens = nasArvores(_abas[_aba]!.aMostra(todas: _todas.contains(_aba)));
    mesa.avaliacoes.pedir([for (final i in _itens) ?i.paraAvaliar]);
  }

  @override
  void aoTrocar() {
    _separar();
    _mostrar();
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final aba = _abas[_aba]!;
    return Scaffold(
      appBar: AppBar(title: Text(textos.foraDoRepertorio)),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
              child: SegmentedButton<QuemSaiu>(
                showSelectedIcon: false,
                segments: [
                  for (final MapEntry(key: quem, value: aba) in _abas.entries)
                    ButtonSegment(
                      value: quem,
                      label: Text(
                        quem == _voce
                            ? textos.voceSaiuTantas(aba.numero)
                            : textos.adversarioSaiuTantas(aba.numero),
                        key: Key('ver-${quem.name}'),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
                selected: {_aba},
                onSelectionChanged: (escolha) => setState(() {
                  _aba = escolha.single;
                  _mostrar();
                }),
              ),
            ),
            if (widget.abertura case final abertura?)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: Text(
                  textos.soAsPartidasDe(abertura.nome),
                  key: const Key('so-as-partidas-de'),
                  style: estiloMiudo(context),
                ),
              ),
            Expanded(
              child: aba.vazia
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: Text(
                        _aba == _voce
                            ? textos.voceNaoSaiu
                            : textos.nenhumAdversarioSaiu,
                        key: const Key('aba-vazia'),
                        style: estiloMiudo(context),
                      ),
                    )
                  : ListaDePosicoes(
                      key: Key('saidas-${_aba.name}'),
                      mesa: mesa,
                      itens: _itens,
                      repertorioDe: (id) => retrato.repertorios[id]!.repertorio,
                      aoTocar: (id) => unawaited(abrir(id)),
                      depois: _todas.contains(_aba) || aba.escondidas == 0
                          ? null
                          : _asDeUmaSo(textos, aba.escondidas),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _asDeUmaSo(AppLocalizations textos, int quantas) => Padding(
    padding: const EdgeInsets.all(16),
    child: Center(
      child: OutlinedButton(
        key: const Key('mostrar-de-uma-so'),
        onPressed: () => setState(() {
          _todas.add(_aba);
          _mostrar();
        }),
        child: Text(
          textos.mostrarAsDeUmaSo(quantas),
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}
