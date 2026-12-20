extends RefCounted
## Cartografia de Malpetrim e galerias sob o porto.
## Os mapas usam índices inteiros, sem recursos ou vetores no salvamento.

# Nome, coordenadas na carta (700 × 394), terreno, ocorrência diurna,
# ocorrência noturna e ponto de interesse oculto.
const PLACES = [
	["Taverna da Benta",171,167,"courtyard","Benta treina um papagaio para cobrar fiado. Ele já sabe seu nome.","Uma roda de viola ocupa o balcão. O papagaio cobra couvert.","Debaixo do balcão há uma gaveta dupla com gorjetas antigas."],
	["Mercado do Sino",359,128,"market","Uma banca leiloa a última manga do verão. A manga protesta.","O sino toca para as barracas vazias. Só um gato atende.","A balança do peixeiro esconde um fundo falso."],
	["Cais das Lanternas",374,262,"dock","Os carregadores erguem uma rede cheia de botas esquerdas.","As luzes dos barcos formam setas apontando para o mar.","Uma garrafa bate no píer. Dentro dela há um vale ao portador."],
	["Beco dos Oleiros",262,211,"alley","Um forno cospe tijolos perfeitos. Convém abaixar a cabeça.","Cada jarro guarda o eco de uma briga diferente.","Um vaso rachado traz o selo de um colecionador."],
	["Armazém da Alfândega",574,163,"warehouse","Um fiscal procura a licença de pesca de uma garça.","O vigia cochila de pé, com os olhos pintados nas pálpebras.","Um barril marcado como vazio ainda guarda moedas de frete."],
	["Escadaria do Poço",390,191,"stairs","Os aguadeiros descem cantando e sobem sem fôlego.","Um pedido de socorro vem do fundo. É o eco de ontem.","Uma fenda entre degraus guarda as oferendas à nascente."],
	["Farol das Conchas",52,228,"stairs","A faroleira lustra os espelhos com casca de limão.","Mariposas do tamanho de pipas rodeiam a torre.","Atrás do espelho há uma caixa de soldos da antiga guarnição."],
	["Moinho de Sal",155,278,"warehouse","O vento cobre a rua de sal. Alguém abre uma banca de limonada.","As pás giram contra o vento e rangem em coro.","Um dente da engrenagem é de prata maciça."],
	["Jardim das Caldeiras",616,68,"courtyard","Um regador encantado corre atrás de quem colhe flores.","A água quente faz as orquídeas brilharem no escuro.","Uma samambaia abraça a bolsa perdida de um jardineiro."],
	["Ponte Alta",503,84,"stairs","Um cortejo de cabras cruza os arcos em fila dupla.","Uma lanterna acende a cada passo sobre a ponte.","Um nicho no arco sustenta uma antiga urna de pedágio."],
	["Templo da Colina",396,43,"courtyard","A noviça vende bênçãos para quem tem medo de escada.","Os sinos dobram baixinho para os marinheiros perdidos.","No livro de promessas esquecidas há um recibo resgatável."],
	["Posto da Vigia",646,202,"warehouse","A guarda ensaia uma revista surpresa com hora marcada.","Um contrabandista tenta convencer a guarda de que é uma árvore.","Uma pedra solta aponta para o cofre de um sargento."],
	["Ponta dos Ventos",103,103,"dock","O vento traz um chapéu com três penas e nenhum dono.","As ondas assoviam uma antiga cantiga de roda.","Uma âncora coberta de algas prende uma corrente de prata."],
	["Gruta da Maré",251,317,"stairs","Um caranguejo de cartola impede a entrada de curiosos.","Água luminosa desenha constelações no teto da gruta.","Na ressaca, a areia devolve as moedas de um pescador."],
	["Casa das Cartas",257,97,"alley","Cartas sem destinatário disputam lugar na janela.","Um pombo sonâmbulo tenta carimbar as próprias asas.","Um envelope lacrado contém uma gratificação para quem o achar."],
	["Ilha do Náufrago",587,307,"dock","A maré baixa revela o casco de um barco de passeio.","Um lampião balança onde já não há mastro.","Na cabine inundada, uma pérola descansa sobre o mapa."],
]
const W = 5
const H = 4
const N = W * H
const STAGES = ["A cisterna salgada","A mina de coral","O palácio submerso"]
const GUARDS = ["Enguia de bronze","Coveiro de sal","Rainha do recife"]
const ROOM_NAMES = {
	"start":"Boca da galeria","fight":"Patrulha do sal","trap":"Lajes soltas",
	"loot":"Baú do mergulhador","riddle":"Porta de coral","boss":"Guardião",
	"stairs":"Escada da maré","spring":"Nascente","cache":"Passagem secreta"
}
const SIGNS = {"start":3,"fight":5,"trap":10,"loot":12,"riddle":1,"boss":15,"stairs":4,"spring":7,"cache":13}
const RIDDLES = [
	["Carrego casas e barcos. Perco o sal quando subo ao céu. Quem sou?","Água","Areia","Vento"],
	["Quanto mais terra tiram de mim, maior fico. Quem sou?","Buraco","Montanha","Raiz"],
	["Três remos em cada canoa, quatro canoas no canal. Dois remos caíram. Quantos ficaram a bordo?","Dez","Doze","Nove"],
	["Tenho cidades sem moradores e rios sem peixes. Dobram minhas costas antes de partir.","Mapa","Ponte","Livro de contas"],
	["Um sino bate duas vezes em três segundos. No mesmo ritmo, quanto leva para bater quatro vezes?","9 segundos","6 segundos","12 segundos"],
	["Não tenho pulmões. Só falo depois de você. Quem sou?","Eco","Apito","Trovão"],
]

