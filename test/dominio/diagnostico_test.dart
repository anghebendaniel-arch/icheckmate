// Regras do Diagnóstico sem tela (TEC-03): áreas e ações, o JSON do registro
// e a data como a tela mostra.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/diagnostico.dart';

void main() {
  test('as 6 áreas, na ordem da tela, com as chaves do arquivo', () {
    expect(AreaDoDiagnostico.values.map((a) => a.chave), [
      'repertorios_ultimo_erro',
      'copia_ultimo_erro',
      'aberturas_ultimo_erro',
      'stockfish_ultimo_erro',
      'partidas_ultimo_erro',
      'outros_ultimo_erro',
    ]);
  });

  test('cada ação sabe sua área; versão e erro não previsto em Outros', () {
    expect(AcaoDoApp.gravarRepertorio.area, AreaDoDiagnostico.repertorios);
    expect(AcaoDoApp.copiarBanco.area, AreaDoDiagnostico.copia);
    expect(AcaoDoApp.carregarAberturas.area, AreaDoDiagnostico.aberturas);
    expect(AcaoDoApp.analisarPosicao.area, AreaDoDiagnostico.stockfish);
    for (final acao in [
      AcaoDoApp.buscarPartidas,
      AcaoDoApp.lerPartidas,
      AcaoDoApp.gravarPartidas,
      AcaoDoApp.apagarPartidas,
      AcaoDoApp.compararComRepertorio,
      AcaoDoApp.abrirPartida,
    ]) {
      expect(acao.area, AreaDoDiagnostico.partidas);
    }
    expect(AcaoDoApp.lerVersao.area, AreaDoDiagnostico.outros);
    expect(AcaoDoApp.usoDoApp.area, AreaDoDiagnostico.outros);
  });

  test('JSON: ida e volta, só as áreas com erro', () {
    final erros = {
      AreaDoDiagnostico.copia: ErroRegistrado(
        quando: DateTime(2026, 12, 22, 9, 3),
        acao: AcaoDoApp.copiarBanco,
        mensagem: 'FileSystemException: sem espaço',
      ),
    };
    final texto = jsonDosErros(erros);
    expect(texto, isNot(contains('repertorios_ultimo_erro')));
    expect(errosDoJson(texto), erros);
    expect(errosDoJson(jsonDosErros(const {})), isEmpty);
  });

  test('data e hora com dois dígitos', () {
    final (:data, :hora) = dataEHoraDoErro(DateTime(2026, 1, 5, 7, 9));
    expect((data, hora), ('05/01/2026', '07:09'));
  });
}
