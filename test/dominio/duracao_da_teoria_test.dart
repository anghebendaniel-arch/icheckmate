// Quanto a teoria dura (R14c): os valores da base de verdade, a média do
// adversário, o círculo, a memória e a conta em passos.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';

import '../apoio/arvore_de_teste.dart';
import '../apoio/lances_de_teste.dart';

ConsultaDaBase _consulta(BaseDeLances base) =>
    ConsultaDaBase(base, FaixaDeRating.de1400a1599);

String _chave(String sans) => sans.isEmpty ? chaveInicial : chaveDepoisDe(sans);

double _doLance(ConsultaDaBase consulta, String sans, String san) {
  final chave = _chave(sans);
  final posicao = posicaoDaChave(chave);
  return consulta.duracao.doLance(
    lanceDaMontagem(chave, posicao.parseSan(san)!, posicao)!,
  );
}

void main() {
  final deVerdade = baseDeLancesDeVerdade();

  // A bancada do chat, na faixa de 1000 a 1300 do Chess.com.
  for (final (sans, esperados) in const [
    ('e4 c6 d4 d5 e5', {'c5': 4.8, 'Bf5': 4.45}),
    ('e4 c6 d4 d5 Nc3 dxe4 Nxe4', {'Bf5': 5.3, 'Nf6': 5.3, 'Nd7': 2.4}),
    ('e4 c5 Nf3', {'d6': 7.6, 'Nc6': 6.9, 'g6': 6.7, 'e6': 5.5, 'a6': 4.0}),
    ('e4 d5 exd5', {'c6': 6.9, 'Qxd5': 6.3, 'Nf6': 3.7}),
    (
      'e4 e5 Nf3 Nc6 Bc4 d6',
      {'d4': 3.3, 'c3': 2.0, 'O-O': 1.7, 'Nc3': 1.5, 'd3': 1.0},
    ),
  ]) {
    test('a base de verdade depois de $sans', () {
      final consulta = _consulta(deVerdade);
      for (final MapEntry(key: san, value: esperado) in esperados.entries) {
        expect(
          _doLance(consulta, sans, san),
          closeTo(esperado, 0.2),
          reason: san,
        );
      }
    });
  }

  test('na vez do adversário, a média com o peso das partidas de mestres; os '
      'sem nenhuma, e os com menos de 1%, ficam de fora', () {
    ConsultaDaBase com(Map<String, int> mestres) => _consulta(
      baseDeLancesPequena(
        const {
          'e4': {'e5': 500, 'c5': 300, 'e6': 200},
          'e4 e5': {'Nf3': 100, 'd4': 100},
          'e4 e5 Nf3': {'Nc6': 90},
          'e4 e5 Nf3 Nc6': {'Bb5': 80},
          'e4 c5': {'Nf3': 100},
          'e4 e6': {'d4': 100},
        },
        teoria: ['e4 e5 Nf3 Nc6 Bb5', 'e4 c5 Nf3', 'e4 e6 d4'],
        mestres: mestres,
      ),
    );
    // 1… e5 dá 2 lances (2. Nf3 e 3. Bb5); os outros, 1.
    final todos = com({'e4 e5': 300, 'e4 c5': 100, 'e4 e5 Nf3 Nc6': 50});
    expect(_doLance(todos, '', 'e4'), 1 + (2 * 300 + 1 * 100) / 400);
    final raro = com({'e4 e5': 995, 'e4 c5': 5, 'e4 e5 Nf3 Nc6': 50});
    expect(_doLance(raro, '', 'e4'), 1 + 2);
    // Nenhuma partida de mestres: não há por onde seguir.
    expect(_doLance(com(const {}), '', 'e4'), 1);
  });

  test('na vez da pessoa, o maior entre os de teoria à vista; numa posição com '
      'poucas partidas, 0', () {
    final consulta = _consulta(
      baseDeLancesPequena(
        const {
          'e4': {'e5': 1000},
          // 2. a3 (0,5%) duraria mais; 2. d4 não é teoria.
          'e4 e5': {'d4': 600, 'Nf3': 395, 'a3': 5},
          'e4 e5 Nf3': {'Nc6': 19},
          'e4 e5 Nf3 Nc6': {'Bb5': 19},
          'e4 e5 a3': {'Nc6': 30},
          'e4 e5 a3 Nc6': {'b4': 30},
        },
        teoria: ['e4 e5 Nf3 Nc6 Bb5', 'e4 e5 a3 Nc6 b4'],
        mestres: {'e4 e5': 10, 'e4 e5 Nf3 Nc6': 10, 'e4 e5 a3 Nc6': 10},
      ),
    );
    expect(_doLance(consulta, '', 'e4'), 2);
    expect(_doLance(consulta, 'e4 e5', 'a3'), 2);
  });

  test('voltar a uma posição do próprio caminho vale 0, e o que dependeu disso '
      'não vai para a memória', () {
    final base = baseDeLancesPequena(
      const {
        '': {'Nf3': 1000},
        'Nf3': {'Nf6': 1000},
        'Nf3 Nf6': {'Ng1': 1000},
        'Nf3 Nf6 Ng1': {'Ng8': 1000},
      },
      teoria: ['Nf3 Nf6 Ng1'],
      mestres: {'': 100, 'Nf3 Nf6': 100},
    );
    double daPessoa(ConsultaDaBase c, String sans) =>
        c.duracao.conta(_chave(sans), daPessoa: true).deUmaVez();
    final uma = _consulta(base);
    expect(daPessoa(uma, ''), 2);
    expect(daPessoa(uma, 'Nf3 Nf6'), 2);
    final outra = _consulta(base);
    expect(daPessoa(outra, 'Nf3 Nf6'), 2);
    expect(daPessoa(outra, ''), 2);
  });

  test('em passos dá o mesmo que de uma vez; na 2ª, a memória já sabe', () {
    final chave = _chave('e4 c6');
    final aosPoucos = _consulta(deVerdade);
    final conta = aosPoucos.duracao.conta(chave, daPessoa: false);
    var passos = 0;
    while (conta.passo()) {
      passos++;
    }
    expect(passos, greaterThan(700));
    expect(
      conta.deUmaVez(),
      _consulta(deVerdade).duracao.conta(chave, daPessoa: false).deUmaVez(),
    );
    expect(aosPoucos.duracao.conta(chave, daPessoa: false).passo(), isFalse);
    // Cada lado tem a dele.
    expect(aosPoucos.duracao.conta(chave, daPessoa: true).passo(), isTrue);
  });
}
