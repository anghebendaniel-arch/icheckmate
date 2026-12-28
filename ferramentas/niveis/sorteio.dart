/// O sorteio das partidas (C02b1): lê o PGN do Lichess em fluxo, decide pelos
/// cabeçalhos e pelo texto dos lances e guarda, por célula, só o texto das
/// sorteadas. Os nomes dos jogadores nunca são lidos.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/tabela_de_niveis.dart';

import '../base_de_lances/contagem.dart' show segundosDoRitmo;
import 'comum.dart';

/// Por que a leitura acabou. O rodar.sh confere estes nomes.
enum FimDaLeitura { cota, tempo, fim }

/// Por que uma partida não entra no sorteio.
enum MotivoDeFora {
  posicaoOuVariante('posição de saída própria ou variante'),
  bot('com BOT'),
  semRating('sem rating numérico'),
  foraDaEscala('rating fora de 800 a 2399'),
  faixasDiferentes('ratings em faixas diferentes'),
  ritmo('ritmo fora da tabela'),
  resultado('sem resultado'),
  terminacao('interrompida ou com infração'),
  poucosLances('lances de menos'),
  semRelogio('sem relógio em algum lance');

  const MotivoDeFora(this.texto);
  final String texto;
}

/// Uma partida sorteada, sem nada que diga quem jogou.
class PartidaSorteada {
  const PartidaSorteada({
    required this.celula,
    required this.resultado,
    required this.ritmo,
    required this.brancas,
    required this.pretas,
    required this.lances,
  });

  factory PartidaSorteada.deJson(Map<String, Object?> json) => PartidaSorteada(
    celula: json['celula']! as int,
    resultado: json['resultado']! as String,
    ritmo: json['ritmo']! as String,
    brancas: json['brancas']! as int,
    pretas: json['pretas']! as int,
    lances: json['lances']! as String,
  );

  /// Índice em [celulas].
  final int celula;

  /// "1-0", "0-1" ou "1/2-1/2".
  final String resultado;

  /// O TimeControl: "180+2".
  final String ritmo;
  final int brancas;
  final int pretas;

  /// O texto dos lances, com os comentários.
  final String lances;

  Map<String, Object> paraJson() => {
    'celula': celula,
    'resultado': resultado,
    'ritmo': ritmo,
    'brancas': brancas,
    'pretas': pretas,
    'lances': lances,
  };
}

/// Os números da leitura, para o relatório.
class ResultadoDoSorteio {
  const ResultadoDoSorteio({
    required this.lidas,
    required this.fora,
    required this.validas,
    required this.primeira,
    required this.ultima,
    required this.parada,
    required this.milissegundos,
  });

  factory ResultadoDoSorteio.deJson(Map<String, Object?> json) =>
      ResultadoDoSorteio(
        lidas: json['lidas']! as int,
        fora: (json['fora']! as Map<String, Object?>).map(
          (nome, n) => MapEntry(MotivoDeFora.values.byName(nome), n! as int),
        ),
        validas: (json['validas']! as List<Object?>).cast<int>(),
        primeira: json['primeira']! as String,
        ultima: json['ultima']! as String,
        parada: FimDaLeitura.values.byName(json['parada']! as String),
        milissegundos: json['milissegundos']! as int,
      );

  final int lidas;
  final Map<MotivoDeFora, int> fora;

  /// Uma por célula, na ordem de [celulas].
  final List<int> validas;

  /// Quando começaram a primeira e a última lidas: "2026.11.01 00:00:03".
  final String primeira;
  final String ultima;
  final FimDaLeitura parada;
  final int milissegundos;

  Map<String, Object> paraJson() => {
    'lidas': lidas,
    'fora': fora.map((motivo, n) => MapEntry(motivo.name, n)),
    'validas': validas,
    'primeira': primeira,
    'ultima': ultima,
    'parada': parada.name,
    'milissegundos': milissegundos,
  };
}

const _resultados = {'1-0', '0-1', '1/2-1/2'};
const _naoAcabaram = {'Rules infraction', 'Unterminated'};

/// Os cabeçalhos que interessam; os outros, com os nomes, nem são guardados.
const _cabecalhos = {
  'Result',
  'UTCDate',
  'UTCTime',
  'WhiteElo',
  'BlackElo',
  'WhiteTitle',
  'BlackTitle',
  'TimeControl',
  'Termination',
  'Variant',
  'FEN',
  'SetUp',
};

