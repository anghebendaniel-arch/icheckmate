// Gravar um passo de plano (R08a): a espera e o lance numa transação só, o que
// o "Desfazer" apaga, apagar e restaurar com os mesmos ids, e quem não pode
// esperar. O resto do repositório: repositorio_da_arvore_test.dart.
import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/repertorio.dart';

import '../apoio/arvore_com_planos.dart';
import '../apoio/arvore_de_teste.dart';

void main() {
  late BancoDoApp banco;
  late RepositorioDaArvore arvores;
  late DateTime relogio;
  late int rep;

  DateTime agora() => relogio = relogio.add(const Duration(minutes: 1));

  setUp(() async {
    banco = BancoDoApp(NativeDatabase.memory());
    relogio = DateTime(2026, 12, 20, 10);
    arvores = RepositorioDaArvore(banco, agora: agora);
    rep = await RepositorioDeRepertorios(
      banco,
      agora: agora,
    ).criar(nome: 'Defesas', descricao: '', cor: CorDoRepertorio.pretas);
    await gravarLinha(arvores, rep, linhaAntesDoPlano);
  });

  tearDown(() => banco.close());

  Future<ArvoreDoRepertorio> arvore() => arvores.observarArvore(rep).first;

  /// Tudo o que está gravado, com os ids.
  Future<String> tudo() async => [
    for (final tabela in ['repertorios', 'posicoes', 'lances'])
      for (final linha
          in await banco.customSelect('SELECT * FROM $tabela').get())
        '$tabela ${linha.data}',
  ].join('\n');

  Future<String> chave([String sans = linhaAntesDoPlano]) async {
    final a = await arvore();
    return linhaDe(a, sans).chaveAtual(a);
  }

  test('a espera e o lance entram juntos; o passo seguinte, e outro lance '
      'depois da mesma espera', () async {
    final antes = await tudo();
    final primeiro = await arvores.gravarPasso(rep, await chave(), 'c5a7');
    expect(primeiro.tipo, TipoDeJogada.novo);
    expect(primeiro.criou, primeiro.esperaId);
    expect(await tudo(), isNot(antes), reason: 'também o atualizado_em');
    final a = await arvore();
    final espera = a.lancePorId(primeiro.esperaId!)!;
    final passo = a.lancePorId(primeiro.lanceId!)!;
    expect((espera.uci, espera.san, espera.ordem), ('0000', '—', 1));
    expect((passo.uci, passo.san, passo.ordem), ('c5a7', 'Ba7', 1));
    expect(passo.dePosicaoId, espera.paraPosicaoId);

    final outro = await arvores.gravarPasso(rep, await chave(), 'c8e6');
    expect(outro.esperaId, primeiro.esperaId);
    expect(outro.criou, outro.lanceId);
    expect((await arvore()).lancePorId(outro.lanceId!)!.ordem, 2);

    final gravado = await tudo();
    final igual = await arvores.gravarPasso(rep, await chave(), 'c5a7');
    expect(igual.tipo, TipoDeJogada.jaExiste);
    expect(igual.criou, isNull);
    expect(
      (igual.esperaId, igual.lanceId),
      (primeiro.esperaId, primeiro.lanceId),
    );
    expect(await tudo(), gravado);
  });

  test('ilegal e repete: nada grava', () async {
    await gravarLinhaComPlano(arvores, rep, '$linhaAntesDoPlano — Ra7');
    final antes = await tudo();
    final fim = await chave('$linhaAntesDoPlano — Ra7');
    for (final (uci, tipo) in [
      ('a7a8', TipoDeJogada.repete),
      ('c5a1', TipoDeJogada.ilegal),
      ('0000', TipoDeJogada.ilegal),
      ('', TipoDeJogada.ilegal),
    ]) {
      final r = await arvores.gravarPasso(rep, fim, uci);
      expect(r.tipo, tipo, reason: uci);
      expect((r.esperaId, r.lanceId, r.criou), (null, null, null));
    }
    expect(await tudo(), antes);
  });

  test('a cor do repertório não espera, nem ninguém na posição inicial ou '
      'fora da árvore', () async {
    final antes = await tudo();
    final naVezDaPessoa = await chave('e4');
    for (final (de, uci) in [
      (naVezDaPessoa, 'd2d4'),
      (chaveInicial, 'e7e5'),
      ('4k3/8/8/8/8/8/8/4K3 w - -', 'e8e7'),
    ]) {
      await expectLater(
        arvores.gravarPasso(rep, de, uci),
        throwsStateError,
        reason: de,
      );
    }
    await RepositorioDeRepertorios(banco, agora: agora).moverParaALixeira(rep);
    await expectLater(
      arvores.gravarPasso(rep, await chave(), 'c5a7'),
      throwsStateError,
    );
    expect(
      (await tudo()).split('\n').skip(1),
      antes.split('\n').skip(1),
      reason: 'só a linha do repertório mudou, pela lixeira',
    );
  });

  test('falha no meio: nem a espera entra', () async {
    final antes = await tudo();
    // A espera grava; o lance, não.
    await banco.customStatement(
      "CREATE TRIGGER falha BEFORE INSERT ON lances WHEN NEW.uci = 'c5a7' "
      "BEGIN SELECT RAISE(ABORT, 'disco'); END",
    );
    await expectLater(
      arvores.gravarPasso(rep, await chave(), 'c5a7'),
      throwsA(isNot(isA<StateError>())),
    );
    expect(await tudo(), antes);
    await banco.customStatement('DROP TRIGGER falha');
    final r = await arvores.gravarPasso(rep, await chave(), 'c5a7');
    expect(r.tipo, TipoDeJogada.novo);
  });

  test('apagar o que o passo criou desfaz só ele', () async {
    final antes = (await tudo()).split('\n').skip(1);
    final novo = await arvores.gravarPasso(rep, await chave(), 'c5a7');
    final comEspera = (await tudo()).split('\n').skip(1);
    final segundo = await arvores.gravarPasso(rep, await chave(), 'c8e6');
    await arvores.apagarRamo(segundo.criou!);
    expect((await tudo()).split('\n').skip(1), comEspera);
    await arvores.apagarRamo(novo.criou!);
    expect((await tudo()).split('\n').skip(1), antes);
  });

  test('apagar o plano, ou o único passo, e restaurar: tudo volta com os '
      'mesmos ids', () async {
    await gravarLinhaComPlano(arvores, rep, '$linhaComPlano h3');
    final a = await arvore();
    await arvores.gravarComentario(
      a.lances.singleWhere((l) => l.san == 'Be6').id,
      'O bispo sai.',
    );
    final cheio = (await tudo()).split('\n').skip(1).toList();
    final espera = a.lances.firstWhere((l) => l.ehEspera);
    final ultimo = a.lances.singleWhere((l) => l.san == 'Be6');
    for (final (id, quantos) in [(espera.id, 9), (ultimo.id, 3)]) {
      final ramo = await arvores.apagarRamo(id);
      expect(ramo.lances, hasLength(quantos));
      final resto = await arvore();
      for (final e in resto.lances.where((l) => l.ehEspera)) {
        expect(
          resto.lancesDe(resto.posicaoPorId(e.paraPosicaoId)!),
          isNotEmpty,
        );
      }
      await arvores.restaurarRamo(ramo);
      expect((await tudo()).split('\n').skip(1), cheio);
    }
  });

  test('o plano gravado abre igual ao da memória', () async {
    await gravarLinhaComPlano(arvores, rep, linhaComPlano);
    final a = await arvore();
    final naMemoria = arvoreComPlanos([linhaComPlano]);
    expect(
      [for (final l in a.lances) (l.uci, l.san, l.ordem)],
      [for (final l in naMemoria.lances) (l.uci, l.san, l.ordem)],
    );
    final linhas = await banco
        .customSelect(
          'SELECT COUNT(*) AS n FROM lances WHERE uci = ?',
          variables: [Variable.withString('0000')],
        )
        .getSingle();
    expect(linhas.data['n'], 4);
  });
}
