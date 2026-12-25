// A posição montada à mão (E03): a conferência, os roques lembrados e o que
// conta como mudança.
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/linha_jogada.dart';
import 'package:icheckmate/dominio/posicao_montada.dart';
import 'package:icheckmate/dominio/texto_colado.dart';
import 'package:icheckmate/l10n/app_localizations_pt.dart';
import 'package:icheckmate/telas/montar_opcoes.dart';

Piece _peca(String letra) => Piece.fromChar(letra)!;

/// "Ke1 ke8 ph7": cada peça, com a letra do FEN, e a casa.
PosicaoMontada _com(String pecas, {Side vez = Side.white}) {
  var p = PosicaoMontada.vazia;
  for (final item in pecas.split(' ').where((i) => i.isNotEmpty)) {
    p = p.por(Square.fromName(item.substring(1)), _peca(item[0]));
  }
  return p.comAVez(vez);
}

Position _doFen(String fen) => lerTextoColado(fen).linha.atual;

void main() {
  test('cada motivo, com o texto dele e as duas cores', () {
    final textos = AppLocalizationsPt();
    const brancas = Side.white;
    const pretas = Side.black;
    for (final (pecas, vez, esperado) in [
      ('', brancas, 'Faltam os dois reis.'),
      ('Pe2', pretas, 'Faltam os dois reis.'),
      ('ke8', brancas, 'Falta o rei das brancas.'),
      ('ke8', pretas, 'Falta o rei das brancas.'),
      ('Ke1 Pa8', brancas, 'Falta o rei das pretas.'),
      ('Ke4 ke5', brancas, 'Os reis não podem ficar lado a lado.'),
      ('Ke4 kf5', pretas, 'Os reis não podem ficar lado a lado.'),
      ('Ke1 ke8 Pa8', brancas, 'Peão não pode ficar na 1ª nem na 8ª fileira.'),
      ('Ke1 ke8 pa1', pretas, 'Peão não pode ficar na 1ª nem na 8ª fileira.'),
      (
        'Ke1 kh8 Rh1',
        brancas,
        'As pretas estão em xeque, mas quem joga são as brancas.',
      ),
      (
        'Kh1 ke8 rh8',
        pretas,
        'As brancas estão em xeque, mas quem joga são as pretas.',
      ),
      ('Ke1 ka8 ra1 rh1', brancas, 'Este xeque não acontece numa partida.'),
      ('Ka1 ke8 Re1 Bb5 Nd6', pretas, 'Este xeque não acontece numa partida.'),
    ]) {
      final (:posicao, :motivo) = _com(pecas, vez: vez).conferir();
      expect(posicao, isNull, reason: pecas);
      expect(textoDoMotivo(textos, motivo!), esperado, reason: pecas);
    }
  });

  test('valem: xeque em quem joga, mate, afogamento e só os dois reis', () {
    for (final (pecas, vez) in [
      ('Ke1 kh8 Rh1', Side.black),
      ('Kg6 kh8 Rh1 Qg7', Side.black),
      ('Kb6 ka8 Qc7', Side.black),
      ('Ke1 ke8', Side.white),
    ]) {
      expect(_com(pecas, vez: vez).conferir().motivo, isNull, reason: pecas);
    }
  });

  test('um rei por cor: o 2º tira o 1º; pôr é sempre pôr', () {
    var p = _com('Ke1 ke8 Ka4');
    expect(p.pecas, {Square.a4: _peca('K'), Square.e8: _peca('k')});
    p = p.por(Square.a4, _peca('K')).por(Square.b2, _peca('P'));
    p = p.por(Square.b2, _peca('P'));
    expect(p.pecas[Square.a4], _peca('K'));
    expect(p.pecas[Square.b2], _peca('P'));
    // No lugar da que estiver: o rei preto sai.
    p = p.por(Square.e8, _peca('K'));
    expect(p.pecas, {Square.e8: _peca('K'), Square.b2: _peca('P')});
    expect(p.tirar(Square.b2).tirar(Square.c3).pecas, hasLength(1));
  });

  test('mover: leva a peça e tira a que estiver lá; na mesma casa ou de uma '
      'casa vazia, nada muda', () {
    final p = _com('Ke1 ke8 Rh1 rh8');
    expect(p.mover(Square.h1, Square.h8).pecas, {
      Square.e1: _peca('K'),
      Square.e8: _peca('k'),
      Square.h8: _peca('R'),
    });
    expect(p.mover(Square.h1, Square.h1).igualA(p), isTrue);
    expect(p.mover(Square.e1, Square.e1).igualA(p), isTrue);
    expect(p.mover(Square.a4, Square.e1).igualA(p), isTrue);
  });

  test('roque: só com o rei e a torre no lugar; a escolha é lembrada, e '
      'desligar vale', () {
    const k = RoqueDaPosicao.brancasCurto;
    const q = RoqueDaPosicao.brancasLongo;
    final inicial = PosicaoMontada.inicial;
    expect(inicial.roques, RoqueDaPosicao.values.toSet());
    final semRei = inicial.mover(Square.e1, Square.e2);
    expect(semRei.podeTer(k), isFalse);
    expect(semRei.roques, {
      RoqueDaPosicao.pretasCurto,
      RoqueDaPosicao.pretasLongo,
    });
    // Impossível, o toque não muda a escolha.
    final devolvido = semRei.trocarRoque(k).mover(Square.e2, Square.e1);
    expect(devolvido.pecas, isNot(contains(Square.e2)));
    expect(devolvido.roques, contains(k));
    final semTorre = inicial.tirar(Square.a1);
    expect(semTorre.roques, isNot(contains(q)));
    expect(semTorre.por(Square.a1, _peca('r')).podeTer(q), isFalse);
    expect(semTorre.por(Square.a1, _peca('R')).roques, contains(q));

    final sem = inicial.trocarRoque(k);
    expect(sem.roques, isNot(contains(k)));
    expect(sem.igualA(inicial), isFalse);
    expect(sem.trocarRoque(k).igualA(inicial), isTrue);
    expect(sem.conferir().posicao!.fen, contains(' w Qkq - 0 1'));
    // Montada do zero, o roque é possível e está desligado.
    final doZero = _com('Ke1 ke8 Rh1');
    expect(doZero.podeTer(k), isTrue);
    expect(doZero.roques, isEmpty);
    expect(doZero.trocarRoque(k).conferir().posicao!.fen, contains(' w K - '));
  });

  test('igual à inicial vira a linha inicial; sem os roques, não', () {
    final montada = PosicaoMontada.vazia.igualA(PosicaoMontada.inicial);
    expect(montada, isFalse);
    final posicao = PosicaoMontada.inicial.conferir().posicao!;
    expect(identical(posicao, Chess.initial), isTrue);
    expect(LinhaJogada.de(posicao).saiDaInicial, isTrue);
    var semRoques = PosicaoMontada.inicial;
    for (final roque in RoqueDaPosicao.values) {
      semRoques = semRoques.trocarRoque(roque);
    }
    final outra = LinhaJogada.de(semRoques.conferir().posicao!);
    expect(outra.saiDaInicial, isFalse);
  });

  test('pretas a jogar: as fichas começam em "1… "', () {
    final posicao = _com('Ke1 ke8 ph7', vez: Side.black).conferir().posicao!;
    final linha = LinhaJogada.de(posicao).jogar(Move.parse('h7h5')!)!;
    expect(linha.fichas, ['1… h5']);
  });

  test('sem mudança é sem mudança: com en passant, contadores e roque fora do '
      'comum', () {
    for (final (fen, roques) in [
      ('rnbqkbnr/ppp1pppp/8/8/3pP3/5N2/PPPP1PPP/RNBQKB1R b KQkq e3 0 3', 4),
      ('4k3/8/8/8/8/8/8/1R2K2R w KQ - 12 60', 1), // a torre de b1 é Chess960
      ('4k3/8/8/8/8/8/8/5KR1 w G - 0 1', 0),
    ]) {
      final posicao = _doFen(fen);
      final p = PosicaoMontada.de(posicao);
      expect(p.roques, hasLength(roques), reason: fen);
      expect(p.vez, posicao.turn);
      expect(p.igualA(PosicaoMontada.de(posicao)), isTrue);
      expect(p.conferir().motivo, isNull, reason: fen);
      expect(p.conferir().posicao!.epSquare, isNull);
      // Tirar e devolver também.
      final de = p.pecas.keys.first;
      expect(p.tirar(de).igualA(p), isFalse);
      expect(p.tirar(de).por(de, p.pecas[de]!).igualA(p), isTrue);
      expect(p.comAVez(p.vez.opposite).igualA(p), isFalse);
    }
  });

  test('uma peça que veio de promoção ("Q~") é igual a outra posta à mão', () {
    final p = PosicaoMontada.de(_doFen('4k3/8/8/8/8/8/8/Q~3K3 w - - 0 1'));
    expect(p.tirar(Square.a1).por(Square.a1, _peca('Q')).igualA(p), isTrue);
  });
}
