// Cenários da P04 + P01c: exportar um PGN (capturas 36 a 39; com planos,
// R08b, sem captura) e o canal de arquivos de verdade (arquivos_reais, sem
// captura). Chamados pelo main() de
// cenarios_test.dart. A tela "Salvar" do Android fica fora: cada cenário a
// troca por uma que guarda o que recebeu.
import 'dart:convert';
import 'dart:io' as io;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/arquivos_do_aparelho.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/erro_de_arquivo.dart';
import 'package:icheckmate/dominio/leitor_de_pgn.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:path_provider/path_provider.dart';

import '../test/apoio/arvore_com_planos.dart';
import 'apoio_dos_cenarios.dart';

const _nome = 'Índia do Rei';

/// Um repertório de pretas pelo banco, sem digitar; com [comentario], no
/// 3… Bg7.
Future<int> _criar(AppDoCenario app, {String? comentario}) async {
  final id = await criarComArvore(
    app,
    _nome,
    'Contra d4, c4 e Nf3',
    CorDoRepertorio.pretas,
    ['d4 Nf6 c4 g6 Nc3 Bg7 e4 d6', 'd4 Nf6 c4 g6 g3 Bg7'],
  );
  if (comentario != null) {
    final lance = await idDoFimDaLinha(app, id, 'd4 Nf6 c4 g6 Nc3 Bg7');
    await app.arvores.gravarComentario(lance, comentario);
  }
  return id;
}

/// Do cartão à janela "Exportar PGN", pelo ⋮ do estudo.
Future<void> _abrirJanela(WidgetTester tester, int id) async {
  await esperar(tester, chave('cartao-$id'));
  await tester.tap(chave('cartao-$id'));
  await esperar(tester, chave('estudo-menu'));
  await esperar(tester, find.text('LANCES GUARDADOS'));
  await tester.tap(chave('estudo-menu'));
  await esperar(tester, chave('estudo-exportar'));
  await tester.tap(chave('estudo-exportar'));
  await esperar(tester, find.text('Incluir comentários'));
}

