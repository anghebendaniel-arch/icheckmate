# C02b2 + R09e: análise completa das partidas

## C02b2
### O que foi feito
- O Stockfish vê até 300 partidas, em qualquer tela do app; 8 medidas, frases, dois cartões e um detalhe por medida.
- Nível só em abertura e erros graves; relógio da tabela corrigido no asset.
- Fim das listas acima da barra do Android no resumo, nas aberturas, no Diagnóstico e no estudo. Meus treinos e Tabuleiro livre não tinham o defeito: não mudaram.
- Atualizar sobe a lista; capturas 128 e 152.

### Decisões
- Análise fora da pilha das telas, uma partida por vez; volta após 1 s sem pedido de tela.
- `desligar()` acaba só com os pedidos de tela; `desligarSemUso()` fecha o processo no fim.
- Fora do normal com a diferença arredondada igual à margem: "A diferença é um pouco maior que ela."
- Com partidas novas por ver, a tela segue com as frases.

## R09e
- Em "Agora, outra linha." e "Mais adiante, nesta linha.", o nome é o da posição no tabuleiro.

## Banco
Não muda (versão 4). Arquivo novo: `analise.json`, sem backup.

## Casos de teste
- CT-195 · celular · Análise completa, "Começar", deixar na tela · não apaga; anotar os minutos
- CT-196 · ambos · analisando, treinar e ligar o Stockfish no Tabuleiro livre · telas como antes; a análise segue sozinha
- CT-197 · ambos · "Parar", fechar o app, abrir, "Continuar" · segue de onde parou
- CT-198 · ambos · análise pronta · frases e cores batem com as faixas
- CT-199 · ambos · tocar em Abertura e em Converter vantagem · detalhes, com brancas e pretas
- CT-200 · ambos · "Apagar contas e partidas" e buscar de novo · começa do zero
- CT-201 · celular · fim do resumo, do Diagnóstico e do estudo; atualizar lá embaixo · nada atrás da barra; a lista sobe
- CT-202 (R09e) · ambos · Montar com ajuda até "Agora, outra linha." · nome da posição no tabuleiro
- No emulador: 142 a 152; mudam 128, 138 e as do resumo. `analise_de_verdade` compara 20 partidas com a ferramenta.

## O que os testes não cobrem
- O Stockfish nativo: na sessão, o cenário passou no Linux com o motor compilado; no Android, falta o Actions.
- Tempo das 300 partidas, tela acesa e barra do Android num aparelho.

## Política e loja
Nenhuma permissão nem saída nova. O app guarda as avaliações das partidas, fora do backup: política atualizada (28/12). Tabela: Lichess, CC0.

## Post-mortem
- Custou mais: dividir o Stockfish sem mudar o que as telas fazem.
- Evitaria: cenário novo sem ensaio no Linux; ele achou 2 erros (faixa sem repertório, botão fora da lista montada).
- Ajudou: provar no plano que "stop" e 2 threads não mudam os números.
