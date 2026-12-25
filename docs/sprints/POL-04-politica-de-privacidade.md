# POL-04 · Política de privacidade (25/12/2026)

## O que foi feito
- `site/` com `privacidade.html` (texto aprovado) e `icone.png`; `.github/workflows/site.yml` a publica no GitHub Pages. Mudança só no site não gera APK.
- Configurações, "Sobre": "Política de privacidade" antes de "Licenças"; abre a página no navegador pelo canal novo `CanalDePaginas.kt` (só https), sem pacote.
- Falha: aviso e erro em Outros (`abrirPolitica`), só com o código.
- `test/guarda_da_politica_test.dart`: a página existe, não carrega nada de fora, e o app não pede permissão. Vista falhar com um uses-permission no manifesto principal e com um `<script>` na página.
- ESTADO enxuto.

## Decisões
- `enderecoDaPolitica` é `final`, não `const`: `Uri` não tem construtor constante para um endereço pronto.
- A guarda também recusa endereço começado por `//`, que carrega de fora como o http.
- No cenário 10, "Versão" é lida mesmo fora da tela: com o item novo ela fica abaixo da dobra, e a captura continua sem rolar.
- ESTADO: para caber nas 80 linhas, as decisões de 20, 22 e 23/12 ficaram numa linha por dia, sem perder texto.

## Banco
Não muda (versão 4).

## Casos de teste
- CT-129 · emulador · Configurações, seção Sobre · "Política de privacidade" antes de "Licenças" (captura 10); tocar pede o endereço da página
- CT-130 · celular · Configurações → Política de privacidade; depois, voltar · a página abre no navegador, e o voltar devolve o app em Configurações
- CT-131 · emulador · workflow Site no Actions · verde, e a página abre no endereço público
No emulador: a captura 10 com o item novo ("Versão" pode não aparecer); as outras, iguais.

## O que os testes não cobrem
- O navegador de verdade e a volta ao app: só no celular (CT-130). O Kotlin foi compilado na sessão contra o Android 14 (com o androidx reduzido a interfaces vazias), mas não com o Gradle.
- A publicação no Pages: só o Actions prova (CT-131).

## Política e loja
Política publicada em https://anghebendaniel-arch.github.io/icheckmate/privacidade.html, contato ican.app.contato@gmail.com (o mesmo do iCan). Nenhum dado, permissão, serviço ou dependência novos; o manifesto principal segue sem permissão.

## Post-mortem
- Custou mais: ler os docs, com linhas compridas, e encaixar o ESTADO no teto.
- Evitaria: buscar os jars do androidx, num endereço bloqueado na sessão; duas interfaces vazias bastam para o Kotlin compilar.
- O HTML e o workflow saíram da mensagem do prompt por script, sem redigitar.