/// A célula de uma partida com estes cabeçalhos, ou por que ela fica de fora.
({int celula, MotivoDeFora? motivo}) celulaDosCabecalhos(
  Map<String, String> c,
) {
  ({int celula, MotivoDeFora? motivo}) fora(MotivoDeFora motivo) =>
      (celula: -1, motivo: motivo);
  if (c.containsKey('FEN') ||
      c.containsKey('SetUp') ||
      (c['Variant'] ?? 'Standard') != 'Standard') {
    return fora(MotivoDeFora.posicaoOuVariante);
  }
  if (c['WhiteTitle'] == 'BOT' || c['BlackTitle'] == 'BOT') {
    return fora(MotivoDeFora.bot);
  }
  final brancas = int.tryParse(c['WhiteElo'] ?? '');
  final pretas = int.tryParse(c['BlackElo'] ?? '');
  if (brancas == null || pretas == null) return fora(MotivoDeFora.semRating);
  final faixa = faixaDoRating(brancas);
  final outra = faixaDoRating(pretas);
  if (faixa == null || outra == null) return fora(MotivoDeFora.foraDaEscala);
  if (faixa != outra) return fora(MotivoDeFora.faixasDiferentes);
  final segundos = segundosDoRitmo(c['TimeControl'] ?? '');
  final ritmo = segundos == null ? null : RitmoDaTabela.dosSegundos(segundos);
  if (ritmo == null) return fora(MotivoDeFora.ritmo);
  if (!_resultados.contains(c['Result'])) return fora(MotivoDeFora.resultado);
  if (_naoAcabaram.contains(c['Termination'])) {
    return fora(MotivoDeFora.terminacao);
  }
  return (celula: celulas.indexOf((ritmo: ritmo, faixa: faixa)), motivo: null);
}

/// Quantos lances tem [texto] e se todos têm o `[%clk]`. Não confere se são
/// legais: isso é do dartchess, só com as sorteadas.
({int lances, bool comRelogio}) contarLances(String texto) {
  var lances = 0;
  var relogios = 0;
  var semRelogio = false;
  var i = 0;
  while (i < texto.length) {
    final c = texto.codeUnitAt(i);
    if (c == 0x7B) {
      // {
      var fim = texto.indexOf('}', i);
      if (fim < 0) fim = texto.length;
      if (relogios < lances) {
        final relogio = texto.indexOf('[%clk ', i);
        if (relogio >= 0 && relogio < fim) relogios = lances;
      }
      i = fim + 1;
      continue;
    }
    if (c == 0x20) {
      i++;
      continue;
    }
    var fim = i;
    while (fim < texto.length &&
        texto.codeUnitAt(fim) != 0x20 &&
        texto.codeUnitAt(fim) != 0x7B) {
      fim++;
    }
    // Lance começa por letra; número, resultado e "$1", não.
    if (c >= 0x41 && c <= 0x7A) {
      if (relogios < lances) semRelogio = true;
      lances++;
    }
    i = fim;
  }
  return (lances: lances, comRelogio: !semRelogio && relogios == lances);
}

/// Lê até [cota] partidas e sorteia até [porCelula] de cada célula, por
/// reservatório: cada válida lida tem a mesma chance.
class Sorteio {
  Sorteio({
    required this.cota,
    required this.porCelula,
    required this.limite,
    int semente = 20261228,
    Duration Function()? relogio,
  }) : _sortes = [
         for (var i = 0; i < celulas.length; i++) Random(semente + i),
       ] {
    final cronometro = Stopwatch()..start();
    _relogio = relogio ?? () => cronometro.elapsed;
  }

  final int cota;
  final int porCelula;

  /// Tempo máximo de leitura.
  final Duration limite;

  /// Uma por célula: o sorteio de uma não depende das outras.
  final List<Random> _sortes;
  late final Duration Function() _relogio;

  final List<List<PartidaSorteada>> _reservas = [
    for (final _ in celulas) <PartidaSorteada>[],
  ];
  final _validas = List.filled(celulas.length, 0);
  final _fora = <MotivoDeFora, int>{};
  var _lidas = 0;
  var _primeira = '';
  var _ultima = '';

  final _cabecalho = <String, String>{};
  final _lances = StringBuffer();
  final _resto = BytesBuilder(copy: false);

