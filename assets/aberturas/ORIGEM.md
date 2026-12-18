# Origem da base de aberturas

- Repositório: https://github.com/lichess-org/chess-openings
- Commit: `48a8c0e733facfdc9a3723fe882e51ec28014074` (20/11/2026)
- Licença: CC0 1.0 (domínio público), arquivo `COPYING.txt` do repositório de origem.
- Arquivos: `a.tsv` a `e.tsv`, copiados sem mudar nenhum byte (TEC-02, 18/12/2026).
- Formato: UTF-8, com cabeçalho; colunas `eco`, `name` e `pgn`. São 3.865 aberturas.

SHA-256 dos arquivos copiados:

```
3282e4c9155289a29224f9a85fba0decb46efa35c2fa5e39662d2ac48fb0f793  a.tsv
2744a3890879bd9dce79093147fe5b6c3a9d9d42a3388af698e67b6829be1c48  b.tsv
447bbd4b15d68067b150faf12bf66aa14b18582cf80d736aaa7c0081131806ef  c.tsv
1cf4057a8aece94f27bb3f278ad410ee2844831a642364eeceaafa091dbcceda  d.tsv
48c6f6645b031a5937c8386839debab0e2e48837251687ba1afb6369677f8546  e.tsv
```

Para atualizar: troque os cinco arquivos pelos de um commit novo, sem editar, e atualize este arquivo e o teste de contagem (`test/dominio/aberturas_test.dart`).
