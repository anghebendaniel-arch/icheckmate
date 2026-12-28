/// O relatório da tabela por rating (C02b1), em Markdown.
library;

import 'dart:math' as math;

import 'package:icheckmate/dominio/medidas_da_partida.dart';
import 'package:icheckmate/dominio/regua_da_perda.dart';
import 'package:icheckmate/dominio/tabela_de_niveis.dart';

import '../base_de_lances/relatorio.dart' show milhar;
import 'analise.dart';
import 'comum.dart';
import 'sorteio.dart';
import 'tabela.dart';

/// A pessoa de "separa os ratings?".
const ratingDoTeste = 1500;
const partidasDoTeste = 300;

/// A bancada do chat (28/12/2026), blitz e rápida juntos, em 100 casos.
/// [faixas]: as da tabela que cobrem os mesmos ratings.
const _bancada = [
  (
    ratings: '1000 a 1199',
    faixas: [1],
    taxas: [16.2, 20.0, 5.7, 10.3, 49.0, 70.0, 30.0],
  ),
  (
    ratings: '1200 a 1399',
    faixas: [2],
    taxas: [12.7, 17.4, 6.6, 8.4, 54.0, 73.0, 27.0],
  ),
  (
    ratings: '1400 a 1599',
    faixas: [3],
    taxas: [8.3, 14.4, 9.0, 6.7, 60.0, 72.0, 28.0],
  ),
  (
    ratings: '1600 a 1799',
    faixas: [4],
    taxas: [6.3, 15.1, 7.6, 6.3, 56.0, 77.0, 23.0],
  ),
  (
    ratings: '1800 a 1999',
    faixas: [5],
    taxas: [3.4, 11.7, 6.6, 4.4, 66.0, 79.0, 21.0],
  ),
  (
    ratings: '2000 a 2300',
    faixas: [6, 7],
    taxas: [2.6, 8.7, 5.4, 3.2, 66.0, 80.0, 20.0],
  ),
];

/// As medidas da bancada, na ordem das taxas dela.
const _medidasDaBancada = [
  MedidaDaPartida.abertura,
  MedidaDaPartida.meioJogo,
  MedidaDaPartida.finalDaPartida,
  MedidaDaPartida.errosGraves,
  MedidaDaPartida.punir,
  MedidaDaPartida.converter,
  MedidaDaPartida.salvar,
];

String nomeDaMedida(MedidaDaPartida medida) => switch (medida) {
  MedidaDaPartida.abertura => 'Abertura',
  MedidaDaPartida.meioJogo => 'Meio-jogo',
  MedidaDaPartida.finalDaPartida => 'Final',
  MedidaDaPartida.errosGraves => 'Erros graves',
  MedidaDaPartida.punir => 'Punir erros',
  MedidaDaPartida.converter => 'Converter vantagem',
  MedidaDaPartida.salvar => 'Salvar posição perdida',
  MedidaDaPartida.relogio => 'Relógio',
};

String _oQueConta(MedidaDaPartida medida) => switch (medida) {
  MedidaDaPartida.abertura =>
    'lances que perdem 10 pontos ou mais, entre os 10 primeiros',
  MedidaDaPartida.meioJogo =>
    'lances que perdem 10 pontos ou mais, do 11º em diante, fora do final',
  MedidaDaPartida.finalDaPartida =>
    'lances que perdem 10 pontos ou mais, do 11º em diante, com 6 peças ou '
        'menos',
  MedidaDaPartida.errosGraves => 'lances que perdem 15 pontos ou mais',
  MedidaDaPartida.punir =>
    'respostas que perdem menos de 5 pontos, depois de um erro grave do '
        'adversário',
  MedidaDaPartida.converter => 'vitórias, entre as partidas com +3.0 ou mais',
  MedidaDaPartida.salvar =>
    'vitórias e empates, entre as partidas com −3.0 ou menos',
  MedidaDaPartida.relogio =>
    'lances pensados com menos de 10% do tempo inicial',
};

String _numero(double valor, [int casas = 1]) =>
    valor.toStringAsFixed(casas).replaceFirst('.', ',');

String _porCento(double? taxa) => taxa == null ? '—' : _numero(taxa * 100);

String _duracao(int milissegundos) {
  final segundos = (milissegundos / 1000).round();
  return segundos < 60
      ? '$segundos s'
      : '${segundos ~/ 60} min ${segundos % 60} s';
}