func neighbors(id:int)->Array:
	var out=[]
	if id%W>0:out.append(id-1)
	if id%W<W-1:out.append(id+1)
	if id>=W:out.append(id-W)
	if id<N-W:out.append(id+W)
	return out

func _link(graph:Array,a:int,b:int):
	graph[a].append(b)
	graph[b].append(a)

func distances(graph:Array,source:int)->Array:
	var dist=[]
	dist.resize(N)
	dist.fill(-1)
	dist[source]=0
	var queue=[source]
	while not queue.is_empty():
		var room=int(queue.pop_front())
		for n in graph[room]:
			if dist[int(n)]==-1:
				dist[int(n)]=dist[room]+1
				queue.append(int(n))
	return dist

# Árvore geradora por fronteira. Um atalho oculto une as duas salas
# vizinhas com maior distância pelo caminho aberto, sem bloquear o chefe.
func layout(seed_value:int,depth:int=1)->Dictionary:
	var gen=RandomNumberGenerator.new()
	gen.seed=seed_value+depth*92821
	var graph=[]
	for i in N:graph.append([])
	var origin=gen.randi_range(0,H-1)*W
	var seen=[origin]
	var edges=[]
	for i in neighbors(origin):edges.append([origin,i])
	while not edges.is_empty():
		var edge=edges.pop_at(gen.randi_range(0,edges.size()-1))
		if edge[1] in seen:continue
		_link(graph,edge[0],edge[1])
		seen.append(edge[1])
		for n in neighbors(edge[1]):
			if n not in seen:edges.append([edge[1],n])
	if graph[origin].size()==1:
		for adj in neighbors(origin):
			if adj not in graph[origin]:
				_link(graph,origin,adj)
				break
	var secret=[]
	var longest=-1
	for i in N:
		var dist=distances(graph,i)
		for j in neighbors(i):
			if j>i and j not in graph[i]:
				if gen.randf()<.18:
					_link(graph,i,j)
				elif dist[j]>longest:
					secret=[i,j]
					longest=dist[j]
	if secret.is_empty():
		secret=[0,1]
		graph[0].erase(1)
		graph[1].erase(0)
	var dist=distances(graph,origin)
	var end=dist.find(dist.max())
	var kinds=["fight","fight","fight","trap","trap","loot","loot","loot","riddle","riddle","spring","spring","trap","loot","fight","riddle","loot","spring"]
	var rooms=[]
	for i in N:
		var kind="start" if i==origin else "boss" if i==end else kinds.pop_at(gen.randi_range(0,kinds.size()-1))
		rooms.append({"kind":kind,"q":gen.randi_range(0,RIDDLES.size()-1),"shift":gen.randi_range(0,2),"cleared":i==origin,"visited":i==origin,"seen":i==origin or i in graph[origin]})
	return {"seed":seed_value,"depth":depth,"pos":origin,"links":graph,"rooms":rooms,"secret":secret,"opened":false,"end":end,"origin":origin,"note":"O chão está molhado. Siga os corredores acesos e procure o guardião.","turn":0}

