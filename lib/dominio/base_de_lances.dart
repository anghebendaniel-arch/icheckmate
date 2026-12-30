/// Base de lances (R09a): quantas partidas passaram por cada posição, em cada
/// faixa de rating e entre mestres, e a regra da teoria.
///
/// O arquivo é feito por `ferramentas/base_de_lances/` e lido aqui, direto
/// dos bytes, sem criar um objeto por posição. Tudo em little-endian:
///
/// 1. Cabeçalho de [FormatoDaBase.tamanhoDoCabecalho] bytes, nesta ordem:
///    assinatura (8 bytes), versão (u16), posições por bloco (u16), tamanho
///    do arquivo, posições, lances e blocos (u32 cada), ano (u16), mês (u16),
///    data AAAAMMDD (u32), os 6 limites das faixas (u16 cada), partidas das 7
///    faixas, partidas de mestres e corte (u32 cada).
/// 2. Índice: para cada bloco, o resumo da 1ª posição (6 bytes) e onde ela
///    começa, contado do fim do índice (u32).
/// 3. Posições em ordem crescente de resumo: resumo (6 bytes), tamanho do
///    resto (variável), marcas (u16), as contagens que as marcas dizem que
///    existem (variáveis) e os lances: código (u16), as faixas com partidas
///    (1 byte, a faixa 0 no bit de baixo) e só as contagens delas (variáveis).
library;

import 'dart:typed_data';

import 'arvore.dart' show chaveInicial;

/// O que o leitor e a ferramenta que escreve precisam saber igual.
abstract final class FormatoDaBase {
  static const assinatura = [0x69, 0x43, 0x6B, 0x4C, 0x61, 0x6E, 0x63, 0x65];
  static const versao = 2;
  static const posicoesPorBloco = 64;
  static const tamanhoDoCabecalho = 84;
  static const tamanhoNoIndice = 10;

  static const marcaDoLichess = 1;
  static const marcaDoScid = 2;
  static const marcaDeMestres = 4;

  /// Marca da faixa 0; a da faixa f é `marcaDaFaixa0 << f`.
  static const marcaDaFaixa0 = 8;

  static const _promocoes = ['', 'n', 'b', 'r', 'q'];

  /// Lance em 2 bytes: casa de saída, casa de chegada (a1 = 0, h8 = 63) e
  /// promoção.
  static int codigoDoLance(String uci) {
    int casa(int i) =>
        uci.codeUnitAt(i) - 97 + 8 * (uci.codeUnitAt(i + 1) - 49);
    final promocao = _promocoes.indexOf(uci.substring(4));
    if (promocao < 0) throw FormatException('Lance que não cabe na base', uci);
    return casa(0) | casa(2) << 6 | promocao << 12;
  }

  static String lanceDoCodigo(int codigo) {
    String casa(int c) => String.fromCharCodes([97 + (c & 7), 49 + (c >> 3)]);
    return '${casa(codigo & 63)}${casa(codigo >> 6 & 63)}'
        '${_promocoes[codigo >> 12]}';
  }
}

/// Resumo de 64 bits da chave da posição (`chaveDaPosicao`): FNV-1a, com a
/// mistura final do MurmurHash3, para os bits de cima mudarem por igual.
/// Conta com o inteiro de 64 bits do Dart nativo (não serve para a web).
int resumoDaChave(String chave) {
  var h = 0xcbf29ce484222325;
  for (var i = 0; i < chave.length; i++) {
    h = (h ^ chave.codeUnitAt(i)) * 0x100000001b3;
  }
  h = (h ^ (h >>> 33)) * 0xff51afd7ed558ccd;
  h = (h ^ (h >>> 33)) * 0xc4ceb9fe1a85ec53;
  return h ^ (h >>> 33);
}

/// O resumo que vai no arquivo: os 48 bits de cima do de 64.
int resumoCurto(int resumo64) => resumo64 >>> 16;

