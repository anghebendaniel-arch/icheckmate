// Amostras sintéticas dos cenários de importar (P01b), como texto: test/ não
// vai para o aparelho. As duas primeiras são cópias de
// test/amostras/chess_prep/ (test/telas/importar_repertorio_test.dart confere).

const amostraAlbin = '''
[Event "Amostra Contragambito Albin Pretas"]
[Site "Chess Prep Pro repertoire"]
[Date "2026.12.18"]
[Round "?"]
[White "?"]
[Black "?"]
[Result "*"]

1. d4 d5 2. c4 e5 3. dxe5 d4 4. Nf3 ( 4. e3 Bb4+ ( 4... Nc6 5. exd4 Nxd4 ) 5. Bd2 dxe3 6. Bxb4 exf2+ 7. Ke2 fxg1=N+ 8. Ke1 Qh4+ 9. Kd2 Nc6 ) ( 4. g3 Nc6 5. Nf3 Be6 6. Nbd2 Qd7 7. Bg2 O-O-O 8. O-O Bh3 9. Kh1 h5 10. Kg1 h4 ) ( 4. e4 Nc6 5. f4 g5 ) 4... Nc6 5. g3 ( 5. a3 a5 6. e3 Bc5 ) 5... Be6 6. Nbd2 ( 6. b3 Qd7 7. Bb2 O-O-O ) 6... Qd7 7. Bg2 O-O-O 8. O-O Bh3 *
''';

const amostraEmpateComAvisos = '''
[Event "Amostra empate com avisos"]
[Site "?"]
[Result "*"]

1. e4 e5 {Aberta: a mais jogada} ( 1... c5 {Siciliana} 2. Nf3 ) 2. Nf3 ( 2. Nc3 Nf6 {Viena} ) 2... Nc6 3. Ng1 Nb8 *

[Event "Jogo que começa fora da posição inicial"]
[FEN "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1"]
[SetUp "1"]
[Result "*"]

1... e5 2. Nf3 *
''';

const amostraComErro =
    '[Event "Amostra com lance em português"]\n\n'
    '1. e4 e5 2. Nf3 Nc6 3. Cf3 *';
