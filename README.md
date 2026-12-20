# Tibares & Tormentas — Contos de Malpetrim

**V1 · 1.0.0-alpha.1 · 20/12/2026**

RPG tático por turnos, com uma mesa de RPG, mestre procedural, personagens com raças e classes e combates em grade isométrica. Projeto de fã experimental, em português do Brasil.

## Jogar

| Edição | Acesso | Estado |
|---|---|---|
| **Mega Drive / Genesis** | [Baixar ROM .bin](builds/Tibares-e-Tormentas-MegaDrive.bin?raw=true) | ROM nativa 68000, 64 KiB; testada por harness de CPU e E/S. |
| **Godot 4** | [Baixar projeto completo](https://github.com/kiltonfernandes/Tibares-e-Tormentas/archive/refs/heads/main.zip) | Projeto executável pelo editor, verificado no Godot 4.8. |

### Mega Drive

Abra o arquivo `Tibares-e-Tormentas-MegaDrive.bin` em um emulador que aceite ROMs de Genesis/Mega Drive.

- Start: iniciar, encerrar o turno e iniciar outra sessão.
- A: investigar na narrativa; mover durante o combate.
- B: negociar na narrativa; atacar durante o combate.
- C: poder especial, custa 2 PM.
- Direcional: selecionar célula.
- Os quatro membros do grupo são fixos nesta edição compacta. O terreno é uma grade isométrica 6×6, com bloqueios, iniciativa, PV, PM e alcance.

A ROM é uma implementação em C para o Motorola 68000, com inicialização do VDP, paletas, tiles originais e controle de três botões. A compatibilidade com console físico e emuladores completos permanece pendente de teste. O build não inclui firmware ou materiais de jogos comerciais.

### Godot 4

1. Instale o Godot 4.8 (versão usada nos testes).
2. Descompacte o projeto e importe `project.godot`.
3. Pressione F5.
4. Selecione One-shot, monte os quatro aventureiros, escolha o teste narrativo e inicie o combate.
5. Escolha Mover, Atacar ou uma habilidade, depois clique na célula. Encerre o turno pelo botão.
6. Com teclado/controle: setas ou D-pad selecionam botões/células, Enter ou A confirma, Esc ou B retorna ao menu de ações.
7. Na tela final, inicie outra sessão ou repita a mesma semente.

## Escopo da V1

- **A mesa**: quatro aventureiros com seis atributos, classe, raça, PV, CA, PM e movimento. Atributos pertencem exclusivamente aos personagens.
- **Mestre procedural**: seis famílias de missões, seis contratantes, seis locais e quatro complicações independentes. São 864 combinações-base possíveis, antes de rolagem, recompensa, terreno e iniciativa. Cada missão conserva objetivo e desfecho coerentes. A semente é exibida na versão Godot.
- **Localidade única**: Malpetrim, com bairros e pontos ficcionais originais para o protótipo. A narrativa combina vida de estalagem, incidentes urbanos, fantasia heroica e humor.
- **Decisão**: investigar ou negociar, com teste d20 e modificador de atributo. Sucesso reduz o número de adversários.
- **Raças (Godot)**: humano, anão, elfo e goblin.
- **Classes (Godot e Mega Drive)**: guerreiro, ladino, mago e clérigo.
- **Poderes (Godot)**: golpe pesado, estocada, golpe furtivo, arremessar adaga, dardo arcano, explosão ígnea, curar ferimentos e luz sagrada. Valores próprios para o protótipo.
- **Batalha (Godot)**: grid isométrico 8×8, alturas, obstáculos, pathfinding em largura, alcance Manhattan, linha de visão, iniciativa d20, CA, críticos, flanqueamento, área de efeito, cura, IA dos inimigos, vitória e derrota.
- **Progressão**: recompensas em XP e tibares acumuladas durante a execução; sem evolução de níveis ou salvamento persistente nesta entrega.
- **Campanha**: entrada futura reservada. Nenhuma campanha roteirizada está incluída nesta V1; veja [plano de expansão](docs/CAMPANHAS.md).

## Estrutura

```
project.godot           projeto Godot
scenes/                 cena principal
scripts/main.gd          mesa, fichas, interface e combate
scripts/story_generator.gd  gerador isolado por semente
data/encounters.json     missões, complicações, locais
data/characters.json     raças, classes e habilidades
tests/smoke.gd           teste do ciclo de jogo
megadrive/              código C do cartucho, fonte gráfica, linker e teste
builds/                 ROM nativa e tabela de símbolos
docs/                   projeto, referências e plano de expansão
```

## Testes e compilação

Godot:

```sh
godot --headless --path . --script tests/smoke.gd
```

Mega Drive: [instruções de build e validação](megadrive/README.md). O teste de CPU usa Unicorn com modelo Motorola 68000 e um harness simplificado de VDP e controle; não substitui testes em hardware.

### Resultado verificado em 20/12/2026

- Godot 4.8: importação/carregamento e teste automatizado do ciclo de sessão passaram. 400 sementes amostradas produziram 324 combinações distintas.
- Mega Drive: compilação C para objeto M68k e montagem da ROM de 64 KiB concluídas. O harness verificou reset, título, controle, escolha, combate, movimento, ataques, gasto de PM, resolução e repetição.
- Não foi possível realizar inspeção visual com janela Godot nesta máquina, exportar Windows/HTML5 ou testar o cartucho em emulador completo ou console físico.

## Direitos

O código original deste projeto é disponibilizado sob MIT. Regras numéricas, missões, miniaturas e arte desta demonstração foram escritas para o jogo. Tormenta, Malpetrim e Holy Avenger são referências de terceiros, não estão abrangidas pela licença MIT do código e não há afiliação ou autorização oficial implícita. Nenhuma página, personagem, diálogo ou arte oficial da HQ foi reproduzida. Para publicação comercial ou uso adicional dos elementos do cenário, consultar os titulares e as condições de licença. A [licença aberta da Jambô](https://jamboeditora.com.br/licenca-aberta/) tem escopo e condições próprios; o conteúdo integral de D&D 3.5 também não é integralmente aberto.

## Changelog

### 1.0.0-alpha.1 (20/12/2026)
- Entrega do primeiro projeto funcional Godot: reparados erros de compilação do protótipo.
- Menu One-shot, montagem de quatro personagens, quatro raças, quatro classes, seis atributos e oito poderes configurados em JSON.
- Gerador por semente e fichas separadas da narrativa, famílias de missões coerentes, locais variados, escolha e teste com consequência.
- Campo isométrico com variedade de terreno, pathfinding, alcance, linha de visão, CA, iniciativa, recursos, flanqueamento e IA.
- Interface original com miniaturas pixeladas, fundo de cidade, HUD e suporte a D-pad, teclado e mouse.
- Edição nativa do Mega Drive em C, VDP e controle, sem engine moderna no cartucho. ROM de 64 KiB incluída.
- Testes automatizados das duas edições e documentação de build.
- Campanha reservada para expansões; salvamento, níveis, inventário, áudio e arte animada mais rica seguem no backlog.

### 0.1.0 (20/12/2026)
- Primeiro README, projeto conceitual de mesa, gerador One-shot e combate.
- Registro da escolha de Godot, Malpetrim e estética de 16 bits.

## Próximas entregas

1. Validação em emuladores e hardware Mega Drive, correções de compatibilidade, controle e áudio.
2. Mais efeitos de combate: zonas de ameaça, ataques de oportunidade, cobertura e condições.
3. Grimório ampliável, equipamento, talentos, ficha com progressão, salvamento e carregamento.
4. Mais encontros urbanos com resolução sem combate e múltiplos atos.
5. Visual original mais elaborado, animações, sons e música originais.
6. Expansões roteirizadas no modo campanha.
