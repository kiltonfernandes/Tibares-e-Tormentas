<p align="center">
  <img src="assets/branding/logo.png" width="410" alt="Tibares &amp; Tormentas, Contos de Malpetrim">
</p>

# Tibares & Tormentas · Contos de Malpetrim

**V3.0.8 · 20/12/2026 · Windows x64 · Godot 4.8 · Português do Brasil**

**[Baixar o EXE portátil](https://github.com/kiltonfernandes/Tibares-e-Tormentas/releases/latest/download/Tibares-e-Tormentas-Windows-x64.exe)** · [ZIP com jogo, guia, artes e música](https://github.com/kiltonfernandes/Tibares-e-Tormentas/releases/latest/download/Tibares-e-Tormentas-Windows-x64.zip) · [Todas as versões](https://github.com/kiltonfernandes/Tibares-e-Tormentas/releases) · [Changelog](#changelog)

[Guia para jogar](docs/GUIA_V3.md) · [150 tarefas da V3](docs/BACKLOG_V3.md) · [Testes por versão](docs/VALIDACAO_V3.md) · [Compilação](docs/BUILD_WINDOWS.md)

A gorjeta da Benta calçou um par de botinas e saiu pela janela. Se a turma quiser jantar de graça, vai ter que correr atrás do dinheiro. Em Malpetrim, dá para fazer carreira até depois de pagar a conta.

![Malpetrim, com os serviços da cidade e a companhia](.github/screenshots/city.png)

## Primeira partida

1. Abra o EXE no Windows de 64 bits. No ROG Ally, selecione o modo Gamepad e pressione View para tela cheia. O ZIP inclui o mesmo EXE, o guia, as artes, as músicas e as licenças.
2. Para aprender o combate, escolha **O Troco que Fugiu**, depois **Montar o grupo** e **Começar sessão**. As quatro fichas iniciais já vêm equipadas.
3. Na feira, selecione **Mover** e escolha uma casa azul perto da primeira pilha de moedas. Use **Atacar** ou **Golpe pesado**. Quando você completa o movimento e a ação, o turno passa automaticamente.
4. Para manter uma equipe de uma sessão para a outra, abra **Malpetrim → Mural de contratos**. Experimente um pedido de investigação. Aceite, viaje até o destino, volte ao contrato, consiga uma pista e entregue o trabalho.

O executável é portátil e ainda não tem assinatura digital. A verificação de controle usa entradas simuladas. Falta testar o desempenho e os comandos no ROG Ally físico. Os downloads do topo acompanham a versão mais recente publicada pelo [GitHub Actions](https://github.com/kiltonfernandes/Tibares-e-Tormentas/actions/workflows/windows-build.yml).

## Escolha sua mesa

| Modo | O que esperar |
| --- | --- |
| **Malpetrim** | Uma companhia persistente com quatro integrantes ativos, reserva na taverna, contratos, oficinas, comércio, caçadas e expedições. |
| **O Troco que Fugiu** | Campanha de cinco atos para iniciantes, com duas batalhas, dois desafios, pedidos paralelos e uma incursão opcional. Reserve cerca de 20 minutos para a história principal. |
| **One-shot** | Escolha um, dois ou quatro episódios, com estimativas de 15, 30 e 60 minutos. Escolha o caminho entre episódios, reencontre o contratante ou repita uma história pela semente. |

Os três modos têm formações próprias e usam a mesma carteira de tibares. A V3 lê o progresso da V2 na primeira abertura, mantém o arquivo antigo e grava os próximos passos em `malpetrim-v3.json`. O botão **Continuar campanha** recupera a etapa mais recente. Uma luta interrompida na cidade ou campanha volta ao primeiro turno. A sequência de uma One-shot termina se você sair da mesa.

## Da praça às galerias

| Viagens e investigação | Masmorras |
| --- | --- |
| ![Mapa dos primeiros destinos de Malpetrim](.github/screenshots/chart.png) | ![Salas e corredores de uma galeria](.github/screenshots/cave.png) |

A viagem consome meio dia. Procure pistas nos 16 destinos e siga os corredores de galerias com até três andares. Uma passagem atrás do coral pode encurtar o caminho até o guardião. Ao voltar, use o que encontrou para fabricar peças ou vender materiais. A cidade tem oito estabelecimentos, cada um com quatro reformas. O bestiário guarda as fraquezas aprendidas em combate.

![Combate no Mercado do Sino com a nova bolsa](.github/screenshots/fight.png)

Na grade isométrica de 8 × 8, a posição determina alcance, cobertura, linha de visão e flanqueamento. O fogo consome o veneno para causar dano extra. A geada pode preparar um golpe pesado. Abra **Bolsa** para consumir um item ou **Diário de combate** para rever as jogadas.

## Personagens

![Montagem de grupo com os quatro protagonistas](.github/screenshots/setup.png)

Cada personagem tem seis atributos, equipamento, talento e dois poderes. O catálogo adapta material aberto da edição 3.5 em **196 perfis raciais e 124 perfis de classe**, incluindo sub-raças, idades, variantes e especializações. Algumas opções compartilham ilustrações e efeitos de combate. As classes de prestígio, opções épicas e criaturas avançadas têm requisitos. No One-shot, é possível ajustar o nível de 1 a 30 antes de montar as fichas.

Consulte [as fichas e regras adaptadas](docs/REGRAS.md) e [o guia da campanha](docs/CAMPANHAS.md). O grimório integral e a reprodução completa das regras de mesa ficam fora desta edição.

## Controles

| Ação | Controle | Teclado e mouse |
| --- | --- | --- |
| Escolher opção ou casa | Direcional ou analógico esquerdo | Setas, Tab ou ponteiro |
| Confirmar | A | Enter ou clique esquerdo |
| Cancelar ou voltar | B | Esc ou clique direito |
| Alternar alvos e páginas | LB e RB | Page Up e Page Down ou roda do mouse |
| Pausar | Start | P ou Esc após cancelar a seleção |
| Tela cheia | View | F11 |
| Buscar raça ou classe | Filtros e páginas | Digite o nome na lista e use Backspace para apagar |

Os volumes de música e efeitos podem ser ajustados separadamente em **Opções**. A mesma tela permite reduzir o movimento das ilustrações.

## Para quem desenvolve

- [Projeto Godot completo](https://github.com/kiltonfernandes/Tibares-e-Tormentas/archive/refs/heads/main.zip). Importe `project.godot` no Godot 4.8 e pressione F5. A área de referência é 1280 × 720 em 16∶9.
- [Compilação e distribuição](docs/BUILD_WINDOWS.md). Execute `bash scripts/build_windows.sh` com o Godot e o modelo de exportação Windows x64 instalados. O pacote fica em `dist/windows/`.
- [Validação da V3](docs/VALIDACAO_V3.md). A compilação percorre os testes da raiz de `tests/`. O teste gráfico de controle roda separadamente.
- [Teste automatizado](tests/smoke.gd). O roteiro verifica requisitos das fichas, 400 sementes, os desafios, uma One-shot, as duas lutas da campanha, derrota, nova tentativa, salvamento e epílogo. Ele roda no projeto e nos recursos do EXE.
- [Mesa e campanha](scripts/session.gd) · [Gerador de histórias](scripts/story_generator.gd) · [Combate](scripts/combat.gd) · [Tabuleiro](scripts/board.gd) · [Fichas](scripts/roster.gd) · [Áudio](scripts/music.gd).

## Mega Drive e RetroArch

A [ROM de Mega Drive](builds/Tibares-e-Tormentas-MegaDrive.bin?raw=true) de 64 KiB foi preservada com seu [código em C](megadrive/). Essa edição histórica tem quatro personagens fixos e tabuleiro 6 × 6. Abra a ROM em um núcleo de Mega Drive. Start inicia ou encerra o turno, A investiga ou move, B negocia ou ataca, C usa o poder e o direcional seleciona a casa. A campanha e as mudanças das edições V2 e V3 pertencem à edição Godot para Windows.

## Identidade visual

<p align="center">
  <img src="assets/branding/capa.png" width="300" alt="Capa vertical do jogo">
</p>

| Peça | Arquivo | Uso |
|---|---|---|
| Capa vertical | [capa.png](assets/branding/capa.png?raw=true) | Apresentação e biblioteca de jogos (1024 × 1536). |
| Arte horizontal | [hero-landscape.png](assets/branding/hero-landscape.png?raw=true) | Fundo do menu e destaque no README (1672 × 941). |
| Logo transparente | [logo.png](assets/branding/logo.png?raw=true) | Título, materiais de divulgação e menu (1774 × 887, RGBA). |
| Ícone do aplicativo | [tibar.png](assets/world/tibar.png?raw=true) | Moeda dourada com o dado de vinte faces |

As ilustrações, os retratos e o tabuleiro seguem o [guia visual](docs/IDENTIDADE_VISUAL.md).

![Arte de apresentação](assets/branding/hero-landscape.png)

## Créditos e licenças

Projeto independente de fã de Kilton Fernandes. O [código original](LICENSE) está sob licença MIT. O conteúdo de regras identificado em [ogl.txt](data/ogl.txt) segue a Open Game License 1.0a. Fontes, motor e componentes externos possuem licenças próprias. Consulte também **Créditos** no jogo. As ilustrações foram geradas com assistência de IA para o projeto. A trilha sonora e os efeitos foram sintetizados para esta edição.

Tormenta, Malpetrim e Holy Avenger pertencem aos seus respectivos titulares. O projeto não possui afiliação oficial. Antes de distribuir comercialmente, é preciso verificar as permissões para o cenário e as marcas. A [licença da Jambô](https://jamboeditora.com.br/licenca-aberta/) tem condições próprias.

## Changelog

### 3.0.8 (20/12/2026) · Interface, compatibilidade e distribuição

- Painel de Malpetrim com atalhos ilustrados, retratos, estado do grupo e ajuda contextual. Ajustes de foco, controle e avisos.
- Leitura das gravações da V2, arquivo separado para a V3 e teste de migração em disco. O adiantamento da guilda de 55 tibares ocorre uma vez.
- Exportação com todos os testes de projeto, verificação do pacote incorporado, guia no ZIP, hashes SHA-256 e inicialização do EXE no Windows antes da publicação.

### 3.0.7 (20/12/2026) · Expedições e histórias

- Oito roteiros de expedição, cem eventos com escolhas, torneio, invasão e desafio diário offline.
- Seis pedidos paralelos para a campanha, galeria opcional e importação de novos pedidos em JSON. One-shots de um, dois ou quatro episódios com caminhos e contratante em comum.

### 3.0.6 (20/12/2026) · Bestiário e taverna

- Vinte criaturas em cinco famílias, variantes raras e veteranas, registros progressivos, espólios e contratos de caça.
- Oito recrutas, trocas entre reserva e formação ativa, conversas, tratamento e descanso.

### 3.0.5 (20/12/2026) · Treinamento e combate

- Progressão individual, atributos, passivas, doze técnicas adicionais, domínio de classe e traços de linhagem.
- Efeitos elementais no terreno, resistências, combinações, invocação, táticas dos adversários e fúria dos chefes.

### 3.0.4 (20/12/2026) · Inventário e ofícios

- Baú compartilhado, bolsas, comparação, seis raridades, 37 itens e quatro espaços de equipamento por integrante da companhia.
- Coleta, pesca, mineração, caça, 29 receitas e quatro oficinas. Consumíveis disponíveis em combate.

### 3.0.3 (20/12/2026) · Comércio e reformas

- Oito estabelecimentos com cinco níveis, 32 reformas, estoque diário, venda, descontos por reputação e serviços de recuperação.

### 3.0.2 (20/12/2026) · Exploração

- Mapa com 16 destinos, viagens de dia e de noite, encontros, investigação e segredos.
- Galerias por semente, salas interligadas, tesouros, armadilhas, enigmas, atalhos e guardiões.

### 3.0.1 (20/12/2026) · Mestre e contratos

- Mural, diário, cadeia principal e cinco tipos de trabalho. Pistas, risco extra e bilhete lacrado.
- Gerador ampliado com 40 tramas, 50 contratantes, 25 motivações, 40 complicações, 30 reviravoltas e 40 desfechos.

### 2.0.0 (20/12/2026)

- Campanha **O Troco que Fugiu** com diálogos, mapa de Malpetrim, testes de atributo, duas batalhas, progressão e epílogo.
- Desafios opcionais **Rastro de cobre** e **O segredo do cais**, com dicas e recompensa.
- Novo menu, fichas, retratos, peças animadas, cenários, tabuleiro, indicadores de turno, prévia de ataque e telas de resultado.
- Fichas ampliadas com 196 perfis de raça, 124 de classe, nove conjuntos de equipamento, dez opções de talento, multiclasse, busca e filtros.
- Cobertura, flanco, armadilhas, ataque de oportunidade, efeitos de estado, caixas destrutíveis e investida anunciada do chefe.
- Salvamento local por etapa, formação independente para One-shot, opções de áudio, redução de movimento, oito músicas e 26 efeitos.
- EXE portátil com ícone próprio e ZIP com artes, músicas e licenças. Validação automatizada no Windows antes da publicação.
- Edição Mega Drive preservada.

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
