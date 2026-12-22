// Trava o esquema exportado em drift_schemas/ (R01): o banco que o código
// cria tem de ser igual ao da última versão exportada. Mudou a tabela sem
// subir a versão e rodar os comandos da seção "Banco de dados" do CLAUDE.md:
// este teste falha. O teste de migração com dados da versão anterior fica em
// migration_test.dart (gerado na R02a).
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';

import 'generated/schema.dart';

void main() {
  test('o banco do código é igual ao último esquema exportado', () async {
    final ultima = GeneratedHelper.versions.last;
    expect(ultima, BancoDoApp.versaoDoEsquema);
    expect(ultima, 3);
    final verificador = SchemaVerifier(GeneratedHelper());
    final conexao = await verificador.startAt(ultima);
    final banco = BancoDoApp(conexao);
    addTearDown(banco.close);
    await verificador.migrateAndValidate(banco, ultima);
  });
}
