extends RefCounted
## A praça de Malpetrim. Cada fachada usa um pincel próprio, isolado da batalha.
const Brush = preload("res://scripts/board.gd")
const SHOPS := ["inn","smith","market","temple","academy","guild","alchemy","tailor"]
const NAMES := ["Taverna da Benta","Ferraria do Porto","Mercado do Sino","Templo das Marés","Academia Arcana","Guilda do Dourado","Botica da Mira","Alfaiataria da Íria"]
const ICONS := [0,5,12,7,9,6,10,14]
const PAINT := [0xb63736,0x406270,0x20848a,0x3072a4,0x873d89,0xb77532,0x3e8652,0xcd4a73]
const MAX_LEVEL := 5
var _facades := {}

func _window(p, x:int, y:int, tint:int):
	p._rect(x-10,y-8,21,19,0x6b3c32)
	p._ell(x,y-7,10,6,0x6b3c32)
	p._rect(x-8,y-8,17,18,0x201e2d)
	p._ell(x,y-7,8,4,0x201e2d)
	p._rect(x-6,y-7,13,15,0xf3a53c)
	p._rect(x-6,y-7,13,8,0xffdc6a)
	p._rect(x-3,y-6,4,9,0xffffb1)
	p._rect(x-1,y-8,2,17,0x512c2b)
	p._rect(x-8,y,16,2,0x512c2b)
	for xx in [x-15,x+9]:
		p._rect(xx,y-7,7,17,0x16323b)
		for yy in range(y-6,y+10,3):p._rect(xx+1,yy,5,2,tint)
	p._rect(x-11,y+10,23,4,0x422834)
	p._rect(x-10,y+10,21,1,0xffd298)

