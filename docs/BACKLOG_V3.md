# Tibares & Tormentas • Roteiro de verificação da V3

Cada número corresponde a uma tarefa. Para conferir uma delas, abra a tela indicada ou consulte a função no arquivo da seção. O escopo é o projeto Godot 4. A ROM de Mega Drive fica fora destas mudanças.

| Incremento | Tarefas | Foco |
| --- | --- | --- |
| 3.0.1 | 001 a 020 | Mestre e contratos |
| 3.0.2 | 021 a 040 | Masmorras e cidade no mapa |
| 3.0.3 | 041 a 050 e 071 a 080 | Prédios e comércio |
| 3.0.4 | 051 a 070 | Inventário e ofícios |
| 3.0.5 | 081 a 100 | Personagens e combate |
| 3.0.6 | 101 a 120 | Bestiário e taverna |
| 3.0.7 | 121 a 140 | Expedições e histórias |
| 3.0.8 | 141 a 150 | Interface, compatibilidade e distribuição |

## 1. Mestre procedural

[Gerador](../scripts/story_generator.gd) · [Catálogo](../data/contracts.json) · [Testes](../tests/contracts.gd)

O catálogo soma 225 entradas nas seis contagens abaixo. Cada desfecho pertence à sua trama. Os testes percorrem mil sementes e cem murais.

- **001. Histórias por etapas.** Aceite um pedido, viaje, compre uma pista ou role o d20, cumpra o objetivo e faça a entrega.
- **002. Arquétipos.** Há 40 tramas, oito por tipo. O gerador também conserva seis histórias da V2 em `data/encounters.json`.
- **003. Contratantes.** A lista `clients` traz 50 perfis curtos com nome e ocupação.
- **004. Motivações.** O mestre escolhe entre 25 razões para pedir ajuda.
- **005. Complicações.** As 40 situações variam a dificuldade do teste entre 10 e 14.
- **006. Reviravoltas.** Uma das 30 revelações aparece depois da pista.
- **007. Desfechos.** Cada uma das 40 tramas tem um encerramento escrito para seu objetivo.
- **008. Coerência.** `generate()` mantém juntos pedido, objetivo, adversário principal e conclusão. O mural evita títulos repetidos.
- **009. Memória.** O diário conserva até 40 contratos entregues. O registro da cidade guarda os 80 acontecimentos mais recentes.
- **010. Decisões.** A missão guarda o resultado da pista e a opção por risco extra. Isso altera a oposição ou o pagamento.

## 2. Missões

[Contratos](../scripts/contracts.gd) · [Testes](../tests/contracts.gd)

- **011. Diário.** Abra o Diário de bordo para retomar trabalhos ou reler entregas.
- **012. Missão principal.** O mural encadeia três episódios com o mesmo contratante.
- **013. Missões paralelas.** Os cinco tipos de trabalho podem ficar ativos ao mesmo tempo.
- **014. Caça.** Rastreie o alvo e enfrente o líder e seus aliados.
- **015. Coleta.** Duas ações reúnem as peças e consomem tempo da cidade.
- **016. Investigação.** Uma pista comprada ou um teste bem-sucedido permite entregar as provas sem combate.
- **017. Escolta e resgate.** A comitiva precisa chegar à saída antes da luta. O resgate exige vencer os captores. A escolta acontece por etapas de texto, sem unidade autônoma no tabuleiro.
- **018. Missão secreta.** Um objetivo extra ou um segredo da cidade revela o bilhete lacrado.
- **019. Continuação.** `_issue()` recupera o título anterior e o contratante ao montar o pedido seguinte da cadeia.
- **020. Objetivo opcional.** Aceitar o risco extra acrescenta 12 tibares ao pagamento, além do ajuste pelo perigo.

## 3. Masmorras procedurais

[Exploração](../scripts/explore.gd) · [Testes](../tests/explore.gd)

