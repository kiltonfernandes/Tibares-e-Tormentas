extends RefCounted
## O baú é da cidade. A bolsa e as peças vestidas viajam com a ficha,
## inclusive quando a pessoa sai da formação ativa e fica na taverna.
const GRADES = ["Comum","Incomum","Raro","Épico","Lendário","Mítico"]
const COLORS = ["d2e3d7","8fe497","75ceff","d3a6ff","ffbf52","ff9295"]
const LABEL = {"weapon":"Arma","armor":"Armadura","accessory":"Acessório","rune":"Runa","material":"Material","consumable":"Consumível","all":"Tudo"}
const GEAR = ["weapon","armor","accessory","rune"]
const ICON = {"weapon":5,"armor":6,"accessory":12,"rune":9,"material":14,"consumable":7}
const ATTR = {"max_hp":"PV","max_mp":"PM","ac":"CA","attack":"Acerto","damage":"Dano","speed":"Passos","initiative":"Iniciativa","range":"Alcance"}
const RECIPES = {"smith":"Ferraria","tailor":"Alfaiataria","alchemy":"Alquimia","academy":"Encantamento"}
const STATIONS = {"smith":"Ferraria do Porto","tailor":"Alfaiataria da Íria","alchemy":"Botica da Mira","academy":"Academia Arcana"}
const CRAFT_ICON = {"smith":5,"tailor":6,"alchemy":10,"academy":9}
const GATHER = {
	"mine":["Mineração","Ferro da falésia e quartzo","ore","crystal",13,5],
	"garden":["Herborismo","Erva-de-sino e cedro","herb","wood",8,7],
	"fish":["Pesca","Peixe-lanterna e pérola","fish","pearl",2,4],
	"hunt":["Caça","Couro e escamas após vencer as feras","hide","scale",12,6]
}
const FILTER = ["all","weapon","armor","accessory","rune","consumable","material"]
const ORDER = ["Nome","Raridade","Valor","Quantidade"]
var db:Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/items.json"))
var owner := 0
var filter_id := 0
var sort_id := 0

func setup(c):
	if not c.world.has("bag"): c.world.bag={}
	if not c.world.has("trades"):
		c.world.trades={}
		# Uma única caixa de boas-vindas por salvamento.
		for id in ["saber","vest","ring","potion","potion","ether","antidote","ore","herb","herb"]:
			add(c,id)
	_prepare(c)

func _prepare(c):
	for hero in c.opts:
		if not hero.has("equipped"):hero.equipped={}
		if not hero.has("pouch"):hero.pouch={}

func add(c,id:String,amount:int=1):
	if amount>0 and db.has(id):c.world.bag[id]=count(c,id)+amount

func count(c,id:String)->int:
	return int(c.world.bag.get(id,0))

func _withdraw(store:Dictionary,id:String,n:int)->bool:
	var qty=int(store.get(id,0))
	if n<=0 or qty<n:return false
	if qty==n:store.erase(id)
	else:store[id]=qty-n
	return true

func take(c,id:String,n:int=1)->bool:
	return _withdraw(c.world.bag,id,n)

func _storage(c,personal:bool)->Dictionary:
	return c.opts[owner].pouch if personal else c.world.bag

func transfer(c,id:String,n:int,personal:bool)->bool:
	_prepare(c)
	if not db.has(id) or not _withdraw(_storage(c,personal),id,n):return false
	var dest=_storage(c,not personal)
	dest[id]=int(dest.get(id,0))+n
	return true

func equip(c,id:String,personal:bool=false)->bool:
	_prepare(c)
	if not db.has(id) or db[id].category not in GEAR:return false
	var where=_storage(c,personal)
	var gear=c.opts[owner].equipped
	var key=db[id].category
	if gear.get(key,"")==id or not _withdraw(where,id,1):return false
	if gear.has(key):
		var old=gear[key]
		where[old]=int(where.get(old,0))+1
	gear[key]=id
	return true

func unequip(c,key:String)->bool:
	var gear=c.opts[owner].equipped
	if not gear.has(key):return false
	add(c,gear[key])
	gear.erase(key)
	return true

func apply(c,slot:int,hero:Dictionary):
	var pieces=c.opts[slot].get("equipped",{})
	for key in GEAR:
		var piece=db.get(pieces.get(key,""),{})
		if piece.get("category")!=key:continue
		for stat in piece.stats:
			hero[stat]=int(hero.get(stat,0))+int(piece.stats[stat])
	hero.speed=mini(8,int(hero.speed))

