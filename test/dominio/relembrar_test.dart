// A passagem do lance 1 até o lance novo (R14b), sem tela.
import 'package:dartchess/dartchess.dart' show Move;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/relembrar.dart';
import 'package:icheckmate/dominio/repertorio.dart';

List<LanceDaMontagem> _linha(String sans) {
  var chave = chaveInicial;
  return [
    for (final san in sans.split(' '))
      () {
        final lance = lanceDaMontagem(
          chave,
          posicaoDaChave(chave).parseSan(san)!,
        )!;
        chave = lance.destino;
        return lance;
      }(),
  ];
}

void main() {
  final linha = _linha('e4 c6 d4 d5 e5');
  final arvore = ArvoreDoRepertorio.vazia.comLances([
    ...linha,
    ..._linha('e4 c6 d4 g6'),
  ]);

  test(
    'de pretas: o app joga os das brancas, a pessoa os dela, e a linha acaba '
    'no lance do adversário',
    () {
      final r = Relembrar(
        linha: linha,
        cor: CorDoRepertorio.pretas,
        arvore: arvore,
      );
      expect(r.total, 2);
      expect(r.vezDaPessoa, isFalse);
      r.jogarDoAdversario();
      expect((r.ultimoNumerado, r.daVezNumerado), ('1. e4', '1… c6'));
      expect(r.vezDaPessoa, isTrue);
      expect(r.responder(Move.parse('c7c6')!), LanceRelembrado.certo);
      expect(r.feitos, 1);
      r.jogarDoAdversario();

      // Errado, ilegal ou outro guardado: a posição não muda.
      expect(r.responder(Move.parse('e7e6')!), LanceRelembrado.errado);
      expect(r.responder(Move.parse('c8h3')!), isNull);
      expect(r.responder(Move.parse('g7g6')!), LanceRelembrado.tambemGuardado);
      expect(r.jogados, 3);
      expect(r.responder(Move.parse('d7d5')!), LanceRelembrado.certo);
      expect(r.acabou, isFalse);
      r.jogarDoAdversario();
      expect(r.acabou, isTrue);
      expect(r.vezDaPessoa, isFalse);
      expect(r.chave, linha.last.destino);
      expect(r.fichas, hasLength(5));
    },
  );

  test('de brancas, a pessoa começa; sem lance dela antes, não há o que '
      'relembrar', () {
    final r = Relembrar(
      linha: _linha('d4 d5'),
      cor: CorDoRepertorio.brancas,
      arvore: ArvoreDoRepertorio.vazia,
    );
    expect(r.vezDaPessoa, isTrue);
    expect(r.ultimoNumerado, isNull);
    expect(r.total, 1);
    expect(
      Relembrar(
        linha: _linha('e4'),
        cor: CorDoRepertorio.pretas,
        arvore: arvore,
      ).total,
      0,
    );
  });
}
