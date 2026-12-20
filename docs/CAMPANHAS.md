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

O jogo grava o progresso em `user://malpetrim-v2.json`. A continuação de uma luta recomeça o confronto. Um desafio interrompido volta ao mapa de onde ele parte. É possível abrir uma sessão One-shot e continuar a campanha depois. Uma nova campanha pede confirmação antes de substituir a anterior.

Os diálogos, escolhas e passagens de ato ficam em [session.gd](../scripts/session.gd), os desafios em [trials.gd](../scripts/trials.gd) e as regras das lutas em [combat.gd](../scripts/combat.gd). A sessão procedural continua usando um gerador independente, com uma semente por história.

## Formato proposto para um pacote de campanha

```json
{
  "id": "campanha_original_01",
  "format_version": 1,
  "title": "Nome da expansão",
  "required_game_version": "1.0.0",
  "start_act": "a1",
  "acts": [
    {
      "id": "a1",
      "story": {
        "title": "Primeiro contrato",
        "client": "NPC original",
        "location": "Local de criação própria",
        "goal": "Objetivo",
        "hook": "Gancho",
        "twist": "Conflito",
        "complication": "Escolha importante",
        "dc": 11,
        "terrain": "market",
        "foes": ["Vigia", "Mercenário", "Capanga", "Batedor", "Líder"],
        "reward": 30,
        "ending": "Desfecho"
      },
      "on_win": "a2",
      "on_loss": "a1"
    }
  ]
}
```

Esse formato serve como proposta para expansões. A campanha atual usa o roteiro incluído no projeto. Um carregador de pacotes externos precisaria validar os identificadores de atos, os destinos e a versão mínima.

## Princípios narrativos

- O mestre descreve situações com clareza antes da rolagem.
- Cada local inclui habitantes, atividades, obstáculos e conflitos originais.
- Resultado de teste muda o estado da sessão.
- Humor nasce da conversa, das escolhas e das consequências dos dados.
- Toda arte, narrativa e personagem específico criado para o jogo deve ser original; avaliar permissões de marcas e elementos oficiais antes de ampliar.