func facade(shop:String, lv:int, night:bool=false)->Texture2D:
	var code := shop + str(lv) + str(night)
	if _facades.has(code):return _facades[code]
	var id:=SHOPS.find(shop)
	var tint:int=PAINT[id]
	var p=Brush.new()
	p._canvas=Image.create(232,120,false,Image.FORMAT_RGBA8)
	p._rand.seed=79+id
	for i in range(76):
		var sky=Color("162441").lerp(Color("9b5365"),i/75.) if night else Color("278caf").lerp(Color("ffcf8d"),i/75.)
		p._canvas.fill_rect(Rect2i(0,i,232,1),sky)
	p._ell(188,29,12,12,0xffd374 if not night else 0xe3d7ad)
	if night:p._ell(183,25,10,11,0x353552)
	for i in 46:
		p._rect(p._rand.randi_range(0,231),p._rand.randi_range(3,57),1 if night else p._rand.randi_range(6,22),1,0xf7e8c0)
	for i in 25:
		var x=i*10
		var y=68-p._rand.randi_range(2,13)
		p._rect(x,y,11,80-y,0x463950 if night else 0xeab483)
		p._rect(x-1,y-2,13,3,0x67414b if night else 0xba5537)
		p._rect(x+2,y+1,2,3,0xf1a44d if night else 0x613943)
	p._rect(0,73,232,22,0x143353 if night else 0x15637b)
	for i in 90:
		p._rect(p._rand.randi_range(0,230),p._rand.randi_range(73,94),p._rand.randi_range(3,14),1,0x36507b if night else 0x4ca9a1)
	for i in 8:
		p._rect(p._rand.randi_range(175,190),74+i*2,p._rand.randi_range(6,15),1,0xbb8872 if night else 0xffcc71)
	p._rect(0,94,232,26,0x633837)
	for i in 5:
		for j in 17:
			var xx=j*15-i%2*6
			p._rect(xx,95+i*5,14,4,[0x965c48,0xab6948,0xb47654][p._rand.randi_range(0,2)])
			p._rect(xx,95+i*5,13,1,0xd3925a)
	p._palm(30,99,1,8)
	p._palm(212,98,-1,6)
	var top:=36 if lv>=3 else 57
	var left:=49 if lv>=4 else 57
	var right:=232-left
	var width:=right-left
	p._ell(109,105,92,8,0x553438)
	if id in [1,6]:
		p._rect(143,top-29,16,32,0x53303a)
		p._rect(145,top-27,8,30,0xc37454)
		p._rect(140,top-31,22,5,0x543038)
		p._rect(141,top-31,20,2,0xfca262)
	p._rect(left-2,top,width+4,106-top,0x241d2c)
	p._rect(left,top,width,104-top,0xf5c888)
	p._rect(left,top,width,8,0xa7684e)
	p._rect(left,94,width,10,tint)
	for i in range(left+1,right,6):
		p._rect(i,97,3,3,0xf9c783)
	for i in [left,left+4,right-8,right-4]:p._rect(i,top,3,104-top,0x713b2c)
	for i in range(19):
		var xx=left+i-9
		var yy=top-i
		p._rect(xx-2,yy,width+22-i*2,1,0x33202a)
		p._rect(xx,yy,width+18-i*2,1,[0x7c2b2e,0xc3542f,0xdc6433,0xae422d][i%4])
		for x in range(xx+2,right-i+8,7):
			p._rect(x,yy,2,1,0x622939)
			if i%4==1:p._rect(x+3,yy,3,1,0xffae4f)
	p._rect(left+8,top-20,width-16,3,0x562838)
	p._rect(left+9,top-20,width-18,1,0xffaf50)
	p._rect(left-10,top+1,width+20,4,0x462335)
	for x in range(left-7,right+7,6):p._rect(x,top+1,4,2,0xe6914d)
	if lv>=3:
		for x in [80,116,152]:_window(p,x,51,tint)
		p._rect(left,63,width,4,0x703431)
		p._rect(left,62,width,1,0xffeca7)
	for x in [82,150]:_window(p,x,83,tint)
	p._ell(116,79,13,12,0x562b2e)
	p._rect(103,79,27,26,0x562b2e)
	p._ell(116,79,10,9,0x341c29)
	p._rect(106,79,21,25,0x341c29)
	for i in 5:p._rect(107+i*4,79,3,23,0x894428)
	p._rect(107,76,19,2,0xf9bd56)
	p._rect(109,82,14,2,0x4e2831)
	p._rect(109,98,14,2,0x4e2831)
	p._rect(120,90,3,3,0xffca57)
	p._rect(100,103,32,3,0xc9804e)
	p._rect(97,106,38,3,0xd9a373)
	if lv>=2 or id in [2,7]:
		for i in 13:
			var x=64+8*i
			p._rect(x,62,8,10,0x44222a)
			p._rect(x,62,8,7,tint if i%2==0 else 0xffe3a0)
			p._ell(x+3,69,4,3,tint if i%2==0 else 0xf5c78c)
	if lv>=2:
		for x in [82,150]:p._green(x,94,9,true)
		p._lamp(134,81)
	if lv>=4:
		for x in range(47,184,5):p._rect(x,53,2,11,0x51242b)
		p._rect(44,52,144,2,0x532731)
		p._rect(44,51,144,1,0xffef9e)
		for x in [53,69,156,176]:p._green(x,53,10,true)
	if lv>=5:
		for x in [69,163]:
			p._rect(x,3,2,18,0x321e29)
			p._rect(x+2,4,14,8,tint)
			p._rect(x+2,10,14,2,0xffcf66)
			p._diamond(x+7,7,3,0xffee97)
		for x in [44,188]:
			p._rect(x-1,70,3,38,0x34202b)
			p._lamp(x,69)
			p._green(x,106,16,true)
	for x in [9,21,209,227]:p._green(x,98,18,true)
	if id in [2,4,6,7]:p._crate(38,104)
	else:p._barrel(43,104)
	if id in [0,1,5]:p._barrel(192,109)
	else:p._green(195,108,15,true)
	p._canvas.resize(696,360,Image.INTERPOLATE_NEAREST)
	_facades[code]=ImageTexture.create_from_image(p._canvas)
	return _facades[code]

const SPECIALTY := [
	"Uma cama para cada herói. Cada reforma barateia a diária e a contratação de aventureiros.",
	"O ferreiro trabalha com ferro da falésia. Cada nível libera uma nova categoria de armas na forja.",
	"As bancas renovam o estoque ao amanhecer. Cada melhoria traz duas novas ofertas e abre itens mais raros.",
	"A irmandade cura doenças e traz de volta quem caiu. Reformas reduzem os custos do atendimento.",
	"Os professores estudam o poder da maré. Amplie a biblioteca para aprender encantamentos avançados.",
	"A guilda contrata grupos para missões e distribui mantimentos. Reformas ampliam as provisões diárias.",
	"Mira prepara tônicos para a próxima batalha. Quanto melhor o laboratório, mais receitas ela conhece.",
	"Íria remenda velas de navio e costura armaduras. Cada reforma libera novas peças na oficina."
]
const COSTS := [0,15,35,65,110]
const TIER := ["Comum","Incomum","Raro","Épico","Lendário","Mítico"]
const KIND_ICON := {"material":12,"weapon":5,"armor":6,"accessory":14,"consumable":7,"rune":9}
var catalog := {}

