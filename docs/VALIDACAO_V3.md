# Validação da V3 · 20/12/2026

O desenvolvimento parte da [V2 no GitHub](https://github.com/kiltonfernandes/Tibares-e-Tormentas/commit/22c276c9e1d64b5e6ca29fa3fe31ac4f926b6c92). Cada versão acrescenta seus testes aos que já existiam. A tabela mostra as suítes da raiz de [tests](../tests) executadas no Godot 4.8 em cada revisão. O [roteiro de 150 itens](BACKLOG_V3.md) aponta para os módulos e as regras de cada grupo. Os testes exercitam vários itens em conjunto.

| Versão | Suítes | O que entrou na verificação |
| --- | ---: | --- |
| 3.0.1 | 2 | Fichas, requisitos, história, campanha e batalhas da V2. Mil sementes de contratos, diário, sequência e pagamento único. |
| 3.0.2 | 3 | Conectividade de 300 mapas, dezesseis destinos, percurso de sessenta salas e encontros. |
| 3.0.3 | 4 | Quarenta variações de fachada, preços, compra, revenda, estoque diário, descanso, templo e guilda. |
| 3.0.4 | 5 | Catálogo de 37 itens, transferência, comparação, equipamento, uso, coleta e fabricação. |
| 3.0.5 | 6 | Linhagens, escolas, treinamento, invocação, terreno, combinações e fases de chefes. |
| 3.0.6 | 8 | Bestiário, materiais, caçadas, contratação, reserva, experiência e cuidados com a equipe. |
| 3.0.7 | 11 | Expedições, cem eventos, sessões de um, dois e quatro episódios, desvios da campanha e ciclo de contrato com derrota, nova tentativa e vitória. |
| 3.0.8 | 12 | Migração V2 para V3 em arquivos temporários, leitura após duas gravações, preservação da origem, módulos e arte incorporados. |

## Repetir a verificação

Em uma cópia limpa, importe os recursos primeiro. Na raiz do projeto, em um terminal Bash com Godot 4.8, execute os comandos abaixo.

```sh
set -e
godot --headless --editor --import --quit
for suite in tests/*.gd; do
    godot --headless --script "$suite"
done
```

Para executar o [teste de controle](../tests/input/gamepad.gd) use uma sessão gráfica. Ele depende dos elementos desenhados em cada quadro. O teste percorre os comandos disponíveis por meio do direcional, envia eventos de botões e confere alvos, confirmações, ações de combate, atalhos e pausa.

```sh
godot --audio-driver Dummy --script tests/input/gamepad.gd
```

Em Linux com janela virtual de 1280 × 720 e renderização por software, o roteiro completou duas lutas da One-shot, as duas da campanha e uma da cidade. O jogo recebeu eventos simulados, com o tempo da IA acelerado pelo modo de teste. A verificação visual também cobriu a praça, o mapa, a taverna, a bolsa, o mural, os pedidos paralelos, as durações e o painel de combate.

## Distribuição

O [script de compilação](../scripts/build_windows.sh) repete as doze suítes, interrompe em caso de erro do Godot, exporta e repete o teste geral com os dados incorporados ao EXE. Ele confere as entradas do ZIP, as licenças e as somas SHA-256. O [fluxo de publicação](../.github/workflows/windows-build.yml) exige que uma máquina Windows x64 confira a soma do EXE, copie apenas o executável para uma pasta nova, inicie o jogo sem janela e encerre normalmente após 30 quadros. O GitHub publica o mesmo pacote dessa verificação.

## Limites e testes manuais

- A suíte de exploração simula resultados em parte das salas. Os testes de contrato e controle jogam combates com a IA do jogo. A verificação de vínculo entre a galeria e o bônus da campanha simula o contador de conclusão.
- Faltam medir desempenho, retomada após suspensão, conforto dos textos e controles no ROG Ally físico. No aparelho, teste o modo Gamepad e View, alterne entre 720p e 1080p, pause durante a escolha de alvo e reabra o jogo após salvar um contrato.
- As estimativas de tempo e o equilíbrio da economia precisam de sessões com jogadores. A cobertura automatizada é uma amostra das combinações de fichas, itens e histórias.
- Os diretórios da edição de Mega Drive ficam fora das alterações e da exportação para Windows. O projeto continua sendo uma criação independente de fã, com as condições descritas no README.
