/// Falha ao manter a tela do aparelho acesa (E06). [codigo] é um dos códigos
/// curtos do CanalDaTela.kt ("sem_valor", "nao_mudou"): nunca traz a mensagem
/// do sistema, e por isso o Diagnóstico o mostra como veio.
class ErroDaTelaAcesa implements Exception {
  const ErroDaTelaAcesa(this.codigo);

  final String codigo;

  @override
  String toString() => codigo;
}
