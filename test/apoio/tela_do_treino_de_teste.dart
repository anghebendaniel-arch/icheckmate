// Monta a TelaDoTreino por cima de outra tela, com a sessão pronta (sem
// sorteio) e o relógio do teste: aqui não se usa pumpAndSettle entre um lance
// e outro, porque as esperas do treino são o que se confere.
import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/etapas_da_sessao.dart';
import 'package:icheckmate/dominio/linha_do_estudo.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/rodada_do_treino.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/dominio/treino.dart';
import 'package:icheckmate/dominio/velocidade_do_treino.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/efeito_do_resultado.dart';
import 'package:icheckmate/telas/treino.dart';
import 'package:icheckmate/telas/treino_para_rever.dart';
import 'package:material_ui/material_ui.dart';

import 'app_de_teste.dart';
import 'motor_falso.dart';
import 'ritmo_do_resultado.dart';
import 'treinos_falsos.dart';

Finder chave(String chave) => find.byKey(Key(chave));

class TreinoDeTeste {
  TreinoDeTeste(this.tester, this.arvore);

  final WidgetTester tester;

  /// A que a tela relê; pode mudar no meio do teste.
  ArvoreDoRepertorio arvore;

  /// Em 2x (T03b): 600 ms de pausa. As outras, nos testes da velocidade.
  final preferencias = Preferencias.emMemoria()
    ..velocidade = VelocidadeDoTreino.duasVezes;
  MotorFalso motor = MotorFalso();
  final treinos = TreinosFalsos();
  final estudosAbertos = <LinhaDoEstudo>[];
  Object? erroAoReler;

  /// O que acontece no estudo aberto pela lista, até a volta.
  FutureOr<void> Function()? noEstudo;

  /// Quantas gravações e o que acontece em cada uma, antes de ela terminar.
  int gravacoes = 0;
  FutureOr<void> Function()? aoGuardar;

  /// "Montar daqui com ajuda": as linhas; sem [comMontagem], não há o botão.
  bool comMontagem = true;
  final montagens = <List<LanceDaMontagem>>[];
  FutureOr<void> Function()? naMontagem;

  late final AcoesParaRever acoes = AcoesParaRever(
    abrirEstudo: (linha) async {
      estudosAbertos.add(linha);
      await noEstudo?.call();
    },
    guardar: (lance) async {
      gravacoes++;
      await aoGuardar?.call();
      arvore = arvore.comLances([lance]);
      return arvore.lanceGuardado(lance.origem, lance.uci)!.id;
    },
    desfazer: (id) async {
      if (arvore.lancePorId(id) == null) throw StateError('já saiu');
      arvore = ArvoreDoRepertorio(arvore.posicoes, [
        for (final l in arvore.lances)
          if (l.id != id) l,
      ]);
    },
    montar: !comMontagem
        ? null
        : (context, arvore, lances) async {
            montagens.add(lances);
            await naMontagem?.call();
          },
  );