func available(c,slot:int,id:String)->int:
	return count(c,id)+int(c.opts[slot].get("pouch",{}).get(id,0))

func use(c,slot:int,id:String,hero:Dictionary)->bool:
	_prepare(c)
	if int(hero.hp)<=0 or available(c,slot,id)<1:return false
	match id:
		"potion":
			if hero.hp>=hero.max_hp:return false
			hero.hp=mini(hero.max_hp,hero.hp+10)
		"ether":
			if hero.mp>=hero.max_mp:return false
			hero.mp=mini(hero.max_mp,hero.mp+5)
		"antidote":
			var ok=false
			for key in ["slow","rooted","poison","burn","mark"]:
				if int(hero.get(key,0))>0:
					hero[key]=0
					ok=true
			if not ok:return false
		_:return false
	if not _withdraw(c.opts[slot].pouch,id,1):take(c,id)
	return true

func _practice(c,job:String,amount:int=1):
	c.world.trades[job]=int(c.world.trades.get(job,0))+amount

func rank_of(c,job:String)->int:
	return mini(5,1+int(c.world.trades.get(job,0))/4)

func _rank_line(c,job:String)->String:
	var level=rank_of(c,job)
	if level==5:return "Mestre"
	return "Grau %d   ·   %d/4"%( [level,int(c.world.trades.get(job,0))%4] )

func _building(c,job:String)->int:
	if c.modules.has("town"):return int(c.modules.town.level(c,job))
	return int(c.world.buildings.get(job,1))

func ingredients(c,id:String)->Dictionary:
	var recipe=db[id].recipe
	var need=recipe.needs.duplicate()
	var rank=rank_of(c,recipe.station)
	for ingredient in need:
		var cost=int(need[ingredient])
		if rank>=3 and cost>=3:cost-=1
		if rank==5 and cost>=2:cost-=1
		need[ingredient]=cost
	return need

func missing(c,id:String)->String:
	var recipe=db[id].recipe
	if int(recipe.level)>_building(c,recipe.station):
		return "%s precisa chegar ao nível %d."%[STATIONS[recipe.station],recipe.level]
	var need=ingredients(c,id)
	for ingredient in need:
		if count(c,ingredient)<int(need[ingredient]):return "Falta no baú · "+db[ingredient].name
	return ""

func craft(c,id:String)->bool:
	if not db.has(id) or not db[id].has("recipe") or not missing(c,id).is_empty():return false
	var recipe=db[id].recipe
	var need=ingredients(c,id)
	for ingredient in need:take(c,ingredient,int(need[ingredient]))
	add(c,id)
	_practice(c,recipe.station,int(recipe.level))
	return true

func _harvest(c,job:String):
	var rank=rank_of(c,job)
	var spec=GATHER[job]
	var units=2+(rank-1)/2
	var bonus=1
	if int(c.world.place)==spec[4]:units+=1
	if rank>=4:bonus+=1
	if job in ["mine","fish"] and (int(c.world.trades.get(job,0))+1)%3!=0:bonus=0
	if job=="hunt":units+=1
	add(c,spec[2],units)
	add(c,spec[3],bonus)
	_practice(c,job)
	var summary="%s +%d"%[db[spec[2]].name,units]
	if bonus>0:summary+="   ·   %s +%d"%[db[spec[3]].name,bonus]
	c.note(summary)

func gather(c,job:String):
	if not GATHER.has(job):return
	c.advance_time()
	if job=="hunt":
		c.fight("skin","Rastros na areia","dock",["Lagarto de sal","Caranguejo da areia","Javali do mangue"],1)
	else:_harvest(c,job)

func result(c,token:String,win:bool):
	if token=="skin" and win:_harvest(c,"hunt")

func sorted_ids(store:Dictionary)->Array:
	var ids=[]
	for id in store:
		if db.has(id) and int(store[id])>0 and (filter_id==0 or db[id].category==FILTER[filter_id]):ids.append(id)
	ids.sort_custom(func(a,b):
		if sort_id==1 and db[a].rarity!=db[b].rarity:return db[a].rarity>db[b].rarity
		if sort_id==2 and db[a].price!=db[b].price:return db[a].price>db[b].price
		if sort_id==3 and store[a]!=store[b]:return store[a]>store[b]
		return db[a].name.naturalnocasecmp_to(db[b].name)<0)
	return ids

