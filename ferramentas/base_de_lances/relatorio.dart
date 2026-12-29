/// O relatorio.md da execução: é por ele que o chat confere a base.
library;

import 'dart:typed_data';

import 'package:dartchess/dartchess.dart' show Move;
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';

import 'contagem.dart';
import 'escritor_da_base.dart';
import 'listas.dart';

/// Onde a teoria tem de acabar, em meios-lances.
const linhasDeConferencia = [
  ('d4 d5 Bf4 Nf6 Nf3 Bf5 e3 Nc6 Bd3', 7),
  ('d4 Nf6 Bf4 g6 Nf3 d6 e3 Bg7 Bd3', 8),
  ('d4 Nf6 c4 g6 Nc3 Bg7 e4 d6 Nf3 O-O h3 e5 dxe5 dxe5 Bg5', 14),
  ('e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+ exf6 Nf3 Bd6 Bd3 O-O O-O Re8 c4', 15),
];

const _cortesDaTeoria = [15000, 20000, 28000, 40000, 60000];
const _cortesDoTamanho = [30000, 40000, 50000, 100000];
const _avisoDoApp = 9000000;

/// O GitHub recusa arquivo de 100 MB no git.
const limiteParaPublicar = 95000000;

const _respostasDepoisDe = ['', 'e4', 'd4', 'd4 d5 Bf4'];

const _nomesDasFaixas = [
  'abaixo de 1200',
  '1200 a 1399',
  '1400 a 1599',
  '1600 a 1799',
  '1800 a 1999',
  '2000 a 2199',
  '2200 ou mais',
];

/// Que lista conta como teoria, além dos mestres.
enum _Listas {
  soScid('só Scid'),
  scidELichess('Scid e Lichess'),
  nenhuma('nenhuma');

  const _Listas(this.texto);
  final String texto;

  bool tem(PosicaoNaBase p) => switch (this) {
    soScid => p.naListaDoScid,
    scidELichess => p.naListaDoScid || p.naListaDoLichess,
    nenhuma => false,
  };
}

/// O que as etapas anteriores contaram e a base não guarda.
class DadosDoRelatorio {
  const DadosDoRelatorio({
    required this.comuns,
    required this.mestres,
    required this.porFaixa,
    required this.posicoesVistas,
    required this.recusadasNasComuns,
    required this.recusadasNosMestres,
    required this.exemplosRecusados,
    required this.segundosDaMontagem,
    required this.picoDaMontagem,
  });

  final ResultadoDaLeitura comuns;
  final ResultadoDaLeitura mestres;
  final int porFaixa;
  final int posicoesVistas;
  final int recusadasNasComuns;
  final int recusadasNosMestres;
  final List<String> exemplosRecusados;
  final int segundosDaMontagem;
  final int picoDaMontagem;
}

/// 1234567 → "1.234.567".
String milhar(int n) =>
    '$n'.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');

String _mega(int bytes) =>
    '${(bytes / 1000000).toStringAsFixed(2).replaceAll('.', ',')} MB';

/// 12062 → "201 min 2 s".
String tempoPorExtenso(int segundos) =>
    segundos < 60 ? '$segundos s' : '${segundos ~/ 60} min ${segundos % 60} s';

String _porCento(double parte) =>
    '${(100 * parte).toStringAsFixed(1).replaceAll('.', ',')}%';

String escreverRelatorio({
  required Uint8List completa,
  required Uint8List doApp,
  required DadosDoRelatorio dados,
}) {
  final base = BaseDeLances.abrir(completa);
  final menor = BaseDeLances.abrir(doApp);
  final r = StringBuffer()
    ..writeln('# Base de lances: relatório')
    ..writeln()
    ..writeln(
      'Partidas comuns de ${base.mes}; até ${milhar(dados.porFaixa)} por '
      'faixa; corte de 1 em ${milhar(menor.corte)}. Data: ${base.data}.',
    )
    ..writeln();
  _avisos(r, base, completa, doApp, dados);
  _leituras(r, dados);
  _tamanhos(r, base, menor);
  _posicoesDasListas(r, base);
  _teoria(r, base);
  _respostas(r, base);
  return r.toString();
}

