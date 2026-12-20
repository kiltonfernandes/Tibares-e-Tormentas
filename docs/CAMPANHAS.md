# Plano de expansão: campanhas

A V1 concentra-se em sessões independentes. A tela principal já distingue One-shot e Campanha, mantendo a segunda opção desativada enquanto não há conteúdo roteirizado.

O gerador de sessões em `scripts/story_generator.gd` aceita uma semente explícita e retorna um contrato de história: título, contratante, objetivo, gancho, complicação, dificuldade, local, inimigos, recompensa e conclusão. A batalha recebe esse contrato, e a interface fica responsável pela apresentação da mesa. Uma campanha futura poderá carregar o mesmo contrato de um arquivo de atos fixos, preservando o motor de combate.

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

O formato acima é uma proposta de contrato, ainda não há carregador/exportador. Próximos passos: validar IDs e destinos, salvar ficha e estado, suportar ramificações, desbloquear atos e adicionar pacotes independentes. Em Godot, pacotes podem ser dados adicionados à distribuição; no Mega Drive requerem novo cartucho ou imagem de ROM, com armazenamento adaptado ao hardware.

## Princípios narrativos

- O mestre descreve situações com clareza antes da rolagem.
- Cada local inclui habitantes, atividades, obstáculos e conflitos originais.
- Resultado de teste muda o estado da sessão.
- Humor nasce da conversa, das escolhas e das consequências dos dados.
- Toda arte, narrativa e personagem específico criado para o jogo deve ser original; avaliar permissões de marcas e elementos oficiais antes de ampliar.
