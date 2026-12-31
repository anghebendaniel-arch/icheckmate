import 'package:material_ui/material_ui.dart';

import 'app/analise_completa.dart';
import 'app/arquivos_do_aparelho.dart';
import 'app/canal_do_processador.dart';
import 'app/carregar_aberturas.dart';
import 'app/carregar_base_de_lances.dart';
import 'app/conferencias.dart';
import 'app/encerrar_com_o_motor_preso.dart';
import 'app/icheckmate_app.dart';
import 'app/licencas.dart';
import 'app/medidor_do_aparelho.dart';
import 'app/minhas_partidas.dart';
import 'app/motor_de_analise.dart';
import 'app/pagina_no_navegador.dart';
import 'app/preferencias.dart';
import 'app/processo_do_stockfish.dart';
import 'app/registro_de_erros.dart';
import 'app/relatar_erro.dart';
import 'app/versao.dart';
import 'dados/conexao.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // O Diagnóstico (TEC-03) abre antes de tudo: o capturador guarda o último
  // erro de cada área e mantém o log do sistema. Nunca impede a abertura.
  final registro = await abrirRegistroDoAparelho();
  instalarCapturadorDeErros(registro);
  registrarLicencas();
  final preferencias = await abrirPreferenciasDoAparelho();
  // Antes de o drift migrar, uma cópia do banco antigo (R02a). Falhou: o erro
  // vai ao Diagnóstico e o app abre assim mesmo.
  await copiarBancoAntesDeAbrir(relatar: relatarErro);
  final motor = ServicoDoMotor(abrir: abrirStockfish);
  // O processador, o calor e quanto o Stockfish trabalha (TEC-10).
  final processador = CanalDoProcessadorDoAndroid();
  final medidor = MedidorDoAparelho(motor: motor, canal: processador);
  final conferencias = Conferencias.doAparelho(calor: medidor.calor);
  final partidas = MinhasPartidas.doAparelho(
    preferencias: preferencias,
    lerVersao: lerVersaoDoAparelho,
  );
  medidor.comecar(buscandoPartidas: () => partidas.buscando);
  final analise = AnaliseCompleta.doAparelho(
    partidas: partidas,
    motor: motor,
    manterTelaAcesa: conferencias.manterTelaAcesa,
    calor: medidor.calor,
  );
  final banco = abrirBancoDoAparelho();
  EncerrarComOMotorPreso(
    motor: motor,
    servicoLigado: () => analise.podeSairDoApp,
    aoMudarOServico: analise,
    gravacoes: () => Future.wait([
      registro.gravado,
      preferencias.gravado,
      conferencias.gravado,
      partidas.arquivo.gravado,
      analise.gravado,
      medidor.arquivo.gravado,
      terminarGravacoes(banco),
    ]),
    encerrar: processador.encerrar,
  );
  runApp(
    ICheckmateApp(
      carregarAberturas: carregarAberturasDosAssets,
      carregarBaseDeLances: carregarBaseDeLancesDosAssets,
      banco: banco,
      lerVersao: lerVersaoDoAparelho,
      escolherArquivo: escolherArquivoDoAparelho,
      salvarArquivo: salvarArquivoNoAparelho,
      abrirPagina: abrirPaginaNoNavegador,
      registro: registro,
      preferencias: preferencias,
      motor: motor,
      conferencias: conferencias,
      partidas: partidas,
      analise: analise,
      medidor: medidor,
    ),
  );
}
