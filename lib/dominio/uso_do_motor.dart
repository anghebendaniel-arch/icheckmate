/// Quem pede ao Stockfish (TEC-10), na ordem do Diagnóstico para tempos iguais.
/// Gravado pelo nome: nunca renomear.
enum UsoDoMotor {
  /// A análise completa e as posições de "Fora do repertório".
  analise,

  /// A conferência de um repertório.
  conferir,

  /// A sessão de uma variante.
  aprender,

  /// "Montar com ajuda", fora de Aprender.
  montar,
  treinar,
  estudo,
  tabuleiro,
}

/// O processo do Stockfish.
enum ProcessoAgora {
  fechado,
  aberto,

  /// Não saiu quando o app o fechou: uma linha dele pode seguir calculando.
  naoFechou,
}

/// O processo e quem o faz calcular agora; [uso] nulo: ninguém.
typedef EstadoDoMotor = ({ProcessoAgora processo, UsoDoMotor? uso});

const EstadoDoMotor motorFechado = (processo: ProcessoAgora.fechado, uso: null);