func stats_text(id:String,old:String="")->String:
	var added=db.get(id,{}).get("stats",{})
	var prior=db.get(old,{}).get("stats",{})
	var parts=[]
	for k in ATTR:
		var d=int(added.get(k,0))-int(prior.get(k,0))
		if d!=0:parts.append("%s %+d"%[ATTR[k],d])
	return "   ·   ".join(parts) if parts.size() else "Sem mudança"

func _detail(c,id:String,personal:bool):
	var d=db[id]
	var store=_storage(c,personal)
	var qty=int(store.get(id,0))
	var source="a bolsa" if personal else "o baú"
	var old=c.opts[owner].equipped.get(d.category,"")
	c.hpage(d.name,LABEL[d.category]+"   /   "+GRADES[int(d.rarity)]+"   /   %d em estoque"%qty,d.desc,ICON[d.category],"market")
	c.canvas=true
	if d.category in GEAR:
		c.option(("Gravar em " if d.category=="rune" else "Equipar em ")+c.party[owner].name,"dress|"+id,ICON[d.category],qty>0 and old!=id,"O equipamento anterior volta para "+source+".")
	c.option("Guardar no baú" if personal else "Passar para "+c.party[owner].name,"move|"+id,12,qty>0)
	if qty>1:c.option("Transferir as %d unidades"%qty,"all|"+id,12)
	if not personal:c.option("Trocar herói","hero",13,true,"Compare a peça com a de outro herói.")
	if d.has("recipe"):c.option("Conferir receita","open|recipe|"+id,14)

func view(c,p:String):
	_prepare(c)
	var fields=p.split("|")
	var name_text=c.party[owner].name
	match fields[0]:
		"show":
			_detail(c,fields[2],fields[1]=="pouch")
		"recipe":
			var id=fields[1]
			var d=db[id]
			var job=d.recipe.station
			var issue=missing(c,id)
			var capability=("Receita pronta. " if issue.is_empty() else issue+" ")+d.desc
			c.hpage(d.name,"%s   /   %s   /   %s"%[RECIPES[job],GRADES[int(d.rarity)],_rank_line(c,job)],capability,ICON[d.category],"market")
			c.canvas=true
			c.option("Produzir 1 unidade","make|"+id,CRAFT_ICON[job],issue.is_empty(),d.desc)
			c.option("Coletar materiais","open|gather",4)
			c.option("Abrir baú","open|vault",12)
			if c.modules.has("town"):c.option("Visitar a praça","town",14)
		"vault","pouch":
			var personal=p=="pouch"
			var store=_storage(c,personal)
			var ids=sorted_ids(store)
			var extra="Os materiais das receitas devem ficar no baú. Consumíveis vão primeiro da bolsa de quem está agindo e depois do baú."
			if ids.is_empty():extra="Nenhum item encontrado. Mude o filtro ou traga materiais de uma expedição."
			var detail=extra+"\n\nSelecione um item para comparar, equipar ou transferir.\n\nHerói atual\n"+name_text
			var marked=c.hint.get_slice("|",3) if c.hint.begins_with("open|show|") else ""
			var icon=12
			if marked in ids:
				var d=db[marked]
				icon=ICON[d.category]
				detail=d.name+"   ·   "+GRADES[int(d.rarity)]+"\n"+d.desc+"\n\n"
				if d.category in GEAR:
					detail+="Ao equipar em "+name_text+"\n"+stats_text(marked,c.opts[owner].equipped.get(d.category,""))+"\n\n"
				detail+="Valor base · %d tibares"%d.price
			c.hpage(("Bolsa de "+name_text) if personal else "Baú do grupo","%s   ·   %d tipos   /   %s"%[LABEL[FILTER[filter_id]],ids.size(),ORDER[sort_id]],detail,icon,"market")
			c.option("Filtro · "+LABEL[FILTER[filter_id]],"filter",14)
			c.option("Ordem · "+ORDER[sort_id],"order",0)
			c.option("Herói · "+name_text,"hero",13)
			for id in ids:
				var d=db[id]
				c.option("%s   ×%d   ·   %s"%[d.name,store[id],GRADES[int(d.rarity)]],"open|show|"+p+"|"+id,ICON[d.category],true,stats_text(id) if d.category in GEAR else d.desc)
		"craft":
			c.hpage("Livro de receitas","29 receitas   /   Quatro ofícios","Cada oficina abre novas receitas conforme a cidade cresce. A prática rende um ponto por nível da peça. A cada quatro pontos, o ofício sobe de grau.\n\nGrau 3 · economize uma unidade em ingredientes de três ou mais.\n\nGrau 5 · economize outra unidade se ainda houver pelo menos duas.",14,"market")
			for job in RECIPES:c.option("%s   ·   %s"%[RECIPES[job],_rank_line(c,job)],"open|"+job,CRAFT_ICON[job],true,STATIONS[job])
			c.option("Coletar materiais","open|gather",4)
		"smith","tailor","alchemy","academy":
			c.hpage(RECIPES[p],"%s   /   Nível %d   /   %s"%[STATIONS[p],_building(c,p),_rank_line(c,p)],"Escolha uma receita para conferir os ingredientes e o efeito.\n\nAs peças prontas vão para o baú. As runas ocupam um selo por personagem. É possível trocar a inscrição sem perder a runa antiga.",CRAFT_ICON[p],"market")
			for id in db:
				var d=db[id]
				if d.get("recipe",{}).get("station")!=p:continue
				var status="Pronto" if missing(c,id)=="" else ("Nível %d"%d.recipe.level if int(d.recipe.level)>_building(c,p) else "Falta material")
				c.option("%s   ·   %s"%[d.name,status],"open|recipe|"+id,ICON[d.category],true,d.desc)
		"gather":
			c.hpage("Coleta na costa","Cada saída leva meio dia","A cada três saídas de pesca ou mineração, vem também uma pérola ou quartzo. Os graus 3 e 5 aumentam a coleta. No grau 4, dobra o material extra.\n\nGanhe uma unidade a mais na Gruta da Maré, no Jardim das Caldeiras, no Cais das Lanternas ou na Ponta dos Ventos, conforme o ofício.\n\nA caça exige vencer um combate.",4,"port")
			for job in GATHER:
				var spec=GATHER[job]
				c.option("%s   ·   %s"%[spec[0],_rank_line(c,job)],"gather|"+job,spec[5],true,spec[1]+("   ·   Bônus local" if int(c.world.place)==spec[4] else ""))
			c.option("Livro de receitas","open|craft",14)
		_:
			c.hpage("Bagagem","%s   /   %s"%[name_text,c.party[owner]["class"]],"Escolha um retrato para trocar de herói. Selecione uma peça vestida para devolvê-la ao baú.",12,"market")
			c.canvas=true
			c.option("Baú do grupo","open|vault",12)
			c.option("Bolsa de "+name_text,"open|pouch",0)
			c.option("Trocar herói","hero",13)
			c.option("Livro de receitas","open|craft",14)
			c.option("Coletar materiais","open|gather",4)

