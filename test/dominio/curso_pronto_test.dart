// Os repertórios prontos (R05): o catálogo de verdade, os 10 arquivos lidos
// com o leitor do app e a regra do "já tenho".
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/curso_pronto.dart';
import 'package:icheckmate/dominio/plano.dart';
import 'package:icheckmate/dominio/esperas_do_rei.dart';
import 'package:icheckmate/dominio/repertorio.dart';

import '../apoio/arvores_sorteadas.dart';

const _pasta = 'assets/repertorios';
final _json = File('$_pasta/catalogo.json').readAsStringSync();

/// O catálogo com o 1º curso mudado.
String _com(void Function(Map<String, Object?> curso) mudar) {
  final dados = jsonDecode(_json) as List<Object?>;
  mudar(dados.first! as Map<String, Object?>);
  return jsonEncode(dados);
}

Repertorio _repertorio(
  int id, {
  String nome = 'Caro-Kann Defense',
  CorDoRepertorio cor = CorDoRepertorio.pretas,
  int dia = 1,
}) => Repertorio(
  id: id,
  nome: nome,
  descricao: '',
  cor: cor,
  criadoEm: DateTime(2026),
  atualizadoEm: DateTime(2026, 1, dia),
);

void main() {
  final cursos = lerCatalogo(_json);

  test('10 cursos, 4 de brancas e depois 6 de pretas; ids, nomes e arquivos '
      'sem repetir, e nenhum .pgn de fora', () {
    expect(
      [for (final c in cursos) c.ordem],
      [for (var i = 1; i <= 10; i++) i],
    );
    expect(
      [for (final c in cursos) c.cor],
      [
        for (var i = 0; i < 4; i++) CorDoRepertorio.brancas,
        for (var i = 0; i < 6; i++) CorDoRepertorio.pretas,
      ],
    );
    expect({for (final c in cursos) c.id}, hasLength(10));
    expect({for (final c in cursos) c.nome}, hasLength(10));
    for (final c in cursos) {
      expect(nomeValido(c.nome), isTrue, reason: c.id);
      expect(c.nome, limparNome(c.nome), reason: c.id);
      expect(c.capitulos, hasLength(3), reason: c.id);
    }
    expect(
      {for (final c in cursos) c.arquivo},
      {
        for (final f in Directory(_pasta).listSync())
          if (f.path.endsWith('.pgn')) f.uri.pathSegments.last,
      },
    );
    expect(
      [
        for (final c in cursos)
          if (c.origem == OrigemDoCurso.iCheckmate) c.id,
      ],
      ['najdorf', 'french'],
    );
  });

  test('a ordem é a do campo, não a do arquivo', () {
    expect(lerCatalogo(_com((c) => c['ordem'] = 11)).last.id, 'italian');
  });

  test('campo que falta, de outro tipo ou com valor desconhecido: '
      'FormatException', () {
    final campos =
        (jsonDecode(_json) as List<Object?>).first! as Map<String, Object?>;
    for (final campo in campos.keys) {
      expect(
        () => lerCatalogo(_com((c) => c.remove(campo))),
        throwsFormatException,
        reason: campo,
      );
    }
    for (final mudar in <void Function(Map<String, Object?>)>[
      (c) => c['cor'] = 'verdes',
      (c) => c['nivel'] = 'mestre',
      (c) => c['origem'] = 'openRep',
      (c) => c['ordem'] = '1',
      (c) => (c['capa']! as Map).remove('ultimo_lance'),
      (c) => (c['conferencia']! as Map).remove('planos'),
      (c) => ((c['capitulos']! as List).first as Map).remove('texto'),
      (c) => c['capitulos'] = ['Giuoco Piano'],
    ]) {
      expect(() => lerCatalogo(_com(mudar)), throwsFormatException);
    }
    expect(() => lerCatalogo('{}'), throwsFormatException);
    expect(() => lerCatalogo('[1]'), throwsFormatException);
    expect(() => lerCatalogo('['), throwsFormatException);
  });

  for (final c in cursos) {
    test('${c.nome}: sem avisos, com os números do catálogo, planos em ordem '
        'e a capa na árvore', () {
      final bytes = File('$_pasta/${c.arquivo}').readAsBytesSync();
      final (:lido, :comPlanos, :falha) = lerPgnComPlanos(bytes);
      expect(falha, isNull);
      expect(lido.avisos, isEmpty);
      expect(
        RegExp(r'^\[Event ', multiLine: true).allMatches(utf8.decode(bytes)),
        hasLength(c.jogos),
      );
      expect(comPlanos.keys, [c.cor], reason: 'nada a trocar na outra cor');
      final PgnComPlanos(lido: curso, :planos) = comPlanos[c.cor]!;
      expect(curso.avisos, isEmpty);
      expect(planos, c.planos);
      expect(curso.totalDePosicoes, c.posicoes);
      expect(
        curso.lances.where((l) => vezDaCor(l.chaveDeOrigem, c.cor)),
        hasLength(c.lancesDaPessoa),
      );
      expect(
        curso.lances.where((l) => l.comentario != null),
        hasLength(c.explicacoes),
      );
      conferirPlanos(curso, c.cor, reason: c.id);
      expect(
        curso.lances.where(
          (l) =>
              l.chaveDeDestino == c.chaveDaCapa && l.uci == c.ultimoLanceDaCapa,
        ),
        isNotEmpty,
      );
      expect(c.chaveDaCapa, isNot(chaveInicial));
    });
  }

  test('"já tenho": o mesmo nome e a mesma cor; com dois, o mudado por último '
      'e, no empate, o de maior id', () {
    final curso = cursos.singleWhere((c) => c.id == 'caro-kann');
    int? achado(List<Repertorio> ativos) =>
        repertorioDoCurso(curso, ativos)?.id;
    expect(achado([]), isNull);
    expect(achado([_repertorio(1, cor: CorDoRepertorio.brancas)]), isNull);
    expect(achado([_repertorio(1, nome: 'caro-kann defense')]), isNull);
    expect(achado([_repertorio(1, nome: 'Caro-Kann')]), isNull);
    expect(achado([_repertorio(1)]), 1);
    expect(achado([_repertorio(1, dia: 3), _repertorio(2, dia: 2)]), 1);
    expect(achado([_repertorio(2, dia: 2), _repertorio(1, dia: 3)]), 1);
    expect(achado([_repertorio(4), _repertorio(7), _repertorio(5)]), 7);
  });
}
