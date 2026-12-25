/// O que o Stockfish escreve (UCI), lido para o app (E01, E02): a avaliação do
/// ponto de vista das brancas, as linhas e os blocos completos delas.
library;

import 'dart:math' as math;

import 'package:dartchess/dartchess.dart';

/// Uma avaliação, sempre do ponto de vista das brancas.
class Avaliacao {
  const Avaliacao.centipeoes(int this.centipeoes) : mateEm = null;

  /// Mate em [mateEm] lances: positivo, das brancas; negativo, das pretas.
  const Avaliacao.mate(int this.mateEm) : centipeoes = null;

  final int? centipeoes;
  final int? mateEm;

  /// "+0.2", "−0.1", "0.0", "M3" (as brancas dão mate) e "−M3" (as pretas).
  String get texto {
    if (mateEm case final n?) return n > 0 ? 'M$n' : '−M${-n}';
    final peoes = (centipeoes!.abs() / 100).toStringAsFixed(1);
    if (peoes == '0.0') return peoes;
    return centipeoes! > 0 ? '+$peoes' : '−$peoes';
  }

  /// Vantagem das pretas, como o texto a mostra ("0.0" é igual).
  bool get dasPretas => texto.startsWith('−');

  /// A parte branca da barra, de 0 a 1.
  double get parteBranca {
    if (mateEm case final n?) return n > 0 ? 1 : 0;
    return 1 / (1 + math.exp(-0.00368208 * centipeoes!));
  }

  @override
  bool operator ==(Object other) =>
      other is Avaliacao &&
      other.centipeoes == centipeoes &&
      other.mateEm == mateEm;

  @override
  int get hashCode => Object.hash(centipeoes, mateEm);

  @override
  String toString() => texto;
}

/// Uma linha "info … multipv … score … pv …" do motor.
class LinhaDoMotor {
  const LinhaDoMotor({
    required this.ordem,
    required this.profundidade,
    required this.avaliacao,
    required this.lances,
  });

  /// Lê [texto], de uma busca em que [vez] joga (o Stockfish dá a avaliação de
  /// quem joga). Nula se não é uma linha com lances ou se a avaliação é só um
  /// limite (lowerbound, upperbound).
  static LinhaDoMotor? ler(String texto, {required Side vez}) {
    final partes = texto.trim().split(RegExp(r'\s+'));
    if (partes.first != 'info' || partes.elementAtOrNull(1) == 'string') {
      return null;
    }
    final pv = partes.indexOf('pv');
    if (pv < 0 || pv == partes.length - 1) return null;
    final antes = partes.sublist(0, pv);
    if (antes.contains('lowerbound') || antes.contains('upperbound')) {
      return null;
    }
    int? depoisDe(String nome) {
      final i = antes.indexOf(nome);
      return i < 0 ? null : int.tryParse(antes.elementAtOrNull(i + 1) ?? '');
    }

    final sinal = vez == Side.white ? 1 : -1;
    final avaliacao = switch ((depoisDe('cp'), depoisDe('mate'))) {
      (final cp?, _) => Avaliacao.centipeoes(cp * sinal),
      (_, final n?) when n != 0 => Avaliacao.mate(n * sinal),
      _ => null,
    };
    final profundidade = depoisDe('depth');
    if (avaliacao == null || profundidade == null) return null;
    return LinhaDoMotor(
      ordem: depoisDe('multipv') ?? 1,
      profundidade: profundidade,
      avaliacao: avaliacao,
      lances: List.unmodifiable(partes.sublist(pv + 1)),
    );
  }

  /// 1 = a melhor.
  final int ordem;
  final int profundidade;
  final Avaliacao avaliacao;

  /// Em UCI: "e2e4", "e7e8q", "e1g1".
  final List<String> lances;
}

/// Junta as linhas de uma busca em blocos completos: da 1 à [quantas], em
/// sequência. Bloco com uma linha faltando nunca sai, e por isso o mesmo lance
/// não aparece em duas linhas.
class LeitorDeBlocos {
  LeitorDeBlocos({required this.vez, required this.quantas});

  final Side vez;
  final int quantas;

  final List<LinhaDoMotor> _bloco = [];
  bool _saiuUm = false;

  /// O bloco que [texto] completa; nulo se nenhum.
  List<LinhaDoMotor>? ler(String texto) {
    final linha = LinhaDoMotor.ler(texto, vez: vez);
    if (linha == null) return null;
    if (linha.ordem == 1) _bloco.clear();
    if (linha.ordem != _bloco.length + 1) {
      _bloco.clear();
      return null;
    }
    _bloco.add(linha);
    if (_bloco.length < quantas) return null;
    _saiuUm = true;
    final completo = List<LinhaDoMotor>.unmodifiable(_bloco);
    _bloco.clear();
    return completo;
  }

  /// No fim da busca: se nenhum bloco se completou, as linhas em sequência que
  /// chegaram (vazia: nenhuma). Nulo se algum bloco já saiu.
  List<LinhaDoMotor>? noFim() => _saiuUm ? null : List.unmodifiable(_bloco);
}

/// O fim de uma busca ("bestmove e2e4 ponder e7e5").
bool ehFimDaBusca(String texto) =>
    texto.startsWith('bestmove ') || texto.trim() == 'bestmove';