func act(c,a:String):
	_prepare(c)
	var fields=a.split("|")
	var personal=c.hsub.begins_with("show|pouch|")
	if fields[0] in ["hero","filter","order","pick","make","gather"] and a!="gather|hunt":c.focus_action="v:"+a
	match fields[0]:
		"open":
			if fields[1] in ["pouch","vault"]:filter_id=0
			c.hopen("items",a.trim_prefix("open|"))
		"town":c.hopen("town")
		"hero":owner=(owner+1)%4
		"pick":owner=clampi(int(fields[1]),0,3)
		"filter":filter_id=(filter_id+1)%FILTER.size()
		"order":sort_id=(sort_id+1)%ORDER.size()
		"dress":
			if equip(c,fields[1],personal):
				c.toast(db[fields[1]].name+"   ·   "+c.opts[owner].name)
				c.hback()
		"remove":
			if unequip(c,fields[1]):c.toast("Peça devolvida ao baú.")
		"move","all":
			var n=int(_storage(c,personal).get(fields[1],0)) if fields[0]=="all" else 1
			if transfer(c,fields[1],n,personal):
				c.toast("Item transferido.")
				c.hback()
		"make":
			if craft(c,fields[1]):c.note(db[fields[1]].name+" foi para o baú.")
			else:c.toast(missing(c,fields[1]))
		"gather":gather(c,fields[1])

