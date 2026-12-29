// O nome embaixo de um lance sugerido e o texto gravado do rating (R09b).
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/rating_dos_adversarios.dart';
import 'package:icheckmate/dominio/variante_do_lance.dart';

import '../apoio/arvore_de_teste.dart';

final _base = BaseDeAberturas.deTsv(const [
  "B00\tKing's Pawn Game\t1. e4",
  'B10\tCaro-Kann Defense\t1. e4 c6',
  'B12\tCaro-Kann Defense: Advance Variation\t1. e4 c6 2. d4 d5 3. e5',
  'B12\tCaro-Kann Defense: Advance Variation, Botvinnik-Carls Defense\t'
      '1. e4 c6 2. d4 d5 3. e5 c5',
  'B01\tScandinavian Defense\t1. e4 d5',
]);

/// Do [lance] jogado depois de [antes] (em SAN).
VarianteDoLance? _de(String antes, String lance) {
  final sans = antes.isEmpty ? <String>[] : antes.split(' ');
  return varianteDoLance(_base, [
    chaveInicial,
    for (var n = 1; n <= sans.length; n++)
      chaveDepoisDe(sans.take(n).join(' ')),
  ], chaveDepoisDe([...sans, lance].join(' ')));
}

void main() {
  test('outra abertura: o nome inteiro', () {
    expect(_de('e4', 'c6'), (nome: 'Caro-Kann Defense', segue: false));
    expect(_de('e4', 'd5'), (nome: 'Scandinavian Defense', segue: false));
  });

  test('outra variante da mesma abertura: só a ramificação', () {
    expect(_de('e4 c6 d4 d5', 'e5'), (nome: 'Advance Variation', segue: false));
  });

  test('a ramificação de agora mais alguma coisa: só o que vem depois', () {
    expect(_de('e4 c6 d4 d5 e5', 'c5'), (
      nome: 'Botvinnik-Carls Defense',
      segue: false,
    ));
  });

  test('a mesma variante: segue nela; sem variante, nada', () {
    expect(_de('e4 c6 d4 d5 e5', 'Bf5'), (
      nome: 'Advance Variation',
      segue: true,
    ));
    expect(_de('e4 c6', 'd4'), isNull);
    expect(_de('', 'a3'), isNull);
  });

  test('o texto gravado do rating nunca muda de nome; outro: sem escolha', () {
    expect(
      [for (final f in FaixaDeRating.values) f.texto],
      [
        'ate-1200', '1200-1400', '1400-1600', '1600-1800', '1800-2000', //
        '2000-2200', '2200-ou-mais',
      ],
    );
    for (final f in FaixaDeRating.values) {
      expect(faixaDoTexto(f.texto), f);
    }
    // Os de antes da R12.
    expect(
      [
        for (final antigo in [
          'ate-1400', '1400-1700', '1700-2000', '2000-ou-mais', //
        ])
          faixaDoTexto(antigo),
      ],
      [
        FaixaDeRating.de1200a1399,
        FaixaDeRating.de1400a1599,
        FaixaDeRating.de1800a1999,
        FaixaDeRating.de2000a2199,
      ],
    );
    expect(ratingDeFabrica, FaixaDeRating.de1400a1599);
    for (final outro in [null, '', '1400', 3]) {
      expect(faixaDoTexto(outro), isNull);
    }
  });
}
