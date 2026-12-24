import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/repertorio.dart';

void main() {
  late BancoDoApp banco;
  late RepositorioDeRepertorios repo;
  // O drift grava DateTime em segundos: o relógio do teste anda de 1 em 1 min.
  late DateTime relogio;

  setUp(() {
    banco = BancoDoApp(NativeDatabase.memory());
    relogio = DateTime(2026, 12, 19, 10);
    repo = RepositorioDeRepertorios(
      banco,
      agora: () => relogio = relogio.add(const Duration(minutes: 1)),
    );
  });

  tearDown(() => banco.close());

  Future<List<Repertorio>> ativos() => repo.observarAtivos().first;

  Future<LinhaDeRepertorio> linha(int id) => (banco.select(
    banco.repertorios,
  )..where((t) => t.id.equals(id))).getSingle();

  test('criar grava limpo, com cor, datas iguais e capa vazia', () async {
    final id = await repo.criar(
      nome: '  Caro-Kann ',
      descricao: '  Tartakower e Clássica\n',
      cor: CorDoRepertorio.pretas,
    );
    final l = await linha(id);
    expect(l.nome, 'Caro-Kann');
    expect(l.descricao, 'Tartakower e Clássica');
    expect(l.cor, CorDoRepertorio.pretas);
    expect(l.criadoEm, DateTime(2026, 12, 19, 10, 1));
    expect(l.atualizadoEm, l.criadoEm);
    expect(l.capaFen, isNull);
    expect(l.apagadoEm, isNull);

    final idVazio = await repo.criar(
      nome: 'Inglesa',
      descricao: '   ',
      cor: CorDoRepertorio.brancas,
    );
    expect((await linha(idVazio)).descricao, '');
  });

  test('criar recusa nome vazio, só espaços ou longo demais', () async {
    for (final nome in ['', '   ', 'a' * 61]) {
      expect(
        () =>
            repo.criar(nome: nome, descricao: '', cor: CorDoRepertorio.brancas),
        throwsArgumentError,
        reason: '"$nome"',
      );
    }
    expect(
      () => repo.criar(
        nome: 'x',
        descricao: 'a' * 201,
        cor: CorDoRepertorio.brancas,
      ),
      throwsArgumentError,
    );
    expect(await ativos(), isEmpty);
  });

  test('nome repetido é permitido', () async {
    await repo.criar(nome: 'Caro', descricao: '', cor: CorDoRepertorio.pretas);
    await repo.criar(nome: 'Caro', descricao: '', cor: CorDoRepertorio.pretas);
    expect(await ativos(), hasLength(2));
  });

  test('editar muda nome, descrição e atualizado_em; cor e criado_em '
      'ficam', () async {
    final id = await repo.criar(
      nome: 'Caro',
      descricao: 'antiga',
      cor: CorDoRepertorio.pretas,
    );
    final antes = await linha(id);
    await repo.editar(id, nome: ' Caro-Kann ', descricao: ' nova ');
    final depois = await linha(id);
    expect(depois.nome, 'Caro-Kann');
    expect(depois.descricao, 'nova');
    expect(depois.cor, CorDoRepertorio.pretas);
    expect(depois.criadoEm, antes.criadoEm);
    expect(depois.atualizadoEm, isNot(antes.atualizadoEm));
    expect(
      () => repo.editar(id, nome: '  ', descricao: ''),
      throwsArgumentError,
    );
  });

  test('lixeira tira dos ativos sem mudar o atualizado_em; desfazer '
      'devolve como estava', () async {
    final id = await repo.criar(
      nome: 'Caro',
      descricao: 'd',
      cor: CorDoRepertorio.pretas,
    );
    await repo.criar(
      nome: 'Inglesa',
      descricao: '',
      cor: CorDoRepertorio.brancas,
    );
    final antes = await linha(id);

    await repo.moverParaALixeira(id);
    final naLixeira = await linha(id);
    expect(naLixeira.apagadoEm, isNotNull);
    expect(naLixeira.atualizadoEm, antes.atualizadoEm);
    expect([for (final r in await ativos()) r.nome], ['Inglesa']);

    await repo.desfazerLixeira(id);
    expect(await linha(id), antes);
    expect(await ativos(), hasLength(2));
  });

  test('o Stream avisa cada mudança, só com os ativos', () async {
    final retratos = <List<String>>[];
    final assinatura = repo.observarAtivos().listen(
      (lista) => retratos.add([for (final r in lista) r.nome]),
    );
    addTearDown(assinatura.cancel);
    Future<void> esperar(int n) async {
      while (retratos.length < n) {
        await Future<void>.delayed(Duration.zero);
      }
    }

    await esperar(1);
    final id = await repo.criar(
      nome: 'Caro',
      descricao: '',
      cor: CorDoRepertorio.pretas,
    );
    await esperar(2);
    await repo.moverParaALixeira(id);
    await esperar(3);
    await repo.desfazerLixeira(id);
    await esperar(4);
    expect(retratos, [
      <String>[],
      ['Caro'],
      <String>[],
      ['Caro'],
    ]);
  });

  test('editar ou mover um id que não existe é erro', () async {
    expect(() => repo.editar(99, nome: 'x', descricao: ''), throwsStateError);
    expect(() => repo.moverParaALixeira(99), throwsStateError);
  });

  test('criar com nome de 60 emojis grava', () async {
    final id = await repo.criar(
      nome: '🐴' * 60,
      descricao: '',
      cor: CorDoRepertorio.brancas,
    );
    expect((await linha(id)).nome, '🐴' * 60);
  });

  test('mover duas vezes é erro e o apagado_em é o da 1ª vez', () async {
    final id = await repo.criar(
      nome: 'Caro',
      descricao: '',
      cor: CorDoRepertorio.pretas,
    );
    await repo.moverParaALixeira(id);
    final primeira = (await linha(id)).apagadoEm;
    expect(primeira, isNotNull);
    await expectLater(repo.moverParaALixeira(id), throwsStateError);
    expect((await linha(id)).apagadoEm, primeira);
  });

  test('desfazer um id que não existe é erro', () {
    expect(() => repo.desfazerLixeira(99), throwsStateError);
  });

  test(
    'editar com nome vazio ou de 61 caracteres é erro e nada muda',
    () async {
      final id = await repo.criar(
        nome: 'Caro',
        descricao: 'd',
        cor: CorDoRepertorio.pretas,
      );
      final antes = await linha(id);
      expect(
        () => repo.editar(id, nome: '  ', descricao: 'x'),
        throwsArgumentError,
      );
      expect(
        () => repo.editar(id, nome: 'a' * 61, descricao: 'x'),
        throwsArgumentError,
      );
      expect(await linha(id), antes);
    },
  );

  test('dois na lixeira, desfazer um: só ele volta', () async {
    final a = await repo.criar(
      nome: 'A',
      descricao: '',
      cor: CorDoRepertorio.brancas,
    );
    final b = await repo.criar(
      nome: 'B',
      descricao: '',
      cor: CorDoRepertorio.brancas,
    );
    await repo.moverParaALixeira(a);
    await repo.moverParaALixeira(b);
    await repo.desfazerLixeira(b);
    expect([for (final r in await ativos()) r.nome], ['B']);
  });

  test(
    'banco num arquivo: fechar e abrir de novo mantém o repertório',
    () async {
      final pasta = Directory.systemTemp.createTempSync('icheckmate_teste');
      addTearDown(() => pasta.deleteSync(recursive: true));
      final arquivo = File('${pasta.path}/icheckmate.sqlite');
      final b1 = BancoDoApp(NativeDatabase(arquivo));
      await RepositorioDeRepertorios(b1)
          .criar(nome: 'Caro-Kann', descricao: '', cor: CorDoRepertorio.pretas);
      await b1.close();
      final b2 = BancoDoApp(NativeDatabase(arquivo));
      final lista = await RepositorioDeRepertorios(b2).observarAtivos().first;
      await b2.close();
      expect([for (final r in lista) r.nome], ['Caro-Kann']);
    },
  );

  test('o esquema está na versão 4', () {
    expect(banco.schemaVersion, 4);
  });
}
