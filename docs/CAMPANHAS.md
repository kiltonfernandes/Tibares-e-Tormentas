# Campanha 1 · O Troco que Fugiu

A campanha é uma história curta para a primeira mesa de quatro personagens. A duração de 20 minutos é uma estimativa para quem está aprendendo os controles. A leitura, a criação de personagens e a resolução dos desafios mudam esse tempo.

## Roteiro da partida

| Ato | Lugar | O que o jogador aprende |
| --- | --- | --- |
| A gorjeta | Taverna da Benta | Acompanhar o mestre, escolher uma abordagem e rolar o d20 com o melhor atributo disponível. |
| Correria na feira | Mercado do Sino | Completar ou pular o percurso de tábuas, mover um herói e atacar as três pilhas de moedas. |
| O barqueiro | Cais das Lanternas | Ajustar o grupo no nível 2 e decidir se vale a pena gastar os tibares recuperados. |
| O Cofre Faminto | Armazém da Alfândega | Resolver o segundo desafio opcional e reagir à investida do chefe. |
| Sobremesa | Taverna da Benta | Encerrar a sessão e receber o saldo da partida. |

O primeiro combate começa com o primeiro personagem. Para estrear, tente cercar uma pilha com o guerreiro e o ladino. Deixe espaço para o clérigo chegar perto de quem precisa de cura. No cais, as opções incluem entrar pela frente, pagar o barco, negociar e investigar o fecho. O barco permite começar em posição de flanco.

## Pontos de retorno

O jogo grava o progresso em `user://malpetrim-v3.json`. A continuação de uma luta recomeça o confronto. Um desafio interrompido volta ao mapa de onde ele parte. É possível abrir uma sessão One-shot e continuar a campanha depois. Uma nova campanha pede confirmação antes de substituir a anterior.

Os diálogos, escolhas e passagens de ato ficam em [session.gd](../scripts/session.gd), os desafios em [trials.gd](../scripts/trials.gd) e as regras das lutas em [combat.gd](../scripts/combat.gd). A sessão procedural continua usando um gerador independente, com uma semente por história.

## Pedidos paralelos e expansões

Entre a taverna e o armazém, o mapa oferece um pedido a cada parada. A escolha fica registrada por ato. Um sucesso rende seis tibares ao concluir a campanha e o benefício exibido na tela. A travessia gratuita só se aplica à rota de barco. O bônus de acerto na feira pode se somar ao resultado da investigação inicial.

Antes da batalha final, as Galerias da maré levam à companhia de Malpetrim. A incursão abre um andar se a cidade estiver sem galeria em curso. Se já houver uma, o progresso dessa galeria é preservado. Termine a exploração, volte à praça e retome a campanha para receber o bônus de quatro PV.

O formato 1 amplia os pedidos dos três atos intermediários. Para usá-lo, crie a pasta `expansoes` ao lado da gravação e salve um arquivo JSON em UTF-8 seguindo [campaign_routes.json](../data/campaign_routes.json). Reinicie o jogo. Os novos pedidos entram no sorteio dos atos ainda sem desvio definido.

- O documento tem `format` igual a 1, `campaign` igual a `troco` e uma lista `branches` com 1 a 60 entradas. O arquivo pode ter até 256 KiB.
- Cada entrada inclui `act` (1, 2 ou 3), `ability` (0 a 5, de Força a Carisma), `title`, `hook`, `safe`, `risk`, `success` e `effect`.
- Use `accuracy` ou `defense` na feira, `fare` no cais, `mana` ou `lock` no armazém. Os textos de contexto e sucesso aceitam 220 caracteres. Título e opções aceitam 48.
- O jogo lê apenas dados. O pacote usa os atos, as regras e os efeitos existentes. Campanhas completas com mapas e atos externos ficam para uma versão futura.

## Princípios narrativos

- O mestre descreve situações com clareza antes da rolagem.
- Cada local inclui habitantes, atividades, obstáculos e conflitos originais.
- Resultado de teste muda o estado da sessão.
- Humor nasce da conversa, das escolhas e das consequências dos dados.
- Toda arte, narrativa e personagem específico criado para o jogo deve ser original; avaliar permissões de marcas e elementos oficiais antes de ampliar.