- **021. Planta.** Cada andar ocupa uma grade de 5 × 4 com 20 salas.
- **022. Conexões.** `_link()` liga todas as salas e a geração acrescenta caminhos alternativos.
- **023. Combate.** Quatro salas de encontro por andar levam à batalha tática.
- **024. Tesouro.** Baús concedem materiais e tibares, com controle de coleta por sala.
- **025. Armadilhas.** O grupo testa Destreza contra dificuldade 12 para escapar.
- **026. Enigmas.** As respostas mudam de ordem e o grupo pode tentar de novo.
- **027. Passagens secretas.** Romper a parede revela o esconderijo e permite recolher uma pérola.
- **028. Chefes.** A sala distante da entrada recebe a Enguia de bronze, o Coveiro de sal ou a Rainha do recife, conforme o andar.
- **029. Névoa.** A visita revela as salas vizinhas no mapa da masmorra.
- **030. Andares.** `begin_dungeon()` aceita de um a três andares. A semente e a profundidade permitem reproduzir a planta.

## 4. Exploração de Malpetrim

[Mapa](../scripts/explore.gd) · [Relógio da cidade](../scripts/harbor.gd) · [Testes](../tests/explore.gd)

- **031. Mapa interativo.** Escolha um ponto em `_paint_chart()`, confira o nome e confirme o destino.
- **032. Locais.** A lista `PLACES` inclui 16 destinos, da Taverna da Benta à Ilha do Náufrago.
- **033. Viagem.** Mudar de local avança meio dia.
- **034. Encontros no caminho.** A viagem pode oferecer uma emboscada, uma erva ou um pequeno serviço.
- **035. Investigação local.** Use a ação de procurar no destino atual para executar `_search()`.
- **036. Segredos.** Cada destino tem uma pista própria. O mapa registra as já encontradas.
- **037. Percepção.** O teste usa d20 e o melhor modificador de Sabedoria disponível. A nova tentativa ganha +5.
- **038. Dia e noite.** `advance_time()` alterna os períodos e conta um dia ao amanhecer.
- **039. Variação local.** Os locais têm descrições diurnas e noturnas próprias. As viagens compartilham o conjunto de eventos.
- **040. Acesso gradual.** Seis locais começam abertos. Viagens, investigações e contratos dão acesso aos demais.

## 5. Cidade evolutiva

[Estabelecimentos](../scripts/town.gd) · [Testes](../tests/town.gd)

- **041. Reformas.** Oito estabelecimentos oferecem quatro melhorias cada, totalizando 32 reformas.
- **042. Níveis.** A cidade guarda o nível de cada prédio, de 1 a 5, em `world.buildings`.
- **043. Taverna.** Reformas reduzem o preço do pernoite e da contratação.
- **044. Ferraria.** A melhoria abre receitas de armas mais avançadas.
- **045. Mercado.** A vitrine passa de oito a dezesseis ofertas diárias.
- **046. Templo.** Cada nível reduz os preços de tratamento e ressurreição.
- **047. Academia.** Reformas barateiam aulas e dão acesso a novos encantamentos.
- **048. Guilda.** As provisões diárias crescem e os contratos pagam mais dois tibares por nível acima do primeiro.
- **049. Oficinas.** A Botica da Mira e a Alfaiataria da Íria têm receitas e exigências de nível próprias.
- **050. Aparência.** `facade()` desenha os oito prédios nos cinco níveis, com iluminação diurna ou noturna.

## 6. Inventário e equipamentos

[Inventário](../scripts/items.gd) · [Catálogo](../data/items.json) · [Testes](../tests/items.gd)

- **051. Bolsa pessoal.** Cada integrante transporta itens próprios.
- **052. Baú compartilhado.** `transfer()` move quantidades entre a bolsa e o estoque comum.
- **053. Espaços de equipamento.** Há um espaço para arma, armadura, acessório e runa por personagem.
- **054. Armas.** O sabre, o arco, o cajado e o arpão modificam a ficha ao equipar.
- **055. Armaduras.** `apply()` aplica os bônus defensivos do equipamento.
- **056. Acessórios mágicos.** O acessório concede bônus próprios e pode ser usado junto da runa.
- **057. Consumíveis.** Tônico de caju, Gotas da ressaca e Chá de sal alteram PV, PM e envenenamento.
- **058. Raridades.** Seis graus de comum a mítico combinam nome e cor.
- **059. Comparação.** `stats_text()` mostra as diferenças em relação à peça equipada.
- **060. Busca na mochila.** Filtre por categoria e ordene por nome, raridade, valor ou quantidade.

