<p align="center">
  <img src="assets/branding/logo.png" width="500" alt="Tibares &amp; Tormentas: Contos de Malpetrim">
</p>

![Arte horizontal de Tibares & Tormentas](assets/branding/hero-landscape.png)

# Tibares & Tormentas: Contos de Malpetrim

**V1 · 1.0.0-alpha.4 · 20/12/2026 · Godot 4 · Landscape 1280×720**

RPG tático por turnos, com uma mesa de RPG, mestre procedural, personagens com raças e classes e combates em grade isométrica. Projeto de fã experimental, em português do Brasil.

## Jogar agora · Windows (ROG Ally / PC)

**[Baixar EXE portátil (Windows x64)](https://github.com/kiltonfernandes/Tibares-e-Tormentas/releases/latest/download/Tibares-e-Tormentas-Windows-x64.exe)** · **[Baixar ZIP com jogo e artes](https://github.com/kiltonfernandes/Tibares-e-Tormentas/releases/latest/download/Tibares-e-Tormentas-Windows-x64.zip)** · [Releases](https://github.com/kiltonfernandes/Tibares-e-Tormentas/releases)

Os links de download acima apontam para a release mais recente publicada pelo workflow. Na primeira publicação, aguarde a conclusão do [build Windows](https://github.com/kiltonfernandes/Tibares-e-Tormentas/actions/workflows/windows-build.yml). O EXE é independente do editor Godot e contém os recursos do jogo.

1. Baixe o EXE ou extraia o ZIP.
2. Abra o executável diretamente no Windows 64 bits.
3. Use o D-pad/setas, A/Enter, B/Esc ou mouse. F11 ou botão View/Back alterna tela cheia.
4. Para organizar no Winhanced, adicione o executável à biblioteca e use as imagens da pasta `artes/` do ZIP.

Este executável experimental ainda não foi assinado digitalmente nem testado fisicamente em um ROG Ally. O pacote é verificado com o runtime Godot em modo headless antes da publicação.

## Outras formas de jogar

| Edição | Acesso | Estado |
|---|---|---|
| **Godot 4 (código-fonte)** | [Baixar projeto completo ZIP](https://github.com/kiltonfernandes/Tibares-e-Tormentas/archive/refs/heads/main.zip) | Alpha 4, para desenvolvimento no editor Godot 4.8. |
| **Mega Drive / Genesis (edição preservada)** | [Baixar ROM .bin](builds/Tibares-e-Tormentas-MegaDrive.bin?raw=true) | ROM nativa 68000, 64 KiB; preservada sem alterações. |

A versão Godot está em desenvolvimento ativo. A edição Mega Drive permanece disponível como registro da primeira versão. A exportação portátil Windows x64 é o alvo principal; Android e navegador permanecem no backlog.

### Mega Drive

Abra o arquivo `Tibares-e-Tormentas-MegaDrive.bin` em um emulador que aceite ROMs de Genesis/Mega Drive.

- Start: iniciar, encerrar o turno e iniciar outra sessão.
- A: investigar na narrativa; mover durante o combate.
- B: negociar na narrativa; atacar durante o combate.
- C: poder especial, custa 2 PM.
- Direcional: selecionar célula.
- Os quatro membros do grupo são fixos nesta edição compacta. O terreno é uma grade isométrica 6×6, com bloqueios, iniciativa, PV, PM e alcance.

A ROM é uma implementação em C para o Motorola 68000, com inicialização do VDP, paletas, tiles originais e controle de três botões. A compatibilidade com console físico e emuladores completos permanece pendente de teste. O build não inclui firmware ou materiais de jogos comerciais.

### Godot 4 (desenvolvimento)

1. Instale o [Godot 4](https://godotengine.org/download/) (versão 4.8 usada nos testes).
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

## Identidade visual

<p align="center">
  <img src="assets/branding/capa.png" width="300" alt="Capa vertical do jogo">
</p>

| Peça | Arquivo | Uso |
|---|---|---|
| Capa vertical | [capa.png](assets/branding/capa.png?raw=true) | Apresentação e biblioteca de jogos (1024 × 1536). |
| Arte horizontal | [hero-landscape.png](assets/branding/hero-landscape.png?raw=true) | Fundo do menu e destaque no README (1672 × 941). |
| Logo transparente | [logo.png](assets/branding/logo.png?raw=true) | Título, materiais de divulgação e menu (1774 × 887, RGBA). |

As três peças são ilustrações promocionais originais geradas para o projeto; as miniaturas e mapas do combate ainda usam a arte simplificada do protótipo. Veja o [guia visual](docs/IDENTIDADE_VISUAL.md).

## Estrutura

```
assets/branding/        identidade visual (PNG)
export_presets.cfg      exportação portátil Windows x64
scripts/build_windows.sh  teste, exportação, ZIP e hashes
.github/workflows/      publicação automatizada em Releases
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

A regra de build e distribuição está em [Build Windows](docs/BUILD_WINDOWS.md). O workflow verifica os testes, gera o EXE e o ZIP e publica a release mais recente após sucesso.

Godot:

```sh
godot --headless --path . --editor --import --quit
godot --headless --path . --script tests/smoke.gd
```

Mega Drive: [instruções de build e validação](megadrive/README.md). O teste de CPU usa Unicorn com modelo Motorola 68000 e um harness simplificado de VDP e controle; não substitui testes em hardware.

### Resultado verificado em 20/12/2026

- Godot 4.8: importação das três imagens, inicialização em modo headless e teste automatizado do ciclo de sessão passaram na alpha.3. 400 sementes amostradas produziram 324 combinações distintas.
- Mega Drive: compilação C para objeto M68k e montagem da ROM de 64 KiB concluídas. O harness verificou reset, título, controle, escolha, combate, movimento, ataques, gasto de PM, resolução e repetição.
- Alpha.4: exportação Windows x64 concluída, com os dados incorporados no EXE. Teste automatizado executado também a partir do pacote exportado. A execução do binário no Windows/ROG Ally, a inspeção visual em janela e o teste em console Mega Drive permanecem pendentes.

## Direitos

O código original deste projeto é disponibilizado sob MIT. Regras numéricas, missões, miniaturas e arte desta demonstração foram escritas para o jogo. Tormenta, Malpetrim e Holy Avenger são referências de terceiros, não estão abrangidas pela licença MIT do código e não há afiliação ou autorização oficial implícita. Nenhuma página, personagem, diálogo ou arte oficial da HQ foi reproduzida. Para publicação comercial ou uso adicional dos elementos do cenário, consultar os titulares e as condições de licença. A [licença aberta da Jambô](https://jamboeditora.com.br/licenca-aberta/) tem escopo e condições próprios; o conteúdo integral de D&D 3.5 também não é integralmente aberto.

## Changelog

### 1.0.0-alpha.4 (20/12/2026)
- Distribuição Windows x64 portátil em EXE único, com engine e dados incorporados.
- ZIP de distribuição com capa, hero art, logo, instruções e licenças.
- Alternância de tela cheia via F11 ou botão View/Back do controle.
- Preset de exportação Godot 4.8, script de build reprodutível e workflow de publicação automática em Releases.
- Links de download da versão mais recente no README e documentação do padrão de distribuição.
- Teste automatizado do código-fonte e do pacote incorporado; execução em Windows/ROG Ally ainda pendente.
- Edição Mega Drive preservada.

### 1.0.0-alpha.3 (20/12/2026)
- Criação da capa vertical, arte horizontal e logo PNG com canal alfa.
- Nova tela inicial Godot com arte de fundo, logo e ações na lateral esquerda, preservando controles e modo One-shot.
- README atualizado com identidade visual, downloads, versão ativa e histórico.
- Guia de identidade visual para manter consistência nas próximas artes.
- Importação das três texturas e teste de regressão do ciclo de sessão aprovados no Godot 4.8; apresentação visual em janela continua pendente.
- ROM e código Mega Drive preservados.

### 1.0.0-alpha.2 (20/12/2026)
- Janela inicial horizontal de 1280 × 720, com canvas lógico de 960 × 540 e proporção 16:9 preservada.
- Ação selecionada destacada e previsão de chance de acerto básico no combate.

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

1. Validar a build portátil em Windows/ROG Ally, polir a interface horizontal e preparar exportações Android e navegador.
2. Mais efeitos de combate: zonas de ameaça, ataques de oportunidade, cobertura e condições.
3. Grimório ampliável, equipamento, talentos, ficha com progressão, salvamento e carregamento.
4. Mais encontros urbanos com resolução sem combate e múltiplos atos.
5. Visual original mais elaborado, animações, sons e música originais.
6. Expansões roteirizadas no modo campanha.
