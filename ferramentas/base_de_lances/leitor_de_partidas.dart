/// Leitura em fluxo de um PGN grande: recebe pedaços de bytes, entrega os
/// cabeçalhos que interessam e os números dos primeiros lances.
///
/// Anda byte a byte, sem montar texto, para dar conta do mês inteiro do
/// Lichess. Aceita LF e CRLF, comentário com qualquer texto (várias linhas,
/// colchetes), variantes aninhadas, `$n`, sinais no fim do lance e a última
/// partida sem linha em branco depois.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'arvore_de_contagem.dart';

/// Cabeçalhos de uma partida. O leitor usa sempre o mesmo objeto.
class Cabecalhos {
  /// Rating, ou -1 se não veio ou não é número ("?").
  int brancas = -1;
  int pretas = -1;
  bool temBot = false;

  /// TimeControl como veio; vazio se não veio.
  String ritmo = '';
  bool temFen = false;
  bool temSetUp = false;

  /// Variant como veio; vazio se não veio.
  String variante = '';

  void limpar() {
    brancas = -1;
    pretas = -1;
    temBot = false;
    ritmo = '';
    temFen = false;
    temSetUp = false;
    variante = '';
  }
}

/// Quem decide o que fazer com cada partida.
abstract interface class OuvinteDePartidas {
  /// Chamado quando os cabeçalhos acabam. Falso: os lances são pulados e
  /// [partida] não é chamado.
  bool cabecalhosProntos(Cabecalhos cabecalhos);

  /// A partida aceita, com os [quantos] primeiros lances. Falso: para de ler.
  bool partida(Uint16List lances, int quantos);
}

class LeitorDePartidas {
  LeitorDePartidas(this._vocabulario, this._ouvinte, {this.maximo = 40});

  final Vocabulario _vocabulario;
  final OuvinteDePartidas _ouvinte;

  /// Meios-lances lidos de cada partida.
  final int maximo;

  // Onde a leitura está.
  static const _fora = 0; // entre partidas e entre cabeçalhos
  static const _cabecalho = 1; // dentro de uma linha [Nome "valor"]
  static const _lances = 2;
  static const _pulando = 3; // lances que não interessam

  var _estado = _fora;
  var _emComentario = false;
  var _ateOFimDaLinha = false; // comentário começado por ";"
  var _profundidade = 0; // variantes abertas

  /// Quebras de linha seguidas, sem outro texto no meio: 1 = começo de linha,
  /// 2 ou mais = depois de uma linha em branco.
  var _quebras = 1;

  var _temCabecalho = false;
  final _cabecalhos = Cabecalhos();
  final _linha = Uint8List(256);
  var _tamanhoDaLinha = 0;

  late final _numeros = Uint16List(maximo);
  var _quantos = 0;

  // O pedaço de texto dos lances que está sendo lido, empacotado.
  var _texto = 0;
  var _tamanhoDoTexto = 0;
  var _soAlgarismos = true;
  var _sinal = false; // $n

  var _parou = false;

  /// Lê os [quantos] primeiros bytes de [dados]. Falso: o ouvinte mandou
  /// parar, e o resto não foi lido.
  bool ler(Uint8List dados, int quantos) {
    var i = 0;
    while (i < quantos && !_parou) {
      if (_estado == _cabecalho) {
        i = _lerCabecalho(dados, i, quantos);
      } else if (_emComentario) {
        while (i < quantos && dados[i] != 0x7d) {
          i++;
        }
        if (i < quantos) {
          i++;
          _emComentario = false;
          _quebras = 0;
        }
      } else if (_ateOFimDaLinha) {
        while (i < quantos && dados[i] != 0x0a) {
          i++;
        }
        if (i < quantos) _ateOFimDaLinha = false; // o \n é lido abaixo
      } else if (_estado == _pulando) {
        i = _pular(dados, i, quantos);
      } else {
        i = _lerTexto(dados, i, quantos);
      }
    }
    return !_parou;
  }