/// Faixa de rating da partida: a média dos dois jogadores, no Lichess.
enum FaixaDeRating {
  ate1199,
  de1200a1399,
  de1400a1599,
  de1600a1799,
  de1800a1999,
  de2000a2199,
  de2200;

  /// Onde começam a 2ª faixa e as seguintes, na escala do Lichess, a da base...
  static const limites = [1200, 1400, 1600, 1800, 2000, 2200];

  /// ... e na do Chess.com. A equivalência é aproximada.
  static const limitesNoChessCom = [700, 1000, 1300, 1600, 1900, 2200];

  PontasDaFaixa get noLichess => _pontas(limites);
  PontasDaFaixa get noChessCom => _pontas(limitesNoChessCom);

  PontasDaFaixa _pontas(List<int> limites) => (
    de: index == 0 ? null : limites[index - 1],
    ate: index == limites.length ? null : limites[index],
  );

  static FaixaDeRating dosRatings(int brancas, int pretas) =>
      _daSoma(brancas + pretas, limites);

  /// A de um rating só, na escala dos [limites] dados.
  static FaixaDeRating daEscala(int rating, List<int> limites) =>
      _daSoma(2 * rating, limites);

  /// De dois ratings somados, sem dividir: 1199,5 é da 1ª faixa.
  static FaixaDeRating _daSoma(int soma, List<int> limites) {
    var faixa = 0;
    while (faixa < limites.length && soma >= 2 * limites[faixa]) {
      faixa++;
    }
    return values[faixa];
  }
}

/// Onde a faixa começa e onde começa a seguinte. [de] nula, a primeira; [ate]
/// nula, a última.
typedef PontasDaFaixa = ({int? de, int? ate});

/// Um lance de uma posição, com as partidas em cada faixa.
class LanceDaBase {
  const LanceDaBase(this.uci, this.partidasPorFaixa);

  /// UCI na forma do app: roque com o rei na casa final (e1g1).
  final String uci;
  final List<int> partidasPorFaixa;
}

/// Um lance visto numa faixa só: [parte] vai de 0 a 1, sobre todas as
/// partidas da posição naquela faixa.
typedef LanceDaFaixa = ({String uci, int partidas, double parte});

/// O que a base sabe de uma posição.
class PosicaoNaBase {
  const PosicaoNaBase({
    required this.resumo,
    required this.partidasPorFaixa,
    required this.partidasDeMestres,
    required this.naListaDoLichess,
    required this.naListaDoScid,
    required this.lances,
  });

  final int resumo;
  final List<int> partidasPorFaixa;
  final int partidasDeMestres;
  final bool naListaDoLichess;
  final bool naListaDoScid;
  final List<LanceDaBase> lances;

  int partidas(FaixaDeRating faixa) => partidasPorFaixa[faixa.index];

  /// Os lances jogados na faixa, do mais jogado ao menos (empate: ordem do
  /// UCI). Lance que só tem partidas em outra faixa fica de fora.
  List<LanceDaFaixa> lancesDaFaixa(FaixaDeRating faixa) {
    final total = partidas(faixa);
    return [
      for (final l in lances)
        if (l.partidasPorFaixa[faixa.index] case final n when n > 0)
          (uci: l.uci, partidas: n, parte: n / total),
    ]..sort((a, b) {
      final porPartidas = b.partidas.compareTo(a.partidas);
      return porPartidas != 0 ? porPartidas : a.uci.compareTo(b.uci);
    });
  }
}

/// Uma posição é teoria se aparece em 1 de cada tantas partidas de mestres.
/// No ensaio de 26/12, com 431 mil partidas de mestres, as quatro linhas de
/// conferência acabavam no lance certo com qualquer corte entre 17.000 e
/// 43.000; 28.000 fica no meio (média geométrica), longe das duas pontas.
const corteDaTeoria = 28000;

