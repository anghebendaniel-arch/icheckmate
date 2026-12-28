import 'package:material_ui/material_ui.dart';

import 'app/analise_completa.dart';
import 'app/arquivos_do_aparelho.dart';
import 'app/carregar_aberturas.dart';
import 'app/carregar_base_de_lances.dart';
import 'app/conferencias.dart';
import 'app/icheckmate_app.dart';
import 'app/licencas.dart';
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
  final conferencias = Conferencias.doAparelho();
  final partidas = MinhasPartidas.doAparelho(
    preferencias: preferencias,
    lerVersao: lerVersaoDoAparelho,
  );
  runApp(
    ICheckmateApp(
      carregarAberturas: carregarAberturasDosAssets,
      carregarBaseDeLances: carregarBaseDeLancesDosAssets,
      banco: abrirBancoDoAparelho(),
      lerVersao: lerVersaoDoAparelho,
      escolherArquivo: escolherArquivoDoAparelho,
      salvarArquivo: salvarArquivoNoAparelho,
      abrirPagina: abrirPaginaNoNavegador,
      registro: registro,
      preferencias: preferencias,
      motor: motor,
      conferencias: conferencias,
      partidas: partidas,
      analise: AnaliseCompleta.doAparelho(
        partidas: partidas,
        motor: motor,
        manterTelaAcesa: conferencias.manterTelaAcesa,
      ),
    ),
  );
}
