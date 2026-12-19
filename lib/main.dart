import 'package:material_ui/material_ui.dart';

import 'app/carregar_aberturas.dart';
import 'app/icheckmate_app.dart';
import 'app/licencas.dart';
import 'app/versao.dart';
import 'dados/conexao.dart';

void main() {
  registrarLicencas();
  runApp(
    ICheckmateApp(
      carregarAberturas: carregarAberturasDosAssets,
      banco: abrirBancoDoAparelho(),
      lerVersao: lerVersaoDoAparelho,
    ),
  );
}
