# Workflows do iCan como referência (cópia de 18/12/2026, commit 2913a84 do app-habitos)

Estes arquivos são do iCan e NÃO rodam aqui (estão fora de `.github/workflows/`). A TEC-02 parte deles para montar o pipeline do iCheckmate e leva só as decisões abaixo, trocando nomes, segredos e versões. No iCheckmate não há versão web: tudo o que é web, Pages, Firebase e Health Connect fica de fora.

## workflows/android.yml (a cada envio ao main) — decisões que valem levar
- `paths-ignore` para `docs/**`, `**.md` e `.claude/**`: commit só de documentação não gasta minutos.
- `concurrency` com `cancel-in-progress: true`: dois envios seguidos, o build antigo é cancelado.
- `runs-on` fixo (ubuntu-24.04), não `latest`: a imagem não muda sem aviso.
- `timeout-minutes` por job e nos passos que podem travar.
- "Liberar espaço em disco" antes do build (sem isso o disco enchia e o cache não era gravado).
- Cache do Gradle e do Flutter.
- Versão do SDK fixa, com comentário dizendo de qual build verde ela veio e em que sprint pode mudar.
- Testes antes de qualquer build; a análise estática com `--no-fatal-infos`.
- App de teste publicado como anexo da pré-release `teste` (anexo de Release não entra na cota de 500 MB de artefatos) e só o mais recente.
- Checagem que falha se o build da loja levar algo que só o app de teste pode ter (no iCan, o Firebase).
- (Não se aplica ao iCheckmate.) Versão web publicada num branch próprio (`web`) e num repositório público de Pages, para o teste do chat.
- (No iCheckmate, vira o job do emulador; ver o fim.) Job `regressao-web` depois do build: abre a web num Chrome sem tela, repete cenários fixos e, se falhar, só avisa; capturas guardadas por 3 dias e só quando falha.

## workflows/play.yml (manual) — decisões que valem levar
- Só `workflow_dispatch`, com opções marcáveis para travas de build (no iCan, "Incluir o Health Connect").
- "Conferir segredos" no começo: falha cedo e com mensagem clara se faltar algum.
- Chave de envio montada a partir de segredo e apagada no fim (`if: always()`).
- Conferências do pacote antes do upload: sem o que é só do teste, permissões sensíveis só com a trava ligada, símbolos de depuração gerados, assinatura certa.
- Apaga pacotes e símbolos anteriores antes do upload e guarda por 3 dias.

## workflows/contrato.yml (agendado, semanal) — quando houver API externa (no iCheckmate, na V2: Lichess e Chess.com)
- Roda toda semana (`cron`) e por botão; testa o contrato com as APIs reais e guarda as respostas reais como artefato por 14 dias, para atualizar as amostras de `test/`.

## Bancada do iCheckmate (no lugar da regressão web do iCan)
- O iCan testava a versão web num Chrome sem tela (`regressao-web`, scripts em `ferramentas/teste_web/` do app-habitos). No iCheckmate isso não serve: os pacotes de xadrez não rodam na web.
- A TEC-02 cria um job que, depois do build, abre o APK de teste num emulador Android, roda os cenários de tela (um por fluxo) e guarda as capturas por 3 dias, para o chat conferir. Como no iCan, se os cenários falharem, o job só avisa: o APK já saiu.
