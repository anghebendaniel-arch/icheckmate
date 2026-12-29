/// O rating dos adversários que a pessoa escolheu em "Montar com ajuda" (R09b),
/// uma das faixas da base de lances.
library;

import 'base_de_lances.dart';

/// A que vem marcada, e a da lista de aberturas enquanto não há escolha.
const ratingDeFabrica = FaixaDeRating.de1400a1599;

extension TextoDaFaixa on FaixaDeRating {
  /// O texto gravado nas preferências: nunca renomear.
  String get texto => switch (this) {
    FaixaDeRating.ate1199 => 'ate-1200',
    FaixaDeRating.de1200a1399 => '1200-1400',
    FaixaDeRating.de1400a1599 => '1400-1600',
    FaixaDeRating.de1600a1799 => '1600-1800',
    FaixaDeRating.de1800a1999 => '1800-2000',
    FaixaDeRating.de2000a2199 => '2000-2200',
    FaixaDeRating.de2200 => '2200-ou-mais',
  };
}

/// As quatro faixas de antes da R12, que as preferências ainda podem ter: a nova
/// mais parecida.
const _antigas = {
  'ate-1400': FaixaDeRating.de1200a1399,
  '1400-1700': FaixaDeRating.de1400a1599,
  '1700-2000': FaixaDeRating.de1800a1999,
  '2000-ou-mais': FaixaDeRating.de2000a2199,
};

/// Nulo sem escolha, ou com um texto desconhecido.
FaixaDeRating? faixaDoTexto(Object? texto) =>
    FaixaDeRating.values.where((f) => f.texto == texto).firstOrNull ??
    _antigas[texto];
