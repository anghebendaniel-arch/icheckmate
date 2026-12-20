import 'package:material_ui/material_ui.dart';

import 'app/carregar_aberturas.dart';
import 'app/icheckmate_app.dart';
import 'app/licencas.dart';
import 'app/relatar_erro.dart';
import 'app/versao.dart';
import 'dados/conexao.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registrarLicencas();
  // Antes de o drift migrar, uma cópia do banco antigo (R02a). Falhou: o erro
  // vai ao capturador e o app abre assim mesmo.
  await copiarBancoAntesDeAbrir(relatar: relatarErro);
  runApp(
    ICheckmateApp(
      carregarAberturas: carregarAberturasDosAssets,
      banco: abrirBancoDoAparelho(),
      lerVersao: lerVersaoDoAparelho,
    ),
  );
}
