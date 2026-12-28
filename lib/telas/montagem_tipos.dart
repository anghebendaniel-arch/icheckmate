// O que o controle da montagem (R09b) diz às telas dela.
import '../dominio/lances_conferidos.dart';
import '../dominio/regua_da_perda.dart';
import '../dominio/sugestoes_da_montagem.dart';

/// Para onde a montagem volta, e o que o fim da etapa oferece: o estudo, a
/// posição de um lance para rever (T22) ou uma das partidas online (C03).
enum OrigemDaMontagem { estudo, treino, partidas }

/// O que a tela avisa embaixo.
enum AvisoDaMontagem { repete, naoSalvou }

/// Um lance da pessoa que perde vantagem, ainda sem gravar.
typedef LanceRuim = ({
  Sugestao jogado,
  PerdaDoLance perda,
  Gravidade gravidade,
});

/// A posição já tem o lance [antigo], e a pessoa escolheu o [novo]: trocar apaga
/// [saem] lances dela que vêm depois do antigo.
typedef DecisaoDeTroca = ({String antigo, String novo, int saem});

enum EscolhaDaTroca { guardarOsDois, trocar }

/// O fim de uma etapa. [acrescenta]: os lances da próxima; 0 se ela não traz
/// nenhum ou não há próxima.
typedef FimDaEtapa = ({int guardados, int pulados, int acrescenta});
