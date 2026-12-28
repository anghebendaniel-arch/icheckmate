import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/analise_completa.dart';
import '../app/minhas_partidas.dart';
import '../dominio/partida_online.dart';
import '../l10n/app_localizations.dart';
import 'partidas_fluxo.dart';
import 'partidas_textos.dart';

/// A seção "Minhas partidas" de Configurações (C02a): as contas e "Apagar".
class ConfiguracoesDasPartidas extends StatefulWidget {
  const ConfiguracoesDasPartidas({
    super.key,
    required this.partidas,
    required this.analise,
  });

  final MinhasPartidas partidas;
  final AnaliseCompleta analise;

  @override
  State<ConfiguracoesDasPartidas> createState() =>
      _ConfiguracoesDasPartidasState();
}

class _ConfiguracoesDasPartidasState extends State<ConfiguracoesDasPartidas> {
  MinhasPartidas get _partidas => widget.partidas;

  /// Daqui não se abre o resumo: treinar e montar são de Meus treinos.
  Future<void> _abrirContas() async {
    if (!await abrirContasDe(context, _partidas) || !mounted) return;
    final textos = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _partidas.nenhumaNova
                ? textos.nenhumaPartidaNova
                : textos.partidasProntas(_partidas.partidas.length),
          ),
        ),
      );
  }

  Future<void> _apagar() async {
    final textos = AppLocalizations.of(context);
    final apagar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(textos.apagarContasPergunta),
        content: Text(textos.apagarContasTexto),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(textos.cancelar),
          ),
          TextButton(
            key: const Key('apagar-partidas-sim'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(textos.apagar),
          ),
        ],
      ),
    );
    if (!(apagar ?? false)) return;
    // A análise para antes de as partidas saírem; o arquivo dela espera a
    // gravação em curso.
    await Future.wait([widget.analise.apagar(), _partidas.apagar()]);
  }

  String _contas(AppLocalizations textos) {
    final contas = [
      for (final site in SiteDePartidas.values)
        if (_partidas.contas[site] case final nome?)
          textos.noSite(nomeDoSite(textos, site), nome),
    ];
    return switch (contas) {
      [] => textos.nenhumaConta,
      [final uma] => uma,
      [final uma, final outra, ...] => textos.juntos(uma, outra),
    };
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _partidas,
      builder: (context, _) {
        final total = _partidas.total;
        return Column(
          children: [
            ListTile(
              key: const Key('suas-contas'),
              leading: const Icon(Icons.manage_accounts_outlined),
              title: Text(textos.suasContas),
              subtitle: Text(_contas(textos)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => unawaited(_abrirContas()),
            ),
            ListTile(
              key: const Key('apagar-partidas'),
              leading: const Icon(Icons.delete_outline),
              title: Text(textos.apagarContas),
              subtitle: Text(
                total == 0
                    ? textos.nenhumaPartidaNoAparelho
                    : textos.partidasNoAparelho(
                        textos.contagemDePartidas(total),
                      ),
              ),
              enabled: total > 0 || _partidas.contas.isNotEmpty,
              onTap: () => unawaited(_apagar()),
            ),
          ],
        );
      },
    );
  }
}
