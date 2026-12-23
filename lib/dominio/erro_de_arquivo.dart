/// Falha do canal de arquivos do Android (P01c). [codigo] é um dos códigos
/// curtos do CanalDeArquivos.kt ("nao_abriu", "nao_gravou", "ocupado",
/// "interrompido"): nunca traz o nome, o endereço do arquivo nem a mensagem
/// do sistema, e por isso o Diagnóstico o mostra como veio.
class ErroDeArquivo implements Exception {
  const ErroDeArquivo(this.codigo);

  final String codigo;

  @override
  String toString() => codigo;
}
