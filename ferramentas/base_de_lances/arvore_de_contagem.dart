/// Contagem das partidas numa árvore de textos de lance, em listas tipadas
/// (nenhum objeto por nó): 1º filho, próximo irmão, texto do lance e uma
/// contagem por faixa. Ninguém monta posição aqui; isso é da montagem.dart.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Cada texto de lance vira um número. O texto chega empacotado, um byte por
/// caractere (cabem 8; o maior lance, "Qa1xb2" ou "exd8=Q", tem 6).
class Vocabulario {
  Vocabulario();

  /// Texto com mais de 8 caracteres: não é lance, e o dartchess o recusa.
  static const grandeDemais = 0x3f; // "?"

  static const _limite = 0x10000; // o número do lance tem 2 bytes

  final _textos = Int64List(_limite);
  final _casas = Uint32List(4 * _limite); // número + 1; 0 = vazia
  int _quantos = 0;

  int get tamanho => _quantos;

  int numero(int empacotado) {
    var i = (empacotado * 0x9E3779B97F4A7C15) >>> 46;
    while (true) {
      final n = _casas[i];
      if (n == 0) break;
      if (_textos[n - 1] == empacotado) return n - 1;
      i = (i + 1) & (4 * _limite - 1);
    }
    if (_quantos == _limite) {
      throw StateError('Mais de $_limite textos de lance diferentes');
    }
    _textos[_quantos] = empacotado;
    _casas[i] = ++_quantos;
    return _quantos - 1;
  }

  String texto(int numero) {
    final letras = <int>[];
    for (var t = _textos[numero]; t != 0; t = t >>> 8) {
      letras.add(t & 0xff);
    }
    return latin1.decode(letras.reversed.toList());
  }
}

class ArvoreDeContagem {
  /// Com [visitasAntesDoFilho] = 2, o filho só nasce quando o pai já passou de
  /// 2 visitas: as 2 primeiras partidas que chegam a cada nó param ali. Um nó
  /// na profundidade d perde, então, no máximo 2 × d partidas.
  ArvoreDeContagem({required this.faixas, this.visitasAntesDoFilho = 0})
    : vocabulario = Vocabulario(),
      _nos = 1,
      _filho = Uint32List(_capacidadeInicial),
      _irmao = Uint32List(_capacidadeInicial),
      _lance = Uint16List(_capacidadeInicial),
      _contagem = Uint32List(_capacidadeInicial * faixas);

  static const _capacidadeInicial = 1 << 16;

  final int faixas;
  final int visitasAntesDoFilho;
  final Vocabulario vocabulario;

  int _nos; // o nó 0 é a posição inicial
  Uint32List _filho; // 0 = não tem
  Uint32List _irmao;
  Uint16List _lance;
  Uint32List _contagem;

  int get nos => _nos;
  int filho(int no) => _filho[no];
  int irmao(int no) => _irmao[no];
  int lance(int no) => _lance[no];
  int contagem(int no, int faixa) => _contagem[no * faixas + faixa];

  int visitas(int no) {
    var soma = 0;
    for (var f = 0; f < faixas; f++) {
      soma += _contagem[no * faixas + f];
    }
    return soma;
  }

  /// Soma uma partida: os [quantos] primeiros números de [lances].
  void somar(Uint16List lances, int quantos, int faixa) {
    var no = 0;
    _contagem[faixa]++;
    for (var i = 0; i < quantos; i++) {
      final lance = lances[i];
      var anterior = 0;
      var proximo = _filho[no];
      while (proximo != 0 && _lance[proximo] != lance) {
        anterior = proximo;
        proximo = _irmao[proximo];
      }
      if (proximo == 0) {
        if (visitasAntesDoFilho > 0 && visitas(no) <= visitasAntesDoFilho) {
          return;
        }
        if (_nos == _filho.length) _crescer();
        proximo = _nos++;
        _lance[proximo] = lance;
        // No fim da fila: os lances comuns aparecem cedo e ficam na frente.
        if (anterior == 0) {
          _filho[no] = proximo;
        } else {
          _irmao[anterior] = proximo;
        }
      }
      no = proximo;
      _contagem[no * faixas + faixa]++;
    }
  }

  void _crescer() {
    final novo = _nos + (_nos >> 1);
    _filho = Uint32List(novo)..setRange(0, _nos, _filho);
    _irmao = Uint32List(novo)..setRange(0, _nos, _irmao);
    _lance = Uint16List(novo)..setRange(0, _nos, _lance);
    _contagem = Uint32List(novo * faixas)
      ..setRange(0, _nos * faixas, _contagem);
  }

  static const _marca = 0x41434b31; // "1KCA", só para não ler outro arquivo

  /// Guarda a árvore para a etapa seguinte, na mesma máquina.
  void gravar(String caminho) {
    final arquivo = File(caminho).openSync(mode: FileMode.write);
    try {
      void listas(TypedData dados) =>
          arquivo.writeFromSync(Uint8List.sublistView(dados));
      listas(
        Uint32List.fromList([
          _marca,
          _nos,
          faixas,
          visitasAntesDoFilho,
          vocabulario._quantos,
          0,
        ]),
      );
      listas(
        Int64List.sublistView(vocabulario._textos, 0, vocabulario._quantos),
      );
      listas(Uint32List.sublistView(_filho, 0, _nos));
      listas(Uint32List.sublistView(_irmao, 0, _nos));
      listas(Uint32List.sublistView(_contagem, 0, _nos * faixas));
      listas(Uint16List.sublistView(_lance, 0, _nos));
    } finally {
      arquivo.closeSync();
    }
  }

  factory ArvoreDeContagem.ler(String caminho) {
    final arquivo = File(caminho).openSync();
    try {
      void encher(TypedData dados) {
        final bytes = Uint8List.sublistView(dados);
        if (arquivo.readIntoSync(bytes) != bytes.length) {
          throw FormatException('Árvore de contagem cortada', caminho);
        }
      }

      final cabecalho = Uint32List(6);
      encher(cabecalho);
      if (cabecalho[0] != _marca) {
        throw FormatException('Não é uma árvore de contagem', caminho);
      }
      final arvore = ArvoreDeContagem(
        faixas: cabecalho[2],
        visitasAntesDoFilho: cabecalho[3],
      );
      final nos = arvore._nos = cabecalho[1];
      final textos = Int64List(cabecalho[4]);
      encher(textos);
      textos.forEach(arvore.vocabulario.numero);
      encher(arvore._filho = Uint32List(nos));
      encher(arvore._irmao = Uint32List(nos));
      encher(arvore._contagem = Uint32List(nos * arvore.faixas));
      encher(arvore._lance = Uint16List(nos));
      return arvore;
    } finally {
      arquivo.closeSync();
    }
  }
}
