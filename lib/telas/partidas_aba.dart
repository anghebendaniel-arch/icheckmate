import 'package:material_ui/material_ui.dart';

import '../app/minhas_partidas.dart';
import '../l10n/app_localizations.dart';
import 'partidas_contas.dart';
import 'partidas_fluxo.dart';
import 'partidas_resumo.dart';
import 'titulo_da_barra.dart';

/// A aba Análise (C02a, C02d): sem partidas guardadas, as contas; com partidas, o
/// resumo. As contas viram o resumo quando a busca dá certo em todos os sites
/// pedidos ou quando a pessoa sai da aba e volta.
class AbaDaAnalise extends StatefulWidget {
  const AbaDaAnalise({super.key, required this.fluxo, required this.escolhida});

  final FluxoDasPartidas fluxo;

  /// A aba está na tela.
  final bool escolhida;

  @override
  State<AbaDaAnalise> createState() => _AbaDaAnaliseState();
}

class _AbaDaAnaliseState extends State<AbaDaAnalise> {
  MinhasPartidas get _partidas => widget.fluxo.partidas;

  /// Nulo enquanto o arquivo é lido.
  bool? _noResumo;
  late int _apagadas;

  @override
  void initState() {
    super.initState();
    _apagadas = _partidas.vezesApagadas;
    _partidas.addListener(_aoMudar);
    if (widget.escolhida) _aoEntrar();
  }

  @override
  void didUpdateWidget(AbaDaAnalise antiga) {
    super.didUpdateWidget(antiga);
    if (widget.escolhida == antiga.escolhida) return;
    if (widget.escolhida) {
      _aoEntrar();
    } else {
      widget.fluxo.comparacao.parar();
      _partidas.esquecerTentadas();
    }
  }

  @override
  void dispose() {
    _partidas.removeListener(_aoMudar);
    if (widget.escolhida) widget.fluxo.comparacao.parar();
    super.dispose();
  }

  void _aoEntrar() {
    // Com uma busca em curso, fica como estava: o andamento está ali.
    if (_noResumo == null || !_partidas.buscando) _escolher();
    if (_noResumo ?? false) widget.fluxo.preparar();
    widget.fluxo.comparacao.comecar();
  }

  void _escolher() {
    if (_partidas.carregado) _noResumo = _partidas.partidas.isNotEmpty;
  }

  void _aoMudar() {
    if (_partidas.vezesApagadas != _apagadas) {
      setState(() {
        _apagadas = _partidas.vezesApagadas;
        _noResumo = false;
      });
    } else if (_noResumo == null) {
      setState(_escolher);
    }
  }

  @override
  Widget build(BuildContext context) {
    final titulo = AppLocalizations.of(context).tituloDeAnalisar;
    return switch (_noResumo) {
      null => Scaffold(appBar: AppBar(title: TituloDaAba(titulo))),
      true => ResumoDasPartidas(fluxo: widget.fluxo),
      false => TelaDasContas(
        key: ValueKey(_apagadas), // outra depois de apagar: os campos, vazios
        titulo: titulo,
        partidas: _partidas,
        aoTerminar: () => setState(() => _noResumo = true),
      ),
    };
  }
}
