/// O que as etapas da ferramenta dos níveis (C02b1) dividem.
library;

import 'package:icheckmate/dominio/tabela_de_niveis.dart';

/// Falha com uma mensagem para quem lê o log.
class ErroDosNiveis implements Exception {
  const ErroDosNiveis(this.mensagem);

  final String mensagem;

  @override
  String toString() => mensagem;
}

/// Um ritmo e uma faixa de rating: as partidas são sorteadas por célula.
typedef Celula = ({RitmoDaTabela ritmo, int faixa});

/// Sempre nesta ordem, que é a da tabela.
final celulas = <Celula>[
  for (final ritmo in RitmoDaTabela.values)
    for (var faixa = 0; faixa < faixasDaTabela; faixa++)
      (ritmo: ritmo, faixa: faixa),
];

String nomeDoRitmo(RitmoDaTabela ritmo) => switch (ritmo) {
  RitmoDaTabela.blitz => 'Blitz',
  RitmoDaTabela.rapida => 'Rápida',
};

String nomeDaCelula(Celula celula) =>
    '${nomeDoRitmo(celula.ritmo)} ${textoDaFaixa(celula.faixa)}';

/// Falha dizendo quais células de [quantas] (na ordem de [celulas]) estão
/// zeradas.
void exigirTodasAsCelulas(List<int> quantas, String oQue) {
  final vazias = [
    for (final (i, celula) in celulas.indexed)
      if (quantas[i] == 0) nomeDaCelula(celula),
  ];
  if (vazias.isNotEmpty) {
    throw ErroDosNiveis('Sem nenhuma partida $oQue em: ${vazias.join(', ')}');
  }
}
