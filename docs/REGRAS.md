# Fichas e combate em Tibares & Tormentas 3

Consulte o [guia de Malpetrim](GUIA_V3.md) para os sistemas de treino, itens e progressão da companhia. O [roteiro de verificação](BACKLOG_V3.md) descreve as regras de linhagem, domínio, elementos e efeitos de terreno nos itens 081 a 100.

## Primeira mesa

A campanha começa no nível 1. Experimente manter o guerreiro perto das moedas, fazer o ladino atacar pelo lado oposto e deixar o mago e o clérigo algumas casas atrás. No intervalo após a feira, o grupo chega ao nível 2, recupera PV e PM e pode trocar de equipamento, escolher talentos e experimentar uma segunda classe.

No modo One-shot, escolha qualquer nível de 1 a 30 antes de montar a equipe. O nível 21 permite experimentar as classes épicas. Os inimigos acompanham o grupo. Para testar o Arqueiro arcano, por exemplo, escolha um elfo, meio-elfo ou drow e confira o nível mínimo na lista. A prévia mostra o resultado de uma escolha mesmo quando há um requisito pendente.

## Abrangência do catálogo

O catálogo adapta as regras abertas da edição revisada 3.5 para partidas curtas em um tabuleiro de 8 × 8. Cada linha selecionável conta como um perfil. A mesma espécie pode aparecer em diferentes idades e uma classe pode aparecer em várias especializações.

| Grupo de raças | Perfis | Conteúdo |
| --- | ---: | --- |
| Básicas | 7 | Humano, anão, elfo, gnomo, halfling, meio-elfo e meio-orc |
| Psiônicas | 10 | Seis raças do capítulo psiônico e quatro criaturas psiônicas |
| Sub-raças | 15 | Linhagens e formas alternativas, incluindo drow e duergar |
| Monstruosas | 104 | Goblin, centauro, criaturas com ajuste de nível e 35 perfis de dragões por cor e idade |
| Variantes | 60 | 36 ambientais, dez elementais e 14 perfis de modelos, incluindo cinco licantropos |
| **Total** | **196** | |

| Grupo de classes | Perfis | Conteúdo |
| --- | ---: | --- |
| Básicas | 11 | Bárbaro, bardo, clérigo, druida, feiticeiro, guerreiro, ladino, mago, monge, paladino e patrulheiro |
| Psiônicas | 4 | Psion, guerreiro psíquico, lâmina mental e selvagem psiônico |
| NPC | 5 | Adepto, aristocrata, combatente, especialista e plebeu |
| Prestígio | 29 | 15 do conjunto básico, nove psiônicas e cinco das regras alternativas |
| Épicas | 9 | Classes de prestígio épicas |
| Variantes | 66 | Três genéricas, 11 modelos raciais, escolas, domínios, totens, estilos e outras especializações |
| **Total** | **124** | |

As 21.841 combinações de raça e classe principal válidas incluem todas as opções que atendem aos requisitos em algum nível até 30. Esses números incluem variantes que compartilham estilos de combate e recursos visuais.

O recorte inclui o núcleo do SRD, as classes psiônicas, de prestígio, épicas e de NPC, além de opções de criaturas e variantes abertas. Ficam fora as obras fechadas, catálogos de terceiros em geral, criaturas exclusivas de seguidores e combinações arbitrárias de modelos. A adaptação simplifica perícias, talentos, poderes raciais, pontos psiônicos, requisitos de prestígio e progressão. O grimório completo e a simulação integral das regras de mesa ficam fora desta versão.

## Como montar a ficha

Cada personagem recebe os atributos da classe principal e os ajustes da raça. Há quatro pontos de distribuição livre. A prévia inclui os efeitos de um dos nove conjuntos de equipamento e de uma das dez opções de talento, contando as escolhas iniciais.

| Atributo | Efeito em combate |
| --- | --- |
| Força | Acerto no alcance básico de uma casa e dano |
| Destreza | Acerto com alcance básico maior que uma casa, classe de armadura e iniciativa |
| Constituição | Pontos de vida |
| Inteligência, Sabedoria e Carisma | O maior dos três ajustes determina o bônus de PM |

A ficha já incorpora o treinamento básico da classe. O modificador adicional de cada atributo usa a soma dos ajustes de raça, talento e pontos distribuídos, dividida por dois e arredondada para baixo, com limite entre −3 e +4. Para preservar o equilíbrio, a CA e o dano recebem de −1 a +2, o acerto recebe de −2 a +2 e a Constituição vale dois PV por ponto de modificador. Os bônus diretos de equipamento, raça e talento também entram no cálculo. O movimento fica entre duas e oito casas.

O nível mínimo dos monstros considera os dados de vida raciais e o ajuste de nível. O requisito explícito da ficha prevalece em casos especiais, como o lich. Algumas classes exigem uma família racial específica.

A partir do nível 2, uma segunda classe diferente substitui o segundo poder da principal. Entra o primeiro poder da segunda classe, ou o seguinte se o primeiro repetir o tipo do poder mantido. PV, PM, acerto, dano e CA recebem um terço da diferença entre as classes, arredondado ao inteiro mais próximo. Por exemplo, um guerreiro com clérigo pode manter o Golpe pesado e ganhar cura.

## Progressão e ações

O jogo sugere um nível por 100 XP acumulados, a partir do primeiro nível e até o nível 30. A campanha tem progressão própria. Cada nível acima do primeiro acrescenta dois PV. A cada dois níveis cresce o dano máximo, a cada três sobem o ataque e os PM, a cada quatro sobe a CA e a cada cinco sobe a iniciativa. O primeiro grau do treino passivo chega no nível 3 e o próximo a cada quatro níveis. O efeito depende da classe principal.

Há dois poderes por ficha, além do ataque básico. A ficha indica o custo em PM e o alcance de cada poder. Os 14 tipos de efeito incluem golpe pesado, estocada, ataque furtivo, magia direta, área, cura, imobilização, veneno, escudo, fogo, gelo, empurrão, lentidão e drenagem. A posição, a cobertura e a altura influenciam os ataques sujeitos à rolagem. Para flanquear, posicione dois aliados em lados opostos de um alvo.

Uma resistência a fogo ou gelo reduz em três o dano daquele elemento. A resistência a gelo também impede a lentidão causada pelo gelo. Resistência a veneno impede o envenenamento. Um empurrão pode mover o alvo até duas casas e ativar uma armadilha.

## Fontes e manutenção

O catálogo está em [characters.json](../data/characters.json). O campo `source` identifica a origem de cada perfil. O cálculo de fichas e requisitos está em [roster.gd](../scripts/roster.gd). Os arquivos salvos guardam posições numéricas, portanto novas opções devem entrar ao fim das listas existentes.

- [Revised System Reference Document](https://olimot.github.io/srd-v3.5/), em especial [raças](https://olimot.github.io/srd-v3.5/basic-rules-and-legal/races.html) e [monstros como raças](https://olimot.github.io/srd-v3.5/monsters/monsters-as-races.html).
- [Variantes de raça](https://www.d20srd.org/indexes/variantRaces.htm), [variantes de classe](https://www.d20srd.org/indexes/variantClasses.htm), [variantes de campanha](https://www.d20srd.org/indexes/variantCampaigns.htm) e [povo-escorpião](https://www.d20srd.org/srd/monsters/scorpionfolk.htm).
- [Licença e atribuições](../data/ogl.txt). Os dados de regras em `data/characters.json` são Open Game Content sob a OGL 1.0a. O código original segue a [licença MIT](../LICENSE).
