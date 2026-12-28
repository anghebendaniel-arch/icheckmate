import '../dominio/diagnostico.dart';
import '../dominio/partida_online.dart';
import 'arquivo_sem_backup.dart';

export 'arquivo_sem_backup.dart' show ForaDaTela, naMesmaLinha;

const nomeDoArquivoDasPartidas = 'partidas.json';

/// As partidas guardadas no aparelho (C02a), num JSON.
class ArquivoDasPartidas extends ArquivoSemBackup<PartidasGuardadas> {
  ArquivoDasPartidas({required super.foraDaTela, super.pasta})
    : super(
        nome: nomeDoArquivoDasPartidas,
        vazio: _nenhuma,
        doTexto: partidasDoJson,
        paraTexto: jsonDasPartidas,
        acoes: _acoes,
      );

  /// Sem arquivo (testes e cenários).
  ArquivoDasPartidas.emMemoria()
    : super(
        nome: nomeDoArquivoDasPartidas,
        vazio: _nenhuma,
        doTexto: partidasDoJson,
        paraTexto: jsonDasPartidas,
        acoes: _acoes,
        foraDaTela: naMesmaLinha,
        pasta: null,
      );

  static PartidasGuardadas _nenhuma() => {};

  static const _acoes = (
    ler: AcaoDoApp.lerPartidas,
    gravar: AcaoDoApp.gravarPartidas,
    apagar: AcaoDoApp.apagarPartidas,
  );
}