  /// [lances]: o tamanho do 1º treino; o dos seguintes vem das
  /// [preferencias].
  /// O [resultado] espera a mesma pausa das respostas e aparece pronto.
  Future<void> abrir({
    RitmoDoResultado resultado = const RitmoDoResultado(
      parada: Duration(milliseconds: 600),
      movimento: Duration.zero,
    ),
    CorDoRepertorio cor = CorDoRepertorio.pretas,
    LinhaDoEstudo comeco = LinhaDoEstudo.inicial,
    Size tamanho = const Size(411, 850),
    double fonte = 1,
    String? familia,
    bool escuro = false,
    int? lances,
    TipoDeTreino? tipo,
    String? rotulo,
    TreinoDeAprender? deAprender,
    BaseDeAberturas? base,
  }) async {
    final aberturas = base ?? baseDeTeste;
    resultadoNoRitmo(resultado);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = tamanho;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          fontFamily: familia,
          brightness: escuro ? Brightness.dark : Brightness.light,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(fonte)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TelaDoTreino(
                    repertorio: Repertorio(
                      id: 1,
                      nome: 'Caro-Kann',
                      descricao: '',
                      cor: cor,
                      criadoEm: DateTime(2026),
                      atualizadoEm: DateTime(2026),
                    ),
                    rodada: RodadaDoTreino(
                      SessaoDeTreino(
                        arvore,
                        cor,
                        comeco: comeco,
                        tamanho: lances,
                      ),
                      tipo:
                          tipo ??
                          (comeco.naInicial
                              ? TipoDeTreino.repertorioInteiro
                              : TipoDeTreino.daquiParaAFrente),
                      rotulo: rotulo,
                    ),
                    deAprender: deAprender,
                    treinos: treinos.daTela,
                    preferencias: preferencias,
                    motor: motor,
                    carregarAberturas: () async => aberturas,
                    lerArvore: () async => switch (erroAoReler) {
                      final erro? => throw erro,
                      null => arvore,
                    },
                    acoes: acoes,
                  ),
                ),
              ),
              child: const Text('estudo'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('estudo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> passar(int milissegundos) async {
    await tester.pump(Duration(milliseconds: milissegundos));
    await tester.pump();
  }

  Chessboard get tabuleiro =>
      tester.widget<Chessboard>(chave('treino-tabuleiro'));
  PlayerSide get quemMove => tabuleiro.controller.game.playerSide;
  String get pecas => tabuleiro.controller.fen.split(' ').first;

  Offset casa(String casa) {
    final r = tester.getRect(chave('treino-tabuleiro'));
    final lado = r.width / 8;
    final coluna = 7 - (casa.codeUnitAt(0) - 97); // pretas embaixo
    final deCima = int.parse(casa[1]) - 1;
    return Offset(
      r.left + (coluna + 0.5) * lado,
      r.top + (deCima + 0.5) * lado,
    );
  }

  /// A peça do lance errado ainda está na casa, com o ✗ (T22).
  bool get pecaFora => tabuleiro.annotations.values.any((a) => a.symbol == '✗');

  /// Espera a peça do lance errado voltar.
  Future<void> esperarAPeca() async {
    for (var i = 0; i < 30 && pecaFora; i++) {
      await passar(100);
    }
    expect(pecaFora, isFalse);
  }

  /// Toca a origem e o destino ("c7c6"), sem esperar o app. Depois de um lance
  /// errado, espera a peça dele voltar antes.
  Future<void> jogar(String uci) async {
    await esperarAPeca();
    await tocarNasCasas(uci);
  }

  Future<void> tocarNasCasas(String uci) async {
    await tester.tapAt(casa(uci.substring(0, 2)));
    await tester.pump();
    await tester.tapAt(casa(uci.substring(2, 4)));
    await tester.pump();
  }

  /// Joga cada um e espera o app responder.
  Future<void> jogarTodos(List<String> ucis) async {
    for (final uci in ucis) {
      await esperarAPeca();
      expect(quemMove, isNot(PlayerSide.none), reason: 'antes de $uci');
      await jogar(uci);
      await passar(600);
    }
  }

  Future<void> tocar(String c) async {
    await tester.tap(chave(c));
    await tester.pump();
  }

  /// Da lista, abre a posição do lance [id] e, dela, o estudo.
  Future<void> abrirNoEstudo(int id) async {
    await tocarEEsperar('rever-$id');
    await tocarEEsperar('posicao-estudo');
  }

  /// Toca e espera a troca de tela.
  Future<void> tocarEEsperar(String c) async {
    await tocar(c);
    await passar(500);
    await passar(500);
  }

  String texto(String c) {
    if (chave(c).evaluate().isEmpty) return '';
    final t = tester.widget<Text>(chave(c));
    return t.data ?? t.textSpan!.toPlainText();
  }

  String get mensagem => texto('treino-mensagem');

  /// Linha, certos, a rever e faltam.
  String get placar => [
    'treino-linha',
    'treino-certos',
    'treino-a-rever',
    'treino-faltam',
  ].map(texto).join(' | ');

  /// Título, resumo, porcentagem e os 4 contadores do fim.
  String get fim => [
    'fim-titulo',
    'fim-resumo',
    'fim-porcentagem',
    'fim-certo',
    'fim-errado',
    'fim-dica',
    'fim-resposta',
  ].map(texto).join(' | ');

  bool ligado(String c) =>
      tester
          .widget<ButtonStyleButton>(
            find.descendant(
              of: chave(c),
              matching: find.bySubtype<ButtonStyleButton>(),
              matchRoot: true,
            ),
          )
          .onPressed !=
      null;
}
