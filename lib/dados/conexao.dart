import 'dart:io';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../dominio/diagnostico.dart';
import 'banco.dart';
import 'copia_antes_da_migracao.dart';

/// Nome do arquivo do banco do aparelho. O drift_flutter 0.3.1 grava
/// `driftDatabase(name: 'icheckmate')` em `<pasta de documentos do app>/`
/// `icheckmate.sqlite` (getApplicationDocumentsDirectory + '$name.sqlite').
const nomeDoArquivoDoBanco = 'icheckmate.sqlite';

/// Abre o banco do aparelho: arquivo `icheckmate.sqlite` na pasta de
/// documentos do app (drift_flutter). Testes usam NativeDatabase.memory().
/// Não mude o nome nem a pasta: os repertórios gravados sumiriam.
BancoDoApp abrirBancoDoAparelho() =>
    BancoDoApp(driftDatabase(name: 'icheckmate'));

/// Termina quando as gravações pedidas antes acabaram: o banco atende um pedido
/// por vez, e uma transação segura os outros (TEC-10).
Future<void> terminarGravacoes(BancoDoApp banco) =>
    banco.customSelect('SELECT 1').get();

/// Caminho do banco do aparelho, calculado à parte, como o drift_flutter.
/// Se estiver errado, a cópia só não acha o arquivo; o banco continua onde
/// está (o cenário banco_real_abre confere que o arquivo existe aqui).
Future<String> caminhoDoBancoDoAparelho({
  Future<Directory> Function() pasta = getApplicationDocumentsDirectory,
}) async =>
    '${(await pasta()).path}${Platform.pathSeparator}$nomeDoArquivoDoBanco';

/// Quem recebe o erro da cópia: no app, relatarErro (lib/app/relatar_erro.dart).
typedef RelatorDaCopia = void Function(
  Object erro,
  StackTrace pilha,
  AcaoDoApp acao,
);

/// Copia o banco do aparelho antes de abrir, se ele for de versão anterior
/// (copiarAntesDeMigrar). Nunca lança e nunca impede a abertura: a falha vai
/// a [relatar] e o app segue. Uma vez por abertura do app, antes de
/// abrirBancoDoAparelho.
Future<ResultadoDaCopia> copiarBancoAntesDeAbrir({
  required RelatorDaCopia relatar,
  Future<Directory> Function() pasta = getApplicationDocumentsDirectory,
}) async {
  ResultadoDaCopia resultado;
  try {
    final caminho = await caminhoDoBancoDoAparelho(pasta: pasta);
    resultado = copiarAntesDeMigrar(caminho, BancoDoApp.versaoDoEsquema);
  } catch (erro, pilha) {
    resultado = CopiaFalhou(erro, pilha);
  }
  if (resultado case CopiaFalhou(:final erro, :final pilha)) {
    relatar(erro, pilha, AcaoDoApp.copiarBanco);
  }
  return resultado;
}