func setup(c):
	if catalog.is_empty() and FileAccess.file_exists("res://data/items.json"):
		catalog = JSON.parse_string(FileAccess.get_file_as_string("res://data/items.json"))
	if catalog.is_empty():
		for id in ["herb","ore","wood","fish","hide","potion"]:
			catalog[id]={"name":{"herb":"Erva","ore":"Ferro","wood":"Madeira","fish":"Peixe","hide":"Couro","potion":"Tônico"}[id],"price":14 if id=="potion" else 5,"rarity":0,"category":"material","desc":"Provisão para a viagem."}
	for shop in SHOPS:c.world.buildings[shop]=level(c,shop)
	if not c.world.has("trader"):c.world.trader={"day":-1,"sold":{}}
	if not c.world.has("rations"):c.world.rations=-1

func level(c,shop:String)->int:
	return clampi(int(c.world.buildings.get(shop,1)),1,MAX_LEVEL)

func discount(c)->int:
	return clampi(int(c.world.rep/2.0),0,20)

func price(c,id:String,selling:bool=false)->int:
	if not catalog.has(id):return 0
	var item:Dictionary=catalog[id]
	var base:=int(item.price)+int(item.rarity)*3
	if selling:return maxi(1,floori(base*0.45))
	return maxi(1,ceili(base*(100-discount(c))/100.0))

func stock(c)->Dictionary:
	var rank:=level(c,"market")
	var eligible:Array=[]
	var offer={}
	var sold:Dictionary=c.world.trader.sold if int(c.world.trader.day)==int(c.world.day) else {}
	# Mantém a vitrine estável depois de salvar, reabrir ou comprar um item.
	var dice:=RandomNumberGenerator.new()
	dice.seed=int(c.world.day)*1823+49
	for id in catalog:
		if id not in ["herb","ore","potion"] and int(catalog[id].rarity)<=rank:eligible.append(id)
	var ids=["herb","ore","potion"]
	while not eligible.is_empty() and ids.size()<6+rank*2:
		ids.append(eligible.pop_at(dice.randi_range(0,eligible.size()-1)))
	for id in ids:
		var units:=1 if id not in ["ore","herb","potion"] else 2+rank
		offer[id]=maxi(0,units-int(sold.get(id,0)))
	return offer

func trade(c,id:String,selling:bool=false)->bool:
	var value:=price(c,id,selling)
	if value<=0:return false
	if selling:
		var qty:=int(c.world.bag.get(id,0))
		if qty<=0:return false
		if qty>1:c.world.bag[id]=qty-1
		else:c.world.bag.erase(id)
		c.coins+=value
	else:
		if c.coins<value or stock(c).get(id,0)<=0:return false
		if int(c.world.trader.day)!=int(c.world.day):c.world.trader={"day":int(c.world.day),"sold":{}}
		c.world.trader.sold[id]=int(c.world.trader.sold.get(id,0))+1
		c.coins-=value
		c.give(id,1)
	c.note(("Venda de %s  ·  +%d T" if selling else "Compra de %s  ·  −%d T")%[catalog[id].name,value])
	return true

func room_rate(c)->int:return 8-level(c,"inn")
func care_rate(c,revive:bool)->int:return (16 if revive else 7)-level(c,"temple")*(2 if revive else 1)

func rest(c)->bool:
	var cost:=room_rate(c)
	if c.coins<cost:return false
	c.coins-=cost
	var count:=0
	for hero in c.opts:
		if not hero.get("fallen",false):
			hero.hp_loss=0
			hero.mp_loss=0
			count+=1
	c.advance_time()
	if c.world.night:c.advance_time()
	c._make_party()
	c.note("Amanheceu! %d heróis recuperaram PV e PM.  −%d T"%[count,cost])
	return true

