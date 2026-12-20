extends "res://scripts/screens.gd"

var focus_action:=""
# The harbor is a separate party. Store only JSON values and ids in the save.
const PORT_ART=preload("res://assets/world/services.png")
const SERVICES=["contracts","explore","town","items","academy","bestiary","inn","expeditions"]
const PORTALS=[
	["contracts","Mural de contratos","Escolha uma missão ou acompanhe um pedido em andamento.",0],
	["explore","Mapa e masmorras","Viaje, procure passagens e investigue as galerias.",14],
	["town","Praça e comércio","Conheça os ofícios da cidade e invista nos estabelecimentos.",12],
	["items","Mochila e oficina","Equipe o grupo, reúna materiais e aprenda receitas.",13],
	["academy","Treinamento","Aprenda magias e especialize seus heróis.",9],
	["bestiary","Bestiário","Consulte os registros de criaturas e aceite caçadas.",1],
	["inn","Taverna","Contrate aventureiros e cuide da formação da equipe.",7],
	["expeditions","Expedições","Aceite desafios no litoral, nas galerias e na arena.",5],
	["formation","Meu grupo","Revise as fichas dos quatro integrantes da companhia.",2],
	["journal","Crônicas","Recorde as decisões recentes da companhia.",0]]
var hmod="home"
var hsub=""
var hint=""
var canvas=false
var hub_stack=[]
var hchoices=[]
var hinfo=[]
var hindex=0
var hcount=1
var htoken=""
var hseed=0
var party_before=[]
var return_campaign=false

func init_harbor():
	for k in SERVICES:
		var path="res://scripts/"+k+".gd"
		if ResourceLoader.exists(path):
			var script=load(path)
			if script and script.can_instantiate():modules[k]=script.new()
	if not world.has("founded"):
		world.founded=true
		coins+=55
		give("potion",3)
		give("ether",2)
		world.log.append("A guilda adiantou 55 tibares para a primeira expedição.")
	for k in modules:modules[k].setup(self)

func enter_hub():
	campaign=false
	city=true
	reset_squad()
	lv=1
	if valid_squad(world.get("squad",{})):apply_squad(world.squad)
	else:_make_party()
	encounter="city"
	hopen("home")
	city_save()
	if world.has("pending"):
		var job=world.pending
		if modules.has(job.key):
			hopen(job.key,job.sub)
			htoken=job.token
			hseed=int(job.seed)
			story=job.story
			city_start()

func city_save():
	if city:world.squad=squad_data()
	save()

func note(s:String):
	world.log.append("Dia %d   ·   "%int(world.day)+s)
	while world.log.size()>80:world.log.pop_front()
	toast(s)

func earn(gold:int,experience:int=0,reputation:int=0):
	coins=maxi(0,coins+gold)
	xp+=experience
	world.rep=int(world.rep)+reputation
	if experience>0:
		world.prestige=int(world.get("prestige",0))+experience
		lv=maxi(lv,roster.level_for_xp(int(world.prestige)))

func give(id:String,n:int=1):
	world.bag[id]=maxi(0,int(world.bag.get(id,0))+n)

func advance_time():
	world.night=not world.night
	if not world.night:world.day=int(world.day)+1

func hpage(heading:String,subtitle:String,body:String,ico:int=0,bg:String="map"):
	hinfo=[heading,subtitle,body,ico,bg]

func option(label:String,action:String,ico:int=-1,enabled:bool=true,help:String=""):
	hchoices.append([label,action,ico,enabled,help])

func hopen(key:String,sub:String=""):
	if key=="home":hub_stack.clear()
	elif hmod!=key or hsub!=sub:
		hub_stack.append([hmod,hsub,hindex,focus])
		if hub_stack.size()>24:hub_stack.pop_front()
	hreplace(key,sub)

func hreplace(key:String,sub:String=""):
	hmod=key
	hsub=sub
	hindex=0
	hint=""
	go("hub")
	fade=0

func harbor_music()->String:
	return "port" if hmod in ["explore","expeditions","home"] else "tavern"

func hback():
	if hmod=="home":
		city_save()
		city=false
		if return_campaign and not checkpoint.is_empty():
			return_campaign=false
			resume_game()
		else:go("menu")
	elif hub_stack.is_empty():hopen("home")
	else:
		var prior=hub_stack.pop_back()
		hreplace(prior[0],prior[1])
		hindex=prior[2]
		focus=prior[3]

