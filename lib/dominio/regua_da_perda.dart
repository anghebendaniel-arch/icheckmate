/// A régua da perda (E06): quanto um lance custa a quem o joga, pela chance de
/// ganhar, e a gravidade disso. Os cortes são os da análise do Lichess. Só
/// compare avaliações de buscas do mesmo tempo.
library;

import 'package:dartchess/dartchess.dart' show Side;

import 'saida_do_motor.dart';

/// Da mais grave para a menos.
enum Gravidade {
  erroGrave(15),
  erro(10),
  imprecisao(5);

  const Gravidade(this.corte);

  /// Quantos pontos perdidos, ou mais.
  final double corte;

  /// A de [pontos] perdidos; nula abaixo do menor corte: o lance não aparece.
  static Gravidade? de(double pontos) =>
      values.where((g) => pontos >= g.corte).firstOrNull;
}

/// Com esta perda ou mais na busca curta, as duas posições são refeitas com a
/// longa.
const corteDaSuspeita = 2.5;

/// Quantas posições (nós) o motor olha em cada busca da análise completa e da
/// tabela por rating (C02b1): `go nodes`, e não tempo, para o celular e o
/// Actions darem o mesmo número. Na bancada, 30 mil acharam os mesmos erros que
/// 1 s inteiro (79 e 83 em 660 lances). Mudou aqui, a tabela tem de ser gerada
/// de novo: o leitor dela recusa a feita com outro número.
const nosPorPosicao = 30000;

/// A queda da chance de ganhar de [lado], em pontos de 0 a 100, da avaliação
/// de [antes] do lance dele para a de [depois]; nunca negativa.
double pontosPerdidos(Avaliacao antes, Avaliacao depois, {required Side lado}) {
  final queda = (antes.parteBranca - depois.parteBranca) * 100;
  final perda = lado == Side.white ? queda : -queda;
  return perda > 0 ? perda : 0;
}

/// Como a tela diz a perda.
enum TipoDaPerda {
  /// A avaliação de antes e a de depois.
  avaliacao,

  /// O adversário passa a ter mate.
  levaMate,

  /// Só quem joga tinha mate.
  perdeOMate,
}

/// O tipo da perda e as avaliações, do lado das brancas (R09d): a tela as
/// escreve com o texto das caixas.
typedef PerdaNaTela = ({TipoDaPerda tipo, Avaliacao antes, Avaliacao depois});

PerdaNaTela perdaNaTela(
  Avaliacao antes,
  Avaliacao depois, {
  required Side lado,
}) {
  final sinal = lado == Side.white ? 1 : -1;
  final tipo = (depois.mateEm ?? 0) * sinal < 0
      ? TipoDaPerda.levaMate
      : antes.mateEm != null || depois.mateEm != null
      ? TipoDaPerda.perdeOMate
      : TipoDaPerda.avaliacao;
  return (tipo: tipo, antes: antes, depois: depois);
}
