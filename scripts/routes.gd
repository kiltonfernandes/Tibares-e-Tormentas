extends "res://scripts/harbor.gd"

# Mini-expansions are data only. A pack adds routes at existing stops.
const BOONS={"accuracy":"+2 de acerto na feira","defense":"+1 de defesa até o final","mana":"+3 PM na luta final","fare":"Barco gratuito","lock":"−10 PV do Cofre","cave":"+4 PV no combate final"}
const LENGTH=[1,2,4]
var side:Dictionary={}
var routes=[]
var chapters=1
var episode=1
var first_seed=0
var previous_job={}
var passage="direto"
var session_sum=[0,0]
var want_fresh=false
var continue_thread=false
var route_summary=""
var total_side=0

func init_harbor():
	super.init_harbor()
	register_pack("res://data/campaign_routes.json")
	var dir=DirAccess.open("user://expansoes")
	if dir:
		for file in dir.get_files():
			if file.ends_with(".json"):register_pack("user://expansoes/"+file)

func register_pack(path:String)->bool:
	var f=FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()>262144:return false
	var pack=JSON.parse_string(f.get_as_text())
	if not pack is Dictionary or pack.get("format")!=1 or pack.get("campaign")!="troco" or not pack.get("branches") is Array:return false
	if pack.branches.is_empty() or pack.branches.size()>60:return false
	for b in pack.branches:
		if not b is Dictionary or not b.has_all(["act","ability","effect"]):return false
		if typeof(b.act) not in [TYPE_FLOAT,TYPE_INT] or typeof(b.ability) not in [TYPE_FLOAT,TYPE_INT]:return false
		if b.act!=int(b.act) or b.ability!=int(b.ability) or int(b.act) not in [1,2,3] or int(b.ability) not in range(6):return false
		if not b.effect is String or not BOONS.has(b.effect) or b.effect=="cave":return false
		for key in ["title","hook","safe","risk","success"]:
			if not b.get(key) is String or b[key].strip_edges()=="" or b[key].length()>(220 if key in ["hook","success"] else 48):return false
	routes.append_array(pack.branches)
	return true

func setup_group(is_campaign:bool):
	super.setup_group(is_campaign)
	chapters=1
	episode=1
	want_fresh=false
	continue_thread=false
	side={}
	return_campaign=false

func start_session():
	if campaign:
		side={"marks":{},"boons":[],"baseline":int(world.get("dungeons_cleared",0))}
	else:
		episode=1
		passage="direto"
		previous_job=world.get("last_job",{}).duplicate() if continue_thread else {}
		session_sum=[0,0]
		world.replay_parent=previous_job.duplicate()
	super.start_session()

func resume_game():
	side=checkpoint.get("side",{}).duplicate(true)
	if side.is_empty():side={"marks":{},"boons":[],"baseline":int(world.get("dungeons_cleared",0))}
	if side.get("visit",false) and int(world.dungeons_cleared)>int(side.baseline) and not "cave" in side.boons:
		side.boons.append("cave")
		toast("O tesouro das galerias protege o grupo. +4 PV contra o Cofre.")
		checkpoint.side=side.duplicate(true)
		save()
	super.resume_game()

func autosave():
	if campaign:
		checkpoint=squad_data()
		checkpoint.merge({"chapter":chapter,"stage":"map" if mode=="branch" else mode,"page":page,"first":first_boon,"approach":approach,"fee":route_fee,"seed":seed_value,"roll":check_roll,"bonus":check_bonus,"dc":check_dc,"actor":check_actor,"note":check_note,"route":check_route,"earned":session_coins,"side":side.duplicate(true)})
		save()

func hero_at(i:int)->Dictionary:
	var u=super.hero_at(i)
	if campaign and not city:
		if chapter==1 and "accuracy" in side.get("boons",[]):u.attack+=2
		if "defense" in side.get("boons",[]):u.ac+=1
		if chapter==3:
			if "mana" in side.get("boons",[]):u.max_mp+=3
			if "cave" in side.get("boons",[]):u.max_hp+=4
	return u

func _foe_ready(actor:Dictionary)->void:
	super._foe_ready(actor)
	if campaign and actor.is_boss and "lock" in side.get("boons",[]):
		actor.max_hp-=10
		actor.hp=actor.max_hp

