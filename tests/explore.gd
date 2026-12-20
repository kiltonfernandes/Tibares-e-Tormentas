extends SceneTree
## Run with godot --headless --script tests/explore.gd.
var errors=[]
var g
var m

func _initialize():
	call_deferred("run")

func test(value:bool,why:String):
	if not value and why not in errors:
		errors.append(why)
		push_error(why)

func run():
	var scene=load("res://scenes/Main.tscn")
	g=scene.instantiate()
	g.test_mode=true
	root.add_child(g)
	g.enter_hub()
	g.hopen("explore")
	m=g.modules.explore
	for seed_value in range(1,101):
		for depth in range(1,4):
			var d=m.layout(seed_value,depth)
			test(d==m.layout(seed_value,depth),"Mesma semente, mesmo piso")
			var dist=m.distances(d.links,d.origin)
			test(dist.min()==0 and dist[d.end]==dist.max(),"Todos os caminhos acessíveis")
			test(d.secret.size()==2 and d.secret[0] not in d.links[d.secret[1]],"Atalho oculto")
			for i in d.rooms.size():
				for j in d.links[i]:test(i in d.links[j] and j in m.neighbors(i),"Conexão inválida")
				test(d.rooms[i].seen==(i==d.origin or i in d.links[d.origin]),"Neblina inicial")
	test(g.world.chart.open.size()==6,"Rotas iniciais")
	g.haction("pin14")
	test(g.world.chart.focus==0,"Destino indisponível")
	var guarded=0
	for id in range(16):
		g.haction("pin"+str(id))
		if id>0:
			var night=g.world.night
			g.haction("travel")
			test(g.world.night!=night,"Dia e noite")
		test(g.world.place==id,"Chegada ao destino")
		if g.world.chart.ambush:
			g.haction("guard")
			test(g.mode=="battle" and g.story.terrain==m.PLACES[id][3],"Combate regional")
			g.city_return(true)
			guarded+=1
		for t in 4:g.haction("look")
		test(id in g.world.chart.secrets,"Teste de percepção")
		var coins=g.coins
		g.haction("look")
		test(g.coins==coins,"Segredo pago uma única vez")
	test(guarded>0,"Encontro de viagem")
	test(g.world.chart.visits.size()==16 and g.world.chart.open.size()==16,"Mapa completo")
	m.begin_dungeon(g,716823)
	g.hopen("explore","dungeon")
	for depth in range(1,4):
		g.world=JSON.parse_string(JSON.stringify(g.world))
		m.setup(g)
		var d=g.world.caves
		test(d.depth==depth and d.seed==716823,"Salvamento das galerias")
		var pos=d.pos
		g.haction("step"+str(d.end))
		test(d.pos==pos,"Impedir salto até o chefe")
		for dest in range(21):
			var target=dest if dest<20 else d.end
			for t in 22:
				if d.pos==target:break
				var dist=m.distances(d.links,target)
				for adj in d.links[d.pos]:
					if dist[adj]<dist[d.pos]:
						g.haction("step"+str(adj))
						break
				var room=d.rooms[d.pos]
				if not room.cleared:
					if room.kind=="riddle":
						g.haction("answer"+str((int(room.shift)+1)%3))
						test(not room.cleared,"Resposta errada")
						g.haction("answer"+str(int(room.shift)))
					elif room.kind in ["fight","boss"]:
						g.haction("engage")
						test(g.mode=="battle" and g.story.boss==(room.kind=="boss"),"Combate da masmorra")
						# The core smoke test handles tactical play. Check hooks and rewards here.
						g.city_return(false)
						test(not room.cleared,"Recuo preserva a patrulha")
						g.haction("engage")
						g.city_return(true)
				test(room.cleared,"Sala resolvida")
				if d.pos in d.secret and not d.opened:
					g.haction("breach")
					test(d.opened and d.secret[0] in d.links[d.secret[1]],"Nova passagem")
			test(d.pos==target,"Reconstrução de rota")
		test(d.opened and d.rooms.all(func(x):return x.visited and x.cleared),"Exploração completa")
		g.haction("descend")
	test(g.world.caves.finished and g.world.dungeons_cleared==1,"Três andares concluídos")
	var balance=g.coins
	g.haction("descend")
	test(g.coins==balance,"Conclusão idempotente")
	print("Exploração • 300 mapas, 16 lugares, 60 salas, %d encontros de viagem, %d falhas."%[guarded,errors.size()])
	g.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
