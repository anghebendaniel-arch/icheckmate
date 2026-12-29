/// O que entra na base e como o arquivo é escrito (o formato está em
/// lib/dominio/base_de_lances.dart). A mesma entrada dá sempre os mesmos
/// bytes, fora a data.
library;

import 'dart:typed_data';

import 'package:icheckmate/dominio/base_de_lances.dart';

/// O corte da base completa, de onde saem todos os outros.
const corteDaCompleta = 300000;

/// Entra a posição de 1 em cada tantas partidas de mestres.
const corteDosMestres = 60000;

/// Com menos partidas que isto na faixa, a posição não entra por ela.
const partidasNoMinimo = 5;

/// O lance entra com 1% das partidas da posição na faixa, e 2 ou mais.
const _umEmCada = 100;
const _partidasDoLanceNoMinimo = 2;

/// Falha prevista da ferramenta: a mensagem basta, sem a pilha.
class ErroDaBase implements Exception {
  ErroDaBase(this.mensagem);
  final String mensagem;
  @override
  String toString() => mensagem;
}

/// O que vale para a base inteira.
class Totais {
  const Totais({
    required this.mes,
    required this.data,
    required this.partidas,
    required this.mestres,
  });

  factory Totais.daBase(BaseDeLances base) => Totais(
    mes: base.mes,
    data: base.data,
    partidas: FaixaDeRating.values.map(base.partidasDaFaixa).toList(),
    mestres: base.partidasDeMestres,
  );

  /// "AAAA-MM".
  final String mes;

  /// AAAAMMDD.
  final int data;
  final List<int> partidas;
  final int mestres;
}

class PosicaoParaGravar {
  PosicaoParaGravar({
    required this.resumo64,
    required this.partidas,
    required this.mestres,
    required this.marcas,
    Map<int, List<int>>? lances,
  }) : lances = lances ?? {};

  final int resumo64;
  final List<int> partidas;
  final int mestres;

  /// Só as marcas das listas; as outras o escritor calcula.
  final int marcas;

  /// Do código do lance para as partidas em cada faixa.
  final Map<int, List<int>> lances;
}

bool entraNaBase(
  List<int> partidas,
  int mestres,
  bool naLista,
  Totais totais,
  int corte,
) {
  if (naLista) return true;
  if (mestres > 0 && mestres * corteDosMestres >= totais.mestres) return true;
  for (var f = 0; f < partidas.length; f++) {
    final n = partidas[f];
    if (n >= partidasNoMinimo && n * corte >= totais.partidas[f]) return true;
  }
  return false;
}

bool _lanceEntra(List<int> doLance, List<int> daPosicao) {
  for (var f = 0; f < doLance.length; f++) {
    final n = doLance[f];
    if (n >= _partidasDoLanceNoMinimo && n * _umEmCada >= daPosicao[f]) {
      return true;
    }
  }
  return false;
}