func setup(c):
	if not c.world.has("chart"):
		c.world.chart={"open":[0,1,2,3,4,5],"visits":[0],"secrets":[],"focus":0,"trip":0,"attempts":{},"message":"","ambush":false}
	var chart=c.world.chart
	for key in ["open","visits","secrets"]:
		for i in chart[key].size():
			chart[key][i]=int(chart[key][i])
	c.world.place=clampi(int(c.world.place),0,15)
	chart.focus=clampi(int(chart.focus),0,15)
	c.world.dungeons_cleared=int(c.world.get("dungeons_cleared",0))
	if not c.world.has("caves"):c.world.caves={}
	var cave=c.world.caves
	if not cave.is_empty():
		for list in cave.links+[cave.secret]:
			for j in list.size():list[j]=int(list[j])
		for key in ["pos","seed","depth","count","end","origin","turn"]:cave[key]=int(cave[key])

func focus_place(c,id:int):
	if id<0 or id>=PLACES.size():return
	var chart=c.world.chart
	if id not in chart.open:chart.open.append(id)
	chart.focus=id
	chart.message=""

func _reveal(chart:Dictionary)->String:
	for i in PLACES.size():
		if i not in chart.open:
			chart.open.append(i)
			return "  Nova rota até " + PLACES[i][0] + "."
	return ""

func _perception(c,attr:int=4)->int:
	var best=0
	for i in c.party.size():
		if not c.opts[i].get("fallen",false):
			best=maxi(best,int(c.party[i].stats[attr]))
	return maxi(0,(best-10)/2)

func _travel(c,id:int):
	var m=c.world.chart
	if id not in m.open or id==int(c.world.place):return
	c.world.place=id
	c.focus_action="v:pin"+str(id)
	m.focus=id
	m.trip=int(m.trip)+1
	c.advance_time()
	m.message=""
	m.ambush=false
	if id not in m.visits:
		m.visits.append(id)
		var added=_reveal(m).strip_edges()
		c.earn(0,4)
		if added!="":c.note(added)
	var g=RandomNumberGenerator.new()
	g.seed=m.trip*73+id*13+int(c.world.day)
	match g.randi_range(0,4):
		0:
			m.ambush=true
			m.message="Salteadores cercam um mercador. Você pode lutar ou seguir viagem."
		1:
			c.give("herb")
			m.message="A florista agradece a ajuda com a carroça. Você recebeu uma erva."
		2:
			c.earn(3)
			m.message="Vocês dividiram a carga de um burrinho. O tropeiro paga 3 tibares."
	c.audio.sfx("move")

func _search(c):
	var id=int(c.world.place)
	var m=c.world.chart
	if id in m.secrets:return
	var tries=int(m.attempts.get(str(id),0))
	var g=RandomNumberGenerator.new()
	g.seed=(id+1)*775+int(m.trip)*11+tries*13
	var roll=g.randi_range(1,20)
	var bonus=_perception(c)+tries*5
	m.attempts[str(id)]=tries+1
	c.advance_time()
	c.audio.sfx("dice")
	m.message="Percepção %d + %d contra 11. "%[roll,bonus]
	if roll+bonus>=11:
		m.secrets.append(id)
		c.earn(9+id,8,1)
		m.message+=PLACES[id][6]
		c.note("%s  •  +%d tibares."%[PLACES[id][0],9+id]+_reveal(m))
	else:m.message+="Os rastros se confundem. A próxima busca recebe +5."
	m.ambush=false

func begin_dungeon(c,seed_value:int,depth_count:int=3):
	c.world.caves=layout(seed_value)
	c.world.caves.count=clampi(depth_count,1,3)
	c.world.caves.finished=false

