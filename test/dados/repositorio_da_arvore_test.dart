// Repositório da árvore (R02a) num banco em memória, com as chaves
// estrangeiras ligadas como no aparelho (beforeOpen do BancoDoApp).
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/repertorio.dart';

void main() {
  late BancoDoApp banco;
  late RepositorioDaArvore arvores;
  late RepositorioDeRepertorios repertorios;
  // O drift grava DateTime em segundos: o relógio anda de 1 em 1 min.
  late DateTime relogio;
  late int rep;

  DateTime agora() => relogio = relogio.add(const Duration(minutes: 1));

  setUp(() async {
    banco = BancoDoApp(NativeDatabase.memory());
    relogio = DateTime(2026, 12, 20, 10);
    arvores = RepositorioDaArvore(banco, agora: agora);
    repertorios = RepositorioDeRepertorios(banco, agora: agora);
    rep = await repertorios.criar(
      nome: 'Italiana',
      descricao: '',
      cor: CorDoRepertorio.brancas,
    );
  });

  tearDown(() => banco.close());

  Future<ArvoreDoRepertorio> arvore([int? id]) =>
      arvores.observarArvore(id ?? rep).first;

  Future<DateTime> atualizadoEm([int? id]) async => (await (banco.select(
    banco.repertorios,
  )..where((t) => t.id.equals(id ?? rep))).getSingle()).atualizadoEm;

  /// Grava a linha em UCI a partir da inicial; devolve a chave final.
  Future<String> linha(String ucis, {int? id}) async {
    var chave = chaveInicial;
    for (final uci in ucis.split(' ')) {
      final r = await arvores.gravarLance(id ?? rep, chave, uci);
      expect(r.tipo, isIn([TipoDeJogada.novo, TipoDeJogada.jaExiste]));
      chave = r.jogada.chaveDeDestino!;
    }
    return chave;
  }

  Future<(int, int)> contar() async => (
    (await banco.select(banco.posicoes).get()).length,
    (await banco.select(banco.lances).get()).length,
  );

  test(
    'gravar lance novo: a raiz nasce, ordem 1 e atualizado_em muda',
    () async {
      final antes = await atualizadoEm();
      final r = await arvores.gravarLance(rep, chaveInicial, 'e2e4');
      expect(r.tipo, TipoDeJogada.novo);
      expect(r.lanceId, isNotNull);
      final a = await arvore();
      expect(a.raiz!.chave, chaveInicial);
      final lance = a.lancePorId(r.lanceId!)!;
      expect((lance.uci, lance.san, lance.ordem), ('e2e4', 'e4', 1));
      expect(a.totalDePosicoes, 1);
      expect((await atualizadoEm()).isAfter(antes), isTrue);
    },
  );

  test('já existente, ilegal e repete: nada grava', () async {
    final antes = await linha('g1f3 g8f6 f3g1');
    final quando = await atualizadoEm();
    final contagem = await contar();

    final ja = await arvores.gravarLance(rep, chaveInicial, 'g1f3');
    expect((ja.tipo, ja.lanceId), (TipoDeJogada.jaExiste, null));
    for (final uci in ['e2e5', '', 'e2', 'zzzz', 'e7e8x']) {
      final r = await arvores.gravarLance(rep, chaveInicial, uci);
      expect(r.tipo, TipoDeJogada.ilegal, reason: uci);
    }
    final repete = await arvores.gravarLance(rep, antes, 'f6g8');
    expect(repete.tipo, TipoDeJogada.repete);

    expect(await contar(), contagem);
    expect(await atualizadoEm(), quando);
  });

  test(
    'repertório na lixeira ou inexistente: StateError e nada grava',
    () async {
      await repertorios.moverParaALixeira(rep);
      await expectLater(
        arvores.gravarLance(rep, chaveInicial, 'e2e4'),
        throwsStateError,
      );
      await expectLater(
        arvores.gravarLance(999, chaveInicial, 'e2e4'),
        throwsStateError,
      );
      expect(await contar(), (0, 0));
    },
  );

  test('posição de origem fora da árvore: StateError', () async {
    final depoisDeE4 = (await arvores.gravarLance(
      rep,
      chaveInicial,
      'e2e4',
    )).jogada.chaveDeDestino!;
    await arvores.apagarRamo((await arvore()).lances.single.id);
    // Árvore vazia: só da inicial.
    await expectLater(
      arvores.gravarLance(rep, depoisDeE4, 'e7e5'),
      throwsStateError,
    );
    await linha('d2d4');
    await expectLater(
      arvores.gravarLance(rep, depoisDeE4, 'e7e5'),
      throwsStateError,
    );
    expect(await contar(), (2, 1));
  });

  test('ordem 1, 2, 3 e, depois de apagar, a maior + 1', () async {
    for (final uci in ['e2e4', 'd2d4', 'c2c4']) {
      await arvores.gravarLance(rep, chaveInicial, uci);
    }
    var a = await arvore();
    expect(a.lancesDe(a.raiz!).map((l) => (l.uci, l.ordem)), [
      ('e2e4', 1),
      ('d2d4', 2),
      ('c2c4', 3),
    ]);
    await arvores.apagarRamo(a.lancesDe(a.raiz!)[1].id);
    await arvores.gravarLance(rep, chaveInicial, 'g1f3');
    a = await arvore();
    expect(a.lancesDe(a.raiz!).map((l) => l.ordem), [1, 3, 4]);
  });

  test('roque: e1h1 grava e1g1, e e1g1 depois já existe', () async {
    final antes = await linha('e2e4 e7e5 g1f3 b8c6 f1c4 f8c5');
    final r = await arvores.gravarLance(rep, antes, 'e1h1');
    expect(r.tipo, TipoDeJogada.novo);
    final gravado = (await arvore()).lancePorId(r.lanceId!)!;
    expect((gravado.uci, gravado.san), ('e1g1', 'O-O'));
    expect(
      (await arvores.gravarLance(rep, antes, 'e1g1')).tipo,
      TipoDeJogada.jaExiste,
    );
  });

  test('transposição grava só o lance, para a posição que já existe', () async {
    final porE4 = await linha('e2e4 e7e5 g1f3');
    final contagem = await contar();
    final porNf3 = await linha('g1f3 e7e5 e2e4');
    expect(porNf3, porE4);
    // 2 posições novas (1.Nf3 e 1...e5) e 3 lances.
    expect(await contar(), (contagem.$1 + 2, contagem.$2 + 3));
  });

  test(
    'apagar e restaurar: mesmas linhas, mesmos ids, atualizado_em de antes',
    () async {
      await linha('e2e4 e7e5 g1f3 b8c6');
      await linha('e2e4 c7c5');
      final posicoesAntes = await banco.select(banco.posicoes).get();
      final lancesAntes = await banco.select(banco.lances).get();
      final quando = await atualizadoEm();
      final e5 = (await arvore()).lances.singleWhere((l) => l.uci == 'e7e5');

      final ramo = await arvores.apagarRamo(e5.id);
      expect(ramo.lances.map((l) => l.uci), ['e7e5', 'g1f3', 'b8c6']);
      expect(ramo.posicoes, hasLength(3));
      expect(ramo.quantidadeDePosicoes, 3);
      expect(await contar(), (3, 2));
      expect((await atualizadoEm()).isAfter(quando), isTrue);

      await arvores.restaurarRamo(ramo);
      expect(await banco.select(banco.posicoes).get(), posicoesAntes);
      expect(await banco.select(banco.lances).get(), lancesAntes);
      expect(await atualizadoEm(), quando);
    },
  );

  test('apagar o único lance tira a raiz; restaurar devolve tudo', () async {
    await linha('e2e4');
    final ramo = await arvores.apagarRamo((await arvore()).lances.single.id);
    expect(ramo.posicoes, hasLength(2));
    expect(ramo.quantidadeDePosicoes, 1);
    expect((await arvore()).raiz, isNull);
    expect(await contar(), (0, 0));
    await arvores.restaurarRamo(ramo);
    expect((await arvore()).totalDePosicoes, 1);
  });

  test('restaurar com conflito não muda nada e o erro chega', () async {
    await linha('e2e4');
    final ramo = await arvores.apagarRamo((await arvore()).lances.single.id);
    await linha('e2e4'); // mesma raiz e mesmo lance gravados de novo
    final posicoes = await banco.select(banco.posicoes).get();
    final lances = await banco.select(banco.lances).get();
    final quando = await atualizadoEm();

    await expectLater(arvores.restaurarRamo(ramo), throwsA(anything));

    expect(await banco.select(banco.posicoes).get(), posicoes);
    expect(await banco.select(banco.lances).get(), lances);
    expect(await atualizadoEm(), quando);
  });

  test('apagar e restaurar em repertório na lixeira: StateError', () async {
    await linha('e2e4 e7e5');
    final e5 = (await arvore()).lances.singleWhere((l) => l.uci == 'e7e5');
    final ramo = await arvores.apagarRamo(e5.id);
    await repertorios.moverParaALixeira(rep);
    await expectLater(arvores.restaurarRamo(ramo), throwsStateError);
    final e4 = (await arvore()).lances.single;
    await expectLater(arvores.apagarRamo(e4.id), throwsStateError);
    await expectLater(arvores.apagarRamo(999), throwsStateError);
    expect(await contar(), (2, 1));
  });

  test(
    'lixeira não apaga a árvore; restaurar o repertório devolve tudo',
    () async {
      await linha('e2e4 e7e5');
      await repertorios.moverParaALixeira(rep);
      expect(await contar(), (3, 2));
      await repertorios.desfazerLixeira(rep);
      expect((await arvore()).totalDePosicoes, 2);
    },
  );

  test('apagar o repertório de vez apaga a árvore (cascata)', () async {
    final outro = await repertorios.criar(
      nome: 'Outro',
      descricao: '',
      cor: CorDoRepertorio.pretas,
    );
    await linha('e2e4 e7e5');
    await linha('d2d4', id: outro);
    await (banco.delete(
      banco.repertorios,
    )..where((t) => t.id.equals(rep))).go();
    expect(await contar(), (2, 1));
    expect((await arvore(outro)).totalDePosicoes, 1);
  });

  test('escolher a capa grava a chave sem mudar o atualizado_em', () async {
    final e4 = await linha('e2e4');
    final e5 = await linha('e2e4 e7e5');
    final quando = await atualizadoEm();
    await arvores.escolherCapa(rep, e4);
    expect(await atualizadoEm(), quando);
    var resumo = (await arvores.observarResumos().first)[rep]!;
    expect(resumo.chaveDaCapa, e4);
    expect(resumo.ultimoLanceDaCapa!.san, 'e4');
    await arvores.escolherCapa(rep, null);
    final linhaDoRep = await (banco.select(
      banco.repertorios,
    )..where((t) => t.id.equals(rep))).getSingle();
    expect(linhaDoRep.capaFen, isNull);
    resumo = (await arvores.observarResumos().first)[rep]!;
    expect(resumo.chaveDaCapa, e5, reason: 'automática: fim da linha');
    await expectLater(arvores.escolherCapa(999, null), throwsStateError);
  });

  test('observarResumos: 2 repertórios ativos, sem o da lixeira', () async {
    final pretas = await repertorios.criar(
      nome: 'Caro-Kann',
      descricao: '',
      cor: CorDoRepertorio.pretas,
    );
    final lixeira = await repertorios.criar(
      nome: 'Velho',
      descricao: '',
      cor: CorDoRepertorio.brancas,
    );
    await linha('e2e4 e7e5 g1f3 b8c6 f1c4 f8c5');
    await linha('e2e4 e7e5 g1f3 b8c6 f1c4 g8f6');
    await linha('e2e4 c7c6', id: pretas);
    await linha('d2d4', id: lixeira);
    await repertorios.moverParaALixeira(lixeira);

    final resumos = await arvores.observarResumos().first;
    expect(resumos.keys, unorderedEquals([rep, pretas]));
    expect(resumos[rep]!.totalDePosicoes, 7);
    expect(resumos[rep]!.ultimoLanceDaCapa!.san, 'Bc4');
    expect(resumos[pretas]!.totalDePosicoes, 2);
    expect(resumos[pretas]!.ultimoLanceDaCapa!.san, 'c6');
  });

  test('observarArvore muda a cada gravação e a cada apagar', () async {
    final totais = <int>[];
    final sub = arvores
        .observarArvore(rep)
        .listen((a) => totais.add(a.totalDePosicoes));
    addTearDown(sub.cancel);
    await pumpEventQueue();
    await linha('e2e4');
    await pumpEventQueue();
    await linha('e2e4 e7e5');
    await pumpEventQueue();
    final e5 = (await arvore()).lances.singleWhere((l) => l.uci == 'e7e5');
    await arvores.apagarRamo(e5.id);
    await pumpEventQueue();
    // Uma leitura por mudança; mudanças seguidas sem pausa podem vir juntas.
    expect(totais, [0, 1, 2, 1]);
  });
}