  /// Lê [arquivo] (pode ser a entrada padrão) até o fim ou até a parada. O
  /// tempo é olhado a cada pedaço lido.
  ResultadoDoSorteio lerTudo(RandomAccessFile arquivo, {int pedaco = 1 << 20}) {
    final dados = Uint8List(pedaco);
    FimDaLeitura? parada;
    while (parada == null) {
      final lidos = arquivo.readIntoSync(dados);
      if (lidos == 0) {
        _linha(_resto.takeBytes());
        _fecharPartida();
        parada = FimDaLeitura.fim;
      } else if (!_pedaco(dados, lidos)) {
        parada = FimDaLeitura.cota;
      } else if (_relogio() >= limite) {
        parada = FimDaLeitura.tempo;
      }
    }
    return ResultadoDoSorteio(
      lidas: _lidas,
      fora: _fora,
      validas: _validas,
      primeira: _primeira,
      ultima: _ultima,
      parada: parada,
      milissegundos: _relogio().inMilliseconds,
    );
  }

  /// As sorteadas, por célula e embaralhadas: se a análise parar no meio, o
  /// que ela fez ainda é uma amostra de todas.
  List<List<PartidaSorteada>> sorteadas() => [
    for (final (i, reserva) in _reservas.indexed)
      [...reserva]..shuffle(_sortes[i]),
  ];

  /// Falso quando a cota enche.
  bool _pedaco(Uint8List dados, int quantos) {
    var comeco = 0;
    while (true) {
      final fim = dados.indexOf(0x0A, comeco);
      if (fim < 0 || fim >= quantos) break;
      final linha = Uint8List.sublistView(dados, comeco, fim);
      if (_resto.isEmpty) {
        _linha(linha);
      } else {
        _resto.add(linha);
        _linha(_resto.takeBytes());
      }
      if (_lidas >= cota) return false;
      comeco = fim + 1;
    }
    if (comeco < quantos) {
      // Cópia: os dados mudam na próxima leitura.
      _resto.add(Uint8List.fromList(dados.sublist(comeco, quantos)));
    }
    return true;
  }

  /// Uma linha, sem a quebra. A partida acaba na linha em branco depois dos
  /// lances ou no cabeçalho da seguinte.
  void _linha(Uint8List bytes) {
    final tamanho = bytes.isNotEmpty && bytes.last == 0x0D
        ? bytes.length - 1
        : bytes.length;
    if (tamanho == 0) {
      if (_lances.isNotEmpty) _fecharPartida();
      return;
    }
    // [ no começo só é cabeçalho fora dos lances.
    if (bytes[0] == 0x5B) {
      if (_lances.isNotEmpty) _fecharPartida();
      _lerCabecalho(latin1.decode(Uint8List.sublistView(bytes, 0, tamanho)));
      return;
    }
    if (_lances.isNotEmpty) _lances.write(' ');
    _lances.write(latin1.decode(Uint8List.sublistView(bytes, 0, tamanho)));
  }

  void _lerCabecalho(String linha) {
    final espaco = linha.indexOf(' ');
    if (espaco < 0) return;
    final nome = linha.substring(1, espaco);
    if (!_cabecalhos.contains(nome)) return;
    final abre = linha.indexOf('"');
    final fecha = linha.lastIndexOf('"');
    if (fecha > abre) _cabecalho[nome] = linha.substring(abre + 1, fecha);
  }

  void _fecharPartida() {
    if (_cabecalho.isEmpty && _lances.isEmpty) return;
    _lidas++;
    final data =
        '${_cabecalho['UTCDate'] ?? '?'} ${_cabecalho['UTCTime'] ?? ''}'.trim();
    if (_primeira.isEmpty) _primeira = data;
    _ultima = data;
    final (:celula, :motivo) = celulaDosCabecalhos(_cabecalho);
    final deFora = motivo ?? _motivoDosLances();
    if (deFora != null) {
      _fora[deFora] = (_fora[deFora] ?? 0) + 1;
    } else {
      _sortear(celula);
    }
    _cabecalho.clear();
    _lances.clear();
  }

  MotivoDeFora? _motivoDosLances() {
    final (:lances, :comRelogio) = contarLances(_lances.toString());
    if (lances < minimoDeMeiosLances) return MotivoDeFora.poucosLances;
    return comRelogio ? null : MotivoDeFora.semRelogio;
  }

  void _sortear(int celula) {
    final reserva = _reservas[celula];
    final vistas = ++_validas[celula];
    final lugar = reserva.length < porCelula
        ? reserva.length
        : _sortes[celula].nextInt(vistas);
    if (lugar >= porCelula) return;
    final partida = PartidaSorteada(
      celula: celula,
      resultado: _cabecalho['Result']!,
      ritmo: _cabecalho['TimeControl']!,
      brancas: int.parse(_cabecalho['WhiteElo']!),
      pretas: int.parse(_cabecalho['BlackElo']!),
      lances: _lances.toString(),
    );
    if (lugar == reserva.length) {
      reserva.add(partida);
    } else {
      reserva[lugar] = partida;
    }
  }
}
