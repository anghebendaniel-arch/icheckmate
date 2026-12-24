// Os treinos guardados, em memória, para testar a tela do treino sem banco.
// O repositório de verdade: test/dados/repositorio_de_treinos_test.dart.
import 'dart:async';

import 'package:icheckmate/dominio/gravador_do_treino.dart';
import 'package:icheckmate/dominio/rodada_do_treino.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/dominio/treino.dart';
import 'package:icheckmate/dominio/treino_antigo.dart';
import 'package:icheckmate/telas/treino.dart';

class GravadorFalso implements GravadorDoTreino {
  GravadorFalso(this._treinos, this.tipo, this.rodada, this._id);

  final TreinosFalsos _treinos;
  final TipoDeTreino tipo;
  final RodadaDoTreino rodada;
  final int _id;
  final gravadas = <LanceTreinado>[];
  final _pendentes = <LanceTreinado>[];

  @override
  int? get treinoId => gravadas.isEmpty ? null : _id;
  @override
  DateTime? primeiraRespostaEm;
  @override
  bool get faltaGravar => _pendentes.isNotEmpty;

  @override
  Future<void> responder(LanceTreinado resposta, {required int linhas}) {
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

  TreinosDaTela get daTela => TreinosDaTela(
    agora: () => agora,
    comecar: (tipo, rodada) {
      final novo = GravadorFalso(this, tipo, rodada, gravadores.length + 1);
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
  );
}
