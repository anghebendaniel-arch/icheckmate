import '../dominio/analise_guardada.dart';
import '../dominio/diagnostico.dart';
import 'arquivo_sem_backup.dart';

const nomeDoArquivoDaAnalise = 'analise.json';

/// O que o Stockfish viu nas partidas (C02b2), num JSON à parte.
class ArquivoDaAnalise extends ArquivoSemBackup<AnaliseGuardada> {
  ArquivoDaAnalise({required super.foraDaTela, super.pasta})
    : super(
        nome: nomeDoArquivoDaAnalise,
        vazio: _nenhuma,
        doTexto: analiseDoJson,
        paraTexto: jsonDaAnalise,
        acoes: (
          ler: AcaoDoApp.lerAnalise,
          gravar: AcaoDoApp.gravarAnalise,
          apagar: AcaoDoApp.apagarAnalise,
        ),
      );

  static AnaliseGuardada _nenhuma() => nenhumaAnalise;
}
