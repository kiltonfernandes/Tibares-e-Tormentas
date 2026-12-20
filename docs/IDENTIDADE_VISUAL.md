# Identidade visual de Tibares & Tormentas

## Direção de arte

Fantasia costeira brasileira, retratada em pixel art inspirada em RPGs de console dos anos 1990. A cidade aparece como um porto de telhados de barro, casas caiadas, praça de pedra, vegetação tropical, estalagens acolhedoras e mar aberto. A atmosfera combina humor de mesa de RPG e fantasia heroica.

## Arquivos

| Arquivo | Dimensões | Aplicação |
|---|---|---|
| [capa.png](../assets/branding/capa.png) | 1024 × 1536 | Capa vertical promocional |
| [hero-landscape.png](../assets/branding/hero-landscape.png) | 1672 × 941 | Fundo do menu e imagem horizontal |
| [logo.png](../assets/branding/logo.png) | 1774 × 887 | Logo transparente em PNG RGBA |

## Paleta e personagens

- Azul-petróleo: #123D46; sombras e contornos.
- Ouro antigo: #D89D3A; título e detalhes de metal.
- Creme: #F5DFBB; letras secundárias e pergaminhos.
- Terracota: #BF5634; telhas, couro e luzes quentes.
- Verde tropical: #758F36; folhagens.
- Grupo ilustrado: guerreiro humano em azul-petróleo, clérigo anão ruivo em ocre, maga elfa de manto violeta e ladino goblin com lenço alaranjado. São designs originais de divulgação, sem correspondência obrigatória com os personagens personalizáveis.

## Uso

Use o logo original com proporção preservada e margem livre. A arte horizontal mantém a área esquerda livre para os comandos, com o grupo à direita. A capa usa o mesmo grupo, cenário, paleta e título. Evite esticar a arte ou inserir letras sobre os rostos. As três imagens foram geradas com IA para esta entrega; não são capturas de tela nem reproduções de arte oficial de terceiros.

No Godot a tela inicial utiliza diretamente `hero-landscape.png` e `logo.png`. A capa fica disponível para materiais externos.

## Aplicação no jogo 2.0

O [tibar com dado vermelho](../assets/world/tibar.png) identifica a janela e o executável. A tela de abertura, os painéis da mesa e as fichas usam as cores da capa. A campanha acompanha o grupo da taverna ao mercado, ao cais e ao armazém, com uma ilustração de encerramento própria. Os fundos narrativos ficam em [world](../assets/world/).

As [pranchas de personagens](../assets/actors/) contêm retratos, figuras de combate, poses, armas e dragões. Os quatro integrantes da capa possuem poses próprias. As demais combinações usam uma biblioteca compartilhada de corpos, armas, efeitos e cores. O tabuleiro é desenhado por código com variações para cada terreno. As imagens do jogo no README são capturas do Godot em 1280 × 720.


## Praça de Malpetrim na V3

A folha [services.png](../assets/world/services.png) reúne nove ilustrações em uma grade de três por três. A praça usa os ícones com rótulos legíveis e destaca a seleção com contorno e losango dourados. O último atalho recupera o ícone de pergaminho do jogo. As fachadas são desenhadas no Godot conforme a hora e o nível de reforma. As capturas do README mostram a janela de 1280 × 720.
