/// O nome embaixo de um lance sugerido (R09b): a variante a que ele leva.
library;

import 'aberturas.dart';
import 'linha_do_estudo.dart';

/// [segue]: o lance continua na variante de agora.
typedef VarianteDoLance = ({String nome, bool segue});

/// Do lance que sai da última das [chaves] para [destino]. Se o nome muda, só a
/// ramificação, ou o nome inteiro se a abertura é outra; se a ramificação
/// continua a de agora, só o que ela acrescenta (T22). Se não muda, a
/// ramificação de agora. Nula sem variante.
VarianteDoLance? varianteDoLance(
  BaseDeAberturas base,
  List<String> chaves,
  String destino,
) {
  final agora = base.daLinhaDeChaves(chaves);
  final depois = base.daLinhaDeChaves([...chaves, destino]);
  if (depois == null) return null;
  if (depois.nome == agora?.nome) {
    return depois.ramificacao.isEmpty
        ? null
        : (nome: depois.ramificacao, segue: true);
  }
  final outraAbertura = depois.familia != agora?.familia;
  final deAgora = '${agora?.ramificacao ?? ''}, ';
  if (!outraAbertura &&
      deAgora.length > 2 &&
      depois.ramificacao.startsWith(deAgora)) {
    return (nome: depois.ramificacao.substring(deAgora.length), segue: false);
  }
  return (
    nome: outraAbertura || depois.ramificacao.isEmpty
        ? depois.nome
        : depois.ramificacao,
    segue: false,
  );
}