## 7. Fabricação e profissões

[Ofícios](../scripts/items.gd) · [Receitas](../data/items.json) · [Testes](../tests/items.gd)

- **061. Mineração.** A extração fornece ferro e acrescenta quartzo a cada terceira coleta.
- **062. Herbalismo.** A coleta fornece ervas e madeira. O local pode elevar o rendimento.
- **063. Caça.** A vitória em Rastros na areia rende couro e escamas.
- **064. Pesca.** O grupo obtém peixe e recebe pérola a cada terceira pescaria.
- **065. Forja.** A ferraria consome os materiais do baú para criar armas.
- **066. Costura.** A alfaiataria transforma materiais em peças de proteção.
- **067. Alquimia.** A botica fabrica consumíveis para o grupo.
- **068. Encantamento.** A academia produz runas equipáveis.
- **069. Receitas.** Há 29 receitas em quatro oficinas. `missing()` informa o nível exigido ou o material em falta.
- **070. Profissões.** Quatro pontos de prática sobem um grau, até o quinto. A experiência aumenta a coleta ou reduz o gasto de ingredientes.

## 8. Economia e comércio

[Mercado](../scripts/town.gd) · [Gravação](../scripts/session.gd) · [Testes](../tests/town.gd)

- **071. Carteira.** O saldo em tibares acompanha a gravação. O jogo contabiliza os ganhos de cada sessão separadamente.
- **072. Compra.** `trade()` confere saldo e estoque antes de transferir a mercadoria.
- **073. Venda.** O mercado compra itens do baú por 45% do valor base, arredondado para baixo, com mínimo de um tibar.
- **074. Estoque rotativo.** A data da cidade determina a seleção. Reabrir a loja conserva as unidades já vendidas.
- **075. Preço por raridade.** Cada grau acima de comum acrescenta três tibares à base.
- **076. Reputação.** A cada dois pontos, as compras ficam 1% mais baratas, até 20%.
- **077. Hospedagem.** O grupo paga oito tibares menos o nível da taverna.
- **078. Investimento.** As quatro reformas custam 15, 35, 65 e 110 tibares por prédio.
- **079. Risco e retorno.** Em `scripts/contracts.gd`, `_gold()` soma cinco tibares por grau de perigo.
- **080. Equilíbrio.** Os testes conferem se comprar e revender dá lucro indevido. A economia de longo prazo ainda pede sessões com jogadores.

## 9. Progressão dos personagens

[Fichas](../scripts/roster.gd) · [Academia](../scripts/academy.gd) · [Testes](../tests/academy.gd)

- **081. Raças.** O teste percorre as 196 fichas do catálogo e verifica a linhagem atribuída.
- **082. Classes.** As 124 fichas compartilham 15 tradições de ensino em `SCHOOL`.
- **083. Traços raciais.** `HERITAGE` reúne características por linhagem. Goblins, por exemplo, escapam sem provocar reação.
- **084. Domínio de classe.** Os três graus melhoram potência, custo em PM e alcance, nessa ordem.
- **085. Biblioteca.** Há 12 técnicas adicionais para aprender e dois espaços de preparo. O grimório completo de D&D 3.5 fica fora desta edição.
- **086. Habilidades passivas.** Escolha entre Linha de frente, Mira de vigia e Canalização.
- **087. Multiclasse.** A classe secundária acrescenta uma disciplina e pode ampliar as afinidades para estudo.
- **088. Experiência individual.** Participantes que terminam de pé uma batalha vitoriosa da cidade recebem XP pessoal.
- **089. Atributos.** Cada 100 XP rende um ponto até o grau 15. Há limite de quatro por atributo e opção de redistribuir.
- **090. Treinamento.** Aulas pagas adiantam o domínio. Os estudos acompanham o personagem na reserva.

## 10. Combate tático

[Regras de combate](../scripts/combat.gd) · [Tabuleiro](../scripts/board.gd) · [Testes](../tests/academy.gd)

