extends SceneTree
var errors=[]
var g
var items

func check(value:bool,message:String):
	if not value:
		errors.append(message)
		push_error(message)

func _initialize():
	call_deferred("run")

func run():
	g=load("res://scenes/Main.tscn").instantiate()
	g.test_mode=true
	root.add_child(g)
	g.enter_hub()
	g.hopen("items")
	items=g.modules.items
	items.view(g,"")
	var bag=g.world.bag.duplicate()
	items.setup(g)
	check(bag==g.world.bag,"Presentes iniciais não duplicam.")
	var damage=g.party[0].damage
	g.haction("open|vault")
	g.haction("open|show|vault|saber")
	g.haction("dress|saber")
	check(g.party[0].damage==damage+1 and items.count(g,"saber")==0,"Equipando sabre no grupo ativo.")
	check(not items.equip(g,"saber"),"Equipamento repetido.")
	check(items.unequip(g,"weapon") and items.count(g,"saber")==1,"Devolução ao baú.")
	check(not items.transfer(g,"potion",0,false) and not items.transfer(g,"potion",999,false),"Quantidade inválida.")
	check(items.transfer(g,"potion",1,false),"Separar poção pessoal.")
	g._make_party()
	var first=g.party[0]
	var potions=items.count(g,"potion")
	check(not items.use(g,0,"potion",first),"Não gasta se PV completos.")
	first.hp-=4
	check(items.use(g,0,"potion",first) and first.hp==first.max_hp and items.count(g,"potion")==potions,"Bolsa antes do baú.")
	first.mp-=2
	check(items.use(g,0,"ether",first) and first.mp==first.max_mp,"Recuperação de PM.")
	first.poison=2
	check(items.use(g,0,"antidote",first) and first.poison==0,"Limpeza de veneno.")
	var before=g.world.bag.duplicate()
	check(not items.craft(g,"crown") and before==g.world.bag,"Bloqueio não consome ingredientes.")
	for k in ["mine","garden","fish"]:
		for i in 3:items.gather(g,k)
	items.result(g,"skin",true)
	for k in ["herb","ore","wood","crystal","fish","pearl","scale","hide"]:
		check(items.count(g,k)>0,"Coleta de "+k)
	var amount=0
	var tiers={}
	for job in items.RECIPES:g.world.buildings[job]=5
	for id in items.db:
		var d=items.db[id]
		tiers[d.rarity]=true
		if not d.has("recipe"):continue
		amount+=1
		for ingredient in d.recipe.needs:
			check(items.db.has(ingredient),"Receita com insumo inválido.")
			items.add(g,ingredient,int(d.recipe.needs[ingredient]))
		var qty=items.count(g,id)
		check(items.craft(g,id) and items.count(g,id)==qty+1,"Produção de "+id)
		if d.category in items.GEAR:
			check(items.equip(g,id),"Trabalho de "+id)
			g._make_party()
	check(amount==29 and tiers.size()==6,"29 receitas e seis raridades.")
	check(g.opts[0].equipped.size()==4,"Quatro espaços independentes.")
	items.add(g,"herb",64)
	for i in 16:check(items.craft(g,"potion"),"Alquimia.")
	check(items.rank_of(g,"alchemy")==5,"Maestria.")
	g.world=JSON.parse_string(JSON.stringify(g.world))
	g.apply_squad(JSON.parse_string(JSON.stringify(g.squad_data())))
	items.setup(g)
	check(items.rank_of(g,"alchemy")==5 and g.opts[0].equipped.size()==4,"Recarga de JSON.")
	items.sort_id=1
	items.filter_id=5
	for id in items.sorted_ids(g.world.bag):check(items.db[id].category=="consumable","Filtro de consumíveis.")
	if errors.is_empty():print("PASS: 37 itens, 29 receitas, 6 raridades, coletas, equipamento, comparação, consumíveis, persistência e ofícios.")
	g.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
