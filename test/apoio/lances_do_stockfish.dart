// 20 partidas curtas, inventadas, para conferir o Stockfish do app com o da
// ferramenta de níveis (C02b2): as mesmas posições, na mesma ordem, têm de dar
// os mesmos números. As duas primeiras acabam em mate. O esperado fica em
// esperado_do_stockfish.dart, escrito por
// ferramentas/niveis/esperado_do_app.dart. Sem Flutter: a ferramenta lê daqui.
const lancesDoStockfish = [
  'e4 e5 Bc4 Nc6 Qh5 Nf6 Qxf7#',
  'f3 e5 g4 Qh4#',
  'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Bf5 c3 Be6 Bd2 Nh6 f4 b5 Ne2 Qc7 h3 Qd7 g4 '
      'a5',
  'e4 e5 Nf3 Nc6 Bc4 Nf6 Ng5 d5 exd5 Nxd5 Nxf7 Kxf7 Qg4 Be6 Qf4+ Ke7 Be2 '
      'h5 Kf1 Rh6',
  'd4 d5 c4 e6 Nc3 Nf6 Bg5 Be7 Ne4 g6 f3 Ng8 Nc3 dxc4 Bd2 Bd7 Bf4 Qc8 Be5 '
      'Kf8',
  'e4 c5 Nf3 d6 d4 cxd4 Nxd4 Nf6 Nc3 a6 Nb1 h6 Bxa6 Nxe4 Bc4 Kd7 Nc3 b5 '
      'Ndxb5 f6',
  'd4 Nf6 c4 g6 Nc3 Bg7 e4 d6 Nf3 O-O Qd3 Bd7 a3 Qe8 Ng5 Qd8 Bd2 d5 cxd5 '
      'Qe8',
  'e4 e6 d4 d5 e5 c5 c3 Nc6 Nf3 Qb6 Be3 a5 h4 Nxd4 Qd2 f5 b4 Ra7 Qd1 g6',
  'c4 e5 Nc3 Nf6 g3 d5 cxd5 Nxd5 Nb5 Bh3 Nxc7+ Ke7 Qc2 Nb6 Qd1 h5 d4 h4 '
      'Rb1 Kd6',
  'e4 e5 Nf3 d6 d4 Bg4 dxe5 Bxf3 Qxf3 dxe5 Qh3 Qg5 Ba6 Qd8 g3 c6 Bd2 h5 '
      'Nc3 Ke7',
  'd4 d5 c4 e6 Nc3 Nf6 Bg5 Be7 Kd2 h5 h3 Ba3 Qc1 Qd7 e3 dxc4',
  'e4 c5 Nf3 d6 d4 cxd4 Nxd4 Nf6 Nc3 a6 h4 Bf5 Rg1 Ng8 g3 g5 Qf3',
  'd4 Nf6 c4 g6 Nc3 Bg7 e4 d6 Nf3 O-O Ng1 Kh8 f4 e5 fxe5 a6 g4 Be6',
  'e4 e6 d4 d5 e5 c5 c3 Nc6 Nf3 Qb6 Rg1 h5 Bd3 Na5 Bc4 Ne7 Ng5 Nec6 Ne4',
  'c4 e5 Nc3 Nf6 g3 d5 cxd5 Nxd5 h3 h6 Nb1 h5 Qa4+ Nd7 Nc3 g5 Qc6 bxc6 '
      'Rh2 Nxc3',
  'e4 e5 Nf3 d6 d4 Bg4 dxe5 Bxf3 Qxf3 dxe5 c3 Ba3 Qf6 Nc6 Bc4 a6',
  'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Bf5 Qe2 Qd5 f4 b6 g3 Bg4 Qe3 g5 Nc5',
  'e4 e5 Nf3 Nc6 Bc4 Nf6 Ng5 d5 exd5 Nxd5 Nxf7 Kxf7 Na3 e4 Be2 Qe7 Kf1 e3',
  'd4 d5 c4 e6 Nc3 Nf6 Bg5 Be7 Qd3 Ng4 e4 Rg8 Rb1 Nxf2 g3 Bf8 Nce2 Qe7 '
      'Nf4',
  'e4 c5 Nf3 d6 d4 cxd4 Nxd4 Nf6 Nc3 a6 Nde2 b6 Qd4 Bb7 Nb5 Nc6 f3 Kd7 '
      'Qf2 d5',
];
