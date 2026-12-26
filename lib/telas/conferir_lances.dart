import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/conferencias.dart';
import '../app/motor_de_analise.dart';
import '../app/preferencias.dart';
import '../app/relatar_erro.dart';
import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/diagnostico.dart';
import '../dominio/lances_a_conferir.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'conferir_ajuda.dart';
import 'conferir_controle.dart';
import 'conferir_lance.dart';
import 'conferir_lista.dart';
import 'conferir_quadro.dart';
import 'meus_treinos_estados.dart';
import 'treino_fim.dart';
import 'treino_lista.dart';

/// "Conferir lances" (E06): o Stockfish compara cada lance da pessoa com o
/// melhor da posição, e a tela lista os que perdem vantagem. Não começa nada
/// sozinha. O andamento é do [ControleDaConferencia].
class TelaDeConferirLances extends StatefulWidget {
  const TelaDeConferirLances({
    super.key,
    required this.repertorio,
    required this.motor,
    required this.preferencias,
    required this.conferencias,
    required this.agora,
    required this.lerArvore,
    required this.carregarAberturas,
    required this.abrirEstudo,
  });

  final Repertorio repertorio;
  final MotorDeAnalise motor;
  final Preferencias preferencias;
  final Conferencias conferencias;
  final DateTime Function() agora;
  final Future<ArvoreDoRepertorio> Function() lerArvore;
  final Future<BaseDeAberturas> Function() carregarAberturas;

  /// Termina na volta.
  final Future<void> Function(LinhaDoEstudo) abrirEstudo;

  @override
  State<TelaDeConferirLances> createState() => _TelaDeConferirLancesState();
}

class _TelaDeConferirLancesState extends State<TelaDeConferirLances> {
  late final ControleDaConferencia _controle = ControleDaConferencia(
    repertorio: widget.repertorio,
    motor: widget.motor,
    preferencias: widget.preferencias,
    conferencias: widget.conferencias,
    lerArvore: widget.lerArvore,
    agora: widget.agora,
  );
  final _base = ValueNotifier<BaseDeAberturas?>(null);

  /// A tela de um lance está aberta (dois toques rápidos).
  bool _lanceAberto = false;

  @override
  void initState() {
    super.initState();
    unawaited(_controle.abrir());
    widget.carregarAberturas().then(
      (base) {
        if (mounted) _base.value = base;
      },
      onError: (Object erro, StackTrace pilha) {
        // Sem a base, os itens ficam sem a abertura.
        relatarErro(erro, pilha, AcaoDoApp.carregarAberturas);
      },
    );
  }

  @override
  void dispose() {
    _controle.dispose();
    _base.dispose();
    super.dispose();
  }

  Future<void> _abrirLance(ChaveDoLance lance) async {
    if (_lanceAberto) return;
    _lanceAberto = true;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TelaDoLanceQuePerde(
          controle: _controle,
          inicial: lance,
          base: _base,
          abrirNoEstudo: _abrirNoEstudo,
        ),
      ),
    );
    _lanceAberto = false;
  }

  /// A conferência para antes de o estudo abrir e, se estava rodando, continua
  /// na volta, com a árvore de agora.
  Future<void> _abrirNoEstudo(LinhaDoEstudo linha) async {
    _controle.pausar(PausaDaConferencia.estudo);
    await widget.abrirEstudo(linha);
    await _controle.relerArvore();
    _controle.despausar(PausaDaConferencia.estudo);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    // A seta, o botão e o gesto de voltar passam por aqui quando a volta é
    // certa: um gesto cancelado no meio não chega.
    onPopInvokedWithResult: (saiu, _) {
      if (saiu) _controle.sair();
    },
    child: Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => fecharRota<void>(context)),
        titleSpacing: 0,
        title: Text(AppLocalizations.of(context).conferirLances),
        actions: const [BotaoDeAjudaDaConferencia(), SizedBox(width: 4)],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            LinhaDoRepertorio(repertorio: widget.repertorio, depois: ''),
            Expanded(
              child: ListenableBuilder(
                listenable: Listenable.merge([_controle, _base]),
                builder: (context, _) => _corpo(AppLocalizations.of(context)),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _corpo(AppLocalizations textos) {
    if (_controle.semArvore) {
      return TextoNoCentro(textos.naoFoiPossivelAbrirORepertorio);
    }
    final retrato = _controle.retrato;
    if (retrato == null) return const SizedBox.shrink();
    if (retrato.total == 0) {
      return TextoNoCentro(textos.nenhumLanceSeuParaConferir);
    }
    final parada = !_controle.ligada && !_controle.falhou;
    if (parada && retrato.conferidos == 0) return _antesDeComecar(textos);
    final agora = widget.agora();
    final terminouEm = _controle.terminouEm;
    final nadaAMostrar = retrato.perdem.isEmpty && retrato.mantidos.isEmpty;
    final tudoCerto = nadaAMostrar && !_controle.ligada && terminouEm != null;
    return Column(
      children: [
        if (!tudoCerto || retrato.faltam.isNotEmpty)
          QuadroDaConferencia(controle: _controle, agora: agora),
        Expanded(
          child: tudoCerto
              ? NenhumLancePerde(
                  conferidos: retrato.conferidos,
                  terminouEm: terminouEm,
                  agora: agora,
                )
              : ListaDosQuePerdem(
                  retrato: retrato,
                  arvore: _controle.arvore!,
                  base: _base.value,
                  aoAbrir: (lance) => unawaited(_abrirLance(lance)),
                  aoDesfazer: _controle.desfazerManter,
                ),
        ),
      ],
    );
  }

  Widget _antesDeComecar(AppLocalizations textos) => Column(
    children: [
      Expanded(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              QuadroDeComecar(controle: _controle),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  textos.conferirOQueNaoEntra,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      BotoesDeBaixo(
        children: [
          FilledButton(
            key: const Key('conferir-comecar'),
            onPressed: _controle.comecar,
            child: Text(textos.conferirComecar),
          ),
        ],
      ),
    ],
  );
}
