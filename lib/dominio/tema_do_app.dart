/// O tema do app (TEC-07): de fábrica, claro, também com o celular no escuro.
library;

enum TemaDoApp {
  claro('claro'),
  escuro('escuro'),

  /// Igual ao celular.
  sistema('sistema');

  const TemaDoApp(this.texto);

  /// O que fica guardado: nunca mudar.
  final String texto;

  /// O de [texto]; claro se ele não é de nenhum.
  static TemaDoApp doTexto(Object? texto) =>
      values.where((t) => t.texto == texto).firstOrNull ?? claro;
}