func treat(c,slot:int,revive:bool)->bool:
	if slot<0 or slot>=c.opts.size():return false
	var hero:Dictionary=c.opts[slot]
	var cost:=care_rate(c,revive)
	if c.coins<cost or hero.get("fallen",false)!=revive:return false
	if not revive and hero.get("ailment","")=="":return false
	c.coins-=cost
	hero.ailment=""
	if revive:
		hero.fallen=false
		hero.hp_loss=0
		hero.mp_loss=0
	c._make_party()
	c.note(("%s voltou à vida.  −%d T" if revive else "%s recebeu tratamento.  −%d T")%[hero.name,cost])
	return true

func improve(c,shop:String)->bool:
	if not shop in SHOPS:return false
	var lv:=level(c,shop)
	if lv>=MAX_LEVEL or c.coins<COSTS[lv]:return false
	c.coins-=COSTS[lv]
	c.world.buildings[shop]=lv+1
	c.note("%s chegou ao nível %d!"%[NAMES[SHOPS.find(shop)],lv+1])
	return true

func _wares(c,sell:bool):
	var ids:Dictionary=c.world.bag if sell else stock(c)
	var starts:="sell/" if sell else "buy/"
	var marked:String=str(c.hint).trim_prefix(starts)
	var first:=""
	for id in ids:
		if catalog.has(id) and int(ids[id])>0:
			first=id
			break
	var text:="Leve materiais e itens ao baú compartilhado para vender na feira." if sell else "As bancas estão vazias. Os navios chegam ao amanhecer."
	var icon_id:=12
	if first!="":
		if not marked in ids or not marked in catalog:marked=first
		var item:Dictionary=catalog[marked]
		icon_id=KIND_ICON.get(item.category,12)
		text="%s\n%s    ·    %d no baú\n\n%s\n\n%s por %d tibares.\n\n%s"%[item.name,TIER[int(item.rarity)],int(c.world.bag.get(marked,0)),item.desc,"Vender" if sell else "Comprar",price(c,marked,sell),"Só são vendidos itens do baú." if sell else "Reputação concede %d%% de desconto."%discount(c)]
	c.hpage("Vender" if sell else "Comprar","Mercado do Sino  ·  Dia %d  ·  %d tibares"%[c.world.day,c.coins],text,icon_id,"market")
	for id in ids:
		if not catalog.has(id) or int(ids[id])<=0:continue
		var item:Dictionary=catalog[id]
		var cost:=price(c,id,sell)
		var hint:="Confirmar venda de uma unidade" if sell else ("Levar uma unidade para o baú" if cost<=c.coins else "Faltam %d tibares."%(cost-c.coins))
		c.option("%s   ×%d   ·   %d T"%[item.name,ids[id],cost],starts+id,KIND_ICON.get(item.category,12),true,hint)
	if first=="":c.option("Voltar às bancas","return",3)

func view(c,p:String):
	if p in ["buy","sell"]:
		_wares(c,p=="sell")
		return
	if p=="care":
		c.hpage("Enfermaria","Templo das Marés","O templo cuida das condições persistentes e ressuscita os heróis caídos. Para recuperar apenas PV e PM, descanse na taverna.",7,"port")
		var need:=false
		for i in c.opts.size():
			var h:Dictionary=c.opts[i]
			var dead:bool=h.get("fallen",false)
			if not dead and h.get("ailment","")=="":continue
			var cost:=care_rate(c,dead)
			c.option(("Ressuscitar %s  ·  %d T" if dead else "Curar %s  ·  %d T")%[h.name,cost],("revive/" if dead else "cure/")+str(i),7,c.coins>=cost,"Recuperação total" if dead else h.ailment)
			need=true
		if not need:c.option("Grupo saudável  ·  Voltar","return",7)
		return
	if not p in SHOPS:
		var k:=maxi(0,SHOPS.find(str(c.hint).trim_prefix("visit/")))
		var total:=0
		for shop in SHOPS:total+=level(c,shop)-1
		c.hpage("Praça dos Ofícios","Malpetrim  ·  %d de 32 melhorias"%total,"%s\n\n%s\n\n%s\n\nReputação  ·  %d%% de desconto na feira."%[NAMES[k],SPECIALTY[k],_benefit(c,SHOPS[k]),discount(c)],ICONS[k],"market")
		for i in SHOPS.size():
			c.option("%s   ·   Nv. %d"%[NAMES[i],level(c,SHOPS[i])],"visit/"+SHOPS[i],ICONS[i],true,_benefit(c,SHOPS[i]))
		return
	var lv:=level(c,p)
	var i:=SHOPS.find(p)
	c.hpage(NAMES[i],"Praça dos Ofícios   /   Nível %d de 5"%lv,_benefit(c,p),ICONS[i],"market")
	c.canvas=true
	match p:
		"inn":
			var cost:=room_rate(c)
			c.option("Dormir até de manhã  ·  %d T"%cost,"sleep",7,c.coins>=cost,"Recupera PV e PM do grupo ativo, exceto caídos.")
			if c.modules.has("inn"):c.option("Recrutar e trocar heróis","inn",13)
			c.option("Mural de contratos","contracts",0)
		"market":
			c.option("Comprar","buy",12)
			c.option("Vender do baú","sell",14)
		"temple":
			c.option("Curar ou ressuscitar","care",7)
		"guild":
			c.option("Mural de contratos","contracts",0)
			c.option("Pegar provisões do dia","rations",12,int(c.world.rations)!=int(c.world.day))
		"academy":
			if c.modules.has("academy"):c.option("Treinar o grupo","academy",9)
	if p in ["academy","smith","tailor","alchemy"] and c.modules.has("items"):
		c.option({"academy":"Encantar","smith":"Forjar armas","tailor":"Costurar","alchemy":"Preparar poções"}[p],"work/"+p,ICONS[i])
	if p!="market":c.option("Visitar a feira","visit/market",12)
	if lv<MAX_LEVEL:
		c.option("Ampliar para Nv. %d  ·  %d T"%[lv+1,COSTS[lv]],"upgrade/"+p,2,c.coins>=COSTS[lv],SPECIALTY[i])
	else:c.option("Nível máximo","complete",15,false)

