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
| drift | 2.36.0 | MIT | sim | banco do aparelho: tabelas, consultas e Stream (R01) |
| drift_flutter | 0.3.1 | MIT | sim | abre o arquivo do banco na pasta do app (`driftDatabase`, R01) |
| sqlite3 | 3.9.3 | MIT (o SQLite em si é domínio público) | sim | abrir o arquivo do banco e copiá-lo com `VACUUM INTO` antes de migrar (R02a); a biblioteca nativa do SQLite vem pelo hook do pacote no build |
| path_provider | 2.1.7 | BSD-3 | sim | pasta de documentos do app, onde fica o banco, para a cópia antes de migrar (R02a) |
| package_info_plus | 10.2.2 | BSD-3 | sim | versão e build do app instalado, em Configurações (POL-01) |
| characters | 1.4.1 | BSD-3 | sim | contar caracteres como a pessoa vê, nos limites do nome e da descrição (R01c) |
| flutter_test | SDK 3.50.3 | BSD-3 | não | testes de domínio e de tela |
| flutter_lints | 6.0.0 | BSD-3 | não | regras do `flutter analyze` (`analysis_options.yaml`) |
| integration_test | SDK 3.50.3 | BSD-3 | não | cenários do emulador (`integration_test/`) |
| flutter_driver | SDK 3.50.3 | BSD-3 | não | driver dos cenários, que grava as capturas (`test_driver/`) |
| drift_dev | 2.36.0 | MIT | não | gera `banco.g.dart` e exporta o esquema para `drift_schemas/` (R01) |
| build_runner | 2.17.2 | BSD-3 | não | roda o gerador do drift (`dart run build_runner build`) |

## Vêm junto e precisam aparecer na tela de licenças (POL-01)
| Pacote | Versão | Licença | Vai no app? | Para quê |
| --- | --- | --- | --- | --- |
| multistockfish_light | 0.2.1 | GPL-3 | sim | biblioteca do sabor light do Stockfish (vem com o multistockfish) |
| multistockfish_chess | 0.7.1 | GPL-3 | não (compila, mas sai do APK) | sabor completo do Stockfish (vem com o multistockfish) |
| multistockfish_variant | 0.5.1 | GPL-3 | não (compila, mas sai do APK) | sabor de variantes do Stockfish (vem com o multistockfish) |
| cupertino_ui | 1.1.8 | BSD-3 | sim | widgets do Cupertino (vem com o material_ui) |
| path_provider_android | 2.3.2 | BSD-3 | sim | parte Android do path_provider (vem com o drift_flutter) |
| jni | 1.3.0 | BSD-3 (cabeçalho JNI do Android, Apache-2.0) | sim | ponte nativa usada pelo path_provider_android |
| jni_flutter | 1.1.1 | BSD-3 | sim | plugin Android do jni (vem com o path_provider_android) |
| Base de aberturas do Lichess (chess-openings @48a8c0e) | — | CC0 | sim | nome da abertura pela posição (`assets/aberturas/`, origem em `ORIGEM.md`) |
| Repertórios prontos (mje07/openrep @10aa162) | — | CC BY-SA 4.0 | sim | textos e linhas dos cursos (`assets/repertorios/`, origem em `ORIGEM.md`; 2 dos 10 são do iCheckmate, com a mesma licença) (R05) |
| Desenho do ícone do app (gerado no Google Gemini) | — | sem licença de terceiro: os termos do Google (https://policies.google.com/terms) dizem que ele não reivindica a propriedade do que a pessoa gera; o desenho não é exclusivo | sim | gerado a pedido do Daniel, em 30/12/2026, e separado em camadas pelo Claude do chat (`ferramentas/icone/camadas/`, origem em `ORIGEM.md`) (POL-02b) |
| Ícone insights (google/material-design-icons) | — | Apache-2.0 | sim (`res/drawable/notificacao_da_analise.xml`) | ícone das notificações da análise (C02b3) |
| Peças das medalhas (jogo cburnett, de Colin M. L. Burnett) | — | GPL-2 ou posterior (entre outras) | sim (`assets/medalhas/`) | peças desenhadas nos discos das medalhas de Aprender; o resto do desenho é do iCheckmate (`ORIGEM.md` na pasta) (R12b) |
| Partidas do Lichess (database.lichess.org, um mês) | — | CC0 | sim (`assets/lances/` e `assets/niveis/`) | contagem dos lances por faixa de rating na base de lances (`ferramentas/base_de_lances/ORIGEM.md`) (R09a); amostra sorteada para a tabela por rating da análise completa (`assets/niveis/ORIGEM.md`) (C02b1, C02b2) |
| Transmissões do Lichess (database.lichess.org/broadcast) | — | CC BY-SA 4.0 | sim (`assets/lances/`) | contagem das partidas de mestres na base de lances, com crédito (R09a) |
| Lista de aberturas do Scid (benini/scid @4a0d935) | — | GPL (sem número de versão; Shane Hudson) | sim (`assets/lances/`) | posições que são teoria na base de lances (R09a) |
