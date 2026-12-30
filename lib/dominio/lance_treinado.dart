/// Um lance está treinado (R14) se já foi acertado de memória uma vez ou se já
/// foi respondido em dois treinos, certo ou não: quem erra refaz só o erro, uma
/// última vez, e a variante fecha mesmo errando de novo. Errar depois não
/// desfaz: disso cuida a Revisão do dia. [respostas]: uma por treino, e a
/// repetição é um treino.
library;

bool lanceTreinado({required bool acertou, required int respostas}) =>
    acertou || respostas >= 2;