- **091. Grade.** O tabuleiro isométrico de 8 × 8 usa deslocamento, altura e linha de visão.
- **092. Condições.** Brio da feira melhora acerto e dano. Sinal da caça marca o alvo para os ataques seguintes.
- **093. Resistências.** O cálculo considera elementos, resistências e vulnerabilidades do alvo.
- **094. Combinações.** Fogo consome veneno para causar dano adicional. Golpe pesado ou empurrão aproveita lentidão.
- **095. Terreno.** Brasa viva e Geada deixam efeitos no chão por duas rodadas.
- **096. Invocação.** Lume do cais chama um vaga-lume por três turnos. Ele ataca ou cura quando falta um alvo visível ao alcance.
- **097. Itens em batalha.** O grupo da cidade pode gastar a ação para usar um consumível disponível.
- **098. Comportamento inimigo.** Na cidade, atiradores buscam feridos expostos e posições altas. Combatentes próximos procuram flanquear.
- **099. Fases de chefe.** Chefes e elites entram em fúria ao cair à metade dos PV ou menos.
- **100. Revisão de combate.** `_odds()`, `_cover()` e `_in_range()` permitem conferir as regras da prévia. Os testes cobrem cenários selecionados, sem esgotar as combinações de fichas e itens.

## 11. Bestiário

[Caderno de campo](../scripts/bestiary.gd) · [Testes](../tests/bestiary.gd)

- **101. Consulta.** Abra uma família e escolha a ficha ilustrada de uma criatura vista.
- **102. Registro.** `record()` separa avistamentos de vitórias e guarda os dados do último encontro.
- **103. Conhecimento gradual.** As três primeiras vitórias revelam defesa, ataque e afinidades elementais em etapas.
- **104. Famílias.** O catálogo reúne 20 criaturas em cinco famílias de fauna, além de Bando e Moeda.
- **105. Espólios.** Cada família tem materiais comuns e raros definidos em `TYPES`.
- **106. Elites.** A variante Veterano recebe bônus de combate e entrega materiais em dobro.
- **107. Raros.** A variante Raro garante material especial ao cair.
- **108. Primeira vitória.** A primeira derrota de cada adversário rende um material extra.
- **109. Histórico.** Consulte os espólios por criatura ou no total, mesmo depois de usar ou vender os materiais.
- **110. Recompensas de caça.** A guilda acompanha uma família por vez e paga por uma cota de três a cinco derrotas.

## 12. Taverna e companhia

[Salão](../scripts/inn.gd) · [Serviços](../scripts/town.gd) · [Testes](../tests/inn.gd)

- **111. Recrutamento.** O salão alterna candidatos entre oito personagens com nomes e falas próprias.
- **112. Reserva.** Novos contratados aguardam uma vaga fora do grupo ativo de quatro.
- **113. Substituição.** `substitute()` preserva itens, estudos e condições de quem sai.
- **114. Descanso.** O pernoite pago avança o relógio até a manhã.
- **115. Recuperação.** Dormir restaura PV e PM dos integrantes de pé.
- **116. Tratamento.** O templo remove a condição persistente de envenenamento.
- **117. Ressurreição.** O atendimento a um personagem caído tem tarifa própria.
- **118. Quadro de missões.** Um atalho no salão abre o mural de contratos.
- **119. Armazenamento.** A taverna dá acesso ao baú compartilhado da companhia.
- **120. Conversas.** Há seis situações com duas respostas cada. Uma conversa por dia oferece reputação ou peixe.

## 13. Expedições e eventos

[Expedições](../scripts/expeditions.gd) · [Eventos](../data/events.json) · [Testes](../tests/expeditions.gd)

- **121. Saídas.** A guilda oferece oito roteiros. O grupo pode voltar à cidade e retomar a expedição em curso.
- **122. Costa.** Ronda das enseadas termina com combate no cais e recompensa de pesca.
- **123. Subsolo.** Galeria das marés leva o grupo até a nascente e concede minério.
- **124. Coleta.** Colheita para a botica tem etapas de decisão sem duelo obrigatório.
- **125. Eventos.** São cem situações com duas alternativas, divididas em cinco conjuntos de vinte. O sorteio de cada conjunto comum evita repetições até esgotá-lo.
- **126. Desafio diário.** A data do dispositivo define o encontro. A primeira vitória rende mais 20 tibares e as repetições pagam a base.
- **127. Arena.** A Taça dos Quatro tem três rodadas, com chefe na última.
- **128. Invasão.** Defesa das muralhas exige um ponto de reputação e dois combates.
- **129. Prestígio.** A pedido da cidade fica disponível com três pontos de reputação.
- **130. Livro de bordo.** As cinquenta últimas saídas incluem etapas, recompensas e retiradas.

