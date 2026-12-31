// Repositório de treinos (T06, T13, T17, T18) num banco em memória, com as
// chaves estrangeiras ligadas como no aparelho. As falhas são de verdade: um
// gatilho do SQLite recusa a gravação no meio da transação.
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dados/treinados_do_repertorio.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/datas_do_treino.dart';
import 'package:icheckmate/dominio/gravador_do_treino.dart';
import 'package:icheckmate/dominio/linha_do_estudo.dart';
import 'package:icheckmate/dominio/niveis_da_abertura.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/revisao_do_dia.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/dominio/treino.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/treino_tipo.dart';
import 'package:material_ui/material_ui.dart' show Locale;

import '../apoio/arvore_de_teste.dart';
import '../apoio/treinos_de_teste.dart';

const _caroKann = [
  'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+ exf6 c3 Bd6',
  'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+ gxf6 Nf3 Bf5',
];

void main() {
  late BancoDoApp banco;
  late RepositorioDaArvore arvores;
  late RepositorioDeRepertorios repertorios;
  late RepositorioDeTreinos treinos;
  late DateTime relogio;
  late int rep;
  late ArvoreDoRepertorio arvore;

  Future<ArvoreDoRepertorio> lerArvore(int id) =>
      arvores.observarArvore(id).first;

  Future<int> criar(
    String nome,
    CorDoRepertorio cor,
    List<String> linhas,
  ) async {
    final id = await repertorios.criar(nome: nome, descricao: '', cor: cor);
    for (final linha in linhas) {
      await gravarLinha(arvores, id, linha);
    }
    return id;
  }

  setUp(() async {
    banco = BancoDoApp(NativeDatabase.memory());
    relogio = DateTime(2026, 12, 24, 14, 32);
    arvores = RepositorioDaArvore(banco, agora: () => relogio);
    repertorios = RepositorioDeRepertorios(banco, agora: () => relogio);
    treinos = RepositorioDeTreinos(banco, agora: () => relogio);
    rep = await criar('Caro-Kann', CorDoRepertorio.pretas, _caroKann);
    arvore = await lerArvore(rep);
  });
  tearDown(() => banco.close());

  Future<List<LinhaDeTreino>> linhasDosTreinos() =>
      banco.select(banco.treinos).get();
  Future<List<LinhaDeResposta>> linhasDasRespostas() =>
      banco.select(banco.respostas).get();

  /// Treinos, seus, certos e a rever do cartão.
  Future<(int, int, int, int)> cartao([int? id]) async {
    final r = (await treinos.lerResumos())[id ?? rep]!;
    return (r.treinos, r.seus, r.certos, r.aRever);
  }

  /// Os totais de cada treino batem com a contagem das respostas dele.
  Future<void> conferirTotais() async {
    final respostas = await linhasDasRespostas();
    for (final t in await linhasDosTreinos()) {
      int de(ResultadoDoLance r) =>
          respostas.where((x) => x.treinoId == t.id && x.resultado == r).length;
      expect(
        (t.certos, t.errados, t.comDica, t.viuAResposta),
        (
          de(ResultadoDoLance.certo),
          de(ResultadoDoLance.errado),
          de(ResultadoDoLance.comDica),
          de(ResultadoDoLance.resposta),
        ),
      );
      expect(respostas.where((x) => x.treinoId == t.id), isNotEmpty);
    }
  }

  GravadorDoTreino comecar({int? id}) => treinos.comecar(
    id ?? rep,
    tipo: TipoDeTreino.repertorioInteiro,
    comeco: LinhaDoEstudo.inicial,
    rotulo: null,
  );

  /// Toda gravação passa a falhar nesta [operacao] até o [voltarAGravar].
  Future<void> falharEm(String operacao) => banco.customStatement(
    'CREATE TRIGGER falha BEFORE $operacao '
    "BEGIN SELECT RAISE(ABORT, 'disco cheio'); END",
  );
  Future<void> voltarAGravar() => banco.customStatement('DROP TRIGGER falha');

  test('a 1ª resposta cria o treino, e os totais batem depois de cada '
      'uma', () async {
    final gravador = comecar();
    expect(await linhasDosTreinos(), isEmpty);
    expect((gravador.treinoId, gravador.primeiraRespostaEm), (null, null));
    final inicio = relogio;
    for (final (i, (san, resultado, jogado)) in const [
      ('c6', ResultadoDoLance.certo, null),
      ('d5', ResultadoDoLance.errado, 'e5'),
      ('dxe4', ResultadoDoLance.comDica, 'Nf6'),
      ('Nf6', ResultadoDoLance.resposta, null),
      ('exf6', ResultadoDoLance.certo, null),
    ].indexed) {
      await gravador.responder(
        resposta(arvore, san, resultado, jogado),
        linhas: i < 3 ? 2 : 3,
        pedidos: 8,
      );
      expect(await linhasDasRespostas(), hasLength(i + 1));
      await conferirTotais();
      relogio = relogio.add(const Duration(minutes: 1));
    }
    final t = (await linhasDosTreinos()).single;
    expect(t.id, gravador.treinoId);
    expect(t.repertorioId, rep);
    expect(
      (t.tipo, t.comeco, t.desde),
      (TipoDeTreino.repertorioInteiro, '', null),
    );
    expect((t.pedidos, t.linhas), (8, 3));
    expect((t.certos, t.errados, t.comDica, t.viuAResposta), (2, 1, 1, 1));
    expect(t.primeiraRespostaEm, inicio);
    expect(t.ultimaRespostaEm, inicio.add(const Duration(minutes: 4)));
    final lidas = await treinos.lerRespostas(t.id);
    expect(
      [for (final r in lidas) r.jogadoNoLugar],
      [null, 'e5', 'Nf6', null, null],
    );
    expect(lidas.map((r) => arvore.lancePorId(r.lanceId)!.san), [
      'c6',
      'd5',
      'dxe4',
      'Nf6',
      'exf6',
    ]);
  });

  test('o começo e o rótulo de um treino que não parte da inicial', () async {
    final comeco = linhaAte(arvore, 'Nxf6+');
    await gravarTreino(treinos, rep, arvore, 'exf6 Bd6', comeco: comeco);
    final t = (await treinos.lerTreinos(rep)).single;
    expect(t.comeco, [for (final l in comeco.lances) l.id]);
    expect(t.desdeNoRotulo, '5. Nxf6+');
    expect(t.tipo, TipoDeTreino.daquiParaAFrente);
  });

  for (final (operacao, quando) in const [
    ('INSERT ON respostas', 'depois de criar o treino'),
    ('UPDATE ON treinos', 'depois de inserir a resposta'),
  ]) {
    test('falha $quando: nada fica no banco, e a próxima gravação leva a que '
        'faltou, com a hora em que foi dada, sem duplicar', () async {
      final gravador = comecar();
      final dadaEm = relogio;
      await falharEm(operacao);
      await expectLater(
        gravador.responder(
          resposta(arvore, 'c6', ResultadoDoLance.errado, 'e6'),
          linhas: 2,
          pedidos: 8,
        ),
        throwsA(anything),
      );
      expect(gravador.faltaGravar, isTrue);
      expect((gravador.treinoId, gravador.primeiraRespostaEm), (null, null));
      expect(await linhasDosTreinos(), isEmpty);
      expect(await linhasDasRespostas(), isEmpty);

      await voltarAGravar();
      relogio = relogio.add(const Duration(minutes: 5));
      await gravador.responder(resposta(arvore, 'd5'), linhas: 2, pedidos: 8);
      expect(gravador.faltaGravar, isFalse);
      final t = (await linhasDosTreinos()).single;
      expect((t.certos, t.errados), (1, 1));
      expect(t.primeiraRespostaEm, dadaEm);
      expect(gravador.primeiraRespostaEm, dadaEm);
      expect(t.ultimaRespostaEm, relogio);

      // No meio do treino: o que já estava gravado continua como estava.
      await falharEm(operacao);
      await expectLater(
        gravador.responder(resposta(arvore, 'dxe4'), linhas: 2, pedidos: 8),
        throwsA(anything),
      );
      expect(await linhasDasRespostas(), hasLength(2));
      await conferirTotais();
      await expectLater(gravador.gravarOQueFalta(), throwsA(anything));
      await voltarAGravar();
      await gravador.gravarOQueFalta();
      await gravador.gravarOQueFalta();
      expect(await linhasDasRespostas(), hasLength(3));
      expect(await linhasDosTreinos(), hasLength(1));
      await conferirTotais();
    });
  }

  test('a mesma resposta duas vezes no mesmo treino é ignorada', () async {
    // A chave única é {treino, lance}: sem o target dela no DoNothing, a 2ª
    // daria erro.
    final gravador = comecar();
    await gravador.responder(resposta(arvore, 'c6'), linhas: 2, pedidos: 8);
    await gravador.responder(
      resposta(arvore, 'c6', ResultadoDoLance.errado),
      linhas: 2,
      pedidos: 8,
    );
    expect(
      (await linhasDasRespostas()).single.resultado,
      ResultadoDoLance.certo,
    );
    await conferirTotais();
  });

  test('uma resposta que falha sempre não trava as leituras nem a gravação de '
      'outra rodada', () async {
    // Repertório que não existe: a chave estrangeira recusa toda tentativa.
    final semRepertorio = comecar(id: 999);
    final falhas = [
      expectLater(
        semRepertorio.responder(resposta(arvore, 'c6'), linhas: 2, pedidos: 8),
        throwsA(anything),
      ),
      expectLater(semRepertorio.gravarOQueFalta(), throwsA(anything)),
    ];
    final outra = comecar();
    final gravou = outra.responder(
      resposta(arvore, 'd5'),
      linhas: 2,
      pedidos: 8,
    );
    // Pedidas com as gravações em curso: esperam as tentativas, não o sucesso.
    const limite = Duration(seconds: 5);
    expect((await treinos.lerResumos().timeout(limite))[rep]!.certos, 1);
    expect(await treinos.temTreinos(rep).timeout(limite), isTrue);
    expect(await treinos.lerTreinos(rep).timeout(limite), hasLength(1));
    final historico = await treinos.lerHistorico(rep).timeout(limite);
    expect(historico.diasSeguidos, 1);
    await gravou;
    await Future.wait(falhas);
    expect(
      await treinos.lerRespostas(outra.treinoId!).timeout(limite),
      hasLength(1),
    );
    expect(semRepertorio.faltaGravar, isTrue);
    await expectLater(semRepertorio.gravarOQueFalta(), throwsA(anything));
    expect(await treinos.lerTreinos(rep).timeout(limite), hasLength(1));
    await outra.responder(resposta(arvore, 'c6'), linhas: 2, pedidos: 8);
    expect(await linhasDasRespostas(), hasLength(2));
  });

  /// Os SAN gravados, na ordem, com o id do treino de cada um.
  Future<List<(String, int)>> naOrdem() async => [
    for (final r in await linhasDasRespostas())
      (arvore.lancePorId(r.lanceId)!.san, r.treinoId),
  ];

  group('pendentes de vários treinos (T06b)', () {
    Future<void> falhar(Future<void> gravacao) =>
        expectLater(gravacao, throwsA(anything));

    test('o treino que não gravou entra pela mão da repetição dele, e o '
        'gravador dele fica em dia', () async {
      final original = comecar();
      final dadaEm = relogio;
      await falharEm('INSERT ON respostas');
      await falhar(
        original.responder(
          resposta(arvore, 'c6', ResultadoDoLance.errado, 'e6'),
          linhas: 2,
          pedidos: 8,
        ),
      );
      await falhar(original.gravarOQueFalta()); // o fim abriu
      expect(original.faltaGravar, isTrue);
      await voltarAGravar();
      relogio = relogio.add(const Duration(minutes: 2));
      final repeticao = treinos.comecar(
        rep,
        tipo: TipoDeTreino.repeticao,
        comeco: LinhaDoEstudo.inicial,
        rotulo: null,
      );
      await repeticao.responder(resposta(arvore, 'c6'), linhas: 1, pedidos: 1);
      expect(original.faltaGravar, isFalse);
      expect(original.primeiraRespostaEm, dadaEm);
      final lista = await treinos.lerTreinos(rep);
      expect(lista.single.id, original.treinoId);
      expect(lista.single.primeiraRespostaEm, dadaEm);
      // A última vez do c6 é a da repetição.
      expect(await cartao(), (1, 8, 1, 0));
      expect((await treinos.lerSituacao(rep)).aRever, isEmpty);
    });

    test('a resposta velha não vira a última vez: treino em pausa com '
        'pendente, outro treino do mesmo lance e volta ao primeiro', () async {
      final emPausa = comecar();
      await falharEm('UPDATE ON treinos');
      await falhar(
        emPausa.responder(
          resposta(arvore, 'c6', ResultadoDoLance.errado, 'e6'),
          linhas: 2,
          pedidos: 8,
        ),
      );
      await voltarAGravar();
      final outro = comecar();
      await outro.responder(resposta(arvore, 'c6'), linhas: 2, pedidos: 8);
      await emPausa.responder(resposta(arvore, 'd5'), linhas: 2, pedidos: 8);
      expect(await naOrdem(), [
        ('c6', emPausa.treinoId),
        ('c6', outro.treinoId),
        ('d5', emPausa.treinoId),
      ]);
      expect(await cartao(), (2, 8, 2, 0));
      await conferirTotais();
    });

    test('alternadas, entram na ordem em que foram dadas, com a hora de cada '
        'uma, ao abrir o fim de qualquer um', () async {
      final a = comecar();
      final b = comecar();
      final c = comecar();
      await falharEm('INSERT ON treinos');
      for (final (gravador, san) in [
        (a, 'c6'),
        (b, 'd5'),
        (a, 'dxe4'),
        (b, 'Nf6'),
      ]) {
        relogio = relogio.add(const Duration(minutes: 1));
        await falhar(
          gravador.responder(resposta(arvore, san), linhas: 2, pedidos: 8),
        );
      }
      await voltarAGravar();
      await c.gravarOQueFalta();
      expect(await naOrdem(), [
        ('c6', a.treinoId),
        ('d5', b.treinoId),
        ('dxe4', a.treinoId),
        ('Nf6', b.treinoId),
      ]);
      expect((a.faltaGravar, b.faltaGravar, c.treinoId), (false, false, null));
      final [doA, doB] = await linhasDosTreinos();
      expect(doA.primeiraRespostaEm, DateTime(2026, 12, 24, 14, 33));
      expect(doA.ultimaRespostaEm, DateTime(2026, 12, 24, 14, 35));
      expect(doB.ultimaRespostaEm, DateTime(2026, 12, 24, 14, 36));
      await conferirTotais();
    });

    test('só um falha: as seguintes dele esperam, na ordem, e as dos outros '
        'entram sem erro', () async {
      final a = comecar();
      final b = comecar();
      await a.responder(resposta(arvore, 'c6'), linhas: 2, pedidos: 8);
      await falharEm('INSERT ON respostas WHEN NEW.treino_id = ${a.treinoId}');
      await falhar(a.responder(resposta(arvore, 'd5'), linhas: 2, pedidos: 8));
      await falhar(
        a.responder(resposta(arvore, 'dxe4'), linhas: 2, pedidos: 8),
      );
      await b.responder(resposta(arvore, 'Nf6'), linhas: 2, pedidos: 8);
      await b.gravarOQueFalta();
      expect(await naOrdem(), [('c6', a.treinoId), ('Nf6', b.treinoId)]);
      expect((a.faltaGravar, b.faltaGravar), (true, false));
      await voltarAGravar();
      await b.gravarOQueFalta();
      expect((await naOrdem()).skip(2), [
        ('d5', a.treinoId),
        ('dxe4', a.treinoId),
      ]);
      expect(a.faltaGravar, isFalse);
      await conferirTotais();
    });
  });

  test('os pedidos acompanham a última resposta, como as linhas: o treino '
      'completo não reabre como interrompido', () async {
    final gravador = comecar();
    await gravador.responder(resposta(arvore, 'c6'), linhas: 3, pedidos: 1);
    await gravador.responder(resposta(arvore, 'd5'), linhas: 4, pedidos: 2);
    final numeros = (await treinos.lerTreinos(rep)).single.numeros;
    expect((numeros.total, numeros.linhas), (2, 4));
    expect(numeros.interrompido, isFalse);
  });

  test('"Continuar" depois do tamanho cria outro treino, do mesmo tipo; o '
      'ramo guarda o nome', () async {
    final primeira = await jogarEGravar(
      treinos,
      rep,
      arvore,
      CorDoRepertorio.pretas,
      tamanho: 5,
    );
    final nova = primeira.outroTreino(arvore, saiuDe: primeira)!;
    final gravador = treinos.comecar(
      rep,
      tipo: nova.tipo,
      comeco: nova.comeco,
      rotulo: nova.rotulo,
    );
    await gravador.responder(
      resposta(arvore, 'gxf6'),
      linhas: nova.sessao.totalDeLinhas,
      pedidos: nova.sessao.total,
    );
    final doRamo = treinos.comecar(
      rep,
      tipo: TipoDeTreino.ramoMaisFraco,
      comeco: LinhaDoEstudo.inicial,
      rotulo: 'Tartakower Variation',
    );
    await doRamo.responder(resposta(arvore, 'Bd6'), linhas: 1, pedidos: 1);
    expect(
      [
        for (final t in await treinos.lerTreinos(rep))
          (t.tipo, t.desde, t.numeros.respondidos, t.numeros.total),
      ],
      [
        (TipoDeTreino.ramoMaisFraco, 'Tartakower Variation', 1, 1),
        (TipoDeTreino.repertorioInteiro, null, 1, 2),
        (TipoDeTreino.repertorioInteiro, null, 6, 6),
      ],
    );
  });

  test('situação: pelas respostas de cada lance, também a da repetição, só '
      'deste repertório e do que ainda está na árvore', () async {
    int id(String san) => resposta(arvore, san).lance.id;
    expect((await treinos.lerSituacao(rep)).prazos, isEmpty);
    await gravarTreino(
      treinos,
      rep,
      arvore,
      'c6 d5 dxe4 exf6',
      errados: {'d5': 'e5'},
      comDica: {'c6'},
      viuAResposta: {'exf6'},
    );
    await gravarTreino(treinos, rep, arvore, 'c6', repeticao: true);
    final outro = await criar('Índia', CorDoRepertorio.pretas, ['d4 Nf6']);
    await gravarTreino(treinos, outro, await lerArvore(outro), 'Nf6');
    final situacao = await treinos.lerSituacao(rep);
    final amanha = PrazoDoLance(0, numeroDoDia(relogio) + 1);
    expect(situacao.prazos, {
      id('c6'): amanha,
      id('d5'): const PrazoDoLance.semDegrau(),
      id('dxe4'): amanha,
      id('exf6'): const PrazoDoLance.semDegrau(),
    });
    expect(situacao.aRever, {id('d5'), id('exf6')});
    expect((await cartao()).$4, 2, reason: 'o mesmo número do cartão');

    final ramo = await arvores.apagarRamo(id('exf6'));
    expect((await treinos.lerSituacao(rep)).aRever, {id('d5')});
    await arvores.restaurarRamo(ramo);
    expect((await treinos.lerSituacao(rep)).aRever, {id('d5'), id('exf6')});
  });

  test('respostas dadas sem esperar entram uma por vez, na ordem', () async {
    final gravador = comecar();
    for (final san in ['Nf6', 'c6', 'd5', 'dxe4']) {
      unawaited(
        gravador.responder(resposta(arvore, san), linhas: 2, pedidos: 8),
      );
    }
    expect((await treinos.lerTreinos(rep)).single.numeros.certos, 4);
    expect(
      [
        for (final r in await linhasDasRespostas())
          arvore.lancePorId(r.lanceId)!.san,
      ],
      ['Nf6', 'c6', 'd5', 'dxe4'],
    );
  });

  test('cartão: vale a última vez de cada lance, também a da repetição, que '
      'não conta como treino', () async {
    expect(await cartao(), (0, 8, 0, 0));
    expect(await treinos.temTreinos(rep), isFalse);
    relogio = DateTime(2026, 12, 22, 22, 40);
    await gravarTreino(
      treinos,
      rep,
      arvore,
      'c6 d5 dxe4 Nf6 exf6 Bd6 gxf6 Bf5',
      errados: {'Nf6': 'Bf5', 'Bd6': 'Be7'},
      comDica: {'exf6'},
    );
    expect(await cartao(), (1, 8, 5, 3));
    // O relógio atrasou: a ordem continua a do id.
    relogio = DateTime(2026, 12, 21, 21, 10);
    await gravarTreino(
      treinos,
      rep,
      arvore,
      'exf6 Bd6 gxf6 Bf5',
      errados: {'Bd6': 'Be7'},
      comeco: linhaAte(arvore, 'Nxf6+'),
    );
    expect(await cartao(), (2, 8, 6, 2));
    expect((await treinos.lerResumos())[rep]!.ultimoEm, relogio);

    relogio = DateTime(2026, 12, 24, 14, 32);
    await gravarTreino(treinos, rep, arvore, 'Nf6 Bd6', repeticao: true);
    expect(await cartao(), (2, 8, 8, 0));
    expect(
      (await treinos.lerResumos())[rep]!.ultimoEm,
      DateTime(2026, 12, 21, 21, 10),
    );
    final lista = await treinos.lerTreinos(rep);
    expect([for (final t in lista) t.numeros.respondidos], [4, 8]);
    // Os dias contam a repetição: 24, e não há 23.
    expect((await treinos.lerHistorico(rep)).diasSeguidos, 1);
  });

  test('dias seguidos: de todos os repertórios, inclusive na lixeira, com o '
      'dia da 1ª e o da última resposta', () async {
    final outro = await criar('Índia', CorDoRepertorio.pretas, ['d4 Nf6']);
    relogio = DateTime(2026, 12, 21, 23, 58);
    final gravador = comecar();
    await gravador.responder(resposta(arvore, 'c6'), linhas: 2, pedidos: 8);
    relogio = DateTime(2026, 12, 22, 0, 3);
    await gravador.responder(resposta(arvore, 'd5'), linhas: 2, pedidos: 8);
    relogio = DateTime(2026, 12, 23, 9);
    await gravarTreino(treinos, outro, await lerArvore(outro), 'Nf6');
    await repertorios.moverParaALixeira(outro);
    relogio = DateTime(2026, 12, 24, 8);
    final (:diasSeguidos, treinos: doRepertorio) = await treinos.lerHistorico(
      rep,
    );
    expect(diasSeguidos, 3);
    expect(doRepertorio, hasLength(1), reason: 'o gráfico é só deste');
    // Tirar da lixeira devolve o repertório com o treino.
    expect((await cartao(outro)).$1, 1);
    await repertorios.desfazerLixeira(outro);
    expect(await cartao(outro), (1, 1, 1, 0));
  });

  test('apagar um ramo tira os lances da conta, e restaurarRamo os devolve '
      'com as respostas', () async {
    await gravarTreino(
      treinos,
      rep,
      arvore,
      'c6 d5 dxe4 Nf6 exf6 Bd6 gxf6 Bf5',
      errados: {'Bd6': 'Be7'},
    );
    final ramo = await arvores.apagarRamo(resposta(arvore, 'exf6').lance.id);
    expect(await cartao(), (1, 6, 6, 0));
    expect(await linhasDasRespostas(), hasLength(8));
    await arvores.restaurarRamo(ramo);
    expect(await cartao(), (1, 8, 7, 1));

    // Apagado e gravado de novo à mão: id novo, não treinado.
    await arvores.apagarRamo(resposta(arvore, 'exf6').lance.id);
    await gravarLinha(arvores, rep, _caroKann.first);
    expect(await cartao(), (1, 8, 6, 0));
  });

  test('com as brancas, contam os lances das brancas; o repertório só com '
      'lances do adversário não conta nenhum', () async {
    final italiana = await criar('Italiana', CorDoRepertorio.brancas, [
      'e4 e5 Nf3 Nc6 Bc4',
    ]);
    final vazio = await criar('Só 1. e4', CorDoRepertorio.pretas, ['e4']);
    await gravarTreino(
      treinos,
      italiana,
      await lerArvore(italiana),
      'e4 Nf3',
      viuAResposta: {'Nf3'},
      pedidos: 3,
    );
    expect(await cartao(italiana), (1, 3, 1, 1));
    expect((await treinos.lerResumos())[vazio], isNull);
  });

  test('gravar um treino não muda o atualizado_em nem faz os resumos das '
      'árvores emitirem', () async {
    Future<DateTime> atualizadoEm() async => (await (banco.select(
      banco.repertorios,
    )..where((t) => t.id.equals(rep))).getSingle()).atualizadoEm;
    final antes = await atualizadoEm();
    var emitidos = 0;
    final escuta = arvores.observarResumos().listen((_) => emitidos++);
    addTearDown(escuta.cancel);
    await pumpEventQueue();
    expect(emitidos, 1);
    relogio = relogio.add(const Duration(hours: 3));
    await gravarTreino(treinos, rep, arvore, 'c6 d5 dxe4');
    await pumpEventQueue();
    expect(emitidos, 1);
    expect(await atualizadoEm(), antes);
    // A escuta funciona: um lance novo emite.
    await gravarLinha(arvores, rep, 'e4 c6 d4 d5 e5');
    await pumpEventQueue();
    expect(emitidos, 2);
  });

  test('apagar o repertório leva só os treinos e as respostas dele', () async {
    final outro = await criar('Índia', CorDoRepertorio.pretas, ['d4 Nf6']);
    await gravarTreino(treinos, rep, arvore, 'c6 d5');
    await gravarTreino(treinos, outro, await lerArvore(outro), 'Nf6');
    await (banco.delete(
      banco.repertorios,
    )..where((t) => t.id.equals(rep))).go();
    expect((await linhasDosTreinos()).single.repertorioId, outro);
    expect(await linhasDasRespostas(), hasLength(1));
  });

  test('os lances treinados (R14): um acerto ou duas respostas, contada a '
      'repetição; errar depois não desfaz; de todos numa leitura', () async {
    final outro = await criar('Outro', CorDoRepertorio.pretas, ['e4 e5']);
    expect(await treinos.lerTreinados(), isEmpty);
    int id(String san) => arvore.lances.firstWhere((l) => l.san == san).id;
    await gravarTreino(
      treinos,
      rep,
      arvore,
      'c6 d5',
      errados: const {'d5': 'g6'},
    );
    expect(
      (await treinos.lerTreinados())[rep],
      isA<TreinadosDoRepertorio>()
          .having((t) => t.lances, 'lances', {id('c6')})
          .having((t) => t.temTreinos, 'temTreinos', isTrue),
    );
    await gravarTreino(
      treinos,
      rep,
      arvore,
      'c6 d5',
      errados: const {'c6': 'e5', 'd5': 'g6'},
      repeticao: true,
    );
    final lidos = await treinos.lerTreinados();
    expect(lidos[rep]!.lances, {id('c6'), id('d5')});
    expect(lidos.keys, isNot(contains(outro)));
  });

  test(
    'a medalha (R12b) sai da prova gravada: a que passou, a interrompida com '
    'acertos que bastam, a que não passou; trocar lance não a tira, e a '
    'lixeira a devolve',
    () async {
      final outro = await criar('Outro', CorDoRepertorio.pretas, ['e4 e5']);
      // A resposta guarda só o id do lance, e cada um entra uma vez no treino.
      final um = arvore.lances.firstWhere((l) => l.san == 'c6');
      LanceDaArvore lance(int i) => i == 0
          ? um
          : LanceDaArvore(
              id: 9000 + i,
              dePosicaoId: um.dePosicaoId,
              paraPosicaoId: um.paraPosicaoId,
              uci: um.uci,
              san: um.san,
              ordem: i,
            );
      Future<void> prova(
        NivelDaAbertura nivel, {
        required int certos,
        required int errados,
        required int pedidos,
      }) async {
        final gravador = treinos.comecar(
          rep,
          tipo: TipoDeTreino.prova,
          comeco: LinhaDoEstudo.inicial,
          rotulo: nivel.chaveGravada,
        );
        for (var i = 0; i < certos + errados; i++) {
          await gravador.responder(
            LanceTreinado(
              lance: lance(i),
              indice: 1,
              resultado: i < certos
                  ? ResultadoDoLance.certo
                  : ResultadoDoLance.errado,
            ),
            linhas: pedidos,
            pedidos: pedidos,
          );
        }
      }

      Future<Set<NivelDaAbertura>?> medalhas() async =>
          (await treinos.lerTreinados())[rep]?.medalhas;

      await prova(NivelDaAbertura.bronze, certos: 7, errados: 3, pedidos: 10);
      expect(await medalhas(), isEmpty);
      await prova(NivelDaAbertura.bronze, certos: 8, errados: 0, pedidos: 10);
      await prova(NivelDaAbertura.ouro, certos: 3, errados: 1, pedidos: 4);
      await prova(NivelDaAbertura.platina, certos: 2, errados: 0, pedidos: 2);
      expect(await medalhas(), {
        NivelDaAbertura.bronze,
        NivelDaAbertura.platina,
      });
      // Não passar depois não a tira, e um treino comum com o mesmo nome não a dá.
      await prova(NivelDaAbertura.bronze, certos: 0, errados: 10, pedidos: 10);
      final comum = treinos.comecar(
        rep,
        tipo: TipoDeTreino.variante,
        comeco: LinhaDoEstudo.inicial,
        rotulo: NivelDaAbertura.prata.chaveGravada,
      );
      await comum.responder(
        LanceTreinado(lance: um, indice: 1, resultado: ResultadoDoLance.certo),
        linhas: 1,
        pedidos: 1,
      );
      expect(await medalhas(), {
        NivelDaAbertura.bronze,
        NivelDaAbertura.platina,
      });

      // Todos os lances apagados do repertório: as respostas e a medalha ficam.
      await banco.customStatement(
        'DELETE FROM lances WHERE repertorio_id = $rep',
      );
      expect(await medalhas(), {
        NivelDaAbertura.bronze,
        NivelDaAbertura.platina,
      });
      expect((await treinos.lerTreinados())[outro], isNull);

      await repertorios.moverParaALixeira(rep);
      await repertorios.desfazerLixeira(rep);
      expect(await medalhas(), hasLength(2));
      // Na lista, com o nível no lugar do lance.
      final daLista = (await treinos.lerTreinos(rep)).last;
      expect((daLista.tipo, daLista.desde), (TipoDeTreino.prova, 'latao'));
    },
  );

  test('as provas gravadas antes da R12c: "latao" é o Bronze, e "bronze", a '
      'Prata; uma chave desconhecida não dá medalha', () async {
    for (final chave in ['latao', 'bronze', 'cobre']) {
      final gravador = treinos.comecar(
        rep,
        tipo: TipoDeTreino.prova,
        comeco: LinhaDoEstudo.inicial,
        rotulo: chave,
      );
      await gravador.responder(
        LanceTreinado(
          lance: arvore.lances.firstWhere((l) => l.san == 'c6'),
          indice: 1,
          resultado: ResultadoDoLance.certo,
        ),
        linhas: 1,
        pedidos: 1,
      );
    }
    expect((await treinos.lerTreinados())[rep]!.medalhas, {
      NivelDaAbertura.bronze,
      NivelDaAbertura.prata,
    });
    final textos = await AppLocalizations.delegate.load(const Locale('pt'));
    expect(
      {
        for (final t in await treinos.lerTreinos(rep))
          textoDoTipoDeTreino(textos, t.tipo, t.desde),
      },
      {'Prova da medalha de Bronze', 'Prova da medalha de Prata', 'Prova'},
    );
  });
}