/// O nível da pessoa do teste: a taxa da tabela, com a margem das partidas da
/// célula ajustada para as dela (cai com a raiz de quantas são).
({double de, double ate, double margem})? nivelDoTeste(
  TabelaDeNiveis tabela,
  MedidaDaPartida medida,
  List<SomaDaCelula> somas,
) {
  const ritmo = RitmoDaTabela.blitz;
  const pesos = {ritmo: 1};
  final celula = celulas.indexOf((
    ritmo: ritmo,
    faixa: faixaDoRating(ratingDoTeste)!,
  ));
  final margemDaCelula = somas[celula].medidas[medida]!.margem;
  if (margemDaCelula == null) return null;
  final lados = somas[celula].partidas * 2;
  final margem = margemDaCelula * math.sqrt(lados / partidasDoTeste);
  final (:de, :ate) = tabela.ratingsComATaxa(
    medida,
    taxa: tabela.taxaEsperada(medida, ratingDoTeste.toDouble(), pesos: pesos),
    margem: margem,
    pesos: pesos,
  );
  return (de: de, ate: ate, margem: margem);
}

String escreverRelatorio(
  TabelaDeNiveis tabela, {
  required ResultadoDoSorteio sorteio,
  required ResultadoDaAnalise analise,
  required int segundosDaCompilacao,
}) {
  final texto = StringBuffer();
  void linha([String l = '']) => texto.writeln(l);

  linha('# Níveis por rating: ${tabela.mes}');
  linha();
  linha(
    'Quanto erra, em cada medida, gente de cada rating, visto pelo Stockfish '
    'do app: ${milhar(nosPorPosicao)} posições por busca, rede ${tabela.rede}. '
    'Feito em ${tabela.data}. As taxas são em 100 casos.',
  );
  linha();
  _separam(tabela, analise, linha);
  _execucao(tabela, sorteio, analise, segundosDaCompilacao, linha);
  for (final medida in MedidaDaPartida.values) {
    _tabelaDaMedida(tabela, medida, analise.celulas, linha);
  }
  _comparacaoComABancada(analise.celulas, linha);
  return texto.toString();
}

void _separam(
  TabelaDeNiveis tabela,
  ResultadoDaAnalise analise,
  void Function([String]) linha,
) {
  linha('## Separa os ratings?');
  linha();
  linha(
    'O nível de uma pessoa de $ratingDoTeste com $partidasDoTeste partidas de '
    'blitz. Até $larguraMaximaDoNivel pontos de largura, a medida separa. O '
    'nível vai de ${menorNivel.round()} a ${maiorNivel.round()}.',
  );
  linha();
  linha('| Medida | Taxa | Margem | Nível | Largura | Separa? |');
  linha('| --- | --- | --- | --- | --- | --- |');
  final naoSeparam = <String>[];
  for (final medida in MedidaDaPartida.values) {
    final nome = nomeDaMedida(medida);
    final nivel = nivelDoTeste(tabela, medida, analise.celulas);
    if (nivel == null) {
      naoSeparam.add(nome);
      linha('| $nome | — | — | — | — | **sem caso** |');
      continue;
    }
    final largura = nivel.ate - nivel.de;
    final separa = largura <= larguraMaximaDoNivel;
    if (!separa) naoSeparam.add(nome);
    final taxa = tabela.taxaEsperada(
      medida,
      ratingDoTeste.toDouble(),
      pesos: const {RitmoDaTabela.blitz: 1},
    );
    linha(
      '| $nome | ${_porCento(taxa)} | ${_porCento(nivel.margem)} | '
      '${nivel.de.round()} a ${nivel.ate.round()} | ${largura.round()} | '
      '${separa ? 'sim' : '**não**'} |',
    );
  }
  linha();
  if (naoSeparam.isNotEmpty) {
    linha(
      '> **Atenção: não separam os ratings: ${naoSeparam.join(', ')}.** Numa '
      'medida assim, quem fica fora da linha quase reta encosta na ponta da '
      'escala e receberia um nível sem base. O chat decide se ela aparece no '
      'app.',
    );
    linha();
  }
  linha(
    'Salvar nunca tem nível no app, só a comparação com o normal: é 100 menos '
    'converter, as mesmas partidas vistas do outro lado, e por isso as duas '
    'separam ou não separam juntas.',
  );
  linha();
}