func _walk(c,d:Dictionary,id:int):
	if id not in d.links[d.pos] or not d.rooms[d.pos].cleared or d.finished:return
	var room=d.rooms[id]
	d.pos=id
	d.turn+=1
	room.visited=true
	for n in d.links[id]:d.rooms[n].seen=true
	c.audio.sfx("move")
	d.note="Caminho livre. Escolha a próxima sala."
	if not room.cleared:
		match room.kind:
			"loot":
				var gold=5+int(room.q)+d.depth*2
				c.earn(gold,4)
				c.give("crystal")
				room.cleared=true
				c.audio.sfx("coin")
				d.note="Um cristal e %d tibares em uma caixa forrada de veludo."%gold
			"spring":
				for opt in c.opts:
					opt.hp_loss=maxi(0,int(opt.get("hp_loss",0))-8)
					opt.mp_loss=maxi(0,int(opt.get("mp_loss",0))-3)
				room.cleared=true
				c.audio.sfx("heal")
				d.note="A nascente devolve até 8 PV e 3 PM por herói."
			"trap":
				var g=RandomNumberGenerator.new()
				g.seed=d.seed+id*121+d.depth
				var v=g.randi_range(1,20)+_perception(c,1)
				d.note="Destreza %d contra 12. "%v
				if v>=12:
					d.note+="Um salto, e a laje cede atrás de vocês."
				else:
					for i in c.opts.size():
						var opt=c.opts[i]
						opt.hp_loss=mini(c.party[i].max_hp-1,int(opt.get("hp_loss",0))+3)
					d.note+="A queda custa até 3 PV a cada herói."
					c.audio.sfx("trap")
				room.cleared=true
			"fight":d.note="Um bando patrulha o túnel. Vença a patrulha para seguir em frente."
			"boss":d.note=GUARDS[d.depth-1]+" guarda a saída. Prepare a equipe antes de atacar."
			"riddle":d.note=RIDDLES[int(room.q)][0]

func _cave_action(c,a:String):
	var d:Dictionary=c.world.caves
	if a=="new":
		if d.is_empty() or d.finished:
			begin_dungeon(c,c.rng.randi_range(1,2147483646))
		return
	if d.is_empty() or d.finished:return
	var room=d.rooms[d.pos]
	if a.begins_with("step"):
		_walk(c,d,a.trim_prefix("step").to_int())
	elif a=="breach" and not d.opened and d.pos in d.secret and room.cleared:
		d.opened=true
		_link(d.links,d.secret[0],d.secret[1])
		for i in d.secret:d.rooms[i].seen=true
		c.give("pearl")
		c.earn(7,8)
		d.note="Um atalho atrás do coral! A passagem esconde uma pérola e 7 tibares."
		c.audio.sfx("coin")
	elif a.begins_with("answer") and room.kind=="riddle" and not room.cleared:
		if a.trim_prefix("answer").to_int()==int(room.shift):
			room.cleared=true
			d.note="A passagem se abre. Você recebeu 10 XP."
			c.earn(0,10)
			c.audio.sfx("guard")
		else:
			d.note="Outra tentativa! "+RIDDLES[int(room.q)][0]
			c.audio.sfx("miss")
	elif a=="engage" and room.kind in ["fight","boss"] and not room.cleared:
		var leader=room.kind=="boss"
		var foes=[GUARDS[d.depth-1],"Vigia"] if leader else ["Saqueador","Vigia"]
		if d.depth>=2:foes.append("Fundeiro")
		if c.modules.has("bestiary"):
			var family=["Pedra","Sombra","Maré"][d.depth-1]
			var stock=c.modules.bestiary.pack(family,d.seed+d.pos,1 if d.depth==3 and not leader else 0)
			for i in range(1 if leader else 0,foes.size()):foes[i]=stock[i]
		c.fight("gallery",STAGES[d.depth-1],"stairs",foes,d.depth,leader)
	elif a=="descend" and d.pos==d.end and room.cleared:
		if d.depth<d.count:
			var floor_map=layout(d.seed,d.depth+1)
			floor_map.count=d.count
			floor_map.finished=false
			c.world.caves=floor_map
			c.advance_time()
		else:
			d.finished=true
			c.world.dungeons_cleared+=1
			c.earn(25*d.count,30*d.count,2)
			d.note="De volta à luz! +%d tibares, +%d XP, +2 de reputação."%[25*d.count,30*d.count]
			c.note("Galerias concluídas • semente %d."%d.seed)
			c.advance_time()