void cenariosDeExportar() {
  testWidgets('36-exportar-menu-do-cartao', (tester) async {
    // CT-054.
    final app = await abrirApp(tester);
    final id = await _criar(app);
    await esperar(tester, chave('menu-$id'));
    await tester.tap(chave('menu-$id'));
    await esperar(tester, find.text('Exportar PGN'));
    double altura(String texto) => tester.getCenter(find.text(texto)).dy;
    expect(altura('Editar nome e descrição'), lessThan(altura('Exportar PGN')));
    expect(altura('Exportar PGN'), lessThan(altura('Mover para a lixeira')));
    await capturar(tester, '36-exportar-menu-do-cartao');
  });

  testWidgets('37-exportar-janela', (tester) async {
    // CT-055.
    final app = await abrirApp(tester);
    final id = await _criar(app, comentario: 'Agora …O-O e …e5');
    await _abrirJanela(tester, id);
    expect(find.text('1 comentário'), findsOneWidget);
    await capturar(tester, '37-exportar-janela');
  });

  testWidgets('38-exportar-salvo-escuro', (tester) async {
    // CT-055.
    temaEscuro(tester);
    final pedidos = <(String, Uint8List)>[];
    final app = await abrirApp(
      tester,
      salvarArquivo: (nome, bytes) async {
        pedidos.add((nome, bytes));
        return true;
      },
    );
    final id = await _criar(app, comentario: 'Agora …O-O e …e5');
    await _abrirJanela(tester, id);
    await tester.tap(chave('exportar-comentarios'));
    await tester.pumpAndSettle();
    // Antes do aviso, que some em 4 s.
    await prepararCaptura(tester);
    await tester.tap(chave('exportar-confirmar'));
    await esperar(tester, find.text('PGN salvo.'));
    await capturar(tester, '38-exportar-salvo-escuro');

    final (nome, bytes) = pedidos.single;
    expect(nome, '$_nome.pgn');
    final texto = utf8.decode(bytes);
    expect(texto, startsWith('[Event "$_nome"]'));
    expect(texto, isNot(contains('{')));
  });

  testWidgets('39-exportar-falhou', (tester) async {
    // CT-056: o erro chega ao Diagnóstico pelo caminho real; o tratador do
    // teste fica de lado só enquanto a falha acontece.
    final registro = RegistroDeErros.emMemoria();
    final app = await abrirApp(
      tester,
      registro: registro,
      salvarArquivo: (_, _) async => throw const ErroDeArquivo('nao_gravou'),
    );
    final id = await _criar(app);
    await esperar(tester, chave('menu-$id'));
    await prepararCaptura(tester);
    await tester.tap(chave('menu-$id'));
    await esperar(tester, chave('exportar-$id'));
    const aviso = 'Não foi possível exportar. Tente de novo.';
    final doTeste = FlutterError.onError;
    FlutterError.onError = (_) {}; // erro-ignorado: o cenário provoca a falha
    final desinstalar = instalarCapturadorDeErros(registro);
    try {
      await tester.tap(chave('exportar-$id'));
      await esperar(tester, find.text(aviso));
    } finally {
      desinstalar();
      FlutterError.onError = doTeste;
    }
    await capturar(tester, '39-exportar-falhou');

    expect(
      registro.erros[AreaDoDiagnostico.outros]?.acao,
      AcaoDoApp.exportarPgn,
    );
    await esperarSumir(tester, find.text(aviso));
    await tester.tap(chave('aba-configuracoes'));
    await tester.pumpAndSettle();
    await rolarConfiguracoes(tester, 'diagnostico');
    expect(find.text('1 erro registrado'), findsOneWidget);
    await tester.tap(chave('diagnostico'));
    await tester.pumpAndSettle();
    await rolarODiagnostico(tester, find.text('Exportar PGN'));
    await rolarODiagnostico(tester, find.text('nao_gravou'));
  });

  testWidgets('exportar_com_plano', (tester) async {
    // CT-101, sem captura.
    final salvos = <String>[];
    final app = await abrirApp(
      tester,
      salvarArquivo: (_, bytes) async {
        salvos.add(utf8.decode(bytes));
        return true;
      },
    );
    final id = await _criar(app);
    await gravarLinhaComPlano(app.arvores, id, 'd4 Nf6 c4 g6 — Bg7 — d6');
    Future<void> exportar(String aviso) async {
      await esperar(tester, chave('menu-$id'));
      await tester.tap(chave('menu-$id'));
      await esperar(tester, chave('exportar-$id'));
      await tester.tap(chave('exportar-$id'));
      await esperar(tester, find.text(aviso));
    }

    await exportar('PGN salvo.');
    expect(salvos.single, contains('1. d4 Nf6 2. c4 g6 3. Nc3'));
    expect(salvos.single, contains('3. Kd2 Bg7 4. Ke1 d6'));
    expect(salvos.single, isNot(contains('—')));

    // Aqui o rei branco não tem para onde ir.
    await esperarSumir(tester, find.text('PGN salvo.'));
    await gravarLinhaComPlano(app.arvores, id, 'Nf3 Nf6 — g6 — Bg7');
    await exportar('PGN salvo. 1 plano ficou de fora.');
    expect(salvos.last, contains('3. Kd2 Bg7 4. Ke1 d6'));
    expect(salvos.last, contains('1. Nf3 Nf6'));
  });

  testWidgets('arquivos_reais', (tester) async {
    // CT-057: o canal do Android, sem os seletores: grava e lê por file://.
    final cache = await getTemporaryDirectory();
    final pasta = cache.createTempSync('arquivos_reais');
    try {
      final pequeno = io.File('${pasta.path}/Índia do Rei.pgn');
      final endereco = Uri.file(pequeno.path);
      final pgn = utf8.encode('[Event "Índia"]\n\n1. d4 Nf6 {ação} 2. c4 *\n');
      expect(await gravarNoEndereco(endereco, pgn), isTrue);
      expect(pequeno.readAsBytesSync(), pgn);
      final lido = await lerDoEndereco(endereco);
      expect(lido!.nome, 'Índia do Rei.pgn');
      expect(lido.bytes, pgn);

      // Gravar por cima de um maior não deixa resto.
      final curto = utf8.encode('1. d4 *\n');
      expect(await gravarNoEndereco(endereco, curto), isTrue);
      expect(pequeno.readAsBytesSync(), curto);

      final grande = io.File('${pasta.path}/grande.bin')
        ..writeAsBytesSync(Uint8List(limiteDeBytesDoPgn));
      final noLimite = await lerDoEndereco(Uri.file(grande.path));
      expect(noLimite!.bytes, hasLength(limiteDeBytesDoPgn));
      grande.writeAsBytesSync(Uint8List(limiteDeBytesDoPgn + 1));
      await expectLater(
        lerDoEndereco(Uri.file(grande.path)),
        throwsA(
          isA<ErroDePgn>().having(
            (e) => e.tipo,
            'tipo',
            TipoDeErroDePgn.arquivoGrande,
          ),
        ),
      );
      await expectLater(
        lerDoEndereco(Uri.file('${pasta.path}/nao-existe.pgn')),
        throwsA(isA<ErroDeArquivo>().having((e) => '$e', 'texto', 'nao_abriu')),
      );
    } finally {
      pasta.deleteSync(recursive: true);
    }
  });
}
