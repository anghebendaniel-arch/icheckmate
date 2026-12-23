# P04 + P01c · Exportar PGN e canal de arquivos (23/12/2026)

## O que foi feito
**P04.** "Exportar PGN" no cartão e no ⋮ do estudo, janela "Incluir comentários", escritor em `escritor_de_pgn.dart` (roda em `compute`). `estudo.dart` dividido (`estudo_menu.dart`).
**P01c.** `CanalDeArquivos.kt` faz o "Abrir" e o "Salvar"; o file_selector saiu. Tela coberta do toque ao fim (`comTelaBloqueada`). `mensagemTecnica`: tipo desconhecido, só o tipo. Cenários digitam pela `digitar`, com guarda.

## Decisões
- O corte de 2 MB conta os bytes do UTF-8 do arquivo todo, com o cabeçalho.
- Grava com "wt"; provedor que recusa: "w".
- Tela destruída com pedido pendente: no seletor, como quem voltou; lendo ou gravando, `interrompido`.
- O 1 s do "Lendo o arquivo…" conta da volta do seletor.
- `BancoDeVersaoMaior` virou tipo conhecido na `mensagemTecnica`: só traz números de versão.
- Falha no meio da gravação deixa o arquivo na pasta: pode ser um que a pessoa já tinha.
- No cenário 05, o teclado fecha antes da cor: cobriria os botões.

## Banco
Não muda (versão 3).

## Casos de teste
- CT-054 · emulador · ⋮ do cartão · Editar, Exportar PGN, Mover, nesta ordem (36)
- CT-055 · emulador · estudo com 1 comentário, exportar sem comentários · janela com "1 comentário"; arquivo sem `{`; "PGN salvo." (37, 38)
- CT-056 · emulador · falha ao gravar · aviso e erro em Outros (39)
- CT-057 · emulador · arquivos_reais · grava e lê igual; 2 MB + 1 byte recusado
- CT-058 · celular · exportar "Índia do Rei Supi", importar no Chess Prep e reimportar · nome ".pgn"; Chess Prep aceita; 918 posições, pretas
- CT-059 · celular · voltar do "Salvar" · nada acontece
- CT-060 · celular · os 4 arquivos reais e um vídeo · importam; "O arquivo passa de 2 MB…" sem fechar
- CT-061 · emulador · 05, 06, 08, 25, 34, 35 · digitam pela `digitar`; o 34 grava "Caro-Kann Clássica"
No emulador: menu com o item novo, janela, aviso de salvo no escuro e de falha; "Salvar" e "Abrir" do sistema só no celular.

## O que os testes não cobrem
- O Kotlin foi compilado na sessão contra o Android 14, mas não com o Gradle nem num aparelho.
- Seletores do sistema, o "w" no lugar do "wt" e a tela destruída no meio.

## Política e loja
Nenhuma permissão; nada sai sem a pessoa escolher onde salvar. Saem as licenças do file_selector e das dele. O `pubspec.lock` não muda: a P01b não o tinha gravado.

## Post-mortem
- Custou mais: ler e atualizar os docs, com linhas muito compridas.
- Os testes do bloqueio foram vistos falhar sem ele.
- Evitaria: dois `flutter test` ao mesmo tempo na mesma pasta; corrompeu `build/test_cache`, e a suíte travou por memória até ele sair.
