// Os treinos guardados, em memória, para testar a tela do treino sem banco.
// O repositório de verdade: test/dados/repositorio_de_treinos_test.dart.
import 'dart:async';

import 'package:icheckmate/dominio/gravador_do_treino.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/revisao_do_dia.dart';
import 'package:icheckmate/dominio/rodada_do_treino.dart';
import 'package:icheckmate/dominio/situacao_dos_lances.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/dominio/treino.dart';
import 'package:icheckmate/dominio/treino_antigo.dart';
import 'package:icheckmate/telas/treino_guardar.dart';

class GravadorFalso implements GravadorDoTreino {
  GravadorFalso(this._treinos, this.rodada, this._id);

  final TreinosFalsos _treinos;
  TipoDeTreino get tipo => rodada.tipo;
  final RodadaDoTreino rodada;
  final int _id;
  final gravadas = <LanceTreinado>[];
  final _pendentes = <LanceTreinado>[];

  /// O da última resposta.
  int? pedidos;

  @override
  int? get treinoId => gravadas.isEmpty ? null : _id;
  @override
  DateTime? primeiraRespostaEm;
  @override
  bool get faltaGravar => _pendentes.isNotEmpty;

  @override
  Future<void> responder(
    LanceTreinado resposta, {
    required int linhas,
    required int pedidos,
  }) {
    this.pedidos = pedidos;
    _pendentes.add(resposta);
    return gravarOQueFalta();
  }

  @override
  Future<void> gravarOQueFalta() async {
    if (_pendentes.isEmpty) return;
    if (_treinos.erroAoGravar case final erro?) throw erro;
    gravadas.addAll(_pendentes);
    _pendentes.clear();
    primeiraRespostaEm ??= _treinos.agora;
  }
}

class TreinosFalsos {
  DateTime agora = DateTime(2026, 12, 24, 14, 32);
  final gravadores = <GravadorFalso>[];
  final abertos = <TreinoGuardado>[];

  /// O treino antigo na tela: como no app, só termina na volta.
  Completer<void>? _aberto;
  void voltarDoAntigo() => _aberto!.complete();
  HistoricoDoFim historico = (diasSeguidos: 1, treinos: const []);
  Object? erroAoGravar;
  Object? erroAoLer;
  int leituras = 0;

  /// O que o fim da revisão lê (T07).
  SituacaoDosLances situacao = const SituacaoDosLances({});
  ParaRevisar? proxima;
  Object? erroNaRevisao;
  int leiturasDaRevisao = 0;

  /// O que acontece no toque em "Próximo".
  Future<bool> Function(Repertorio) abrirProxima = (_) async => false;

  TreinosDaTela get daTela => TreinosDaTela(
    agora: () => agora,
    comecar: (rodada) {
      final novo = GravadorFalso(this, rodada, gravadores.length + 1);
      gravadores.add(novo);
      return novo;
    },
    lerHistorico: () async {
      leituras++;
      if (erroAoLer case final erro?) throw erro;
      return historico;
    },
    abrirAntigo: (treino) {
      abertos.add(treino);
      return (_aberto = Completer<void>()).future;
    },
    lerSituacao: () async {
      leiturasDaRevisao++;
      if (erroNaRevisao case final erro?) throw erro;
      return situacao;
    },
    lerProxima: () async {
      leiturasDaRevisao++;
      if (erroNaRevisao case final erro?) throw erro;
      return proxima;
    },
    abrirProxima: (r) => abrirProxima(r),
  );
}
