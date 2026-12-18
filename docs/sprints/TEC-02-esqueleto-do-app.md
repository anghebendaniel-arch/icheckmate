# TEC-02 — Esqueleto do app e pipeline (18/12/2026)

## O que foi feito
- App Flutter (`app.icheckmate`, só Android, modelo do 3.50.3): tabuleiro, nome da abertura e "Recomeçar".
- Domínio: `lib/dominio/aberturas.dart` (chave = 4 campos do FEN do dartchess) e `linha_jogada.dart`; a base carrega com compute.
- Base do Lichess @48a8c0e em `assets/aberturas/`, sem mudar bytes, com `ORIGEM.md`.
- APK de teste: profile com `.teste`, "iCheckmate teste", chave `android/app/debug.keystore`.
- `android.yml`: jobs build (testes, APK arm64+x64, pré-release `teste`) e emulador (`rodar.sh`, cenários, `capturas-emulador`).

## Decisões
- Flutter 3.50.3 no Actions, igual à sessão (Daniel): android/ e pubspec como o modelo gera (AGP 9.3.1, Gradle 9.5.0, Kotlin 2.4.20).
- Material pelo `material_ui`, com os delegates de localização dele.
- Tabuleiro na largura; deitado, até 75% da altura.
- Falha ao carregar a base vai para `FlutterError.reportError`; `aberturas_ultimo_erro` fica para a TEC-03.

## Banco
Não existe; o app não grava nada.

## Casos de teste
- CT-001 · emulador · abrir o APK de teste · abre sem fechar, com "iCheckmate", o tabuleiro na posição inicial e "Posição inicial" (captura 01-apk-aberto)
- CT-002 · emulador · jogar 1. e4 e5 2. Nf3 Nc6 3. Bc4 · o texto mostra "C50 Italian Game" (captura 03-italiana)
- CT-003 · emulador · depois do CT-002, tocar "Recomeçar" · tabuleiro na posição inicial e "Posição inicial" (captura 04-recomecar)
- CT-004 · emulador · cenário stockfish_responde · o motor light responde "readyok" e "bestmove" em até 20 s cada

Na sessão: 20 testes (domínio e tela, um com a base real dos assets).
No emulador: as capturas 01-apk-aberto, 02-posicao-inicial, 03-italiana e 04-recomecar, no artefato capturas-emulador.

## O que os testes não cobrem
- A compilação Android e o APK (sem Android SDK na sessão): prova no 1º build.
- O motor nativo: só roda no emulador (CT-004).
- No celular: a sensação ao arrastar as peças e o APK de teste instalando por cima do anterior.

## Política e loja
- Nada muda: sem saída de dados nem permissão nova. A rede do Stockfish light é baixada só na compilação, no Actions.
- Licenças novas: dartchess 0.15.0, chessground 11.1.2, multistockfish 0.7.1, multistockfish_light 0.2.1, multistockfish_chess 0.7.1 e multistockfish_variant 0.5.1 (GPL-3, conferidas no pub-cache); base de aberturas do Lichess (CC0); material_ui 1.14.0 e cupertino_ui 1.1.8 (BSD-3); flutter_localizations e intl 0.20.3 (BSD). A tela de licenças fica para a POL-01.

## Post-mortem
- Custou mais: o Material no pacote `material_ui`, com localização própria.
- Ler o README do pacote antes da tela evitou o erro de localização.
- O `flutter create` num rascunho antes do plano mostrou cedo a diferença de versões.
