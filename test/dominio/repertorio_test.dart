import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/repertorio.dart';

int _proximoId = 1;

Repertorio _r(
  String nome, {
  String descricao = '',
  CorDoRepertorio cor = CorDoRepertorio.brancas,
  DateTime? criadoEm,
  int? id,
}) {
  final data = criadoEm ?? DateTime(2026, 12, 19);
  return Repertorio(
    id: id ?? _proximoId++,
    nome: nome,
    descricao: descricao,
    cor: cor,
    criadoEm: data,
    atualizadoEm: data,
  );
}

List<String> _nomes(List<Repertorio> lista) => [for (final r in lista) r.nome];

void main() {
  group('nome e descrição', () {
    test('limites: 60 no nome e 200 na descrição', () {
      expect(limiteDoNome, 60);
      expect(limiteDaDescricao, 200);
      expect(nomeValido('a' * 60), isTrue);
      expect(nomeValido('a' * 61), isFalse);
      expect(descricaoValida('a' * 200), isTrue);
      expect(descricaoValida('a' * 201), isFalse);
    });

    test('espaços das pontas saem e não contam no limite', () {
      expect(limparNome('  Caro-Kann \n'), 'Caro-Kann');
      expect(nomeValido('  ${'a' * 60}  '), isTrue);
      expect(limparDescricao('  linha 1\nlinha 2  '), 'linha 1\nlinha 2');
      expect(descricaoValida(' ${'a' * 200} '), isTrue);
    });

    test('nome vazio ou só com espaços não vale; descrição vazia vira ""', () {
      expect(nomeValido(''), isFalse);
      expect(nomeValido('   '), isFalse);
      expect(nomeValido('\t\n'), isFalse);
      expect(nomeValido(' x '), isTrue);
      expect(limparDescricao('   '), '');
      expect(descricaoValida(''), isTrue);
    });
  });

  group('normalizar', () {
    test('minúsculas e sem acento, com todas as letras da lista', () {
      expect(
        normalizar('ÁÀÂÃÄ ÉÈÊË ÍÌÎÏ ÓÒÔÕÖ ÚÙÛÜ Ç Ñ'),
        'aaaaa eeee iiii ooooo uuuu c n',
      );
      expect(
        normalizar('áàâãä éèêë íìîï óòôõö úùûü ç ñ'),
        'aaaaa eeee iiii ooooo uuuu c n',
      );
      expect(normalizar('Índia do Rei'), 'india do rei');
      expect(normalizar('Caro-Kann 1.e4'), 'caro-kann 1.e4');
    });
  });

  group('ordem', () {
    test('alfabética sem diferença de maiúscula e acento', () {
      final lista = filtrarEOrdenar([
        _r('Índia do Rei'),
        _r('caro-Kann'),
        _r('Abert. Inglesa'),
        _r('Defesa Siciliana'),
      ]);
      expect(_nomes(lista), [
        'Abert. Inglesa',
        'caro-Kann',
        'Defesa Siciliana',
        'Índia do Rei',
      ]);
    });

    test('nomes iguais: o mais antigo primeiro; mesma data, o menor id', () {
      final novo = _r('Caro', criadoEm: DateTime(2026, 12, 20), id: 1);
      final velho = _r('caro', criadoEm: DateTime(2026, 12, 18), id: 2);
      final mesmaData1 = _r('CARO', criadoEm: DateTime(2026, 12, 19), id: 3);
      final mesmaData2 = _r('Caró', criadoEm: DateTime(2026, 12, 19), id: 4);
      final lista = filtrarEOrdenar([mesmaData2, novo, mesmaData1, velho]);
      expect([for (final r in lista) r.id], [2, 3, 4, 1]);
    });
  });

  group('filtro e pesquisa', () {
    final inglesa = _r(
      'Abert. Inglesa',
      descricao: 'Sistema com g3 e Bg2 contra tudo',
    );
    final caro = _r('Caro-Kann', cor: CorDoRepertorio.pretas);
    final india = _r(
      'Índia do Rei',
      descricao: 'Contra d4, c4 e Nf3',
      cor: CorDoRepertorio.pretas,
    );
    final todos = [india, inglesa, caro];

    test('por cor', () {
      expect(_nomes(filtrarEOrdenar(todos)), [
        'Abert. Inglesa',
        'Caro-Kann',
        'Índia do Rei',
      ]);
      expect(_nomes(filtrarEOrdenar(todos, cor: FiltroDeCor.brancas)), [
        'Abert. Inglesa',
      ]);
      expect(_nomes(filtrarEOrdenar(todos, cor: FiltroDeCor.pretas)), [
        'Caro-Kann',
        'Índia do Rei',
      ]);
    });

    test('pesquisa no nome e na descrição, em qualquer parte, sem acento', () {
      expect(_nomes(filtrarEOrdenar(todos, pesquisa: 'india')), [
        'Índia do Rei',
      ]);
      expect(_nomes(filtrarEOrdenar(todos, pesquisa: 'ÍNDIA')), [
        'Índia do Rei',
      ]);
      expect(_nomes(filtrarEOrdenar(todos, pesquisa: 'kann')), ['Caro-Kann']);
      expect(_nomes(filtrarEOrdenar(todos, pesquisa: 'bg2')), [
        'Abert. Inglesa',
      ]);
      expect(_nomes(filtrarEOrdenar(todos, pesquisa: 'contra')), [
        'Abert. Inglesa',
        'Índia do Rei',
      ]);
    });

    test('espaços nas pontas da pesquisa não contam; os do meio contam', () {
      expect(_nomes(filtrarEOrdenar(todos, pesquisa: '  caro  ')), [
        'Caro-Kann',
      ]);
      expect(filtrarEOrdenar(todos, pesquisa: '   '), hasLength(3));
      expect(_nomes(filtrarEOrdenar(todos, pesquisa: 'do rei')), [
        'Índia do Rei',
      ]);
      expect(filtrarEOrdenar(todos, pesquisa: 'dorei'), isEmpty);
    });

    test('cor e pesquisa juntas; nada achado é lista vazia', () {
      expect(
        _nomes(
          filtrarEOrdenar(todos, cor: FiltroDeCor.pretas, pesquisa: 'contra'),
        ),
        ['Índia do Rei'],
      );
      expect(
        filtrarEOrdenar(todos, cor: FiltroDeCor.brancas, pesquisa: 'caro'),
        isEmpty,
      );
    });
  });

  group('limites contados como a pessoa vê', () {
    test('nome de 60 emojis vale e de 61 não', () {
      expect(nomeValido('🐴' * 60), isTrue);
      expect(nomeValido('🐴' * 61), isFalse);
    });
    test('descrição de 200 emojis vale e de 201 não', () {
      expect(descricaoValida('🐴' * 200), isTrue);
      expect(descricaoValida('🐴' * 201), isFalse);
    });
    test('emoji composto conta 1', () {
      expect(nomeValido('👨‍👩‍👧' * 60), isTrue);
      expect(nomeValido('👨‍👩‍👧' * 61), isFalse);
    });
  });
}
