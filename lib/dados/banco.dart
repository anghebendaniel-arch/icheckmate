// Esquema do banco do aparelho (drift). Sem Flutter: o drift_dev lê este
// arquivo para gerar banco.g.dart e exportar o esquema (build.yaml).
// Mudar tabela: siga a seção "Banco de dados" do CLAUDE.md.
import 'package:drift/drift.dart';

import '../dominio/repertorio.dart';

part 'banco.g.dart';

/// Repertórios de Meus treinos (R01). `apagado_em` preenchido: está na
/// lixeira.
@DataClassName('LinhaDeRepertorio')
class Repertorios extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text().withLength(min: 1, max: limiteDoNome)();
  TextColumn get descricao => text().withDefault(const Constant(''))();

  /// Gravada pelo nome do enum: valor novo só no fim.
  TextColumn get cor => textEnum<CorDoRepertorio>()();

  /// Posição da capa do cartão (R02); nula = posição inicial.
  TextColumn get capaFen => text().nullable()();
  DateTimeColumn get criadoEm => dateTime()();
  DateTimeColumn get atualizadoEm => dateTime()();
  DateTimeColumn get apagadoEm => dateTime().nullable()();
}

@DriftDatabase(tables: [Repertorios])
class BancoDoApp extends _$BancoDoApp {
  BancoDoApp(super.e);

  @override
  int get schemaVersion => 1;
}