void _avisos(
  StringBuffer r,
  BaseDeLances base,
  Uint8List completa,
  Uint8List doApp,
  DadosDoRelatorio dados,
) {
  final avisos = [
    if (doApp.length > _avisoDoApp)
      'A base do app passou de 9 MB: ${_mega(doApp.length)}.',
    if (completa.length > limiteParaPublicar)
      'A base completa passou de 95 MB (${_mega(completa.length)}) e não foi '
          'publicada.',
    for (final (f, n) in dados.comuns.contadas.indexed)
      if (n < dados.porFaixa)
        'A faixa ${_nomesDasFaixas[f]} não encheu: ${milhar(n)} de '
            '${milhar(dados.porFaixa)} partidas.',
    for (final (linha, esperado) in linhasDeConferencia)
      if (_ondeAcaba(base, linha, corteDaTeoria, _Listas.soScid) case final n
          when n != esperado)
        'Teoria: `$linha` acabou em $n, e devia acabar em $esperado.',
  ];
  if (avisos.isEmpty) return;
  r
    ..writeln('## ⚠️ Atenção')
    ..writeln();
  for (final aviso in avisos) {
    r.writeln('- **$aviso**');
  }
  r.writeln();
}

void _leituras(StringBuffer r, DadosDoRelatorio dados) {
  final comuns = dados.comuns;
  final mestres = dados.mestres;
  r
    ..writeln('## Partidas')
    ..writeln()
    ..writeln('| | Comuns | Mestres |')
    ..writeln('| --- | ---: | ---: |')
    ..writeln('| Lidas | ${milhar(comuns.lidas)} | ${milhar(mestres.lidas)} |');
  for (final (f, n) in comuns.contadas.indexed) {
    r.writeln('| Contadas, ${_nomesDasFaixas[f]} | ${milhar(n)} | |');
  }
  r.writeln('| Contadas, mestres | | ${milhar(mestres.contadas.single)} |');
  for (final motivo in Descarte.values) {
    final deComuns = comuns.descartes[motivo] ?? 0;
    final deMestres = mestres.descartes[motivo] ?? 0;
    if (deComuns + deMestres == 0) continue;
    r.writeln(
      '| Fora: ${motivo.texto} | ${milhar(deComuns)} | ${milhar(deMestres)} |',
    );
  }
  r
    ..writeln(
      '| Com lance recusado | ${milhar(dados.recusadasNasComuns)} | '
      '${milhar(dados.recusadasNosMestres)} |',
    )
    ..writeln('| Nós | ${milhar(comuns.nos)} | ${milhar(mestres.nos)} |')
    ..writeln(
      '| Tempo de leitura | ${tempoPorExtenso(comuns.milissegundos ~/ 1000)} | '
      '${tempoPorExtenso(mestres.milissegundos ~/ 1000)} |',
    )
    ..writeln(
      '| Pico de memória | ${_mega(comuns.picoDeMemoria)} | '
      '${_mega(mestres.picoDeMemoria)} |',
    )
    ..writeln()
    ..writeln(
      'A leitura das comuns parou ${switch (comuns.parada) {
        Parada.cota => 'pela cota: as sete faixas encheram',
        Parada.tempo => 'pelo limite de tempo',
        Parada.fim => 'no fim do arquivo',
      }}, depois de ${tempoPorExtenso(comuns.milissegundos ~/ 1000)}.',
    )
    ..writeln(
      'Montagem: ${tempoPorExtenso(dados.segundosDaMontagem)}, pico de '
      '${_mega(dados.picoDaMontagem)}, ${milhar(dados.posicoesVistas)} '
      'posições vistas.',
    );
  if (dados.exemplosRecusados.isNotEmpty) {
    r.writeln(
      'Exemplos de lance recusado (o último de cada): '
      '${dados.exemplosRecusados.map((e) => '`$e`').join('; ')}.',
    );
  }
  r.writeln();
}

void _tamanhos(StringBuffer r, BaseDeLances base, BaseDeLances menor) {
  r
    ..writeln('## Arquivos')
    ..writeln()
    ..writeln('| Arquivo | Corte | Posições | Lances | Tamanho |')
    ..writeln('| --- | ---: | ---: | ---: | ---: |');
  for (final (nome, b) in [
    ('base_de_lances.bin', menor),
    ('base_completa.bin', base),
  ]) {
    r.writeln(
      '| $nome | ${milhar(b.corte)} | ${milhar(b.posicoes)} | '
      '${milhar(b.lances)} | ${_mega(b.tamanhoEmBytes)} |',
    );
  }
  for (final corte in _cortesDoTamanho) {
    r.writeln(
      '| (só o tamanho) | ${milhar(corte)} | | | '
      '${_mega(cortarBase(base, corte).length)} |',
    );
  }
  r.writeln();
}

