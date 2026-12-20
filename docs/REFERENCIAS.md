# Referências e decisões de design

## Atmosfera

A referência solicitada é a fantasia brasileira de Tormenta e Holy Avenger. Consultei as descrições públicas da Jambô, que apresentam Holy Avenger como quadrinho de fantasia nacional, com grupo de personagens distintos, magia, humor e conflitos de maior escala. A edição integral da HQ não foi lida, pois não foi fornecida uma cópia autorizada completa.

A V1 utiliza a cidade solicitada como referência de fã. Os seis locais, os contratantes, os conflitos, as falas e a arte foram criados para o protótipo, sem reproduzir o mapa, quadros ou enredos da HQ.

- [Holy Avenger, edição definitiva vol. 1](https://jamboeditora.com.br/produto/holy-avenger-edicao-definitiva-vol-1/)
- [Coleção Holy Avenger](https://jamboeditora.com.br/produto/pacote-holy-avenger/)
- [Sobre a Jambô](https://jamboeditora.com.br/sobre-a-jambo/)
- [Licença aberta Jambô](https://jamboeditora.com.br/licenca-aberta/)

## Tecnologia

- [Godot, plataformas suportadas](https://docs.godotengine.org/en/stable/about/list_of_features.html)
- [SGDK, referência de desenvolvimento para Mega Drive](https://stephane-d.github.io/SGDK/)
- [Documentação comunitária do VDP](https://md.railgun.works/index.php?title=VDP)
- [Inicialização do Mega Drive](https://www.darkdust.net/writings/megadrive/initializing)

A edição nativa utiliza C, LLVM M68k, VDP e controle diretamente, sem bibliotecas de terceiros embutidas. A versão Godot roda em plataformas modernas. As duas edições são independentes e compartilham as escolhas de design, mas a versão do cartucho possui escopo visual e mecânico menor.