func hstep(d:int):
	hindex=clampi(hindex+d,0,hcount-1)
	focus=0
	over=""
	clickable_buttons.clear()

func haction(a:String):
	if mode!="hub":return
	focus=0
	over=""
	clickable_buttons.clear()
	var from_contract=hmod=="contracts" and a=="travel"
	match hmod:
		"home":
			if a=="leave":hback()
			elif a=="resume":resume_game()
			else:hopen(a)
		"formation":edit(a.to_int())
		"journal":hreplace("journal",a)
		_:
			if modules.has(hmod):modules[hmod].act(self,a)
	if mode=="hub":_make_party()
	if from_contract and hmod=="explore" and int(world.chart.focus)!=int(world.place):
		focus_action="v:travel"
	if mode!="sheet":city_save()

func fight(token:String,heading:String,terrain:String,foes:Array,difficulty:int=1,boss:bool=false):
	if foes.is_empty():return
	htoken=token
	hseed=rng.randi_range(1,2147483646)
	story={"title":heading,"location":heading,"goal":"Vença os adversários","terrain":terrain,"foes":foes.slice(0,5),"difficulty":clampi(difficulty,1,5),"boss":boss}
	world.pending={"key":hmod,"sub":hsub,"token":token,"story":story.duplicate(true),"seed":hseed}
	city_save()
	city_start()

func city_start():
	campaign=false
	city=true
	encounter="city"
	seed_value=hseed
	rng.seed=hseed
	_make_party()
	if party.all(func(u):return u.hp<=0):
		for o in opts:
			o.fallen=false
			o.hp_loss=999
		_make_party()
	board=preload("res://scripts/board.gd").new()
	go("battle")
	_new_battle()

func _foe_ready(actor:Dictionary)->void:
	if city and modules.has("bestiary"):modules.bestiary.prepare(self,actor)

func city_outcome(win:bool):
	won=win
	enemy_pending=false
	if win:city_return(true)
	else:
		stage_message="Os barqueiros resgatam a turma. Tente de novo ou volte à cidade para preparar a próxima saída."
		go("end")

func city_return(win:bool):
	if not world.has("pending"):return
	world.erase("pending")
	var entry=hmod
	if win:
		track_encounter()
		for i in 4:
			var u=party[i]
			var o=opts[i]
			o.hp_loss=maxi(0,u.max_hp-u.hp)
			o.mp_loss=maxi(0,u.max_mp-u.mp)
			o.fallen=u.hp<=0
			o.ailment="Veneno" if u.poison>0 else ""
			if modules.has("academy") and not o.fallen:modules.academy.award(self,i,15+int(story.difficulty)*5)
		earn(0,10+int(story.difficulty)*5)
		audio.sfx("coin")
		note("Vitória em "+story.title+".")
	go("hub")
	_make_party()
	if modules.has(entry) and modules[entry].has_method("result"):modules[entry].result(self,htoken,win)
	if mode=="hub":_make_party()
	city_save()