# Miniaturas originais em grade de 12 pixels. O esmalte assume a cor da raridade.
const SIGILS={
	"bow":["....#....#..","...#g###.##.","..#bgggg#w#.",".#b#..##g##.","#b#...#sb#..","##...#s#b#..","....#s#.#g#.","...#s#..#g#.","..#s#...#g#.",".#s#...#g#..","#b#...#b#...",".#...###...."],
	"staff":[".......###..","......#gww#.",".....#gsbsg#",".....#gsssg#","......#ggg#.",".....#gg##..","....#gb#....","...#gb#.....","..#gb#......",".#gb#.......","#gb#........","##.........."],
	"fish":["............","....###.....","...#sgb##...","..#sssss#..#",".#wgwwsss##s","#ww#ggsssssb","#wwwwssss##s",".#sssbb##..#","..####sb#...","......##....","............","............"],
	"herb":[".....##.....","....#ws#.###","....#ws##ws#","##..#sb#wsb#","#w##.##ssb#.","#wws#.#bb#..",".#bsb#gb#...","..###g##....","...#g#......","..#g#.......",".#g#........",".##........."],
	"wood":["........##..",".......#gg#.","......#gwgb#",".....#gsbbb#","....#gsbbg#.","...#gsbbg#..","..#gsbbg#...",".####bg#....","#gwwg##.....","#gssg#......",".#gg#.......","..##........"],
	"pearl":["....####....","..##wwss##..",".#wwssssss#.",".#wwssggss#.","#wwssgggssb#","#wssssssssb#","#wsssssssbb#","#sssssssbbb#",".#ssssbbbb#.",".#ssbbbbgw#.","..##bbgg##..","....####...."],
	"crystal":[".....##.....","....#ww#....","...#wwws#...","..#wwgsbs#..",".#wwsgsbbs#.",".#wssgsbbb#.",".#wssgsbbb#.",".#sssgsbbb#.","..#ssgsbb#..","...#sgsb#...","....#gs#....",".....##....."],
	"weapon":["..........##",".........#w#","........#ws#",".......#ws#.","......#ws#..","..#..#ws#...","..#g#ws#....","...#gg#.....","..#b##g#....",".#b#..##....","#g#.........","##.........."],
	"armor":["...######...","..#s#..#s#..",".#wsb##bsw#.","#wsssggsssw#","#ssggssggss#","#gs#sggs#sg#",".##swssws##.","..#sswwss#..","..#bsggsb#..","..#gggggg#..","..#ssbbss#..","...######..."],
	"accessory":["....####....","...#gwwg#...","..#gwsssg#..","..#gsbssg#..","...#gbbg#...",".###gggg###.","#gwg####gwg#","#gb#....#bg#","#gg#....#gg#",".#gg####gg#.","..#gggggg#..","...######..."],
	"rune":[".....##.....","....#wg#....","...#wssg#...","..#wsgssg#..",".#wsggsssg#.","#wggssssssg#","#gssssssggb#",".#bsssggsb#.","..#bssgsb#..","...#bssb#...","....#bb#....",".....##....."],
	"material":["......###...",".....#wws#..","...##wsss#..","..#wg#sssb#.",".#wggg#ssb#.","#wggggb#b#..","#gggggb##...","#ggggb#ss##.",".#ggb#wwssb#","..###wssssb#","....#ssbbb#.",".....#####.."],
	"consumable":["....####....","...#gggg#...","...#bbbb#...","....#ws#....","...#w..s#...","..#w....s#..",".#wggggggs#.","#wsswsssssb#","#swwssssssb#","#ssssssssbb#",".#ssssbbbb#.","..########.."]
}

func _seal(c,kind:String,pos:Vector2,scale:int,tint:Color,id:String=""):
	var pattern=SIGILS.get(id,SIGILS[kind])
	if id=="herb":tint=Color("7bbf53")
	if id=="fish":tint=Color("38bad2")
	if id=="wood":tint=Color("ac6a37")
	if id=="potion":tint=Color("ea5563")
	if id=="ether":tint=Color("569afd")
	if id=="antidote":tint=Color("49c393")
	var palette={"#":Color("030c16"),"w":Color("fbf8da"),"g":Color("ecac45"),"s":tint,"b":tint.darkened(.48)}
	for y in pattern.size():
		for x in pattern[y].length():
			var code=pattern[y][x]
			if code!=".":c.draw_rect(Rect2(pos+Vector2(x,y)*scale,Vector2.ONE*scale),palette[code])

