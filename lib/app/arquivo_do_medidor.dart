import '../dominio/diagnostico.dart';
import '../dominio/vigia_do_processador.dart';
import 'arquivo_sem_backup.dart';

const nomeDoArquivoDoMedidor = 'medidor.json';

/// Quanto o Stockfish trabalhou hoje e o último trabalho sem motivo (TEC-10),
/// num JSON pequeno, montado na própria linha.
class ArquivoDoMedidor extends ArquivoSemBackup<MedidaGuardada> {
  ArquivoDoMedidor({super.pasta})
    : super(
        nome: nomeDoArquivoDoMedidor,
        vazio: _nada,
        doTexto: medidaDoJson,
        paraTexto: jsonDaMedida,
        acoes: (
          ler: AcaoDoApp.medirProcessador,
          gravar: AcaoDoApp.medirProcessador,
          apagar: AcaoDoApp.medirProcessador,
        ),
        foraDaTela: naMesmaLinha,
      );

  static MedidaGuardada _nada() => (hoje: null, semMotivo: null);
}
