import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/repertorio.dart';
import '../dominio/treino.dart';
import '../dominio/treino_feito.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'cartao_de_repertorio.dart';
import 'icone_do_treino.dart';
import 'treino_fim.dart';

/// "Lances para rever" (T15): os errados, com dica e com a resposta vista,
/// nessa ordem. Fecha com `true` no "Repetir os N". Um lance que saiu do
/// repertório no estudo aberto por aqui sai da lista ([arvore] muda); se não
/// sobra nenhum, ela fecha.
class TelaDeRever extends StatefulWidget {
  const TelaDeRever({
    super.key,
    required this.repertorio,
    required this.treino,
    required this.data,
    required this.arvore,
    required this.base,
    required this.abrirNoEstudo,
  });

  final Repertorio repertorio;
  final TreinoFeito treino;

  /// "hoje, 14:32"; nula se o treino não foi gravado.
  final String? data;
  final ValueListenable<ArvoreDoRepertorio> arvore;
  final ValueListenable<BaseDeAberturas?> base;

  /// Termina na volta do estudo, com a [arvore] já relida.
  final Future<void> Function(LinhaDoEstudo) abrirNoEstudo;

  @override
  State<TelaDeRever> createState() => _TelaDeReverState();
}

class _TelaDeReverState extends State<TelaDeRever> {
  /// Um estudo aberto por vez (dois toques rápidos).
  bool _abrindo = false;

  List<RespostaNaLinha> get _itens =>
      widget.treino.paraRever(widget.arvore.value);

  Future<void> _abrir(RespostaNaLinha item) async {
    if (_abrindo) return;
    _abrindo = true;
    try {
      await widget.abrirNoEstudo(item.pergunta);
    } finally {
      _abrindo = false;
    }
    if (mounted && _itens.isEmpty) fecharRota(context, false);
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(key: Key('rever-voltar')),
        titleSpacing: 0,
        title: Text(textos.lancesParaRever),
      ),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: Listenable.merge([widget.arvore, widget.base]),
          builder: (context, _) {
            final itens = _itens;
            return Column(
              children: [
                LinhaDoRepertorio(
                  repertorio: widget.repertorio,
                  depois: switch (widget.data) {
                    final data? => textos.nomeEData(data),
                    null => '',
                  },
                ),
                Expanded(
                  child: ListView.separated(
                    itemCount: itens.length,
                    separatorBuilder: (_, _) =>
                        Divider(height: 1, color: cores.outlineVariant),
                    itemBuilder: (context, i) => _Item(
                      key: Key('rever-${itens[i].resposta.lance.id}'),
                      item: itens[i],
                      nome: _nome(itens[i]),
                      aoTocar: () => _abrir(itens[i]),
                    ),
                  ),
                ),
                if (itens.isNotEmpty)
                  BotoesDeBaixo(
                    children: [
                      FilledButton(
                        key: const Key('rever-repetir'),
                        onPressed: () => fecharRota(context, true),
                        child: Text(textos.repetirOsLances(itens.length)),
                      ),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// A ramificação; sem ela, a família; sem nome (ou sem a base), nada.
  String? _nome(RespostaNaLinha item) {
    final abertura = widget.base.value?.daLinha(posicoesDasChaves(item.chaves));
    if (abertura == null) return null;
    final ramificacao = abertura.ramificacao;
    return ramificacao.isEmpty ? abertura.familia : ramificacao;
  }
}

/// A bolinha e o nome do repertório, embaixo da barra de cima: "Caro-Kann ·
/// 10 treinos". O nome corta com reticências; [depois], não.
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
      child: Row(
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
            Text(depois, key: const Key('depois-do-nome'), style: estilo),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    super.key,
    required this.item,
    required this.nome,
    required this.aoTocar,
  });

  final RespostaNaLinha item;
  final String? nome;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final (icone, comoFoi) = switch (item.resposta.resultado) {
      ResultadoDoLance.errado || ResultadoDoLance.certo => (
        IconeDoTreino.errado,
        textos.voceJogou(item.jogadoNoLugar ?? ''),
      ),
      ResultadoDoLance.comDica => (IconeDoTreino.dica, textos.comDica),
      ResultadoDoLance.resposta => (
        IconeDoTreino.resposta,
        textos.viuAResposta,
      ),
    };
    return InkWell(
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Row(
          children: [
            icone.comLado(32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: item.numerado,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (nome case final nome?)
                          TextSpan(
                            text: '  $nome',
                            style: const TextStyle(fontSize: 14.5),
                          ),
                      ],
                    ),
                    style: TextStyle(color: cores.onSurface),
                  ),
                  Text(
                    comoFoi,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: cores.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: cores.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