func _benefit(c,p:String)->String:
	var lv:=level(c,p)
	match p:
		"inn":return "Pernoite por %d T para a equipe. Pela manhã, PV e PM voltam ao máximo."%room_rate(c)
		"market":return "%d ofertas por dia. Desconto de %d%% pela reputação."%[6+lv*2,discount(c)]
		"temple":return "Tratamento por %d T. Ressurreição por %d T."%[care_rate(c,false),care_rate(c,true)]
		"guild":return "%d ervas e %d ferros por dia. Tônico no nível 3. Contratos rendem +%d T."%[lv,1+lv/2,(lv-1)*2]
		_:return "Oficina de nível %d. As receitas disponíveis acompanham o nível do estabelecimento."%lv

func paint(c,r:Rect2):
	var shop:String=c.hsub
	if not shop in SHOPS:return
	var lv:=level(c,shop)
	var i:=SHOPS.find(shop)
	c.panel(r,c.INK,c.COPPER,true)
	var x:=r.position.x
	var y:=r.position.y
	var area:=Rect2(x+10,y+10,r.size.x-20,r.size.y-108)
	c.draw_texture_rect(facade(shop,lv,c.world.night),area,false)
	c.draw_rect(area,c.COPPER,false,1)
	for k in 5:c.diamond(Vector2(x+26+k*19,r.end.y-71),7,c.GOLD if k<lv else c.RIM)
	c.tag("Nível %d"%lv,x+123,r.end.y-65,18,c.GOLD)
	c.prose(SPECIALTY[i],x+19,r.end.y-40,r.size.x-38,17,c.CREAM,2,20)

func act(c,a:String):
	var what:=a.get_slice("/",0)
	var target:=a.get_slice("/",1) if a.contains("/") else ""
	match what:
		"visit":
			if target in SHOPS:c.hopen("town",target)
		"upgrade":improve(c,target)
		"sleep":rest(c)
		"care":c.hopen("town","care")
		"cure","revive":
			if target.is_valid_int():treat(c,int(target),what=="revive")
		"buy","sell":
			if target.is_empty():c.hopen("town",what)
			elif not trade(c,target,what=="sell"):c.toast("Saldo ou estoque insuficiente.")
		"contracts","academy","inn":
			if c.modules.has(what):c.hopen(what)
		"work":
			if c.modules.has("items"):c.hopen("items",target)
		"rations":
			if int(c.world.day)==int(c.world.rations):return
			var rank:=level(c,"guild")
			c.world.rations=int(c.world.day)
			c.give("herb",rank)
			c.give("ore",1+rank/2)
			if rank>=3:c.give("potion",1)
			c.note("As provisões da guilda foram para o baú.")
		"return":c.hback()
