// Esquema do banco do aparelho (drift). Sem Flutter: o drift_dev lê este
// arquivo para gerar banco.g.dart e exportar o esquema (build.yaml).
// Mudar tabela: siga a seção "Banco de dados" do CLAUDE.md.
import 'package:drift/drift.dart';

import '../dominio/repertorio.dart';
import '../dominio/tipo_de_treino.dart';
import '../dominio/treino.dart';
import 'banco.steps.dart';
import 'erros_do_banco.dart';

part 'banco.g.dart';

/// Repertórios de Meus treinos (R01). `apagado_em` preenchido: está na
/// lixeira.
@DataClassName('LinhaDeRepertorio')
class Repertorios extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text().withLength(min: 1)();
  TextColumn get descricao => text().withDefault(const Constant(''))();

  /// Gravada pelo nome do enum: valor novo só no fim.
  TextColumn get cor => textEnum<CorDoRepertorio>()();

  /// Chave da posição escolhida como capa do cartão (chaveDaPosicao, a
  /// partir da R02a); nula = capa automática (ArvoreDoRepertorio.capa). O
  /// nome da coluna ficou da v1.
  TextColumn get capaFen => text().nullable()();
  DateTimeColumn get criadoEm => dateTime()();
  DateTimeColumn get atualizadoEm => dateTime()();
  DateTimeColumn get apagadoEm => dateTime().nullable()();
}

/// Posições da árvore de um repertório (R02a): uma por repertório e chave,
/// por qualquer caminho que se chegue a ela (transposição = um nó só).
@DataClassName('LinhaDePosicao')
class Posicoes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get repertorioId =>
      integer().references(Repertorios, #id, onDelete: KeyAction.cascade)();

  /// Os 4 primeiros campos do FEN, sempre por chaveDaPosicao
  /// (lib/dominio/aberturas.dart), a mesma chave da base do Lichess.
  TextColumn get chave => text()();
  DateTimeColumn get criadoEm => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {repertorioId, chave},
  ];
}