  /// Fim da entrada: fecha a última partida, tenha ou não linha em branco.
  void terminar() {
    if (_parou) return;
    if (_estado == _cabecalho) _fecharCabecalho();
    if (_estado == _lances) {
      _fecharTexto();
      if (_estado == _lances) _entregar();
    } else if (_temCabecalho) {
      _comecarLances();
      if (_estado == _lances) _entregar();
    }
    _estado = _fora;
  }

  int _lerCabecalho(Uint8List dados, int de, int ate) {
    var i = de;
    while (i < ate) {
      final b = dados[i++];
      if (b == 0x0a) {
        _fecharCabecalho();
        return i;
      }
      if (_tamanhoDaLinha < _linha.length) _linha[_tamanhoDaLinha++] = b;
    }
    return i;
  }

  void _fecharCabecalho() {
    _estado = _fora;
    _quebras = 1;
    // [Nome "valor"]: _linha não tem o "[" do começo.
    var espaco = 0;
    while (espaco < _tamanhoDaLinha && _linha[espaco] != 0x20) {
      espaco++;
    }
    var fim = _tamanhoDaLinha - 1;
    while (fim > espaco && _linha[fim] != 0x22) {
      fim--;
    }
    final comeco = espaco + 2;
    String valor() =>
        fim > comeco ? latin1.decode(_linha.sublist(comeco, fim)) : '';
    bool ehNome(List<int> nome) {
      if (nome.length != espaco) return false;
      for (var i = 0; i < espaco; i++) {
        if (_linha[i] != nome[i]) return false;
      }
      return true;
    }

    if (ehNome(_event)) {
      // Partida nova sem que a anterior tivesse lances nem resultado.
      if (_temCabecalho) {
        _comecarLances();
        if (_estado == _lances) _entregar();
        _estado = _fora;
        if (_parou) return;
      }
    } else if (ehNome(_whiteElo)) {
      _cabecalhos.brancas = _numeroEm(comeco, fim);
    } else if (ehNome(_blackElo)) {
      _cabecalhos.pretas = _numeroEm(comeco, fim);
    } else if (ehNome(_timeControl)) {
      _cabecalhos.ritmo = valor();
    } else if (ehNome(_whiteTitle) || ehNome(_blackTitle)) {
      if (valor() == 'BOT') _cabecalhos.temBot = true;
    } else if (ehNome(_fen)) {
      _cabecalhos.temFen = true;
    } else if (ehNome(_setUp)) {
      _cabecalhos.temSetUp = true;
    } else if (ehNome(_variant)) {
      _cabecalhos.variante = valor();
    }
    _temCabecalho = true;
  }

  int _numeroEm(int de, int ate) {
    if (de >= ate || ate - de > 4) return -1;
    var n = 0;
    for (var i = de; i < ate; i++) {
      final algarismo = _linha[i] - 0x30;
      if (algarismo < 0 || algarismo > 9) return -1;
      n = 10 * n + algarismo;
    }
    return n;
  }

  static final _event = ascii.encode('Event');
  static final _whiteElo = ascii.encode('WhiteElo');
  static final _blackElo = ascii.encode('BlackElo');
  static final _timeControl = ascii.encode('TimeControl');
  static final _whiteTitle = ascii.encode('WhiteTitle');
  static final _blackTitle = ascii.encode('BlackTitle');
  static final _fen = ascii.encode('FEN');
  static final _setUp = ascii.encode('SetUp');
  static final _variant = ascii.encode('Variant');

  void _comecarLances() {
    _estado = _ouvinte.cabecalhosProntos(_cabecalhos) ? _lances : _pulando;
    _cabecalhos.limpar();
    _temCabecalho = false;
    _quantos = 0;
    _profundidade = 0;
    _limparTexto();
  }

  void _entregar() {
    _estado = _fora;
    if (!_ouvinte.partida(_numeros, _quantos)) _parou = true;
  }

  void _limparTexto() {
    _texto = 0;
    _tamanhoDoTexto = 0;
    _soAlgarismos = true;
    _sinal = false;
  }

