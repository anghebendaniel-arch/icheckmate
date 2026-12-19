# Dependências do iCheckmate

Toda dependência de `dependencies` e de `dev_dependencies` do `pubspec.yaml` tem uma linha aqui (a guarda `test/guarda_de_dependencias_test.dart` confere). Dependência nova só com licença compatível com GPL-3 (regra 7 do `CLAUDE.md`); a sprint que a trouxer acrescenta a linha no mesmo commit. Versões do `pubspec.lock`; licenças conferidas no arquivo LICENSE do pub-cache (TEC-02b, 19/12/2026).

## Diretas
| Pacote | Versão | Licença | Vai no app? | Para quê |
| --- | --- | --- | --- | --- |
| flutter | SDK 3.50.3 | BSD-3 | sim | o framework do app |
| flutter_localizations | SDK 3.50.3 | BSD-3 | sim | textos em português (delegates de localização) |
| material_ui | 1.14.0 | BSD-3 | sim | widgets do Material, como o modelo do Flutter 3.50.3 |
| intl | 0.20.3 | BSD-3 | sim | textos gerados do `.arb` (`flutter gen-l10n`) |
| dartchess | 0.15.0 | GPL-3 | sim | regras do xadrez, FEN e SAN (Lichess) |
| chessground | 11.1.2 | GPL-3 | sim | tabuleiro (Lichess) |
| multistockfish | 0.7.1 | GPL-3 | sim | Stockfish nativo (só o sabor light é usado) |
| flutter_test | SDK 3.50.3 | BSD-3 | não | testes de domínio e de tela |
| flutter_lints | 6.0.0 | BSD-3 | não | regras do `flutter analyze` (`analysis_options.yaml`) |
| integration_test | SDK 3.50.3 | BSD-3 | não | cenários do emulador (`integration_test/`) |
| flutter_driver | SDK 3.50.3 | BSD-3 | não | driver dos cenários, que grava as capturas (`test_driver/`) |

## Vêm junto e precisam aparecer na tela de licenças (POL-01)
| Pacote | Versão | Licença | Vai no app? | Para quê |
| --- | --- | --- | --- | --- |
| multistockfish_light | 0.2.1 | GPL-3 | sim | biblioteca do sabor light do Stockfish (vem com o multistockfish) |
| multistockfish_chess | 0.7.1 | GPL-3 | sim | sabor completo do Stockfish (vem com o multistockfish) |
| multistockfish_variant | 0.5.1 | GPL-3 | sim | sabor de variantes do Stockfish (vem com o multistockfish) |
| cupertino_ui | 1.1.8 | BSD-3 | sim | widgets do Cupertino (vem com o material_ui) |
| Base de aberturas do Lichess (chess-openings @48a8c0e) | — | CC0 | sim | nome da abertura pela posição (`assets/aberturas/`, origem em `ORIGEM.md`) |