/// A regra da teoria: está na lista do Scid, ou os mestres a jogam o
/// bastante. A lista do Lichess não conta: ela dá nome a linhas que ninguém
/// chama de teoria.
bool ehPosicaoDeTeoria({
  required bool naListaDoScid,
  required int partidasDeMestres,
  required int totalDeMestres,
  int corte = corteDaTeoria,
}) =>
    naListaDoScid ||
    (partidasDeMestres > 0 && partidasDeMestres * corte >= totalDeMestres);

/// Quantos meios-lances, desde o começo, são teoria: para na primeira posição
/// que não é, seja de quem for o lance, e não volta depois. O item 0 de
/// [linha] é a posição de saída e não conta como lance.
int contarTeoria<T>(List<T> linha, bool Function(T) ehTeoria) {
  var lances = 0;
  while (lances + 1 < linha.length && ehTeoria(linha[lances + 1])) {
    lances++;
  }
  return lances;
}

/// A base aberta. Guarda só os bytes; cada consulta lê o seu pedaço.
class BaseDeLances {
  BaseDeLances._(this._bytes, this._dados);

  /// Abre a base. Arquivo cortado, de outra versão ou que não é a base lança
  /// [FormatException].
  factory BaseDeLances.abrir(Uint8List bytes) {
    const assinatura = FormatoDaBase.assinatura;
    if (bytes.length < assinatura.length) {
      throw const FormatException('Não é uma base de lances');
    }
    for (var i = 0; i < assinatura.length; i++) {
      if (bytes[i] != assinatura[i]) {
        throw const FormatException('Não é uma base de lances');
      }
    }
    if (bytes.length < FormatoDaBase.tamanhoDoCabecalho) {
      throw const FormatException('Base de lances cortada no cabeçalho');
    }
    final base = BaseDeLances._(bytes, ByteData.sublistView(bytes));
    final versao = base._u16(8);
    if (versao != FormatoDaBase.versao) {
      throw FormatException('Base de lances na versão $versao');
    }
    if (base._u32(12) != bytes.length) {
      throw FormatException(
        'Base de lances com ${bytes.length} bytes; eram ${base._u32(12)}',
      );
    }
    final blocos = (base.posicoes + base._porBloco - 1) ~/ base._porBloco;
    if (base._blocos != blocos || base._inicioDosRegistros > bytes.length) {
      throw const FormatException('Base de lances com o índice errado');
    }
    for (var i = 0; i < FaixaDeRating.limites.length; i++) {
      if (base._u16(36 + 2 * i) != FaixaDeRating.limites[i]) {
        throw const FormatException('Base de lances com outras faixas');
      }
    }
    return base;
  }

  final Uint8List _bytes;
  final ByteData _dados;

  int _u16(int onde) => _dados.getUint16(onde, Endian.little);
  int _u32(int onde) => _dados.getUint32(onde, Endian.little);
  int _u48(int onde) => _u32(onde) | _u16(onde + 4) << 32;

  int get _porBloco => _u16(10);
  int get _blocos => _u32(24);
  int get _inicioDosRegistros =>
      FormatoDaBase.tamanhoDoCabecalho +
      _blocos * FormatoDaBase.tamanhoNoIndice;

  int get tamanhoEmBytes => _bytes.length;
  int get posicoes => _u32(16);
  int get lances => _u32(20);

  /// Mês das partidas comuns, "AAAA-MM".
  String get mes => '${_u16(28)}-${'${_u16(30)}'.padLeft(2, '0')}';

  /// Dia em que a base foi feita, como número AAAAMMDD.
  int get data => _u32(32);

  int partidasDaFaixa(FaixaDeRating faixa) => _u32(48 + 4 * faixa.index);
  int get partidasDeMestres => _u32(76);

  /// Entrou a posição jogada em 1 de cada [corte] partidas de alguma faixa.
  int get corte => _u32(80);

