# TEC-03 · Diagnóstico (mockup aprovado pelo Daniel em 22/12/2026)

- Use as cores do tema, não hexadecimais fixos. Valores de referência (claro / escuro): fundo #FEF7FF / #141218; texto onSurface #1D1B20 / #E6E0E9; secundário onSurfaceVariant #49454F / #CAC4D0; primary #6750A4 / #D0BCFF; cartão de erro errorContainer #F9DEDC / #8C1D18 com onErrorContainer #410E0B / #F9DEDC.
- Configurações: títulos "Ajuda" e "Sobre" no mesmo estilo do "Sobre" de hoje. Item com ícone `Icons.troubleshoot`, título "Diagnóstico", subtítulo e `Icons.chevron_right`.
- Diagnóstico: título "Diagnóstico"; seção "Último erro de cada área"; área sem erro = `Icons.check_circle_outline` em primary, nome da área e "Nenhum erro registrado".
- Área com erro = cartão errorContainer, margem 12 dp dos lados, cantos 14 dp, 12 dp por dentro: `Icons.error`, nome da área (16 sp) e "22/12/2026 às 14:05" (14 sp) ao lado do ícone; embaixo, "Ao gravar um repertório" (14 sp) e a mensagem técnica (13 sp), que quebra linha e não é cortada.
- Seção "Este app": "Versão" / "1.0.0 (build 1)" (`Icons.info_outline`) e "Banco de dados" / "Versão 2" (`Icons.storage`).
- No fim da lista, dois OutlinedButton de 40 dp lado a lado, à esquerda: "Copiar tudo" (`Icons.content_copy`) e "Limpar" (`Icons.delete_outline`). Com a letra grande do sistema, quebram para a linha de baixo (Wrap). A tela inteira rola.
- Meus treinos com banco de versão maior, no centro: `Icons.system_update` de 44 dp em primary; "Atualize o iCheckmate" (20 sp); "Seus repertórios foram salvos por uma versão mais nova do app. Eles continuam guardados: instale a versão mais nova para abrir." (15 sp, onSurfaceVariant). Barra de cima só com o título; barra de baixo igual.

Quadros no emulador: A = 10-configuracoes (item novo), B = 22-diagnostico-sem-erros, C = 23-diagnostico-com-erro-escuro, D = 24-banco-mais-novo.
