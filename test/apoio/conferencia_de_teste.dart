// Os números da conferência do "Defesas contra e4" (E06), dos testes de tela e
// dos cenários do emulador: 5 dos 26 lances das pretas perdem vantagem, 1, 1 e
// 3 nos grupos.
import 'arvore_de_teste.dart';
import 'motor_falso.dart';

/// (a linha até antes do lance, ele, antes, depois, a linha do motor).
const _perdas = [
  (
    'e4 e6 d4 d5 Nc3 Nf6 Bg5 Be7 e5', 'Nfd7', 30, 250, //
    'h7h6 e5f6 e7f6 h2h4 e8g8',
  ),
  (
    'e4 c6 d4 d5 e5 Bf5 Nf3 e6 Be2', 'Nd7', 40, 170, //
    'c6c5 c1e3 c5d4 f3d4 g8e7 c2c4',
  ),
  (
    'e4 c5 Nf3 d6 d4 cxd4 Nxd4 Nf6 Nc3 a6 Be3', 'e5', 30, 100, //
    'e7e6 f2f3 b7b5 g2g4 h7h6',
  ),
  (
    'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d3 d6 O-O O-O Re1', 'a6', 20, 80, //
    'a7a5 h2h3 h7h6 b1d2 c8e6',
  ),
  (
    'e4 c5 Nf3 d6 d4 cxd4 Nxd4 Nf6 Nc3 a6 Be3 e5 Nb3', 'Be6', 50, 120, //
    'f8e7 f2f3 c8e6 d1d2 e8g8',
  ),
];

/// A posição de onde sai o 6… O-O da Italiana, o 21º lance: segurar aqui para a
/// conferência em 20 de 26, com o 5… Nfd7 e o 5… Nd7 na lista.
final antesDoVigesimoPrimeiro = chaveDepoisDe(
  'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d3 d6 O-O',
);

/// O motor com esses números; em qualquer outra posição, 0.0.
MotorFalso motorDaConferencia({String? segurarDesde}) => MotorFalso(
  responderTudo: true,
  segurarDesde: segurarDesde,
  respostas: {
    for (final (antes, lance, daOrigem, depois, linha) in _perdas) ...{
      chaveDepoisDe(antes): [(daOrigem, linha)],
      // O lance das brancas não aparece em lugar nenhum: qualquer um serve.
      chaveDepoisDe('$antes $lance'): [(depois, 'a2a3')],
    },
  },
);