  /// A posição desta chave (`chaveDaPosicao`), ou nulo se não está na base.
  PosicaoNaBase? daChave(String chave) {
    final procurado = resumoCurto(resumoDaChave(chave));
    var de = 0;
    var ate = _blocos; // o bloco certo é o último que começa até o procurado
    while (de < ate) {
      final meio = (de + ate) >> 1;
      if (_u48(_noIndice(meio)) <= procurado) {
        de = meio + 1;
      } else {
        ate = meio;
      }
    }
    if (de == 0) return null;
    final cursor = _Cursor(_bytes, _inicioDoBloco(de - 1));
    final fim = de < _blocos ? _inicioDoBloco(de) : _bytes.length;
    while (cursor.onde < fim) {
      final resumo = _u48(cursor.onde);
      if (resumo > procurado) return null;
      if (resumo == procurado) return _lerPosicao(cursor);
      cursor.onde += 6;
      final tamanho = cursor.variavel();
      cursor.onde += tamanho;
    }
    return null;
  }

  int _noIndice(int bloco) =>
      FormatoDaBase.tamanhoDoCabecalho + bloco * FormatoDaBase.tamanhoNoIndice;

  int _inicioDoBloco(int bloco) =>
      _inicioDosRegistros + _u32(_noIndice(bloco) + 6);

  /// Todas as posições, em ordem de resumo (para a ferramenta e o relatório).
  Iterable<PosicaoNaBase> get todas sync* {
    final cursor = _Cursor(_bytes, _inicioDosRegistros);
    for (var i = 0; i < posicoes; i++) {
      yield _lerPosicao(cursor);
    }
  }

  PosicaoNaBase _lerPosicao(_Cursor cursor) {
    final resumo = _u48(cursor.onde);
    cursor.onde += 6;
    final tamanho = cursor.variavel();
    final fim = cursor.onde + tamanho;
    final marcas = _u16(cursor.onde);
    cursor.onde += 2;
    final partidas = _porFaixa(cursor, marcas ~/ FormatoDaBase.marcaDaFaixa0);
    final mestres = marcas & FormatoDaBase.marcaDeMestres != 0
        ? cursor.variavel()
        : 0;
    final lances = <LanceDaBase>[];
    while (cursor.onde < fim) {
      final codigo = _u16(cursor.onde);
      final faixas = _bytes[cursor.onde + 2];
      cursor.onde += 3;
      lances.add(
        LanceDaBase(
          FormatoDaBase.lanceDoCodigo(codigo),
          _porFaixa(cursor, faixas),
        ),
      );
    }
    return PosicaoNaBase(
      resumo: resumo,
      partidasPorFaixa: partidas,
      partidasDeMestres: mestres,
      naListaDoLichess: marcas & FormatoDaBase.marcaDoLichess != 0,
      naListaDoScid: marcas & FormatoDaBase.marcaDoScid != 0,
      lances: lances,
    );
  }

  /// Uma contagem por faixa: só as que têm o bit em [faixas] estão no arquivo.
  static List<int> _porFaixa(_Cursor cursor, int faixas) => [
    for (var f = 0; f < FaixaDeRating.values.length; f++)
      faixas & (1 << f) != 0 ? cursor.variavel() : 0,
  ];

  /// A posição desta chave é teoria? A inicial sempre é.
  bool ehTeoria(String chave) {
    if (chave == chaveInicial) return true;
    final posicao = daChave(chave);
    return posicao != null &&
        ehPosicaoDeTeoria(
          naListaDoScid: posicao.naListaDoScid,
          partidasDeMestres: posicao.partidasDeMestres,
          totalDeMestres: partidasDeMestres,
        );
  }

  /// Quantos meios-lances da linha são teoria ([contarTeoria]). [chaves] vai
  /// da posição inicial à atual.
  int lancesDeTeoria(List<String> chaves) => contarTeoria(chaves, ehTeoria);
}

class _Cursor {
  _Cursor(this._bytes, this.onde);

  final Uint8List _bytes;
  int onde;

  /// Inteiro de tamanho variável: 7 bits por byte, os de baixo primeiro.
  int variavel() {
    var valor = 0;
    var desloca = 0;
    while (true) {
      final b = _bytes[onde++];
      valor |= (b & 0x7f) << desloca;
      if (b < 0x80) return valor;
      desloca += 7;
    }
  }
}
