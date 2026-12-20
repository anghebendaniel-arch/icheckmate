// O app instala os serviços reais (regra 5 do CLAUDE.md): os testes de tela
// usam banco em memória e versão falsa, então este confere que o main.dart
// passa o banco do aparelho, o leitor de versão do package_info_plus,
// registra as licenças e copia o banco antes de abri-lo (R02a). O banco real abrir no Android, o cenário
// banco_real_abre do emulador prova.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/versao.dart';
import 'package:icheckmate/dados/conexao.dart';

void main() {
  final main = File('lib/main.dart').readAsStringSync();

  test('o main.dart usa o banco do aparelho e a versão do app instalado', () {
    expect(main, contains('banco: abrirBancoDoAparelho()'));
    expect(main, contains('lerVersao: lerVersaoDoAparelho'));
    // Garante que o nome acima é o leitor real.
    const LeitorDeVersao leitor = lerVersaoDoAparelho;
    expect(leitor, isNotNull);
  });

  test('o main.dart registra as licenças antes de abrir o app', () {
    expect(main.indexOf('registrarLicencas();'), greaterThan(0));
    expect(
      main.indexOf('registrarLicencas();'),
      lessThan(main.indexOf('runApp(')),
    );
  });

  test('o banco do aparelho é o arquivo "icheckmate" do drift_flutter', () {
    final conexao = File('lib/dados/conexao.dart').readAsStringSync();
    expect(conexao, contains("driftDatabase(name: 'icheckmate')"));
    // A cópia calcula o mesmo arquivo à parte: '<name>.sqlite'.
    expect(nomeDoArquivoDoBanco, 'icheckmate.sqlite');
  });

  test('o main.dart copia o banco antes de abri-lo, e relata a falha', () {
    const copiar = 'await copiarBancoAntesDeAbrir(relatar: relatarErro);';
    expect(main.indexOf(copiar), greaterThan(0));
    expect(
      main.indexOf(copiar),
      lessThan(main.indexOf('abrirBancoDoAparelho()')),
    );
    expect(
      main.indexOf('WidgetsFlutterBinding.ensureInitialized();'),
      lessThan(main.indexOf(copiar)),
    );
    expect(copiar.allMatches(main), hasLength(1), reason: 'uma cópia só');
  });
}
