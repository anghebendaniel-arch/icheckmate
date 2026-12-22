// Erros do banco que o app reconhece (TEC-03). Sem Flutter: banco.dart, lido
// pelo drift_dev, importa este arquivo.
import 'package:drift/drift.dart';
// ignore: experimental_member_use, só o tipo DriftRemoteException, que o drift exporta só por aqui
import 'package:drift/remote.dart';

/// O arquivo do banco foi gravado por uma versão mais nova do app: o
/// esquema [doArquivo] é maior que o [doApp]. Lançada no começo do
/// onUpgrade, antes de qualquer gravação; o arquivo não muda.
class BancoDeVersaoMaior implements Exception {
  const BancoDeVersaoMaior(this.doArquivo, this.doApp);

  final int doArquivo;
  final int doApp;

  @override
  String toString() =>
      'BancoDeVersaoMaior: banco na versão $doArquivo, app na versão $doApp';
}

/// O erro original, sem os embrulhos do drift. A DriftRemoteException pode
/// vir dentro de outra (drift 2.36: o onUpgrade roda do lado do app, o
/// isolate do banco embrulha o erro e a consulta embrulha de novo), então
/// desembrulha em laço. DriftWrappedException: a `cause`, se houver.
/// CouldNotRollBackException: a `cause` (o erro que pediu o rollback).
Object erroOriginal(Object erro) {
  var atual = erro;
  // Um limite só para nunca girar sem fim com um embrulho que aponte para si.
  for (var voltas = 0; voltas < 20; voltas++) {
    final dentro = switch (atual) {
      DriftRemoteException(:final remoteCause) => remoteCause,
      DriftWrappedException(:final cause?) => cause,
      CouldNotRollBackException(:final cause) => cause,
      _ => null,
    };
    if (dentro == null) return atual;
    atual = dentro;
  }
  return atual;
}

/// O banco não abriu porque é de uma versão mais nova do app, com ou sem os
/// embrulhos do drift.
bool ehBancoDeVersaoMaior(Object erro) =>
    erroOriginal(erro) is BancoDeVersaoMaior;
