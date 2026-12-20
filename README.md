# Tibares & Tormentas

**V0.1.0 · One-shot procedural · Godot 4 · protótipo de combate**

RPG tático experimental e de código aberto ambientado provisoriamente em Malpetrim. A V1 começa com aventuras procedurais curtas, mesa de RPG e combates em grade isométrica. O primeiro commit inclui os arquivos fundamentais do projeto.

## Executar

1. Instale Godot 4.2 ou posterior.
2. Importe este repositório como projeto Godot.
3. Execute `scenes/Main.tscn` ou pressione F5.
4. Escolha **Começar One-shot**, leia o gancho do mestre e entre no combate.
5. Durante a batalha, escolha mover, atacar, habilidade especial ou encerrar turno; clique nas células destacadas.

## Funcionalidades iniciais

- Mesa com mestre e quatro heróis de demonstração.
- Gerador narrativo com ganchos, locais, complicações e desfechos combinados.
- Grid isométrico 8×8 com terrenos de alturas diferentes.
- Iniciativa d20, alcance, ataque contra CA, dano e vida.
- Guerreiro, Ladino, Mago e Clérigo demonstrativos, cada um com uma habilidade.
- Inimigos com IA básica, encerramento de partida, XP e tibares.

## Limites desta entrega

O sistema é um **protótipo inicial**, ainda sem criação de personagem, seis raças e seis classes completas, grimório de 24 magias, pathfinding e missões em vários atos. A estética pretende lembrar jogos de 16 bits, mas **Godot 4 não exporta diretamente uma ROM de Mega Drive**. Para isso seria necessário um port separado, por exemplo utilizando SGDK.

Não foram reproduzidas páginas ou falas de *Holy Avenger*, e a leitura integral da HQ ainda não ocorreu. A localização Malpetrim é usada provisoriamente, sujeita à análise dos direitos de Tormenta. O código original está sob MIT; elementos protegidos da franquia não são abrangidos por essa licença.

## Changelog

### v0.1.0 · 20/12/2026
- Início do projeto Godot 4 com título, mesa, combate e encerramento.
- Sistema procedimental de histórias curtas e encontros.
- Combate isométrico demonstrativo com iniciativa, movimentos, ataques e habilidades.
- Documentação das limitações técnicas e de licença.

## Próximos incrementos

1. Testes de importação Godot e correção de problemas.
2. Pathfinding, alcance, elevação, flanqueamento e ataques de oportunidade.
3. Fichas de raças/classes, magias configuráveis, talentos e equipamento.
4. Gerador narrativo de múltiplos atos com escolhas e consequências.
5. Assets 16-bit autorais, áudio e builds para Windows e navegador.
6. Modo campanha expansível em lançamentos posteriores.

Referência de permissões: https://jamboeditora.com.br/licenca-aberta/
