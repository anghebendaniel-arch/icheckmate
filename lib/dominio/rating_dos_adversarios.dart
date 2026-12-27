/// O rating dos adversários que a pessoa escolheu em "Montar com ajuda" (R09b),
/// uma das faixas da base de lances.
library;

import 'base_de_lances.dart';

/// A que vem marcada, e a da lista de aberturas enquanto não há escolha.
const ratingDeFabrica = FaixaDeRating.de1400a1699;

extension TextoDaFaixa on FaixaDeRating {
  /// O texto gravado nas preferências: nunca renomear.
  String get texto => switch (this) {
    FaixaDeRating.ate1399 => 'ate-1400',
    FaixaDeRating.de1400a1699 => '1400-1700',
    FaixaDeRating.de1700a1999 => '1700-2000',
    FaixaDeRating.de2000 => '2000-ou-mais',
  };
}

/// Nulo sem escolha, ou com um texto desconhecido.
FaixaDeRating? faixaDoTexto(Object? texto) =>
    FaixaDeRating.values.where((f) => f.texto == texto).firstOrNull;
