/// O calor do celular (TEC-10), dos números do Android (PowerManager, do 10 em
/// diante): 0 é NONE; 1, LIGHT; 2, MODERATE; daí em diante, cada vez pior.
enum CalorDoCelular {
  normal,
  morno,

  /// A análise completa e o Conferir pausam.
  quente,

  /// Android 9 ou anterior, ou a leitura falhou: nada pausa.
  naoInforma;

  static CalorDoCelular doAndroid(int? numero) => switch (numero) {
    0 => normal,
    1 => morno,
    final n? when n >= 2 => quente,
    _ => naoInforma,
  };
}
