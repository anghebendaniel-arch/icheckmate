/// Falha ao abrir uma página no navegador (POL-04). [codigo] é um dos códigos
/// curtos do CanalDePaginas.kt ("endereco_recusado", "sem_navegador",
/// "nao_abriu"): nunca traz a mensagem do sistema, e por isso o Diagnóstico o
/// mostra como veio.
class ErroDePagina implements Exception {
  const ErroDePagina(this.codigo);

  final String codigo;

  @override
  String toString() => codigo;
}
