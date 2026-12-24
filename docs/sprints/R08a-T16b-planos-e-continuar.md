# R08a + T16b · Planos numa posição e "Continuar"

## O que foi feito
### R08a
- Estudo: "Anotar plano" na vez do adversário, modo plano com "Desfazer" e "Concluir", plano no topo da lista com setas numeradas, 🗑 com DESFAZER.
- Treino: o app joga a espera e pergunta "Plano, passo 2 de 4.".
- Exportar deixa os planos de fora e diz quantos.
### T16b
- Treino em pausa segue na árvore mudada, no mesmo registro.
- "Continuar" volta depois do ramo mais fraco, sem os lances já respondidos.
- "Não foi possível guardar" sai quando outro treino gravou; dois toques em "Continuar" não pedem a "Dica".

## Decisões
- A espera é um lance com uci "0000"; a espera e o passo entram numa transação só.
- Só o treino em pausa troca de sessão; o que acabou, também pelo tamanho, fica com a dele.
- O erro ou a ajuda da pergunta só fica se ela continua a mesma.
- Pausa que acaba pelo desconto na última linha do tamanho: "Continuar" segue no que ficou para depois.
- O painel não recebe toque por 300 ms ao entrar no modo e ao sair.
- A gravação do lance novo saiu de estudo.dart para um mixin.

## Banco
Não muda (versão 4). Um APK anterior abre o banco com planos, mas mostra a espera como "—" e exportaria um PGN inválido.

## Casos de teste
### R08a
- CT-093 · emulador · estudo na vez do adversário, sem plano · "Anotar plano" no fim da lista
- CT-094 · emulador · anotar 2 passos, desfazer 1, completar 4 e concluir · volta à posição de origem com o plano na lista
- CT-095 · emulador · posição com plano e um lance das brancas; apagar o plano e DESFAZER · as setas numeradas e a verde; o plano volta igual
- CT-096 · emulador · treinar a partir da posição do plano · "Plano, passo 2 de 4." e 4 lances no fim
- CT-097 · emulador · exportar um repertório com um plano · "PGN salvo. 1 plano ficou de fora."
### T16b
- CT-098 · emulador · terminar o ramo mais fraco de um treino que acabou pelo tamanho · botão cheio "Continuar"; ele abre o treino com "faltam 5 lances"
No emulador: as capturas 64 a 67, comparadas pelo chat com o mockup.

## O que os testes não cobrem
- Setas, selos e bandeira como desenho: só pelas capturas.
- Cenários novos ensaiados na sessão, sem o Android e sem as fotos.

## Post-mortem
- Custou mais: o treino em pausa numa árvore mudada, com pergunta, linha e tamanho.
- Um teste que apaga cada lance em cada ponto do treino cobriu casos que o plano não listava.
- Evitaria: rodar testes sem limite de tempo; um travou 5 minutos.
