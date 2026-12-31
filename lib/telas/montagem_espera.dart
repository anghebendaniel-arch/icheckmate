import 'dart:async';

import 'package:flutter/foundation.dart';

import '../dominio/consulta_da_base.dart';
import '../dominio/linha_do_estudo.dart' show lanceNumerado;
import '../dominio/montagem_do_repertorio.dart';
import '../dominio/saida_do_motor.dart';
import '../dominio/sugestoes_da_montagem.dart';

/// Quanto dura cada parte da espera de "Montar com ajuda" (R09d).
class RitmoDaMontagem {
  const RitmoDaMontagem({
    this.andar = const Duration(milliseconds: 500),
    this.guardado = const Duration(milliseconds: 900),
    this.mudanca = const Duration(milliseconds: 1200),
    this.fatia = const Duration(milliseconds: 8),
  });

  /// Tudo de uma vez: um passo que dura zero não aparece.
  static const semEspera = RitmoDaMontagem(
    andar: Duration.zero,
    guardado: Duration.zero,
    mudanca: Duration.zero,
    fatia: Duration(days: 1),
  );

  /// O das montagens abertas daqui em diante. O app nunca o troca; testes e
  /// cenários podem encurtar ou segurar.
  static RitmoDaMontagem atual = const RitmoDaMontagem();

  /// O movimento de uma peça.
  final Duration andar;

  /// "5… h6 guardado.", depois que a peça chega.
  final Duration guardado;

  /// "Agora, outra linha." ou "Mais adiante, nesta linha.".
  final Duration mudanca;

  /// Quanto a 1ª conta toma de cada quadro (R14c).
  final Duration fatia;
}

enum PassoDaEspera {
  /// A peça da pessoa anda, com a linha do lance marcada.
  guardado,

  /// A próxima pergunta é de outro lugar: a posição de antes do último lance do
  /// adversário.
  outraLinha,
  maisAdiante,

  /// A peça do adversário anda.
  adversario,
}

/// A pergunta que a pessoa acabou de responder, como estava na tela: o controle
/// já está na próxima.
class PerguntaRespondida {
  const PerguntaRespondida({
    required this.aqui,
    required this.guardado,
    required this.jaGuardados,
    required this.linhas,
    required this.comTodas,
    required this.semStockfish,
    required this.avaliacoes,
    required this.jaAndou,
  });

  final PosicaoDaMontagem aqui;
  final LanceDaMontagem guardado;

  /// Os que a posição já tinha, pelo UCI.
  final Set<String> jaGuardados;
  final LinhasNaTela linhas;

  /// O "Mais N" estava aberto.
  final bool comTodas;
  final bool semStockfish;

  /// De cada linha, pelo UCI; ausente se não chegou.
  final Map<String, Avaliacao> avaliacoes;

  /// O lance foi jogado no tabuleiro: a peça já está na casa, ou a caminho.
  final bool jaAndou;

  String get numerado => numerar(guardado);
  String numerar(LanceDaMontagem lance) =>
      lanceNumerado(aqui.caminho.length, lance.san);
}

/// O que a tela mostra num passo da espera.
class MomentoDaEspera {
  const MomentoDaEspera._(
    this.passo,
    this.respondida, {
    required this.chave,
    required this.lance,
    required this.chaves,
  });

  final PassoDaEspera passo;
  final PerguntaRespondida respondida;

  /// A posição no tabuleiro e o lance que trouxe até ela.
  final String chave;
  final LanceDaMontagem? lance;

  /// As do nome da abertura: até o lance da pessoa ser guardado, as da pergunta
  /// respondida; depois, as da posição no tabuleiro (R09e).
  final List<String> chaves;

  /// Um toque no tabuleiro pula o passo.
  bool get pulaComToque => passo != PassoDaEspera.adversario;
}

/// A espera entre um lance guardado e a próxima pergunta (R09d): o lance da
/// pessoa, a mudança de lugar, se há, e o lance do adversário. Só diz o que
/// mostrar; o controle já está na próxima pergunta, e o Stockfish já a confere.
class EsperaDaMontagem {
  EsperaDaMontagem({required this.aoMudar});

  final VoidCallback aoMudar;
  final RitmoDaMontagem ritmo = RitmoDaMontagem.atual;

  /// Nulo: não há espera, e a tela mostra a pergunta (ou o fim) do controle.
  MomentoDaEspera? get agora => _agora;
  MomentoDaEspera? _agora;

  late PerguntaRespondida _respondida;
  PosicaoDaMontagem? _proxima;

  /// O fim do passo.
  Timer? _relogio;

  /// A peça da pessoa ainda anda.
  Timer? _andando;

  /// A peça da pessoa começou a andar no tabuleiro.
  void andar() {
    _andando?.cancel();
    _andando = ritmo.andar == Duration.zero
        ? null
        : Timer(ritmo.andar, () {
            _andando = null;
            if (_agora == null) return;
            _contarOGuardado();
            aoMudar();
          });
  }

  /// O lance de [respondida] gravou. [proxima] nula: a etapa acabou.
  void comecar(PerguntaRespondida respondida, PosicaoDaMontagem? proxima) {
    _relogio?.cancel();
    _relogio = null;
    _respondida = respondida;
    _proxima = proxima;
    final novo = respondida.guardado;
    _agora = MomentoDaEspera._(
      PassoDaEspera.guardado,
      respondida,
      chave: novo.destino,
      lance: novo,
      chaves: respondida.aqui.chaves,
    );
    if (!respondida.jaAndou) andar();
    if (_andando == null) _contarOGuardado();
  }

  void _contarOGuardado() => _depoisDe(ritmo.guardado, _sairDoGuardado);

  void _sairDoGuardado() {
    final anterior = _proxima?.anterior;
    if (anterior == null) return _acabar();
    final destino = _respondida.guardado.destino;
    if (anterior.chave == destino) return _adversario();
    _agora = MomentoDaEspera._(
      anterior.passouPor(destino)
          ? PassoDaEspera.maisAdiante
          : PassoDaEspera.outraLinha,
      _respondida,
      chave: anterior.chave,
      lance: anterior.lance,
      chaves: anterior.chaves,
    );
    _depoisDe(ritmo.mudanca, _adversario);
  }

  void _adversario() {
    final proxima = _proxima!;
    _agora = MomentoDaEspera._(
      PassoDaEspera.adversario,
      _respondida,
      chave: proxima.chave,
      lance: proxima.lance,
      chaves: proxima.chaves,
    );
    _depoisDe(ritmo.andar, _acabar);
  }

  void _acabar() {
    parar();
    _agora = null;
  }

  /// Zero não espera. Quem começou o passo já avisa a tela.
  void _depoisDe(Duration tempo, VoidCallback fazer) {
    _relogio?.cancel();
    _relogio = null;
    if (tempo == Duration.zero) {
      fazer();
      return;
    }
    _relogio = Timer(tempo, () {
      _relogio = null;
      fazer();
      aoMudar();
    });
  }

  /// O toque no tabuleiro.
  void pular() {
    final passo = _agora;
    if (passo == null || !passo.pulaComToque) return;
    parar();
    passo.passo == PassoDaEspera.guardado ? _sairDoGuardado() : _adversario();
    aoMudar();
  }

  /// Para o relógio, com a tela como está: a pessoa saiu, ou a peça voltou.
  void parar() {
    _relogio?.cancel();
    _relogio = null;
    _andando?.cancel();
    _andando = null;
  }
}
