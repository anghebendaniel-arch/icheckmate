// Qual repertório treina uma abertura das partidas online (C02a). As árvores
// vêm do banco em memória, como no app.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/repertorio_da_abertura.dart';

import '../apoio/arvore_com_planos.dart';
import '../apoio/arvore_de_teste.dart';

const _brancas = CorDoRepertorio.brancas;
const _pretas = CorDoRepertorio.pretas;

void main() {
  late BancoDoApp banco;
  setUp(() => banco = BancoDoApp(NativeDatabase.memory()));
  tearDown(() => banco.close());

  Future<ArvoreDoRepertorio> arvore(
    List<String> linhas, [
    CorDoRepertorio cor = _pretas,
  ]) async {
    final arvores = RepositorioDaArvore(banco);
    final id = await RepositorioDeRepertorios(banco)
        .criar(nome: 'x', descricao: '', cor: cor);
    for (final linha in linhas) {
      await gravarLinhaComPlano(arvores, id, linha);
    }
    return arvores.observarArvore(id).first;
  }

  final caro = chaveDepoisDe('e4 c6');

  test('tem a posição e algum lance da pessoa dela em diante', () async {
    expect(
      treinaAPosicao(await arvore(['e4 c6 d4 d5']), caro, _pretas),
      isTrue,
    );
    // A posição é o fim da linha, ou só o adversário joga depois.
    expect(treinaAPosicao(await arvore(['e4 c6']), caro, _pretas), isFalse);
    expect(treinaAPosicao(await arvore(['e4 c6 d4']), caro, _pretas), isFalse);
    // Outra abertura, e sem nenhum lance.
    expect(
      treinaAPosicao(await arvore(['e4 e5 Nf3 Nc6']), caro, _pretas),
      isFalse,
    );
    expect(treinaAPosicao(await arvore([]), caro, _pretas), isFalse);
    // De brancas, o lance da pessoa é o seguinte.
    expect(
      treinaAPosicao(await arvore(['e4 c6 d4'], _brancas), caro, _brancas),
      isTrue,
    );
  });

  test('a posição por outra ordem de lances vale', () async {
    expect(
      treinaAPosicao(
        await arvore(['Nf3 d5 d4 Nf6 c4 e6']),
        chaveDepoisDe('d4 d5 c4 Nf6 Nf3'),
        _pretas,
      ),
      isTrue,
    );
  });

  test('mais de um: o de mais posições; empate, o mais antigo', () async {
    Repertorio repertorio(int id, int dia) => Repertorio(
      id: id,
      nome: 'r$id',
      descricao: '',
      cor: _pretas,
      criadoEm: DateTime(2026, 12, dia),
      atualizadoEm: DateTime(2026, 12, 20),
    );
    final pequena = await arvore(['e4 c6 d4 d5']);
    final outra = await arvore(['e4 c6 Nc3 d5']);
    final grande = await arvore(['e4 c6 d4 d5 e5 Bf5']);
    final maiorSemEla = await arvore(['e4 e5 Nf3 Nc6 Bb5 a6 Ba4 Nf6']);
    final novo = repertorio(1, 9);
    final antigo = repertorio(2, 3);
    final maior = repertorio(3, 10);
    final fora = repertorio(4, 1);
    expect(
      repertorioDaAbertura({
        novo: pequena,
        maior: grande,
        fora: maiorSemEla,
        antigo: outra,
      }, caro),
      maior,
    );
    expect(repertorioDaAbertura({novo: pequena, antigo: outra}, caro), antigo);
    expect(repertorioDaAbertura({fora: maiorSemEla}, caro), isNull);
    expect(repertorioDaAbertura(const {}, caro), isNull);
  });
}