void _posicoesDasListas(StringBuffer r, BaseDeLances base) {
  var scid = 0;
  var lichess = 0;
  var juntas = 0;
  for (final p in base.todas) {
    if (p.naListaDoScid) scid++;
    if (p.naListaDoLichess) lichess++;
    if (p.naListaDoScid || p.naListaDoLichess) juntas++;
  }
  r
    ..writeln('## Posições das listas')
    ..writeln()
    ..writeln('| Lista | Na base | Esperado | |')
    ..writeln('| --- | ---: | ---: | --- |');
  for (final (nome, n, esperado) in [
    ('Scid', scid, posicoesDoScid),
    ('Lichess', lichess, posicoesDoLichess),
    ('As duas juntas', juntas, posicoesDasDuasListas),
  ]) {
    r.writeln(
      '| $nome | ${milhar(n)} | ${milhar(esperado)} | '
      '${n == esperado ? 'ok' : '**diferente**'} |',
    );
  }
  r.writeln();
}

int _ondeAcaba(BaseDeLances base, String linha, int corte, _Listas listas) {
  final chaves = posicoesDaLinha(linha).map(chaveDaPosicao).toList();
  return contarTeoria(chaves, (chave) {
    final p = base.daChave(chave);
    return p != null && _ehTeoria(p, base, corte, listas);
  });
}

bool _ehTeoria(PosicaoNaBase p, BaseDeLances base, int corte, _Listas listas) =>
    ehPosicaoDeTeoria(
      naListaDoScid: listas.tem(p),
      partidasDeMestres: p.partidasDeMestres,
      totalDeMestres: base.partidasDeMestres,
      corte: corte,
    );

void _teoria(StringBuffer r, BaseDeLances base) {
  r
    ..writeln('## Teoria')
    ..writeln()
    ..writeln('Onde cada linha tem de acabar:')
    ..writeln();
  for (final (i, (linha, esperado)) in linhasDeConferencia.indexed) {
    r.writeln('${i + 1}. `$linha` → $esperado');
  }
  r
    ..writeln()
    ..writeln(
      'A regra do app é 1 em ${milhar(corteDaTeoria)} com ${_Listas.soScid.texto}. '
      'Em negrito, a linha que não deu certo.',
    )
    ..writeln()
    ..writeln(
      '| Mestres, 1 em | Lista | Certas | 1 | 2 | 3 | 4 | Posições de teoria |',
    )
    ..writeln('| ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: |');
  final quantas = {
    for (final corte in _cortesDaTeoria)
      for (final listas in _Listas.values) (corte, listas): 0,
  };
  for (final p in base.todas) {
    for (final (corte, listas) in quantas.keys) {
      if (_ehTeoria(p, base, corte, listas)) {
        quantas[(corte, listas)] = quantas[(corte, listas)]! + 1;
      }
    }
  }
  for (final MapEntry(key: (corte, listas), value: posicoes)
      in quantas.entries) {
    final onde = [
      for (final (linha, esperado) in linhasDeConferencia)
        (_ondeAcaba(base, linha, corte, listas), esperado),
    ];
    final certas = onde.where((o) => o.$1 == o.$2).length;
    final celulas = onde.map((o) => o.$1 == o.$2 ? '${o.$1}' : '**${o.$1}**');
    r.writeln(
      '| ${milhar(corte)} | ${listas.texto} | $certas de ${onde.length} | '
      '${celulas.join(' | ')} | ${milhar(posicoes)} |',
    );
  }
  r.writeln();
}

void _respostas(StringBuffer r, BaseDeLances base) {
  r
    ..writeln('## Respostas mais jogadas')
    ..writeln()
    ..writeln(
      'Posição que se repete na mesma partida conta de novo: a inicial pode '
      'passar um pouco das partidas contadas.',
    )
    ..writeln();
  for (final linha in _respostasDepoisDe) {
    final posicao = posicoesDaLinha(linha).last;
    final p = base.daChave(chaveDaPosicao(posicao));
    r
      ..writeln(linha.isEmpty ? '### Posição inicial' : '### Depois de $linha')
      ..writeln()
      ..writeln('| Faixa | Partidas | Lances |')
      ..writeln('| --- | ---: | --- |');
    for (final faixa in FaixaDeRating.values) {
      final lances = (p?.lancesDaFaixa(faixa) ?? []).take(8).map((l) {
        final lance = posicao.makeSan(Move.parse(l.uci)!).$2;
        return '$lance ${_porCento(l.parte)}';
      });
      r.writeln(
        '| ${_nomesDasFaixas[faixa.index]} | ${milhar(p?.partidas(faixa) ?? 0)}'
        ' | ${lances.join(' · ')} |',
      );
    }
    r.writeln();
  }
}