func result(c,token:String,win:bool):
	if token=="road":
		c.world.chart.ambush=false
		c.world.chart.message="O mercador agradece a escolta. +18 tibares e +15 XP." if win else "O mercador conseguiu fugir pela travessa."
		if win:c.earn(18,15,1)
	elif token=="gallery":
		var d=c.world.caves
		if d.is_empty() or d.finished:return
		var room=d.rooms[d.pos]
		if room.cleared or room.kind not in ["boss","fight"]:return
		if win:
			room.cleared=true
			var boss=room.kind=="boss"
			c.earn(14 if boss else 6,20 if boss else 10)
			d.note="O guardião caiu! A escada está livre. +14 tibares, +20 XP." if boss else "A patrulha se rendeu. +6 tibares, +10 XP."
		else:d.note="A sala continua ocupada. Retorne à cidade se precisar de ajuda."

func act(c,a:String):
	if a=="cave":
		if c.world.caves.is_empty():begin_dungeon(c,c.rng.randi_range(1,2147483646))
		c.hopen("explore","dungeon")
	elif c.hsub=="dungeon":_cave_action(c,a)
	elif a.begins_with("pin"):
		var id=a.trim_prefix("pin").to_int()
		if id in c.world.chart.open:c.world.chart.focus=id
		c.focus_action="v:travel" if id!=int(c.world.place) else "v:look" if id not in c.world.chart.secrets else "v:cave"
	elif a=="travel":_travel(c,c.world.chart.focus)
	elif a=="here":
		c.world.chart.focus=int(c.world.place)
		c.focus_action="v:pin"+str(c.world.place)
	elif a in ["nextpin","prevpin"]:
		var m=c.world.chart
		c.focus_action="v:"+a
		m.focus=m.open[posmod(m.open.find(m.focus)+(1 if a=="nextpin" else -1),m.open.size())]
	elif a=="look":_search(c)
	elif a=="guard" and c.world.chart.ambush:
		c.fight("road","Assalto no caminho",PLACES[int(c.world.place)][3],["Bandido","Batedor","Capanga"])
	elif a=="wait":
		c.advance_time()
		c.world.chart.message=""
		c.world.chart.ambush=false

func view(c,p:String):
	if p=="dungeon":
		_dungeon(c)
		return
	var m=c.world.chart
	var i=int(m.focus)
	var here=i==int(c.world.place)
	var place=PLACES[i]
	var scene=place[5 if c.world.night else 4]
	if here and m.message!="":scene=m.message
	var sub="Ponto %02d    /    %s    /    %d de 16 destinos visitados"%[i+1,"Você está aqui" if here else "Rota disponível",m.visits.size()]
	c.hpage(place[0],sub,scene,14,"map")
	c.canvas=true
	if not here:
		c.option("Viajar até aqui","travel",4,true,"A viagem leva meio dia e pode trazer surpresas.")
		c.option("Voltar ao ponto atual","here",14)
	else:
		if m.ambush:c.option("Proteger o mercador","guard",5,true,"Vença os três salteadores para receber uma gratificação.")
		if i not in m.secrets:
			var bonus=_perception(c)+5*int(m.attempts.get(str(i),0))
			c.option("Investigar • d20 + %d"%bonus,"look",1,true,"Percepção contra 11. Cada busca leva meio dia. Errou? A próxima ganha +5.")
		else:c.option("Segredo encontrado","look",12,false)
		var resume=not c.world.caves.is_empty() and not c.world.caves.finished
		c.option("Continuar nas galerias" if resume else "Explorar as galerias","cave",3,true,"Procure tesouros, resolva enigmas e enfrente guardiões em três andares.")
	c.option("Destino seguinte","nextpin",14,true,"Selecione um marcador no mapa ou percorra os destinos com os botões.")
	c.option("Destino anterior","prevpin",14)
	if here and not m.ambush:c.option("Esperar amanhecer" if c.world.night else "Esperar anoitecer","wait",6,true,"Passa meio dia no jogo. Os acontecimentos mudam com a luz.")