  /// Começa uma linha de cabeçalho no "[" de [dados].
  void _abrirCabecalho() {
    _estado = _cabecalho;
    _tamanhoDaLinha = 0;
  }

  /// Pula os lances até o "[" que abre uma linha depois de linha em branco.
  int _pular(Uint8List dados, int de, int ate) {
    var i = de;
    while (i < ate) {
      final b = dados[i++];
      if (b == 0x7b) {
        _emComentario = true;
        return i;
      }
      if (b == 0x0a) {
        _quebras++;
      } else if (b == 0x5b && _quebras >= 2) {
        _abrirCabecalho();
        return i;
      } else if (b > 0x20) {
        _quebras = 0;
        if (b == 0x3b) {
          _ateOFimDaLinha = true;
          return i;
        }
      }
    }
    return i;
  }

  /// Lê entre partidas ([_fora]) e dentro dos lances ([_lances]).
  int _lerTexto(Uint8List dados, int de, int ate) {
    var i = de;
    while (i < ate) {
      final b = dados[i++];
      if (b <= 0x20) {
        if (b == 0x0a) _quebras++;
        if (_estado == _lances) {
          _fecharTexto();
          if (_estado != _lances) return i;
        }
        continue;
      }
      if (b == 0x5b) {
        final novaPartida = _estado == _fora
            ? _quebras >= 1
            : _quebras >= 2; // partida que acabou sem resultado
        if (novaPartida) {
          if (_estado == _lances) {
            _entregar();
            if (_parou) return i;
          }
          _abrirCabecalho();
          return i;
        }
      }
      _quebras = 0;
      if (_estado == _fora) {
        // Lances sem nenhum cabeçalho antes: resto solto, não é partida.
        if (!_temCabecalho) {
          if (b == 0x7b) {
            _emComentario = true;
            return i;
          }
          continue;
        }
        _comecarLances();
        if (_estado == _pulando) return i - 1; // este byte pode abrir um "{"
      }
      switch (b) {
        case 0x7b: // {
          _fecharTexto();
          _emComentario = true;
          return i;
        case 0x3b: // ;
          _fecharTexto();
          _ateOFimDaLinha = true;
          return i;
        case 0x28: // (
          _fecharTexto();
          _profundidade++;
        case 0x29: // )
          _fecharTexto();
          if (_profundidade > 0) _profundidade--;
        case 0x24: // $
          _fecharTexto();
          _sinal = true;
        case 0x21 || 0x3f || 0x2b || 0x23: // ! ? + #, só no fim do lance
          break;
        case 0x2e when _soAlgarismos: // o ponto de "1." e de "1..."
          _limparTexto();
        default:
          if (b < 0x30 || b > 0x39) _soAlgarismos = false;
          _texto = _texto << 8 | b;
          _tamanhoDoTexto++;
      }
      if (_estado != _lances) return i;
    }
    return i;
  }

  /// Fecha o pedaço lido: número de lance, resultado, sinal ou lance.
  void _fecharTexto() {
    if (_tamanhoDoTexto == 0) {
      _sinal = false;
      return;
    }
    final texto = _tamanhoDoTexto <= 8 ? _texto : Vocabulario.grandeDemais;
    final ignorar = _sinal || _soAlgarismos || _profundidade > 0;
    _limparTexto();
    if (ignorar) return;
    if (texto == _venceBrancas ||
        texto == _vencePretas ||
        texto == _empate ||
        texto == _semResultado) {
      _entregar();
      return;
    }
    _numeros[_quantos++] = _vocabulario.numero(texto);
    if (_quantos == maximo) {
      _entregar();
      if (!_parou) _estado = _pulando;
    }
  }

  static int _empacotar(String s) =>
      ascii.encode(s).fold(0, (n, b) => n << 8 | b);
  static final _venceBrancas = _empacotar('1-0');
  static final _vencePretas = _empacotar('0-1');
  static final _empate = _empacotar('1/2-1/2');
  static final _semResultado = _empacotar('*');
}
