// O que o controle da montagem (R09b) diz às telas dela.
import '../dominio/lances_conferidos.dart';
import '../dominio/regua_da_perda.dart';
import '../dominio/saida_do_motor.dart';
import '../dominio/sugestoes_da_montagem.dart';

/// Para onde a montagem volta, e o que o fim da etapa oferece: o estudo, a
/// posição de um lance para rever (T22) ou uma das partidas online (C03).
enum OrigemDaMontagem { estudo, treino, partidas }

/// O que a tela avisa embaixo.
enum AvisoDaMontagem { repete, naoSalvou }

/// Um lance jogado no tabuleiro, ainda sem gravar, que espera a pessoa decidir
/// (R09d): perde vantagem, com a [gravidade], ou não estava à vista. Sem
/// [avaliacao], o Stockfish falhou ou a posição não vai a ele.
typedef LanceADecidir = ({
  Sugestao jogado,
  Avaliacao? avaliacao,
  PerdaDoLance? perda,
  Gravidade? gravidade,
});

/// A posição já tem o lance [antigo], e a pessoa escolheu o [novo]: trocar apaga
/// [saem] lances dela que vêm depois do antigo.
typedef DecisaoDeTroca = ({String antigo, String novo, int saem});

enum EscolhaDaTroca { guardarOsDois, trocar }

/// O fim de uma etapa. [acrescenta]: os lances da próxima; 0 se ela não traz
/// nenhum ou não há próxima.
typedef FimDaEtapa = ({int guardados, int pulados, int acrescenta});