func draw_hub():
	hint=highlighted.trim_prefix("v:") if highlighted.begins_with("v:") else ""
	hchoices.clear()
	canvas=false
	hinfo=[]
	match hmod:
		"home":
			draw_home()
			return
		"formation":
			hpage("Companhia","Selecione uma ficha","Cada herói guarda seus equipamentos e o próprio treinamento.\n\nTroque raça, classe ou talento, distribua os atributos e confirme a ficha para gravar as mudanças.",13,"tavern")
			for i in 4:
				var u=party[i]
				option("%s  ·  %s  ·  %d/%d PV"%[u.name,u["class"],u.hp,u.max_hp],str(i),skill_icon(u.skills[0].kind))
		"journal":
			var at=clampi(int(hsub),0,world.log.size()-1)
			hpage("Crônicas da companhia","Mais recentes primeiro",world.log[world.log.size()-1-at],0,"tavern")
			for i in world.log.size():option(str(world.log[world.log.size()-1-i]).left(48),str(i),14)
		_:
			if modules.has(hmod):modules[hmod].view(self,hsub)
	if hinfo.is_empty():hpage("Malpetrim","Cidade","Volte à praça para escolher uma atividade.")
	backdrop(hinfo[4],.55,0)
	hud_city(hinfo[0],hinfo[1])
	var per=6 if canvas else 8
	hcount=maxi(1,ceili(hchoices.size()/float(per)))
	hindex=clampi(hindex,0,hcount-1)
	panel(Rect2(24,120,724,480),Color("0a1f2bef"),COPPER,true)
	panel(Rect2(762,120,494,480),Color("0a1f2bfa"),COPPER,true)
	if canvas:
		modules[hmod].paint(self,Rect2(38,134,695,451))
		prose(hinfo[2],784,153,449,18,CREAM,3,22)
	else:
		icon(hinfo[3],792,146,72)
		title(hinfo[0],877,191,27,GOLD,349)
		line_gold(792,229,433)
		prose(hinfo[2],791,263,434,19,CREAM,13,24)
	var visible=mini(per,hchoices.size()-hindex*per)
	if not canvas and visible<=6:
		var y=148+visible*55
		var frame=Rect2(47,y,678,578-y)
		var tex=background(hinfo[4])
		var crop=tex.get_size()
		crop.y=minf(crop.y,crop.x*frame.size.y/frame.size.x)
		draw_texture_rect_region(tex,frame,Rect2((tex.get_size()-crop)*.5,crop),Color(.87,.91,.94))
		draw_rect(frame,COPPER,false,2)
	var tip=""
	for i in mini(per,hchoices.size()-hindex*per):
		var b=hchoices[hindex*per+i]
		var rect=Rect2(782,222+i*60,454,52) if canvas else Rect2(47,140+i*55,678,49)
		button(rect,b[0],"v:"+b[1],b[2],false,b[3])
		if hint==b[1]:tip=b[4]
	button(Rect2(28,613,200,45),"Voltar","hback",3)
	button(Rect2(242,613,240,45),"Malpetrim","hhome",14)
	if hcount>1:
		button(Rect2(768,613,156,45),"Anterior","hprev",-1,false,hindex>0)
		tag("%d / %d"%[hindex+1,hcount],1007,642,18,CREAM,152,1)
		button(Rect2(1090,613,162,45),"Próxima","hnext",-1,false,hindex+1<hcount)
	prompt(tip if tip!="" else "A / Enter escolhe     ·     B / Esc volta     ·     LB / RB troca de página")

func hud_city(heading:String,sub:String):
	band(0,103)
	title(heading,34,49,36,GOLD,728)
	txt(sub,36,82,19,CREAM,732)
	tag("DIA %d   /   %s     ·     NÍVEL %d"%[int(world.day),"NOITE" if world.night else "DIA",lv],1240,40,18,MINT,442,2)
	tag("%d tibares     ·     Reputação %d"%[coins,int(world.rep)],1240,78,22,GOLD,445,2)

func draw_home():
	backdrop("map",.48 if not world.night else .71)
	hud_city("Malpetrim","Escolha o próximo passo da sua companhia.")
	var i=0
	var tip="Visite o mural para escolher o primeiro trabalho."
	for b in PORTALS:
		if b[0] not in ["formation","journal"] and not modules.has(b[0]):continue
		var x=32+(i%2)*367
		var y=142+(i/2)*86
		var card=Rect2(x,y,350,72)
		var on=hot(card,"v:"+b[0])
		if on:tip=b[2]
		panel(card,Color("205859") if on else Color("0c252ff7"),GOLD if on else Color("7b735a"))
		if i<9:
			var cell=PORT_ART.get_size()/3.0
			draw_texture_rect_region(PORT_ART,Rect2(x+6,y+5,62,62),Rect2(Vector2(i%3,i/3)*cell,cell).grow(-5))
		else:icon(0,x+8,y+7,58)
		tag(b[1],x+81,y+43,22,GOLD if on else CREAM,241)
		if on:diamond(Vector2(x+330,y+36),6,GOLD)
		i+=1
	panel(Rect2(787,131,458,442),Color("0b202afa"),COPPER,true)
	title("Sua companhia",811,177,30,GOLD)
	for j in 4:
		var u=party[j]
		var y=202+j*88
		face(u,Rect2(817,y,65,65))
		tag(u.name+"   ·   "+u["class"],899,y+21,19,CREAM,318)
		tag("%d/%d PV    %d/%d PM"%[u.hp,u.max_hp,u.mp,u.max_mp],899,y+46,16,MINT,308)
		bar(900,y+55,302,8,u.hp,u.max_hp,MINT)
	button(Rect2(32,598,352,51),"Retomar campanha" if return_campaign else "Menu principal","v:leave",3)
	panel(Rect2(405,598,840,51),INK,RIM)
	txt(str(world.log.back()),421,630,19,CREAM,809)
	prompt(tip)