func route(key:String):
	super.route(key)
	if chapter==2 and approach=="boat" and "fare" in side.get("boons",[]):
		session_coins+=route_fee
		route_fee=0
		check_note="O barqueiro confere o recibo, devolve o dinheiro e os deixa na janela dos fundos."
		autosave()

func current_branch():
	var k=str(chapter)
	if not side.marks.has(k):
		var pool=routes.filter(func(b):return int(b.act)==chapter)
		var gen=RandomNumberGenerator.new()
		gen.seed=seed_value+chapter*739
		var branch=pool[gen.randi_range(0,pool.size()-1)].duplicate()
		var storylet=StoryGenerator.new().generate(seed_value+chapter,"investigação")
		branch.client=storylet.client
		branch.dc=storylet.dc
		branch.resolved=false
		side.marks[k]=branch
	return side.marks[k]

func branch_choice(paid:bool):
	var b=current_branch()
	if b.resolved or (paid and coins<4):return
	if paid:coins-=4
	var success=paid or check_stat(int(b.ability),int(b.dc))
	b.resolved=true
	b.roll="4 tibares do baú da cidade" if paid else "%s   /   d20 %d %+d contra %d"%[check_actor,check_roll,check_bonus,b.dc]
	if success:
		b.note=b.success+"   "+BOONS[b.effect]+"."
		if b.effect not in side.boons:side.boons.append(b.effect)
		session_coins+=6
		b.roll+="   ·   +6 tibares ao concluir"
	else:
		b.note="O sino toca e todo mundo sai correndo. Uma testemunha deixa um tônico no baú da cidade antes de partir."
		give("potion")
	world.log.append(b.title+"   ·   "+b.roll)
	autosave()
	focus=0

func draw_branch():
	var b=current_branch()
	backdrop(ART[chapter],.36)
	panel(Rect2(99,127,1082,468),DARK,COPPER,true)
	face({"npc":"mestre"},Rect2(153,188,142,142))
	title(b.title,332,209,39,GOLD,792)
	tag(b.roll if b.resolved else b.client,332,252,20,MINT,773)
	prose(b.note if b.resolved else b.hook,332,302,766,23,CREAM,5)
	if b.resolved:
		button(Rect2(329,477,618,63),"Voltar ao mapa","map_back",14,true)
	else:
		tag("Benefício   ·   "+BOONS[b.effect]+"    /    Baú   ·   %d tibares"%coins,156,447,20,GOLD,940)
		button(Rect2(154,474,462,64),b.risk+"  ·  "+ATTR[int(b.ability)]+"  CD "+str(int(b.dc)),"branch_roll",1,true)
		button(Rect2(632,474,496,64),b.safe+"  ·  4 T","branch_pay",12,false,coins>=4)
		button(Rect2(98,616,245,49),"Voltar ao mapa","map_back",3)

func draw_map():
	super.draw_map()
	if chapter in [1,2,3]:
		var done=side.get("marks",{}).get(str(chapter),{}).get("resolved",false)
		button(Rect2(83,473,382,57),"Rever o desvio" if done else "Pedido paralelo","branch",0)
		if chapter==3:
			button(Rect2(779,473,417,57),"Galerias da maré  ·  Opcional","cave_side",3)

func side_cave():
	if not world.has("pending"):
		side.visit=true
		autosave()
	return_campaign=true
	enter_hub()
	if mode=="hub":
		if world.caves.is_empty() or world.caves.finished:modules.explore.begin_dungeon(self,int(checkpoint.seed)+221,1)
		hopen("explore","dungeon")
		city_save()
		toast("Termine a galeria para ganhar +4 PV. Volte pela praça para retomar a campanha.")

