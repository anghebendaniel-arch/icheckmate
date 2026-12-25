// Guarda da política de privacidade (POL-04): a página existe no endereço que
// o app abre, e o que ela promete continua verdade (sem cookies nem contagem
// de visitas; o app sem nenhuma permissão).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/pagina_no_navegador.dart';

import 'apoio_das_guardas.dart';

const _pagina = 'site/privacidade.html';

/// O que faria a página carregar algo de fora ou rodar código.
final _deFora = RegExp(
  r'<script|<iframe|@import|url\(|\bsrc\s*=\s*["'
  "'"
  r']?\s*(?:https?:)?//|<link\b[^>]*(?:https?:)?//',
  caseSensitive: false,
);

final _permissao = RegExp(r'<uses-permission[^>]*>');
final _comentario = RegExp('<!--.*?-->', dotAll: true);

/// As tags uses-permission (também a -sdk-23) do manifesto de [tipo].
List<String> _permissoes(String tipo) => [
  for (final m in _permissao.allMatches(
    File('android/app/src/$tipo/AndroidManifest.xml')
        .readAsStringSync()
        .replaceAll(_comentario, ''),
  ))
    m.group(0)!,
];

void main() {
  test('a página e o ícone existem, e o app abre este arquivo', () {
    expect(File(_pagina).existsSync(), isTrue);
    expect(File('site/icone.png').existsSync(), isTrue);
    expect(enderecoDaPolitica.scheme, 'https');
    expect('site/${enderecoDaPolitica.pathSegments.last}', _pagina);
  });

  test('a página tem título, nome do app, data e contato', () {
    final html = File(_pagina).readAsStringSync();
    final titulo = RegExp('<title>(.*?)</title>').firstMatch(html)?.group(1);
    expect(titulo, contains('Política de privacidade'));
    expect(html, contains('iCheckmate'));
    expect(html, matches(RegExp(r'Atualizada em \d{2}/\d{2}/\d{4}\.')));
    expect(html, contains('mailto:ican.app.contato@gmail.com'));
  });

  test('a página não carrega nada de fora nem roda código', () {
    final html = File(_pagina).readAsStringSync();
    final problemas = [
      for (final m in _deFora.allMatches(html))
        '$_pagina:${linhaDe(html, m.start)}: tem "${m.group(0)}". A política '
            'diz que a página não usa cookies nem conta visitas: tire, ou '
            'atualize o texto antes.',
    ];
    expect(problemas, isEmpty, reason: problemas.join('\n'));
  });

  test('o app não pede permissão; os de debug e profile, só internet', () {
    const motivo =
        'A política (site/privacidade.html) diz que o app não pede nenhuma '
        'permissão, e que só a versão de teste tem a de internet. Atualize a '
        'página, com a data, antes de mudar o manifesto.';
    expect(_permissoes('main'), isEmpty, reason: motivo);
    for (final tipo in ['debug', 'profile']) {
      expect(
        _permissoes(tipo),
        everyElement(contains('"android.permission.INTERNET"')),
        reason: '$tipo: $motivo',
      );
    }
  });
}