/// Escreve a base. Falha se duas posições tiverem o mesmo resumo de 48 bits:
/// uma responderia pela outra.
Uint8List escreverBase(
  List<PosicaoParaGravar> posicoes,
  Totais totais,
  int corte,
) {
  final ordem = [
    ...posicoes,
  ]..sort((a, b) => resumoCurto(a.resumo64).compareTo(resumoCurto(b.resumo64)));
  for (var i = 1; i < ordem.length; i++) {
    if (resumoCurto(ordem[i].resumo64) == resumoCurto(ordem[i - 1].resumo64)) {
      throw ErroDaBase(
        'Duas posições com o mesmo resumo de 48 bits: '
        '${ordem[i - 1].resumo64.toRadixString(16)} e '
        '${ordem[i].resumo64.toRadixString(16)}',
      );
    }
  }

  const porBloco = FormatoDaBase.posicoesPorBloco;
  final registros = _Bytes();
  final indice = _Bytes();
  final corpo = _Bytes();
  var lances = 0;
  for (var i = 0; i < ordem.length; i++) {
    final posicao = ordem[i];
    final resumo = resumoCurto(posicao.resumo64);
    if (i % porBloco == 0) {
      indice
        ..u48(resumo)
        ..u32(registros.tamanho);
    }
    corpo.limpar();
    var marcas = posicao.marcas;
    if (posicao.mestres > 0) marcas |= FormatoDaBase.marcaDeMestres;
    for (var f = 0; f < posicao.partidas.length; f++) {
      if (posicao.partidas[f] > 0) marcas |= FormatoDaBase.marcaDaFaixa0 << f;
    }
    corpo.u16(marcas);
    posicao.partidas.where((n) => n > 0).forEach(corpo.variavel);
    if (posicao.mestres > 0) corpo.variavel(posicao.mestres);
    for (final codigo in posicao.lances.keys.toList()..sort()) {
      final partidas = posicao.lances[codigo]!;
      if (!_lanceEntra(partidas, posicao.partidas)) continue;
      var faixas = 0;
      for (var f = 0; f < partidas.length; f++) {
        if (partidas[f] > 0) faixas |= 1 << f;
      }
      corpo
        ..u16(codigo)
        ..u8(faixas);
      partidas.where((n) => n > 0).forEach(corpo.variavel);
      lances++;
    }
    registros
      ..u48(resumo)
      ..variavel(corpo.tamanho)
      ..tudoDe(corpo);
  }

  final [ano, mes] = totais.mes.split('-').map(int.parse).toList();
  final arquivo = _Bytes();
  FormatoDaBase.assinatura.forEach(arquivo.u8);
  arquivo
    ..u16(FormatoDaBase.versao)
    ..u16(porBloco)
    ..u32(FormatoDaBase.tamanhoDoCabecalho + indice.tamanho + registros.tamanho)
    ..u32(ordem.length)
    ..u32(lances)
    ..u32(indice.tamanho ~/ FormatoDaBase.tamanhoNoIndice)
    ..u16(ano)
    ..u16(mes)
    ..u32(totais.data);
  FaixaDeRating.limites.forEach(arquivo.u16);
  totais.partidas.forEach(arquivo.u32);
  arquivo
    ..u32(totais.mestres)
    ..u32(corte)
    ..tudoDe(indice)
    ..tudoDe(registros);
  return arquivo.pronto();
}

/// Uma base menor a partir da [completa], sem ler partida nenhuma: dá os
/// mesmos bytes que gerá-la direto com este [corte].
Uint8List cortarBase(BaseDeLances completa, int corte) {
  if (corte > completa.corte) {
    throw ErroDaBase(
      'Corte de $corte: a base de origem só tem até ${completa.corte}',
    );
  }
  final totais = Totais.daBase(completa);
  final posicoes = <PosicaoParaGravar>[];
  for (final p in completa.todas) {
    final naLista = p.naListaDoScid || p.naListaDoLichess;
    if (!entraNaBase(
      p.partidasPorFaixa,
      p.partidasDeMestres,
      naLista,
      totais,
      corte,
    )) {
      continue;
    }
    posicoes.add(
      PosicaoParaGravar(
        resumo64: p.resumo << 16,
        partidas: p.partidasPorFaixa,
        mestres: p.partidasDeMestres,
        marcas:
            (p.naListaDoScid ? FormatoDaBase.marcaDoScid : 0) |
            (p.naListaDoLichess ? FormatoDaBase.marcaDoLichess : 0),
        lances: {
          for (final l in p.lances)
            FormatoDaBase.codigoDoLance(l.uci): l.partidasPorFaixa,
        },
      ),
    );
  }
  return escreverBase(posicoes, totais, corte);
}

/// Bytes que crescem, em little-endian.
class _Bytes {
  var _dados = Uint8List(256);
  int tamanho = 0;

  void limpar() => tamanho = 0;

  void _caber(int mais) {
    if (tamanho + mais <= _dados.length) return;
    var novo = 2 * _dados.length;
    while (novo < tamanho + mais) {
      novo *= 2;
    }
    _dados = Uint8List(novo)..setRange(0, tamanho, _dados);
  }

  void u8(int n) {
    _caber(1);
    _dados[tamanho++] = n;
  }

  void _inteiro(int n, int bytes) {
    for (var i = 0; i < bytes; i++) {
      u8(n >> (8 * i) & 0xff);
    }
  }

  void u16(int n) => _inteiro(n, 2);
  void u32(int n) => _inteiro(n, 4);
  void u48(int n) => _inteiro(n, 6);

  void variavel(int n) {
    var resto = n;
    while (resto >= 0x80) {
      u8(resto & 0x7f | 0x80);
      resto >>= 7;
    }
    u8(resto);
  }

  void tudoDe(_Bytes outro) {
    _caber(outro.tamanho);
    _dados.setRange(tamanho, tamanho + outro.tamanho, outro._dados);
    tamanho += outro.tamanho;
  }

  Uint8List pronto() => Uint8List.sublistView(_dados, 0, tamanho);
}
