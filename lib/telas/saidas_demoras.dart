import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/comparacao_das_partidas.dart';
import '../dominio/grupos_das_saidas.dart';
import '../dominio/posicao_da_saida.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'partidas_fluxo.dart';
import 'partidas_pecas.dart';
import 'saidas_fluxo.dart';
import 'saidas_item.dart';
import 'saidas_textos.dart';

/// "Onde você demorou" (C03): a pessoa jogou o lance do repertório, mas pensou
/// muito mais que o normal dela.
class TelaDasDemoras extends StatefulWidget {
  const TelaDasDemoras({super.key, required this.fluxo, required this.inicial});

  final FluxoDasPartidas fluxo;
  final RetratoDaComparacao inicial;

  @override
  State<TelaDasDemoras> createState() => _TelaDasDemorasState();
}

class _TelaDasDemorasState extends State<TelaDasDemoras>
    with ListaDaComparacao<TelaDasDemoras> {
  @override
  FluxoDasPartidas get fluxo => widget.fluxo;
  @override
  RetratoDaComparacao get inicial => widget.inicial;

  @override
  List<PosicaoDaSaida> get itens => _itens;
  late List<PosicaoDaSaida> _itens = nasArvores(retrato.comparacao.demoras);

  /// Sem mais nenhuma, a lista fecha.
  @override
  void aoTrocar() {
    final novos = nasArvores(retrato.comparacao.demoras);
    if (novos.isEmpty) return fecharRota<void>(context);
    _itens = novos;
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final demoras = [for (final i in _itens) i.posicao as Demorou];
    final umRitmoSo = demoras.map((d) => d.ritmo).toSet().length == 1;
    return Scaffold(
      appBar: AppBar(title: Text(textos.ondeVoceDemorou)),
      body: SafeArea(
        top: false,
        child: ListaDePosicoes(
          key: const Key('demoras'),
          mesa: mesa,
          itens: _itens,
          repertorioDe: (id) => retrato.repertorios[id]!.repertorio,
          aoTocar: (id) => unawaited(abrir(id)),
          antes: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Text(
                umRitmoSo
                    ? textos.demorouMaisQueONormal(
                        segundosInteiros(textos, demoras.first.normal),
                      )
                    : textos.demorouMaisQueONormalDoRitmo,
                key: const Key('o-que-e-demorar'),
                style: estiloMiudo(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
