import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../dominio/lances_para_rever.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'cartao_de_repertorio.dart';
import 'conferir_selos.dart' show letraPequena;
import 'treino_fim.dart';
import 'treino_item.dart';
import 'treino_para_rever.dart';
import 'treino_posicao.dart';

/// Abre a [lista] por cima e termina quando ela fecha: `true` no "Repetir os
/// N", que com [corrige] é "Corrigir os N lances" (R14c). [data]: "hoje, 14:32"; nula se o treino não foi gravado.
Future<bool> mostrarLancesParaRever(
  BuildContext context,
  ListaParaRever lista, {
  required String? data,
  bool corrige = false,
}) async {
  final repetir = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => TelaDeRever(lista: lista, data: data, corrige: corrige),
    ),
  );
  lista.avaliacoes.parar();
  return repetir ?? false;
}

/// "Lances para rever" (T15, T22): os marcados e os outros, com a posição, as
/// setas e quanto vale o lance da pessoa. Um toque abre a posição. Um lance que
/// saiu do repertório sai da lista; se não sobra nenhum, ela fecha.
class TelaDeRever extends StatefulWidget {
  const TelaDeRever({
    super.key,
    required this.lista,
    required this.data,
    this.corrige = false,
  });

  /// Acaba com esta tela.
  final ListaParaRever lista;
  final String? data;
  final bool corrige;

  @override
  State<TelaDeRever> createState() => _TelaDeReverState();
}

class _TelaDeReverState extends State<TelaDeRever> {
  ListaParaRever get _lista => widget.lista;

  /// Uma posição aberta por vez (dois toques rápidos).
  bool _abrindo = false;

  @override
  void dispose() {
    _lista.dispose();
    super.dispose();
  }

  Future<void> _abrir(LanceParaRever item) async {
    if (_abrindo) return;
    _abrindo = true;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => TelaDaPosicaoParaRever(lista: _lista, inicial: item.id),
      ),
    );
    _abrindo = false;
    if (mounted && _lista.itens.isEmpty) fecharRota(context, false);
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(key: Key('rever-voltar')),
        titleSpacing: 0,
        title: Text(textos.lancesParaRever),
      ),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: _lista,
          builder: (context, _) => Column(
            children: [
              LinhaDoRepertorio(
                repertorio: _lista.repertorio,
                depois: switch (widget.data) {
                  final data? => textos.nomeEData(data),
                  null => '',
                },
              ),
              Expanded(child: _itens(context)),
              if (_lista.itens.isNotEmpty)
                BotoesDeBaixo(
                  children: [
                    FilledButton(
                      key: const Key('rever-repetir'),
                      onPressed: () => fecharRota(context, true),
                      child: Text(
                        repetirOuCorrigir(
                          textos,
                          _lista.itens.length,
                          widget.corrige,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _itens(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final divisoria = Theme.of(context).colorScheme.outlineVariant;
    final itens = _lista.itens;
    final marcados = _lista.marcados;
    final outros = itens.length - marcados;
    return ListView.builder(
      itemCount: itens.length,
      itemBuilder: (context, i) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (i == 0 && marcados > 0)
            _Titulo(textos.tituloDosMarcados(marcados))
          else if (i == marcados && marcados > 0)
            _Titulo(textos.tituloDosOutros(outros))
          else if (i > 0)
            Divider(height: 1, color: divisoria),
          ItemParaRever(
            key: Key('rever-${itens[i].id}'),
            lista: _lista,
            item: itens[i],
            aoTocar: () => unawaited(_abrir(itens[i])),
          ),
        ],
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
    child: Text(
      texto,
      style: letraPequena(context)
          .copyWith(fontWeight: FontWeight.w600, letterSpacing: 0.4),
    ),
  );
}

/// A bolinha e o nome do repertório, embaixo da barra de cima: "Caro-Kann ·
/// 10 treinos". O nome corta com reticências; [depois],
/// não: com a data de outro ano e a letra grande, quebra a linha.
class LinhaDoRepertorio extends StatelessWidget {
  const LinhaDoRepertorio({
    super.key,
    required this.repertorio,
    required this.depois,
  });

  final Repertorio repertorio;
  final String depois;

  @override
  Widget build(BuildContext context) {
    final estilo = TextStyle(
      fontSize: 13.5,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: LayoutBuilder(
        builder: (context, limites) => Row(
          children: [
            BolinhaDaCor(cor: repertorio.cor),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                repertorio.nome,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: estilo,
              ),
            ),
            if (depois.isNotEmpty)
              ConstrainedBox(
                // Um quarto fica para a bolinha e o nome.
                constraints: BoxConstraints(maxWidth: limites.maxWidth * 0.75),
                child: Text(
                  depois,
                  key: const Key('depois-do-nome'),
                  style: estilo,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
