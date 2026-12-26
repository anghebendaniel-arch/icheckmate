/// Da árvore de textos para as posições: anda pela árvore com o dartchess uma
/// vez só, junta os caminhos que chegam à mesma posição e escolhe o que entra.
library;

import 'dart:typed_data';

import 'package:dartchess/dartchess.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';

import 'arvore_de_contagem.dart';
import 'escritor_da_base.dart';

final _faixas = FaixaDeRating.values.length;

/// As posições vistas, achadas pelo resumo de 64 bits da chave. São dezenas de
/// milhões, então não há texto guardado: duas posições só se misturariam com
/// o mesmo resumo de 64 bits (chance de uns 3 em 100 mil com 30 milhões). O de
/// 48 bits, que vai no arquivo, nunca junta posições; o escritor confere.
class PosicoesContadas {
  static const _capacidadeInicial = 1 << 16;

  var _resumos = Int64List(_capacidadeInicial);
  var _partidas = Uint32List(_capacidadeInicial * _faixas);
  var _mestres = Uint32List(_capacidadeInicial);
  var _marcas = Uint8List(_capacidadeInicial);
  var _casas = Uint32List(4 * _capacidadeInicial); // índice + 1; 0 = vazia
  int _quantas = 0;

  int get quantas => _quantas;

  int resumo(int posicao) => _resumos[posicao];
  int partidas(int posicao, int faixa) => _partidas[posicao * _faixas + faixa];
  int mestres(int posicao) => _mestres[posicao];
  int marcas(int posicao) => _marcas[posicao];

  /// O índice da posição com este resumo de 64 bits, ou -1.
  int procurar(int resumo) {
    var i = resumo & (_casas.length - 1);
    while (_casas[i] != 0) {
      if (_resumos[_casas[i] - 1] == resumo) return _casas[i] - 1;
      i = (i + 1) & (_casas.length - 1);
    }
    return -1;
  }

  /// Como [procurar], criando a posição se ela ainda não existe.
  int indice(int resumo) {
    final achada = procurar(resumo);
    if (achada >= 0) return achada;
    if (_quantas == _resumos.length) _crescer();
    _resumos[_quantas] = resumo;
    _ocupar(_quantas++);
    return _quantas - 1;
  }

  void _ocupar(int posicao) {
    var i = _resumos[posicao] & (_casas.length - 1);
    while (_casas[i] != 0) {
      i = (i + 1) & (_casas.length - 1);
    }
    _casas[i] = posicao + 1;
  }

  void _crescer() {
    final novo = 2 * _quantas;
    _resumos = Int64List(novo)..setRange(0, _quantas, _resumos);
    _partidas = Uint32List(novo * _faixas)
      ..setRange(0, _quantas * _faixas, _partidas);
    _mestres = Uint32List(novo)..setRange(0, _quantas, _mestres);
    _marcas = Uint8List(novo)..setRange(0, _quantas, _marcas);
    if (4 * _quantas > _casas.length) {
      _casas = Uint32List(4 * novo);
      for (var p = 0; p < _quantas; p++) {
        _ocupar(p);
      }
    }
  }

  void somarPartidas(int posicao, int faixa, int n) =>
      _partidas[posicao * _faixas + faixa] += n;
  void somarMestres(int posicao, int n) => _mestres[posicao] += n;
  void marcar(int posicao, int marca) => _marcas[posicao] |= marca;
}

/// O caminho feito numa árvore: a posição e o lance de cada nó.
class _Percurso {
  _Percurso(int nos)
    : posicoes = Uint32List(nos)..fillRange(0, nos, naoVisitado),
      lances = Uint16List(nos);

  static const recusado = 0xffff;
  static const naoVisitado = 0xffffffff;

  /// Índice da posição de cada nó; [naoVisitado] no lance recusado e em tudo
  /// o que vem depois dele.
  final Uint32List posicoes;
  final Uint16List lances;

  /// Partidas que passaram por um lance que o dartchess recusou.
  int partidasRecusadas = 0;

  /// Os primeiros lances recusados, para o relatório.
  final exemplos = <String>[];
}

/// As posições das duas árvores e das duas listas, já somadas.
class Montagem {
  Montagem({
    required this.comuns,
    required this.mestres,
    required Set<String> doScid,
    required Set<String> doLichess,
  }) {
    _percursoDasComuns = _percorrer(comuns, (posicao, no) {
      for (var f = 0; f < _faixas; f++) {
        posicoes.somarPartidas(posicao, f, comuns.contagem(no, f));
      }
    });
    _percursoDosMestres = _percorrer(
      mestres,
      (posicao, no) => posicoes.somarMestres(posicao, mestres.contagem(no, 0)),
    );
    for (final (chaves, marca) in [
      (doScid, FormatoDaBase.marcaDoScid),
      (doLichess, FormatoDaBase.marcaDoLichess),
    ]) {
      for (final chave in chaves) {
        posicoes.marcar(posicoes.indice(resumoDaChave(chave)), marca);
      }
    }
  }

