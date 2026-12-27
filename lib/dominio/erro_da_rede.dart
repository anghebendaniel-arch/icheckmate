/// Falha ao buscar partidas (C02a). [codigo] é um dos códigos curtos daqui:
/// nunca traz a mensagem do sistema, que leva o endereço e, nele, o nome de
/// usuário da pessoa. Por isso o Diagnóstico o mostra como veio.
class ErroDaRede implements Exception {
  const ErroDaRede(this.codigo);

  const ErroDaRede.status(int status) : this('status_$status');

  static const semInternet = 'sem_internet';
  static const tempoEsgotado = 'tempo_esgotado';
  static const muitosPedidos = 'muitos_pedidos';

  /// Certificado e o resto.
  static const conexaoFalhou = 'conexao_falhou';
  static const respostaInvalida = 'resposta_invalida';
  static const grandeDemais = 'grande_demais';

  final String codigo;

  /// O endereço não existe (404) ou não existe mais (410).
  bool get naoExiste => codigo == 'status_404' || codigo == 'status_410';

  @override
  String toString() => codigo;
}
