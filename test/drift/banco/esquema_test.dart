// Trava o esquema exportado em drift_schemas/ (R01): o banco que o código
// cria tem de ser igual ao da última versão exportada. Mudou a tabela sem
// subir a versão e rodar os comandos da seção "Banco de dados" do CLAUDE.md:
// este teste falha. Na 1ª migração (R02), o make-migrations gera aqui o
// teste de migração com dados da versão anterior.
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';

import 'generated/schema.dart';

void main() {
  test('o banco do código é igual ao esquema exportado da versão 1', () async {
    final verificador = SchemaVerifier(GeneratedHelper());
    final conexao = await verificador.startAt(1);
    final banco = BancoDoApp(conexao);
    addTearDown(banco.close);
    await verificador.migrateAndValidate(banco, 1);
  });
}
