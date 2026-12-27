import 'package:dartchess/dartchess.dart' show Move;
import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dominio/arvore_em_ensaio.dart';
import '../dominio/base_de_lances.dart';
import '../dominio/comeco_da_montagem.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/diagnostico.dart';
import '../dominio/montagem_do_repertorio.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'cartao_de_repertorio.dart';
import 'meus_treinos_estados.dart';
import 'montagem_partes.dart';
import 'montagem_textos.dart';
import 'treino_fim.dart';

/// O que falta num repertório que já existe (R09c), antes da primeira pergunta.
/// A base de lances é carregada aqui, na 1ª vez.
class TelaDoQueFalta extends StatefulWidget {
  const TelaDoQueFalta({
    super.key,
    required this.comeco,
    required this.faixa,
    required this.carregarBase,
    required this.aoComecar,
  });

  /// De um repertório que já existe.
  final ComecoDaMontagem comeco;
  final FaixaDeRating faixa;
  final Future<BaseDeLances> Function() carregarBase;
  final ValueChanged<BaseDeLances> aoComecar;

  @override
  State<TelaDoQueFalta> createState() => _TelaDoQueFaltaState();
}

class _TelaDoQueFaltaState extends State<TelaDoQueFalta> {
  late final _arvore = widget.comeco.existente!.arvore;
  BaseDeLances? _base;
  MontagemDoRepertorio? _montagem;

  /// Nulo com a [_montagem] pronta: não falta nada.
  OQueFalta? _falta;
  bool _falhou = false;

  @override
  void initState() {
    super.initState();
    widget.carregarBase().then(
      (base) {
        // A conta passa pelo repertório inteiro: só com a tela já desenhada.
        WidgetsBinding.instance
          ..addPostFrameCallback((_) => _contar(base))
          ..ensureVisualUpdate();
      },
      onError: (Object erro, StackTrace pilha) {
        relatarErro(erro, pilha, AcaoDoApp.abrirBaseDeLances);
        if (mounted) setState(() => _falhou = true);
      },
    );
  }

  void _contar(BaseDeLances base) {
    if (!mounted) return;
    final montagem = MontagemDoRepertorio(
      consulta: ConsultaDaBase(base, widget.faixa),
      linha: widget.comeco.lances,
      cor: widget.comeco.cor,
      antes: _arvore,
    );
    final falta = montagem.semPartidas ? null : montagem.oQueFalta(_arvore);
    setState(() {
      _base = base;
      _montagem = montagem;
      _falta = falta;
    });
  }

  void _comecar() {
    if (ModalRoute.of(context)?.isCurrent ?? false) widget.aoComecar(_base!);
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => fecharRota<void>(context)),
        titleSpacing: 0,
        title: Text(textos.montarComAjuda),
      ),
      body: SafeArea(top: false, child: _corpo(textos)),
    );
  }

  Widget _corpo(AppLocalizations textos) {
    if (_falhou) return TextoNoCentro(textos.naoFoiPossivelAbrirABaseDeLances);
    final falta = _falta;
    final comeco = widget.comeco;
    return Column(
      children: [
        Expanded(
          child: ListView(
            key: const Key('o-que-falta'),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            children: [
              CabecalhoDaMontagem(
                comeco,
                textos: [
                  ladoEPartida(
                    textos,
                    comeco,
                    brancas: textos.brancasAPartirDe,
                    pretas: textos.pretasAPartirDe,
                  ),
                  textos.lancesSeusGuardados(
                    _arvore.lances
                        .where((l) => _arvore.ehDaCor(l, comeco.cor))
                        .length,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (falta != null)
                ..._lista(textos, falta)
              else if (_montagem case final montagem?)
                Text(
                  montagem.semPartidas
                      ? textos.poucasPartidasDaqui
                      : textos.nadaFaltaAqui(
                          EtapaDaMontagem.values.last.umaEmCada,
                          adversariosDaFaixa(textos, widget.faixa),
                        ),
                  key: const Key('falta-nada'),
                  style: const TextStyle(fontSize: 15),
                ),
            ],
          ),
        ),
        if (_montagem != null)
          BotoesDeBaixo(
            children: [
              if (falta == null)
                FilledButton(
                  key: const Key('falta-voltar'),
                  onPressed: () => fecharRota<void>(context),
                  child: Text(textos.voltarAPergunta),
                )
              else
                FilledButton(
                  key: const Key('falta-comecar'),
                  onPressed: _comecar,
                  child: Text(
                    textos.comecarNaEtapa(falta.lances, falta.etapa.numero),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  List<Widget> _lista(AppLocalizations textos, OQueFalta falta) {
    final cores = Theme.of(context).colorScheme;
    final pequeno = TextStyle(fontSize: 13.5, color: cores.onSurfaceVariant);
    return [
      Text(
        textos.faltaRespostaSua,
        style: TextStyle(fontSize: 18, color: cores.onSurface),
      ),
      const SizedBox(height: 4),
      Text(
        textos.entreAdversariosNoLichess(
          adversariosDaFaixa(textos, widget.faixa),
        ),
        style: pequeno,
      ),
      const SizedBox(height: 8),
      for (final p in falta.perguntas)
        _Falta(
          p,
          rotulo: _montagem!.rotuloDa(p),
          maior: falta.perguntas.first.chance,
          comeco: widget.comeco,
        ),
      if (falta.outras) ...[
        const SizedBox(height: 6),
        Text(
          switch (falta.seguintes) {
            [] => textos.outrasMenosComuns,
            [final uma] => textos.outrasNaEtapa(uma.numero),
            [final uma, final outra, ...] => textos.outrasNasEtapas(
              uma.numero,
              outra.numero,
            ),
          },
          key: const Key('falta-outras'),
          style: pequeno,
        ),
      ],
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cores.surfaceContainer,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
        ),
        child: Row(
          children: [
            Icon(Icons.lock_outline, size: 20, color: cores.onSurfaceVariant),
            const SizedBox(width: 10),
            Expanded(child: Text(textos.oQueGuardouNaoMuda, style: pequeno)),
          ],
        ),
      ),
    ];
  }
}

/// Uma pergunta: a posição dela, o lance que leva a ela e a chance.
class _Falta extends StatelessWidget {
  _Falta(
    this.pergunta, {
    required this.rotulo,
    required this.maior,
    required this.comeco,
  }) : super(key: Key('falta-${pergunta.chave}'));

  final PosicaoDaMontagem pergunta;

  /// Nulo: a própria posição de partida, sem número.
  final String? rotulo;

  /// A chance da primeira da lista.
  final double maior;
  final ComecoDaMontagem comeco;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            MiniTabuleiro(
              lado: 46,
              cor: comeco.cor,
              fen: pergunta.chave,
              ultimoLance: switch (pergunta.lance) {
                null => null,
                final lance => Move.parse(lance.uci),
              },
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rotulo ?? textos.estaPosicao,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: cores.onSurface,
                    ),
                  ),
                  const SizedBox(height: 5),
                  ExcludeSemantics(
                    child: LinearProgressIndicator(
                      minHeight: 5,
                      value: pergunta.chance / maior,
                      borderRadius: const BorderRadius.all(Radius.circular(3)),
                    ),
                  ),
                ],
              ),
            ),
            if (rotulo != null) ...[
              const SizedBox(width: 12),
              Text(
                textos.tantasEmCem((pergunta.chance * 100).round()),
                style: TextStyle(fontSize: 13, color: cores.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
