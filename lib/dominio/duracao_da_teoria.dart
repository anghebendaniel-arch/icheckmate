/// Quantos lances de teoria da própria pessoa ainda vêm de uma posição, se o
/// adversário só jogar teoria (R14c).
library;

import 'consulta_da_base.dart';
import 'sugestoes_da_montagem.dart' show parteDaTeoriaAVista;

/// A conta e o que ela já sabe, por posição e lado: dura enquanto durar a
/// [ConsultaDaBase], que a guarda. Com [meus], só os lances que ela diz contam na
/// vez da pessoa; onde ela é nula, a teoria.
class DuracaoDaTeoria {
  DuracaoDaTeoria(this._consulta, {this.meus});

  final ConsultaDaBase _consulta;

  /// Os destinos dos lances da pessoa numa posição.
  final List<String>? Function(String chave)? meus;
  final Map<(String, bool), double> _memoria = {};

  /// A de um lance de teoria da pessoa, contando ele. O que a memória ainda não
  /// tem se calcula na hora.
  double doLance(LanceDaMontagem lance) =>
      1 + conta(lance.destino, daPessoa: false).deUmaVez();

  /// A de [chave], com a vez da pessoa ou do adversário.
  ContaDaDuracao conta(String chave, {required bool daPessoa}) =>
      ContaDaDuracao._(this, chave, daPessoa: daPessoa);

  /// Os lances de teoria que contam em [chave]: o destino e o peso.
  List<(String, int)> _seguintes(String chave, {required bool daPessoa}) {
    final lugar = _consulta.lugar(chave);
    if (daPessoa) {
      if (meus?.call(chave) case final destinos?) {
        return [for (final d in destinos) (d, 1)];
      }
      if (!_consulta.segue(chave)) return const [];
      final legais = [
        for (final r in lugar.respostas)
          if (lugar.lance(r.uci) case final l?) (r.parte, l.destino),
      ];
      return [
        // O mais jogado conta também com menos de 1%.
        for (final (i, (parte, destino)) in legais.indexed)
          if ((i == 0 || parte >= parteDaTeoriaAVista) &&
              _consulta.lugar(destino).ehTeoria)
            (destino, 1),
      ];
    }
    final deMestres = <(String, int)>[
      for (final r in lugar.respostas)
        if (lugar.lance(r.uci) case final l?)
          if (_consulta.lugar(l.destino)
              case LugarNaBase(ehTeoria: true, :final partidasDeMestres)
              when partidasDeMestres > 0)
            (l.destino, partidasDeMestres),
    ];
    final total = deMestres.fold(0, (soma, l) => soma + l.$2);
    return [
      for (final l in deMestres)
        if (l.$2 >= total * _parteDosMestres) l,
    ];
  }
}

/// Um lance do adversário com menos que isto das partidas de mestres não conta.
const _parteDosMestres = 0.01;

/// Uma posição do caminho em conta.
class _NoCaminho {
  _NoCaminho(this.chave, this.seguintes, {required this.daPessoa});

  final String chave;
  final bool daPessoa;
  final List<(String, int)> seguintes;
  int indice = 0;

  /// Na vez da pessoa, o maior; na do adversário, a soma com os pesos.
  double valor = 0;

  /// A posição mais alta do caminho a que a conta daqui voltou. Quem faz parte
  /// de um círculo não vai para a memória: o valor depende de por onde se chega.
  int? volta;

  void somar(double seguinte) {
    final peso = seguintes[indice++].$2;
    if (!daPessoa) {
      valor += seguinte * peso;
    } else if (seguinte + 1 > valor) {
      valor = seguinte + 1;
    }
  }

  void voltouA(int? nivel) {
    if (nivel != null && (volta == null || nivel < volta!)) volta = nivel;
  }

  double get resultado {
    if (daPessoa || seguintes.isEmpty) return valor;
    return valor / seguintes.fold(0, (soma, l) => soma + l.$2);
  }
}

/// A conta de uma posição, uma por [passo]: a tela para no meio dela para não
/// travar.
class ContaDaDuracao {
  ContaDaDuracao._(this._duracao, this._chave, {required this._daPessoa}) {
    _valor = _duracao._memoria[(_chave, _daPessoa)];
    if (_valor == null) _entrar(_chave, daPessoa: _daPessoa);
  }

  final DuracaoDaTeoria _duracao;
  final String _chave;
  final bool _daPessoa;
  final List<_NoCaminho> _caminho = [];
  final Map<String, int> _niveis = {};
  double? _valor;

  double deUmaVez() {
    while (passo()) {}
    return _valor!;
  }

  /// Falso: acabou.
  bool passo() {
    if (_valor != null) return false;
    final aqui = _caminho.last;
    if (aqui.indice < aqui.seguintes.length) {
      final (destino, _) = aqui.seguintes[aqui.indice];
      if (_niveis[destino] case final nivel?) {
        // Voltou a uma posição do próprio caminho: vale 0.
        aqui
          ..voltouA(nivel)
          ..somar(0);
      } else if (_duracao._memoria[(destino, !aqui.daPessoa)]
          case final sabido?) {
        aqui.somar(sabido);
      } else {
        _entrar(destino, daPessoa: !aqui.daPessoa);
      }
      return true;
    }
    _caminho.removeLast();
    _niveis.remove(aqui.chave);
    final nivel = _caminho.length;
    final volta = aqui.volta;
    if (volta == null) {
      _duracao._memoria[(aqui.chave, aqui.daPessoa)] = aqui.resultado;
    } else if (volta < nivel) {
      _caminho.last.voltouA(volta);
    }
    if (nivel > 0) {
      _caminho.last.somar(aqui.resultado);
      return true;
    }
    _valor = aqui.resultado;
    return false;
  }

  void _entrar(String chave, {required bool daPessoa}) {
    _niveis[chave] = _caminho.length;
    _caminho.add(
      _NoCaminho(
        chave,
        _duracao._seguintes(chave, daPessoa: daPessoa),
        daPessoa: daPessoa,
      ),
    );
  }
}
