/// Falha ao medir o processador ou ler o calor do celular (TEC-10). [codigo] é um
/// dos códigos curtos do CanalDoProcessador.kt: nunca traz a mensagem do sistema,
/// e por isso o Diagnóstico o mostra como veio.
class ErroDoMedidor implements Exception {
  const ErroDoMedidor(this.codigo);

  final String codigo;

  @override
  String toString() => codigo;
}
