import 'package:drift_flutter/drift_flutter.dart';

import 'banco.dart';

/// Abre o banco do aparelho: arquivo `icheckmate.sqlite` na pasta de
/// documentos do app (drift_flutter). Testes usam NativeDatabase.memory().
BancoDoApp abrirBancoDoAparelho() =>
    BancoDoApp(driftDatabase(name: 'icheckmate'));
