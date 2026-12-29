/// Falha do serviço do Android que mantém a análise das partidas com o app fora
/// da tela (C02b3). [codigo] é um dos códigos curtos do CanalDaAnalise.kt
/// ("sem_valor", "nao_ligou", "nao_deu"): nunca traz a mensagem do sistema, e
/// por isso o Diagnóstico o mostra como veio.
class ErroDoSegundoPlano implements Exception {
  const ErroDoSegundoPlano(this.codigo);

  final String codigo;

  @override
  String toString() => codigo;
}