  final ArvoreDeContagem comuns;
  final ArvoreDeContagem mestres;
  final posicoes = PosicoesContadas();
  late final _Percurso _percursoDasComuns;
  late final _Percurso _percursoDosMestres;

  int get recusadasNasComuns => _percursoDasComuns.partidasRecusadas;
  int get recusadasNosMestres => _percursoDosMestres.partidasRecusadas;
  List<String> get exemplosRecusados => [
    ..._percursoDasComuns.exemplos,
    ..._percursoDosMestres.exemplos,
  ];

  /// Falha se mais de 0,1% das partidas de uma das árvores tem lance recusado.
  void conferirRecusados() {
    for (final (nome, arvore, percurso) in [
      ('comuns', comuns, _percursoDasComuns),
      ('de mestres', mestres, _percursoDosMestres),
    ]) {
      if (percurso.partidasRecusadas * 1000 > arvore.visitas(0)) {
        throw ErroDaBase(
          'Lance recusado em ${percurso.partidasRecusadas} de '
          '${arvore.visitas(0)} partidas $nome (o limite é 0,1%): '
          '${percurso.exemplos.join('; ')}',
        );
      }
    }
  }

  _Percurso _percorrer(
    ArvoreDeContagem arvore,
    void Function(int posicao, int no) somar,
  ) {
    final percurso = _Percurso(arvore.nos);
    void visitar(int no, Position posicao, int indice, List<String> caminho) {
      percurso.posicoes[no] = indice;
      somar(indice, no);
      for (var f = arvore.filho(no); f != 0; f = arvore.irmao(f)) {
        final texto = arvore.vocabulario.texto(arvore.lance(f));
        final lance = posicao.parseSan(texto);
        final jogado = lance == null ? null : normalizarLance(posicao, lance);
        if (jogado == null) {
          percurso.lances[f] = _Percurso.recusado;
          percurso.partidasRecusadas += arvore.visitas(f);
          if (percurso.exemplos.length < 5) {
            percurso.exemplos.add([...caminho, texto].join(' '));
          }
          continue;
        }
        percurso.lances[f] = FormatoDaBase.codigoDoLance(jogado.uci);
        caminho.add(texto);
        visitar(
          f,
          jogado.destino,
          posicoes.indice(resumoDaChave(jogado.chaveDeDestino)),
          caminho,
        );
        caminho.removeLast();
      }
    }

    visitar(
      0,
      Chess.initial,
      posicoes.indice(resumoDaChave(chaveDaPosicao(Chess.initial))),
      [],
    );
    return percurso;
  }

  /// As posições que entram com este [corte], com os lances delas, prontas
  /// para o [escreverBase].
  List<PosicaoParaGravar> escolher(Totais totais, int corte) {
    final escolhidas = <PosicaoParaGravar>[];
    final lugar = Uint32List(posicoes.quantas); // índice em escolhidas + 1
    for (var p = 0; p < posicoes.quantas; p++) {
      final partidas = [
        for (var f = 0; f < _faixas; f++) posicoes.partidas(p, f),
      ];
      final marcas = posicoes.marcas(p);
      final mestres = posicoes.mestres(p);
      if (!entraNaBase(partidas, mestres, marcas != 0, totais, corte)) continue;
      escolhidas.add(
        PosicaoParaGravar(
          resumo64: posicoes.resumo(p),
          partidas: partidas,
          mestres: mestres,
          marcas: marcas,
        ),
      );
      lugar[p] = escolhidas.length;
    }
    // Os lances: cada nó soma os filhos na posição dele.
    final percurso = _percursoDasComuns;
    for (var no = 0; no < comuns.nos; no++) {
      final posicao = percurso.posicoes[no];
      if (posicao == _Percurso.naoVisitado) continue;
      final onde = lugar[posicao];
      if (onde == 0) continue;
      final lances = escolhidas[onde - 1].lances;
      for (var f = comuns.filho(no); f != 0; f = comuns.irmao(f)) {
        final codigo = percurso.lances[f];
        if (codigo == _Percurso.recusado) continue;
        final contagem = lances[codigo] ??= List.filled(_faixas, 0);
        for (var faixa = 0; faixa < _faixas; faixa++) {
          contagem[faixa] += comuns.contagem(f, faixa);
        }
      }
    }
    return escolhidas;
  }
}
