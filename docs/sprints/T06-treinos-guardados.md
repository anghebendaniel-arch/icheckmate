# T06 + T13 + T17 + T18 · Treinos guardados

## O que foi feito
- **T06:** cada resposta vai para o banco na hora; o cartão mostra treinos, último, certos e a rever.
- **T13, T17:** dias seguidos e gráfico dos 10 últimos no fim do treino; a barra abre o treino.
- **T18:** "Treinos anteriores" no ⋮ do cartão e do estudo; a lista reabre o fim de cada um.
- `capturar` espera 300 ms e mais um quadro antes da foto.

## Decisões
- Os totais do treino são recontados das respostas na mesma transação.
- Uma fila de gravação; as leituras esperam a tentativa em curso, não o sucesso.
- Resposta que falha volta a ser tentada na seguinte e ao abrir o fim; se nem aí gravar, perde-se ao sair, com o aviso.
- `TreinoFeito` é o contrato comum da rodada da tela e do treino antigo.
- O começo guarda os ids dos lances e o texto do rótulo.

## Banco
Versão 4: tabelas `treinos` e `respostas`, com cascata a partir do repertório. As 3 antigas não mudam. Cópia antes de migrar; um APK anterior não abre mais o banco.

## Casos de teste
- CT-077 · emulador · Meus treinos com um repertório treinado e outro não · número de treinos, último, barra, certos e a rever; "Ainda não treinado" no outro
- CT-078 · emulador · ⋮ e "Treinos anteriores" · do mais novo ao mais antigo, com data, tipo, porcentagem e números; sem treino, item apagado
- CT-079 · emulador · tocar num treino da lista · o fim dele, com os mesmos números, a data e "Repetir os 3"
- CT-080 · emulador · terminar um treino no 3º dia seguido · "3 dias seguidos" e 3 barras
- CT-081 · emulador · tocar numa barra e voltar aos cartões · abre aquele treino; o cartão conta o novo
- CT-082 · emulador · gravar um treino no banco do aparelho, fechar e abrir · continua; apagar o repertório leva treino e resposta
- CT-083 · celular · instalar por cima da versão anterior · repertórios, posições e comentários iguais; Diagnóstico com "Versão 4" e sem erro em "Cópia antes de atualizar"
- CT-084 · celular · treinar uns 10 lances do "Índia do Rei Supi", fechar o app pelos recentes no meio e abrir · o cartão mostra o treino, e "Treinos anteriores" tem os lances respondidos
No emulador: as capturas 55 a 59, comparadas pelo chat com o mockup; 22 e 23 com "Versão 4"; as dos cartões com a linha do treino.

## O que os testes não cobrem
- O app morto pelo Android no meio (CT-084).
- Cenários ensaiados na sessão, sem o Android.

## Política e loja
Nenhum dado sai do aparelho além do backup automático do Android, que já leva o banco; agora ele leva também os treinos.

## Post-mortem
- Custou mais: separar o fim do treino da rodada, para servir também ao treino antigo.
- O teste sem o `target` do DoNothing falha: a chave única precisa dele.
- Evitaria: arquivos de tela perto do limite; 2 foram divididos.