void _execucao(
  TabelaDeNiveis tabela,
  ResultadoDoSorteio sorteio,
  ResultadoDaAnalise analise,
  int segundosDaCompilacao,
  void Function([String]) linha,
) {
  final feitas = analise.celulas.fold(0, (n, c) => n + c.partidas);
  final segundos = analise.milissegundos / 1000;
  linha('## A execução');
  linha();
  linha(
    '- Lidas: ${milhar(sorteio.lidas)} partidas, de ${sorteio.primeira} a '
    '${sorteio.ultima} (UTC); parou por: ${sorteio.parada.name}.',
  );
  linha(
    '- Analisadas: ${milhar(feitas)} partidas; parou por: '
    '${analise.parada.texto}.',
  );
  linha(
    '- Tempo: leitura ${_duracao(sorteio.milissegundos)}; compilação do motor '
    '${_duracao(segundosDaCompilacao * 1000)}; análise '
    '${_duracao(analise.milissegundos)}, com ${analise.motores} motores.',
  );
  if (segundos > 0) {
    linha(
      '- Velocidade: ${milhar((analise.posicoes / segundos).round())} posições '
      'por segundo; ${milhar((feitas * 60 / segundos).round())} partidas por '
      'minuto.',
    );
  }
  linha();
  linha('| Célula | Válidas | Sorteadas | Analisadas |');
  linha('| --- | --- | --- | --- |');
  final aMenos = <String>[];
  for (final (i, celula) in celulas.indexed) {
    final partidas = analise.celulas[i].partidas;
    if (partidas < tabela.partidasPorCelula) aMenos.add(nomeDaCelula(celula));
    linha(
      '| ${nomeDaCelula(celula)} | ${milhar(sorteio.validas[i])} | '
      '${milhar(analise.sorteadas[i])} | ${milhar(partidas)} |',
    );
  }
  linha();
  if (aMenos.isNotEmpty) {
    linha(
      '> **Atenção: menos que as ${milhar(tabela.partidasPorCelula)} partidas '
      'pedidas em: ${aMenos.join(', ')}.**',
    );
    linha();
  }
  linha('| Fora do sorteio | Partidas |');
  linha('| --- | --- |');
  for (final motivo in MotivoDeFora.values) {
    linha('| ${motivo.texto} | ${milhar(sorteio.fora[motivo] ?? 0)} |');
  }
  for (final motivo in MotivoDaRecusa.values) {
    linha(
      '| sorteada, mas com ${motivo.texto} | '
      '${milhar(analise.recusadas[motivo] ?? 0)} |',
    );
  }
  linha();
}

void _tabelaDaMedida(
  TabelaDeNiveis tabela,
  MedidaDaPartida medida,
  List<SomaDaCelula> somas,
  void Function([String]) linha,
) {
  linha('## ${nomeDaMedida(medida)}');
  linha();
  linha('Em 100: ${_oQueConta(medida)}.');
  linha();
  linha('| Rating | Blitz | Alisada | Rápida | Alisada |');
  linha('| --- | --- | --- | --- | --- |');
  final semCaso = <String>[];
  for (var faixa = 0; faixa < faixasDaTabela; faixa++) {
    final colunas = <String>[];
    for (final ritmo in RitmoDaTabela.values) {
      final c = contagensDoRitmo(somas, medida, ritmo)[faixa];
      if (c.somaN == 0) {
        semCaso.add(nomeDaCelula((ritmo: ritmo, faixa: faixa)));
      }
      colunas
        ..add(
          c.somaN == 0
              ? 'sem caso'
              : '${_porCento(c.taxa)} ± ${_porCento(c.margem)}',
        )
        ..add(_porCento(tabela.linha(medida, ritmo, faixa).alisada));
    }
    linha('| ${textoDaFaixa(faixa)} | ${colunas.join(' | ')} |');
  }
  linha();
  if (semCaso.isNotEmpty) {
    linha(
      '> **Atenção: nenhum caso em ${semCaso.join(', ')}.** A alisada é a da '
      'faixa vizinha.',
    );
    linha();
  }
}

void _comparacaoComABancada(
  List<SomaDaCelula> somas,
  void Function([String]) linha,
) {
  linha('## Ao lado da bancada do chat');
  linha();
  linha(
    'Em cada casa, a bancada e, depois da barra, esta execução; blitz e rápida '
    'juntos. A bancada usou as mesmas definições e o mesmo motor, com umas 150 '
    'partidas antigas do Lichess por linha, sem relógio e sem a regra do '
    'melhor lance. Nela, abertura, meio-jogo, graves e punir separaram; final, '
    'converter e salvar, não. A última linha desta execução vai até 2399.',
  );
  linha();
  linha('| Rating | ${_medidasDaBancada.map(nomeDaMedida).join(' | ')} |');
  linha('| --- |${' --- |' * _medidasDaBancada.length}');
  for (final (:ratings, :faixas, :taxas) in _bancada) {
    final colunas = [
      for (final (i, medida) in _medidasDaBancada.indexed)
        '${_numero(taxas[i])} / ${_porCento(_juntos(somas, medida, faixas))}',
    ];
    linha('| $ratings | ${colunas.join(' | ')} |');
  }
}

double? _juntos(
  List<SomaDaCelula> somas,
  MedidaDaPartida medida,
  List<int> faixas,
) {
  var soma = ContagemDaMedida.vazia;
  for (final ritmo in RitmoDaTabela.values) {
    final contagens = contagensDoRitmo(somas, medida, ritmo);
    for (final faixa in faixas) {
      soma += contagens[faixa];
    }
  }
  return soma.taxa;
}