func _dungeon(c):
	var d=c.world.caves
	if d.is_empty():
		c.hpage("Galerias da maré","Subsolo de Malpetrim","Saia em busca de pérolas e tesouros. Você pode partir e retornar à sala em que parou a qualquer momento.",3,"warehouse")
		c.option("Entrar nas galerias","new",4)
		return
	var room=d.rooms[d.pos]
	var sub="Andar %d de %d    /    %s    /    Semente %d"%[d.depth,d.count,ROOM_NAMES[room.kind],d.seed]
	c.hpage(STAGES[d.depth-1],sub,d.note,SIGNS[room.kind],"warehouse")
	c.canvas=true
	if d.finished:
		c.option("Explorar outra galeria","new",3,true,"Cria um novo percurso com uma nova semente.")
		return
	if not room.cleared:
		if room.kind=="riddle":
			for i in 3:c.option(RIDDLES[int(room.q)][1+posmod(i-int(room.shift),3)],"answer"+str(i),1)
		elif room.kind in ["fight","boss"]:c.option("Enfrentar o guardião" if room.kind=="boss" else "Enfrentar a patrulha","engage",5)
		return
	if d.pos==d.end:c.option("Voltar à superfície" if d.depth==d.count else "Descer ao próximo andar","descend",3,true,"Recolha o que falta antes de sair. A maré fechará esta passagem.")
	if d.pos in d.secret and not d.opened:c.option("Investigar a parede oca","breach",14,true,"Uma corrente de ar passa pelos tijolos.")
	for id in d.links[d.pos]:
		var dir={1:"Leste",-1:"Oeste",W:"Sul",-W:"Norte"}[id-d.pos]
		var n=d.rooms[id]
		var label=ROOM_NAMES[n.kind] if n.visited else "Sala desconhecida"
		if n.cleared:label+="  ·  livre"
		c.option(dir+"   /   "+label,"step"+str(id),SIGNS[n.kind] if n.visited else 4,true,"As salas acesas ficam ao alcance do grupo. As demais se revelam ao caminhar.")

func paint(c,r:Rect2):
	if c.hsub=="dungeon":
		if not c.world.caves.is_empty():_paint_dungeon(c,r,c.world.caves)
	else:_paint_chart(c,r)

func _pin(r:Rect2,id:int)->Vector2:
	return r.position+Vector2(PLACES[id][1],PLACES[id][2])*r.size/Vector2(700,394)

func _paint_chart(c,r:Rect2):
	var m=c.world.chart
	var pos=int(c.world.place)
	var sel=int(m.focus)
	var bounds=Rect2(r.position+Vector2(8,8),r.size-Vector2(16,59))
	c.panel(r,c.DARK,c.COPPER,true)
	c.draw_texture_rect(c.background("map"),bounds,false,Color("6a82b8") if c.world.night else Color("eee9df"))
	if sel!=pos:
		var a=_pin(bounds,pos)
		var b=_pin(bounds,sel)
		var n=ceili(a.distance_to(b)/13)
		for j in range(1,n):
			var dot=a.lerp(b,float(j)/n)
			c.draw_circle(dot,4,c.INK)
			c.draw_circle(dot,2.4,c.CREAM)
	for i in PLACES.size():
		var q=_pin(bounds,i)
		if i not in m.open:
			c.draw_circle(q,12,Color("0e1c30cc"))
			c.tag("?",q.x,q.y+6,17,c.MUTED,20,1)
			continue
		var on=c.hot(Rect2(q-Vector2(24,24),Vector2(48,48)),"v:pin"+str(i))
		var tone=c.GOLD if sel==i or on else c.MINT if i in m.visits else c.CREAM
		if i==pos:
			c.art.pawn(c,c.party[0],q-Vector2(0,12),49 if i==10 else 61,c.clock)
		if on or i==sel:
			c.draw_circle(q,25,Color("092131dd"))
			c.draw_arc(q,24,0,TAU,36,c.GOLD if on else c.CREAM,2.5,true)
		c.draw_circle(q,18,c.INK)
		c.draw_arc(q,16,0,TAU,30,tone,2,true)
		c.tag(str(i+1),q.x,q.y+6,16,tone,28,1)
		if i in m.secrets:c.diamond(q+Vector2(0,16),5,c.MINT)
	var label="Aqui   /   "+PLACES[pos][0]
	if c.hint.begins_with("pin"):
		var idx=c.hint.trim_prefix("pin").to_int()
		if idx in m.open:label="Destino %02d   /   %s"%[idx+1,PLACES[idx][0]]
	c.tag(label,r.position.x+18,r.end.y-19,18,c.CREAM,r.size.x-260)
	c.tag("%d segredos  ·  %d rotas"%( [m.secrets.size(),m.open.size()] ),r.end.x-18,r.end.y-19,17,c.MINT,222,2)

