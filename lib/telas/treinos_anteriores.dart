import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dominio/diagnostico.dart';
import '../dominio/repertorio.dart';
import '../dominio/tipo_de_treino.dart';
import '../dominio/treino_antigo.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'meus_treinos_estados.dart';
import 'treino_anel.dart';
import 'treino_datas.dart';
import 'treino_lista.dart';

/// "Treinos anteriores" (T18): os treinos de um repertório, do mais novo ao
/// mais antigo, sem as repetições. Um toque abre o fim daquele treino.
class TelaDeTreinosAnteriores extends StatefulWidget {
  const TelaDeTreinosAnteriores({
    super.key,
    required this.repertorio,
    required this.agora,
    required this.ler,
    required this.abrir,
  });

  final Repertorio repertorio;
  final DateTime Function() agora;
  final Future<List<TreinoGuardado>> Function() ler;

  /// Termina na volta.
  final Future<void> Function(TreinoGuardado) abrir;

  @override
  State<TelaDeTreinosAnteriores> createState() =>
      _TelaDeTreinosAnterioresState();
}

class _TelaDeTreinosAnterioresState extends State<TelaDeTreinosAnteriores> {
  /// Nula até a leitura chegar.
  List<TreinoGuardado>? _treinos;
  bool _falhou = false;

  /// Um treino aberto por vez (dois toques rápidos).
  bool _abrindo = false;

  @override
  void initState() {
    super.initState();
    unawaited(_ler());
  }

  Future<void> _ler() async {
    try {
      final treinos = await widget.ler();
      if (mounted) setState(() => _treinos = treinos);
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirTreinos);
      // Ao reler, fica a lista que já estava na tela.
      if (mounted && _treinos == null) setState(() => _falhou = true);
    }
  }

  Future<void> _abrir(TreinoGuardado treino) async {
    if (_abrindo) return;
    _abrindo = true;
    try {
      await widget.abrir(treino);
    } finally {
      _abrindo = false;
    }
    // O ramo mais fraco, no fim do treino antigo, é um treino novo (T19).
    if (mounted) await _ler();
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          key: const Key('treinos-voltar'),
          onPressed: () => fecharRota<void>(context),
        ),
        titleSpacing: 0,
        title: Text(textos.treinosAnteriores),
      ),
      body: _falhou
          ? TextoNoCentro(textos.naoFoiPossivelAbrirOsTreinos)
          : switch (_treinos) {
              null => const SizedBox.shrink(),
              final treinos => SafeArea(
                top: false,
                child: _lista(context, treinos),
              ),
            },
    );
  }

  Widget _lista(BuildContext context, List<TreinoGuardado> treinos) {
    final textos = AppLocalizations.of(context);
    return Column(
      children: [
        LinhaDoRepertorio(
          repertorio: widget.repertorio,
          depois: textos.nomeETreinos(textos.contagemDeTreinos(treinos.length)),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: treinos.length,
            separatorBuilder: (context, _) => Divider(
              height: 1,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            itemBuilder: (context, i) => _Linha(
              key: Key('treino-antigo-${treinos[i].id}'),
              treino: treinos[i],
              agora: widget.agora(),
              aoTocar: () => unawaited(_abrir(treinos[i])),
            ),
          ),
        ),
      ],
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({
    super.key,
    required this.treino,
    required this.agora,
    required this.aoTocar,
  });

  final TreinoGuardado treino;
  final DateTime agora;
  final VoidCallback aoTocar;

  String _tipo(AppLocalizations textos) => switch (treino.tipo) {
    TipoDeTreino.aRever => textos.treinarARever,
    TipoDeTreino.revisaoDoDia => textos.revisaoDoDia,
    TipoDeTreino.novos => textos.treinarNovos,
    TipoDeTreino.ramoMaisFraco => textos.ramoDoTreino(treino.desde ?? ''),
    TipoDeTreino.repertorioInteiro ||
    TipoDeTreino.daquiParaAFrente ||
    TipoDeTreino.repeticao => switch (treino.desdeNoRotulo) {
      final lance? => textos.desdeOLance(lance),
      null => textos.repertorioInteiro,
    },
  };

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final secundario = TextStyle(fontSize: 12.5, color: cores.onSurfaceVariant);
    final numeros = treino.numeros;
    return InkWell(
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: Row(
          children: [
            AnelDoTreino(
              porcentagem: numeros.porcentagem,
              lado: 46,
              traco: 5,
              fonte: 12,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dataDoTreino(textos, treino.primeiraRespostaEm, agora),
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: cores.onSurface,
                    ),
                  ),
                  Text(_tipo(textos), style: secundario),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  textos.contagemDeLances(numeros.respondidos),
                  style: secundario,
                ),
                Text(textos.contagemARever(numeros.aRever), style: secundario),
              ],
            ),
            Icon(Icons.chevron_right, color: cores.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