func draw_lengths():
	backdrop("port",.35)
	panel(Rect2(100,59,1080,600),Color("0b202bf7"),COPPER,true)
	title("Quanto tempo temos?",151,133,43,GOLD)
	txt("A duração depende das suas escolhas. Você pode ler e jogar no seu ritmo.",152,176,22,CREAM,972)
	for i in 3:
		var x=150+i*332
		var r=Rect2(x,221,312,187)
		var on=hot(r,"length"+str(LENGTH[i]))
		panel(r,Color("1c5154") if on else DARK,GOLD if on else RIM,true)
		icon([1,0,15][i],x+124,237,64)
		title(["15 minutos","30 minutos","60 minutos"][i],x+156,346,34,GOLD,276,1)
		tag(["1 episódio","2 episódios ligados","4 episódios ligados"][i],x+156,380,19,MINT,275,1)
	button(Rect2(151,441,474,61),"Grupo   /   "+("Novo" if want_fresh or loadout.is_empty() else "Última formação"),"fresh",13,false,not loadout.is_empty())
	button(Rect2(643,441,484,61),"História   /   "+("Continuar" if continue_thread else "Nova"),"thread",14,false,world.has("last_job"))
	if world.has("last_job"):txt("Último contrato   ·   "+world.last_job.title,154,539,20,MUTED,965)
	else:txt("Conclua uma sessão para reencontrar o contratante em outra história.",154,539,20,MUTED,965)
	button(Rect2(152,568,241,51),"Voltar","back",3)

func begin_length(n:int):
	var fresh=want_fresh
	var follow=continue_thread
	setup_group(false)
	chapters=n
	continue_thread=follow
	want_fresh=fresh
	if fresh:
		reset_squad()
		lv=1
		_make_party()

func _create_story(replay:int=0):
	super._create_story(replay)
	if episode==1:first_seed=seed_value
	if not previous_job.is_empty():
		story=StoryGenerator.new().generate(seed_value,"",previous_job.client,-1,previous_job.title)
	if passage=="risk":
		story.dc+=2
		story.reward+=15
		story.complication="A rota vigiada vale mais 15 tibares. "+story.complication
	elif passage=="scout":
		story.dc=maxi(6,int(story.dc)-2)
		story.complication="O vigia abriu caminho. "+story.complication

func draw_table():
	super.draw_table()
	if chapters>1:
		panel(Rect2(22,84,329,47),INK,COPPER)
		tag("Episódio %d de %d   ·   Semente %d"%[episode,chapters,first_seed],36,115,18,CREAM,302)

func _finish(win:bool):
	super._finish(win)
	if not win or city or campaign:return
	session_sum[0]+=session_xp
	session_sum[1]+=session_coins
	world.last_job={"title":story.title,"client":story.client}
	save()
	if episode<chapters:go("bridge")
	elif chapters>1:
		session_xp=session_sum[0]
		session_coins=session_sum[1]
		stage_message="A mesa concluiu %d episódios. "%chapters+story.ending

func draw_bridge():
	backdrop("tavern",.40)
	panel(Rect2(74,135,1132,474),DARK,COPPER,true)
	title("Episódio %d concluído   /   %s"%[episode,story.title],124,211,36,GOLD,1007)
	prose(story.ending,126,263,1000,23,CREAM,3)
	tag("+%d XP     +%d tibares     /     %d episódios restantes"%[session_xp,session_coins,chapters-episode],125,361,20,MINT)
	prose(story.client+" pede mais um favor. Como o grupo vai chegar ao próximo destino?",126,403,1015,21,CREAM,2)
	button(Rect2(122,492,312,62),"Caminho direto","direct",14,true)
	button(Rect2(448,492,338,62),"Vigia   ·   5 T  /  CD −2","scout",12,false,coins>=5)
	button(Rect2(801,492,353,62),"Risco   ·   +15 T  /  CD +2","risk",5)
	prompt("Cada episódio recupera PV e PM. As recompensas ficam no baú da cidade.")

func next_job(way:String):
	if mode!="bridge" or (way=="scout" and coins<5):return
	if way=="scout":coins-=5
	passage=way
	previous_job=world.last_job.duplicate()
	episode+=1
	lv=maxi(lv,roster.level_for_xp(xp))
	_create_story(1+posmod(first_seed+episode*13397,2147483646))
	save()

func _finish_story():
	super._finish_story()
	if side.get("boons",[]).size()>0:
		stage_message="Benta recuperou o caixa. O cais ainda comenta a ajuda do grupo em %d desvio(s). A gorjeta já trabalha na taverna."%side.boons.size()