/// Lances da árvore (R02a): de uma posição para outra do mesmo repertório.
@DataClassName('LinhaDeLance')
@TableIndex(name: 'lances_para_posicao', columns: {#paraPosicaoId})
class Lances extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get repertorioId =>
      integer().references(Repertorios, #id, onDelete: KeyAction.cascade)();
  @ReferenceName('lancesQueSaem')
  IntColumn get dePosicaoId =>
      integer().references(Posicoes, #id, onDelete: KeyAction.cascade)();
  @ReferenceName('lancesQueChegam')
  IntColumn get paraPosicaoId =>
      integer().references(Posicoes, #id, onDelete: KeyAction.cascade)();

  /// Forma padrão: e2e4, e1g1 (roque com o rei na casa final), e7e8q.
  TextColumn get uci => text()();

  /// Sem número de lance: e4, Nxf6+, O-O, e8=Q.
  TextColumn get san => text()();

  /// Ordem de gravação entre os lances da mesma posição de origem: começa
  /// em 1, a próxima é a maior + 1 (buracos depois de apagar são normais).
  IntColumn get ordem => integer()();
  DateTimeColumn get criadoEm => dateTime()();

  /// Comentário do lance (P03), já limpo por limparComentario
  /// (lib/dominio/comentario.dart); nulo = sem comentário, nunca vazio.
  TextColumn get comentario => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {dePosicaoId, uci},
  ];
}

/// Treinos (T06): um por treino com pelo menos uma resposta, gravado a cada
/// resposta por RepositorioDeTreinos. Os totais batem com a contagem das
/// [Respostas].
@DataClassName('LinhaDeTreino')
class Treinos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get repertorioId =>
      integer().references(Repertorios, #id, onDelete: KeyAction.cascade)();

  /// Gravado pelo nome do enum: valor novo só no fim.
  TextColumn get tipo => textEnum<TipoDeTreino>()();

  /// Os ids dos lances da posição inicial até o começo, separados por espaço;
  /// '' = posição inicial.
  TextColumn get comeco => text()();

  /// O rótulo do treino: o último lance do começo, já numerado ("5. Nxf6+"),
  /// que não muda se o lance sair do repertório; no ramo mais fraco (T19), o
  /// nome dele. Nulo nos outros que partem da inicial.
  TextColumn get desde => text().nullable()();
  DateTimeColumn get primeiraRespostaEm => dateTime()();
  DateTimeColumn get ultimaRespostaEm => dateTime()();

  /// Quantos lances e quantas linhas a sessão pede, atualizados a cada
  /// resposta: com tamanho (T16), mudam quando a pessoa escolhe outro lance.
  IntColumn get pedidos => integer()();
  IntColumn get linhas => integer()();
  IntColumn get certos => integer()();
  IntColumn get errados => integer()();
  IntColumn get comDica => integer()();
  IntColumn get viuAResposta => integer()();
}

/// As respostas de cada treino (T06). A ordem do treino é a do id.
@DataClassName('LinhaDeResposta')
@TableIndex(name: 'respostas_do_lance', columns: {#lanceId})
class Respostas extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get treinoId =>
      integer().references(Treinos, #id, onDelete: KeyAction.cascade)();

  /// O id do lance, de propósito SEM referência a [Lances]: com ela, apagar
  /// um ramo apagaria as respostas, e o DESFAZER (restaurarRamo) devolve os
  /// lances com os mesmos ids, mas não as respostas. Sem ela, as respostas
  /// voltam a valer sozinhas. Id de lance nunca é reusado (autoIncrement).
  IntColumn get lanceId => integer()();

  /// Gravado pelo nome do enum: valor novo só no fim.
  TextColumn get resultado => textEnum<ResultadoDoLance>()();

  /// O SAN do 1º lance fora do repertório jogado na pergunta; nulo se não
  /// houve.
  TextColumn get jogadoNoLugar => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {treinoId, lanceId},
  ];
}

@DriftDatabase(tables: [Repertorios, Posicoes, Lances, Treinos, Respostas])
class BancoDoApp extends _$BancoDoApp {
  BancoDoApp(super.e);

  /// Versão do esquema: usada pelo schemaVersion e pela cópia antes de migrar
  /// (lib/dados/copia_antes_da_migracao.dart), que roda antes de o banco
  /// abrir. Campo da classe porque o drift_dev só lê o schemaVersion de um
  /// número ou de um campo constante da classe.
  static const versaoDoEsquema = 4;

  @override
  int get schemaVersion => versaoDoEsquema;

  /// Banco novo: cria tudo. Banco antigo: um passo por versão (banco.steps.dart,
  /// gerado pelo make-migrations), numa transação só que termina gravando a
  /// versão de destino (R02c): o drift 2.36 roda o onUpgrade fora de
  /// transação e só grava a versão depois, então o app morto no meio deixava
  /// o passo feito e a versão antiga. Antes de migrar, o app já copiou o
  /// arquivo (copiarBancoAntesDeAbrir). Toda abertura liga as chaves
  /// estrangeiras, fora da transação (dentro dela o SQLite ignora o PRAGMA):
  /// sem isso, o SQLite ignora o cascade da árvore. Banco de uma versão
  /// mais nova do app (TEC-03): BancoDeVersaoMaior antes da transação, sem
  /// gravar nada (Meus treinos mostra "Atualize o iCheckmate").
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, de, para) {
      if (de > para) throw BancoDeVersaoMaior(de, para);
      return transaction(() async {
        await stepByStep(
          from1To2: _passoDe1Para2,
          from2To3: _passoDe2Para3,
          from3To4: _passoDe3Para4,
        )(m, de, para);
        await customStatement('PRAGMA user_version = $para');
      });
    },
    beforeOpen: (detalhes) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Cria a árvore. Tolera um banco que já tenha as tabelas e o índice com a
  /// versão 1 (migração interrompida antes da R02c): o createTable do drift
  /// usa IF NOT EXISTS, e o índice só é criado se ainda não existe.
  Future<void> _passoDe1Para2(Migrator m, Schema2 schema) async {
    await m.createTable(schema.posicoes);
    await m.createTable(schema.lances);
    final indice = schema.lancesParaPosicao;
    final existe = await customSelect(
      "SELECT 1 FROM sqlite_master WHERE type = 'index' AND name = ?",
      variables: [Variable.withString(indice.entityName)],
    ).getSingleOrNull();
    if (existe == null) await m.createIndex(indice);
  }

  /// Comentário por lance (P03): só a coluna nova, nula em todos os lances.
  /// Não precisa tolerar a coluna já criada: desde a R02c, passo e versão
  /// entram juntos.
  Future<void> _passoDe2Para3(Migrator m, Schema3 schema) =>
      m.addColumn(schema.lances, schema.lances.comentario);

  /// Treinos guardados (T06): duas tabelas novas e um índice. As outras três
  /// não mudam.
  Future<void> _passoDe3Para4(Migrator m, Schema4 schema) async {
    await m.createTable(schema.treinos);
    await m.createTable(schema.respostas);
    await m.createIndex(schema.respostasDoLance);
  }
}