func paint(c,r:Rect2):
	var x=r.position.x
	var y=r.position.y
	var fields=c.hsub.split("|")
	var gear=c.opts[owner].equipped
	var actor=c.party[owner]
	if fields[0] not in ["show","recipe"]:
		for i in 4:
			var hero=c.party[i]
			var rect=Rect2(x+6+i*171,y+9,165,85)
			var on=c.hot(rect,"v:pick|"+str(i))
			c.panel(rect,Color("20505a") if i==owner else c.PANEL,c.GOLD if on else (c.MINT if i==owner else c.RIM))
			c.face(hero,Rect2(rect.position+Vector2(10,14),Vector2(56,56)))
			c.tag(hero.name,rect.position.x+77,y+44,19,c.CREAM,82)
			c.txt("Nv. %d"%hero.level,rect.position.x+77,y+68,16,c.MINT)
		c.tag("Peças em uso",x+18,y+139,23,c.GOLD)
		c.txt("PV %d/%d    PM %d/%d    CA %d    Dano %d"%[actor.hp,actor.max_hp,actor.mp,actor.max_mp,actor.ac,actor.damage],x+673,y+139,19,c.MINT,457,2)
		for i in 4:
			var key=GEAR[i]
			var id=gear.get(key,"")
			var d=db.get(id,{})
			var rect=Rect2(x+6+345*(i%2),y+166+136*(i/2),336,124)
			var on=c.hot(rect,"v:remove|"+key,id!="")
			var col=Color(COLORS[int(d.rarity)]) if id!="" else c.RIM
			c.panel(rect,c.PANEL,c.GOLD if on else col)
			var p=rect.position
			_seal(c,key,p+Vector2(13,17),5,col,id)
			c.tag(LABEL[key].to_upper(),p.x+84,p.y+33,16,c.MUTED)
			c.tag(d.get("name","Livre"),p.x+84,p.y+64,22,col if id!="" else c.MUTED,235)
			var hint="Devolver ao baú" if on else (stats_text(id) if id!="" else "Equipe pelo baú ou pela bolsa")
			c.txt(hint,p.x+19,p.y+101,17,c.GOLD if on else c.CREAM,298)
		return
	var id=fields[fields.size()-1]
	var piece=db[id]
	var col=Color(COLORS[int(piece.rarity)])
	c.panel(Rect2(x+16,y+18,127,127),c.INK,col,true)
	_seal(c,piece.category,Vector2(x+31,y+33),8,col,id)
	c.tag(LABEL[piece.category].to_upper()+"    /    "+GRADES[int(piece.rarity)].to_upper(),x+172,y+49,17,col)
	c.title(piece.name,x+172,y+91,32,c.CREAM,486)
	var values=stats_text(id) if piece.category in GEAR else "Valor base · %d tibares"%piece.price
	c.tag(values,x+172,y+127,20,c.MINT,485)
	c.line_gold(x+21,y+168,652)
	if fields[0]=="recipe":
		var need=ingredients(c,id)
		c.tag("Materiais do baú",x+20,y+210,21,c.GOLD)
		c.txt("Possui   /   Precisa",x+667,y+210,18,c.MUTED,198,2)
		var n=0
		for ingredient in need:
			var have=count(c,ingredient)
			var enough=have>=need[ingredient]
			var yy=y+227+51*n
			c.draw_rect(Rect2(x+18,yy,654,46),c.PANEL)
			_seal(c,db[ingredient].category,Vector2(x+32,yy+5),3,Color(COLORS[int(db[ingredient].rarity)]),ingredient)
			c.txt(db[ingredient].name,x+86,yy+31,21,c.CREAM)
			c.tag("%d   /   %d"%[have,need[ingredient]],x+643,yy+31,20,c.MINT if enough else c.RED,150,2)
			n+=1
	else:
		var old=gear.get(piece.category,"")
		if piece.category in GEAR:
			c.tag("Em uso por "+actor.name,x+20,y+214,22,c.GOLD,646)
			c.txt(db[old].name+"    ·    "+stats_text(old) if old!="" else "Espaço livre",x+20,y+252,20,c.CREAM,638)
			c.tag("Ao equipar",x+20,y+320,22,c.GOLD)
			c.prose(stats_text(id,old),x+20,y+362,645,21,c.MINT,2)
		else:
			c.tag("Baú   ×%d     ·     Bolsa de %s   ×%d"%[count(c,id),actor.name,c.opts[owner].pouch.get(id,0)],x+20,y+219,22,c.GOLD,650)
			if piece.category=="material":
				var uses=[]
				for candidate in db:
					if db[candidate].get("recipe",{}).get("needs",{}).has(id):uses.append(db[candidate].name)
				c.tag("Usado em",x+20,y+269,20,c.MINT)
				c.prose("   ·   ".join(uses),x+20,y+302,645,19,c.CREAM,5)
			else:c.prose("No seu turno de combate, abra os itens para usar uma dose. Cada herói usa a própria bolsa antes de recorrer ao baú.",x+20,y+278,637,21,c.CREAM,4)
