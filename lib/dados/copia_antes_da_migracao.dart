// Cópia do banco antes de migrar (R02a, como no iCan, P07c). Sem Flutter:
// só dart:io e sqlite3. banco.dart não importa este arquivo, porque o
// drift_dev o lê sem Flutter; quem chama é copiarBancoAntesDeAbrir
// (conexao.dart), com BancoDoApp.versaoDoEsquema.
import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

/// Nome da cópia, na mesma pasta do banco. A anterior só é trocada pela
/// nova pronta, de uma vez (renomear por cima).
const nomeDaCopiaAntesDaMigracao = 'icheckmate-antes-da-migracao.sqlite';

/// O que [copiarAntesDeMigrar] fez.
sealed class ResultadoDaCopia {
  const ResultadoDaCopia();
}

/// Não havia o que copiar: arquivo inexistente, banco novo (`user_version`
/// 0), mesma versão do app ou versão maior.
final class NadaACopiar extends ResultadoDaCopia {
  const NadaACopiar();
}

/// A cópia foi feita em [caminho].
final class Copiou extends ResultadoDaCopia {
  const Copiou(this.caminho, this.versaoCopiada);

  final String caminho;

  /// `user_version` do banco copiado.
  final int versaoCopiada;
}

/// A cópia não foi feita. O banco original não foi alterado.
final class CopiaFalhou extends ResultadoDaCopia {
  const CopiaFalhou(this.erro, this.pilha);

  final Object erro;
  final StackTrace pilha;
}

/// Se o banco em [caminho] é de uma versão anterior a [versaoDoApp], copia
/// o arquivo para [nomeDaCopiaAntesDaMigracao] na mesma pasta. Nunca lança.
///
/// O banco é aberto para escrita, sem criar (para o SQLite poder desfazer um
/// diário pendente), e só lido: `VACUUM INTO` grava a cópia num `.tmp` sem
/// mexer no original. Depois, o `.tmp` é renomeado por cima da cópia
/// anterior: no Android e no Linux o rename troca de forma atômica, então,
/// se falhar, a anterior continua (R02c).
ResultadoDaCopia copiarAntesDeMigrar(String caminho, int versaoDoApp) {
  try {
    if (!File(caminho).existsSync()) return const NadaACopiar();
    final banco = sqlite3.open(caminho, mode: OpenMode.readWrite);
    final int versao;
    final String destino;
    try {
      versao = banco.userVersion;
      if (versao == 0 || versao >= versaoDoApp) return const NadaACopiar();
      final pasta = File(caminho).parent.path;
      destino = '$pasta${Platform.pathSeparator}$nomeDaCopiaAntesDaMigracao';
      final temporario = File('$destino.tmp');
      // Sobra de uma tentativa interrompida: o VACUUM INTO não grava por cima.
      if (temporario.existsSync()) temporario.deleteSync();
      // Na 1ª abertura do app, o drift_flutter ainda não disse ao SQLite qual
      // pasta temporária usar (no Android, /tmp não existe): fica na memória.
      banco.execute('PRAGMA temp_store = MEMORY');
      banco.execute('VACUUM INTO ?', [temporario.path]);
    } finally {
      banco.close();
    }
    File('$destino.tmp').renameSync(destino);
    return Copiou(destino, versao);
  } catch (erro, pilha) {
    return CopiaFalhou(erro, pilha);
  }
}
