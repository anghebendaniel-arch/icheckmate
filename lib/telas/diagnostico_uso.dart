// A seção "Uso do processador" do Diagnóstico (TEC-10): os textos de cada linha,
// os mesmos na tela e em "Copiar tudo".
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../app/medidor.dart';
import '../app/motor_de_analise.dart';
import '../l10n/app_localizations.dart';
import 'barra_de_baixo.dart' show AbaDoApp;
import 'diagnostico_textos.dart';

String stockfishAgora(AppLocalizations textos, EstadoDoMotor estado) =>
    switch (estado) {
      (processo: ProcessoAgora.naoFechou, uso: _) => textos.stockfishNaoFechou,
      (processo: _, :final uso?) => textos.stockfishTrabalhando(
        textos.usoDoStockfish(uso.name),
      ),
      (processo: ProcessoAgora.aberto, uso: _) => textos.stockfishParadoEAberto,
      _ => textos.stockfishParado,
    };

/// O total é a soma do que aparece.
String stockfishHoje(AppLocalizations textos, UsoDoDia hoje) {
  final minutos = hoje.minutos;
  if (minutos.isEmpty) return textos.stockfishNaoTrabalhou;
  return textos.stockfishMinutosPorUso(
    minutos.fold(0, (soma, m) => soma + m.minutos),
    [
      for (final (:uso, :minutos) in minutos)
        textos.usoEMinutos(textos.usoDoStockfish(uso.name), minutos),
    ].join(', '),
  );
}

String appAgora(AppLocalizations textos, AppAgora agora) => switch (agora) {
  (porcento: _, falhou: true) => textos.naoDeuParaMedir,
  (porcento: null, falhou: _) => textos.medindoOProcessador,
  (porcento: final p?, falhou: _) =>
    p < 1 ? textos.menosDeUmPorcento : textos.porcentoDeUmNucleo(p.round()),
};

String calorDoCelular(AppLocalizations textos, CalorDoCelular calor) =>
    switch (calor) {
      CalorDoCelular.normal => textos.calorNormal,
      CalorDoCelular.morno => textos.calorMorno,
      CalorDoCelular.quente => textos.calorQuente,
      CalorDoCelular.naoInforma => textos.calorNaoInformado,
    };

String trabalhoSemMotivo(AppLocalizations textos, TrabalhoSemMotivo vez) {
  final stockfish = switch (vez.stockfish) {
    StockfishNoTrabalho.parado => textos.stockfishEstavaParado,
    StockfishNoTrabalho.fechadoAgora => textos.stockfishFoiFechado,
    StockfishNoTrabalho.naoFechou => textos.stockfishNaoFechouQuandoDevia,
  };
  final aba = vez.aba;
  return aba == null
      ? textos.semMotivoForaDaTela(vez.porcento, stockfish)
      : textos.semMotivoNaAba(vez.porcento, _nomeDaAba(textos, aba), stockfish);
}

/// O da barra de baixo. O arquivo pode ter o nome de uma aba que já não existe.
String _nomeDaAba(AppLocalizations textos, String aba) =>
    switch (AbaDoApp.values.asNameMap()[aba]) {
      AbaDoApp.aprender => textos.aprender,
      AbaDoApp.meusTreinos => textos.meusTreinos,
      AbaDoApp.analise => textos.analise,
      AbaDoApp.tabuleiroLivre => textos.tabuleiro,
      AbaDoApp.configuracoes => textos.configuracoes,
      null => aba,
    };

/// As linhas de "Copiar tudo", com o título da seção.
List<String> linhasDoUso(
  AppLocalizations textos, {
  required Medidor medidor,
  required EstadoDoMotor motor,
}) {
  final vez = medidor.semMotivo.value;
  return [
    textos.usoDoProcessador,
    for (final (titulo, valor) in [
      (textos.stockfishAgora, stockfishAgora(textos, motor)),
      (textos.stockfishHoje, stockfishHoje(textos, medidor.hoje.value)),
      (textos.appInteiroAgora, appAgora(textos, medidor.agora.value)),
      (textos.calorDoCelular, calorDoCelular(textos, medidor.calor.value)),
      (
        textos.trabalhoSemMotivo,
        vez == null
            ? textos.nenhumaVez
            : '${quandoDoErro(textos, vez.quando)}. '
                  '${trabalhoSemMotivo(textos, vez)}',
      ),
    ])
      textos.tituloEValor(titulo, valor),
  ];
}

/// Uma linha que se refaz sozinha quando o valor muda.
class LinhaDoUso<T> extends StatelessWidget {
  const LinhaDoUso({
    super.key,
    required this.icone,
    required this.titulo,
    required this.valor,
    required this.texto,
    this.erro,
  });

  final IconData icone;
  final String titulo;
  final ValueListenable<T> valor;
  final String Function(T valor) texto;

  /// Quando o texto vai na cor de erro.
  final bool Function(T valor)? erro;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icone, color: cores.primary),
      title: Text(titulo),
      subtitle: ValueListenableBuilder(
        valueListenable: valor,
        builder: (_, agora, _) => Text(
          texto(agora),
          style: erro?.call(agora) ?? false
              ? TextStyle(color: cores.error)
              : null,
        ),
      ),
    );
  }
}