## 14. Campanha e One-shot

[Rotas](../scripts/routes.gd) · [Pedidos da campanha](../data/campaign_routes.json)

As durações são estimativas de seleção no menu. A leitura, os combates e as escolhas podem mudar o tempo total. Faltam medições com jogadores.

- **131. Mestre na campanha.** `current_branch()` sorteia um pedido do ato e usa o gerador para escolher contratante e dificuldade.
- **132. Caminhos alternativos.** Em O Troco que Fugiu, o mapa oferece desvios sem exigir que o grupo abandone a trama principal.
- **133. Missões secundárias.** Nos atos 1 a 3, escolha Pedido paralelo e resolva com um teste ou quatro tibares.
- **134. Masmorra opcional.** As Galerias da maré usam a companhia da cidade. Concluir a incursão concede +4 PV na luta final da campanha.
- **135. Consequências entre atos.** O ponto salvo guarda os benefícios dos desvios, como travessia grátis ou menos 10 PV para o Cofre.
- **136. One-shot de 15 minutos.** Uma história com um episódio.
- **137. One-shot de 30 minutos.** Dois episódios com o mesmo contratante e escolha de caminho entre eles.
- **138. One-shot de 60 minutos.** Quatro episódios com recompensas acumuladas e escolhas que alteram o próximo teste.
- **139. Continuidade opcional.** Escolha grupo novo ou última formação. Após uma sessão concluída, também é possível continuar com o último contratante.
- **140. Expansões.** `register_pack()` lê JSON em `user://expansoes`. O formato 1 acrescenta pedidos aos três atos existentes de O Troco que Fugiu, com efeitos predefinidos.

## 15. Interface, compatibilidade e distribuição

[Interface da cidade](../scripts/harbor.gd) · [Controles](../scripts/main.gd) · [Gravação](../scripts/session.gd) · [Testes](../tests) · [Exportação](../scripts/build_windows.sh) · [Automação](../.github/workflows/windows-build.yml)

- **141. Exploração.** O painel do mapa combina destino, ações de viagem e marcadores. A masmorra destaca a sala atual e corredores visíveis.
- **142. Inventário.** A mochila oferece listagem por categoria e detalhes da peça selecionada.
- **143. Oficinas.** A tela de fabricação mostra ofício, grau, ingredientes e requisitos.
- **144. Cidade.** A praça reúne atalhos. O painel de reforma mostra fachada, nível, benefício e preço.
- **145. Diário e bestiário.** O diário separa contratos por andamento. As fichas de criaturas revelam informações conforme o número de vitórias.
- **146. Arte.** Os atalhos de [services.png](../assets/world/services.png), as fachadas em `town.gd` e os símbolos em `items.gd` complementam cenários e personagens reaproveitados da V2.
- **147. Controle e ROG Ally.** A [verificação](../tests/input/gamepad.gd) em janela virtual de 1280 × 720 usou eventos simulados do direcional, A, B, LB e RB. Faltam testes físicos de desempenho e conforto no portátil.
- **148. Gravações da V2.** `read_save()` procura o arquivo da V2 se faltar o da V3. A nova gravação usa `malpetrim-v3.json` e preserva o arquivo antigo.
- **149. Testes automatizados.** Há um teste geral em `tests/smoke.gd` e testes por módulo. Para repetir um deles na raiz, use `godot --headless --path . --script tests/contracts.gd`, trocando o nome do arquivo.
- **150. Windows x64.** O processo de exportação incorpora os dados no EXE portátil e prepara ZIP e SHA-256. O fluxo do GitHub exige abrir o EXE isolado no Windows por 30 quadros antes da publicação. O executável é distribuído sem assinatura digital.