func _node(r:Rect2,id:int)->Vector2:
	return (r.position+Vector2(80,58)+Vector2((r.size.x-160)*(id%W)/(W-1),(r.size.y-162)*(id/W)/(H-1))).round()

func _paint_dungeon(c,r:Rect2,d:Dictionary):
	c.panel(r,Color("071520"),c.COPPER,true)
	# Ladrilhos sob a neblina. O brilho varia com a posição da tocha.
	for y in int((r.size.y-55)/17):
		for x in int((r.size.x-31)/33):
			var brick=Rect2(r.position+Vector2(12+x*33+(y%2)*15,10+y*17),Vector2(31,15))
			c.draw_rect(brick,Color("0c202b") if posmod(x*13+y*3,7)>1 else Color("102630"))
	var choices=d.links[d.pos] if d.rooms[d.pos].cleared and not d.finished else []
	for i in N:
		if not d.rooms[i].seen:continue
		var node=_node(r,i)
		for j in d.links[i]:
			if j<i or not (d.rooms[i].visited or d.rooms[j].visited):continue
			var next=_node(r,j)
			var secret=d.opened and i in d.secret and j in d.secret
			var tone=c.GOLD if secret else c.MINT if d.pos in [i,j] else c.RIM
			c.draw_line(node,next,c.INK,15)
			c.draw_line(node,next,tone,8)
			c.draw_line(node,next,Color("21505c"),4)
	var explored=0
	for i in N:
		var q=_node(r,i)
		var room=d.rooms[i]
		if not room.seen:
			c.diamond(q,3,Color("314654"))
			continue
		if room.visited:explored+=1
		var rt=Rect2(q-Vector2(42,33),Vector2(84,66))
		var on=i in choices and c.hot(rt,"v:step"+str(i))
		var hot=on or (i in choices and c.hint=="step"+str(i))
		var tone=c.GOLD if hot or i==d.pos else c.MINT if i in choices else c.RIM
		c.panel(rt,Color("255257") if hot else Color("17303c") if room.visited else Color("10202f"),tone,i==d.pos)
		if i==d.pos:c.art.pawn(c,c.party[0],q+Vector2(0,22),71,c.clock)
		elif room.visited:c.icon(SIGNS[room.kind],q.x-22,q.y-22,44,room.cleared and i!=d.end)
		else:c.title("?",q.x,q.y+10,31,tone,65,1)
		if i in choices:c.diamond(q+Vector2(0,33),5,tone)
	c.line_gold(r.position.x+17,r.end.y-49,r.size.x-34)
	c.tag("Salas visitadas   %02d / 20"%explored,r.position.x+20,r.end.y-19,17,c.CREAM,235)
	c.tag("Atalho aberto" if d.opened else "Atalho oculto",r.get_center().x,r.end.y-19,17,c.GOLD,180,1)
	c.tag("Guardião vencido" if d.rooms[d.end].cleared else "Procure o guardião",r.end.x-20,r.end.y-19,17,c.MINT,202,2)
