extends "res://scripts/skin.gd"

const PREVIOUS="user://malpetrim-v2.json"
const SAVE="user://malpetrim-v3.json"
var world:Dictionary={"rep":0,"day":1,"night":false,"bag":{},"buildings":{},"place":0,"log":[]}
var modules:Dictionary={}
var city:=false
func init_harbor():
	pass
func city_outcome(_win:bool):
	pass
func track_encounter():
	if not modules.has("bestiary"):return
	for foe in enemies:
		if foe.get("is_enemy",false):modules.bestiary.record(self,foe,not _alive(foe))

const NAMES=["Ciro","Téo","Lina","Eron"]
const TITLES=["A gorjeta","Correria na feira","O barqueiro","O Cofre Faminto","Sobremesa"]
const AREAS=["Taverna da Benta","Mercado do Sino","Cais das Lanternas","Armazém da Alfândega","Taverna da Benta"]
const ART=["tavern","market","port","warehouse","ending"]
const DIALOGUE=[
	[
		["mestre","É noite de feira em Malpetrim. Vocês acabam de derrotar uma travessa de peixe com banana. Falta encarar a conta."],
		["benta","Oito tibares pelo jantar. Deixo a gorjeta por conta da consciência de vocês. Ou do peso da bolsa."],
		["1","Nove na mesa. O último é seu, Benta. Ué... desde quando dinheiro usa botina?"],
		["mestre","O tibar se espreguiça, estala dois joelhinhos de cobre e salta pela janela. O resto do caixa vai atrás, em fila indiana."],
		["benta","A gorjeta fugiu! E levou o aluguel, o troco e a poupança da minha mãe! Tragam as moedas de volta e a casa paga o jantar."],
		["mestre","Há marcas de fuligem no balcão. Lá fora, um bando de moedas sobe a ladeira. Qual é a primeira ideia do grupo?"]
	],[
		["mestre","As barracas estão fechando. Uma galinha cisca um tibar e leva um chute no bico. Do outro lado da praça, o sino toca sozinho."],
		["2","Elas respondem ao metal. Ouçam bem. A cada badalada, as moedas se juntam em montinhos maiores."],
		["0","Então vamos separar esses montinhos antes que eles aprendam a fazer uma pirâmide."],
		["mestre","Derrubem as três pilhas. No seu turno, mova uma vez e use um ataque ou poder, em qualquer ordem. O chão azul mostra onde você pode pisar."]
	],[
		["mestre","Entre as moedas recuperadas há uma ficha de latão. Nela, o desenho de uma fechadura com dentes. O rastro termina no píer."],
		["barqueiro","Conheço a marca. A alfândega comprou um cofre encantado pra guardar os impostos. Mandaram ele recolher tudo que sobrasse."],
		["3","E como é que um cofre sabe a diferença entre um imposto e uma gorjeta?"],
		["barqueiro","Aí é que está. Nem o fiscal sabe. A coisa se instalou no armazém e agora cobra até das gaivotas."],
		["barqueiro","Por cinco tibares, levo vocês à janela dos fundos. Ou tentem descobrir como o fecho funciona. Só não enfiem a mão lá dentro."]
	],[
		["mestre","O chão vibra. As tábuas rangem e o tesouro inteiro abre um olho. Depois o outro. Duas correntes se erguem no escuro."],
		["cofre","Declarem seus bens. Inclusive os sentimentais. Estimo que essa amizade de vocês valha pelo menos doze tibares."],
		["1","Doze? Ofereceram dezoito ontem. E olha que a gente estava de ressaca."],
		["mestre","Quebrem a fechadura do Cofre. Quando ele preparar a investida, tirem o grupo da área marcada. O combate acaba assim que o Cofre cair."]
	],[
		["mestre","A fechadura cai com um estalo. As moedas perdem as pernas. A última ainda consegue dar três passos antes de se render ao bolso de Benta."],
		["benta","Conferi o caixa duas vezes. Tá tudo aqui, menos um tibar. Quem ficou com ele?"],
		["mestre","Uma colherinha bate na travessa. No alto do pudim, a antiga gorjeta ergue a mão."],
		["moeda","Moça, mais uma sobremesa, por favor. Hoje é por minha conta."]
	]
]
var campaign:=false
var chapter:=0
var page:=0
var check_roll:=0
var check_bonus:=0
var check_dc:=0
var check_actor:=""
var check_note:=""
var check_route:=""
var first_boon:=false
var route_fee:=0
var lv:=1
var opts:Array=[]
var checkpoint:Dictionary={}
var history:Dictionary={}
var loadout:Dictionary={}
var slot:=0
var field:=""
var category:=""
var catalog_page:=0
var catalog_ids:=[]
var candidate:=-1
var name_buf:=""
var search:=""
var old_state:Dictionary={}
var turn_pause:=false
var read_page:=0
var credits_lines:=[]
var evasion:=false
var core_gear:=false

func reset_squad():
	race_ids=[0,3,2,1]
	class_ids=[0,1,2,3]
	opts=[]
	for i in 4:
		opts.append({"name":NAMES[i],"subclass":-1,"gear":0,"feat":0,"stats":[0,0,0,0,0,0]})

func hero_at(i:int)->Dictionary:
	var spec=opts[i].duplicate(true)
	spec.level=lv
	var u=roster.hero(i,int(race_ids[i]),int(class_ids[i]),spec)
	if city:
		if modules.has("academy"):modules.academy.apply(self,i,u)
		if modules.has("items"):modules.items.apply(self,i,u)
		u.hp=0 if spec.get("fallen",false) else maxi(1,u.max_hp-int(spec.get("hp_loss",0)))
		u.mp=maxi(0,u.max_mp-int(spec.get("mp_loss",0)))
		u.sick=spec.get("ailment","")=="Veneno"
	return u

func problems(i:int)->String:
	var msg=roster.requirement(int(race_ids[i]),int(class_ids[i]),lv,int(opts[i].subclass))
	if msg!="":return msg
	if int(opts[i].subclass)>=0:
		if int(opts[i].subclass)==int(class_ids[i]):return "Escolha uma segunda classe diferente."
		return roster.requirement(int(race_ids[i]),int(opts[i].subclass),lv)
	return ""

func _make_party():
	party.clear()
	for i in 4:party.append(hero_at(i))

func _ready():
	Engine.max_fps=60
	if not test_mode:get_tree().auto_accept_quit=false
	init_skin()
	rng.randomize()
	char_db=roster.db
	reset_squad()
	if not test_mode:read_save()
	init_harbor()
	audio.volumes(mv*.1,sv*.1)
	audio.theme("menu")
	queue_redraw()

func read_save(current:String=SAVE,previous:String=PREVIOUS):
	var path=current if FileAccess.file_exists(current) else previous
	if not FileAccess.file_exists(path):return
	var json=JSON.new()
	if json.parse(FileAccess.get_file_as_string(path))!=OK or not json.data is Dictionary:return
	var data=json.data
	if int(data.get("version",0)) not in [2,3]:return
	if data.get("world") is Dictionary:world.merge(data.world,true)
	mv=clampi(int(data.get("music",6)),0,10)
	sv=clampi(int(data.get("effects",8)),0,10)
	slow_motion=data.get("motion",false)
	xp=int(data.get("xp",0))
	coins=int(data.get("coins",0))
	if data.get("history") is Dictionary:history=data.history
	if valid_squad(data.get("loadout",{})):loadout=data.loadout
	var cp=data.get("checkpoint",{})
	if valid_squad(cp) and cp.has_all(["page","seed","first","approach","fee","roll","bonus","dc","actor","note","route","earned"]) and cp.get("stage","") in ["dialog","map","check","battle","rest"] and int(cp.get("chapter",-1)) in range(5):
		checkpoint=cp

func valid_squad(cp)->bool:
	if not cp is Dictionary or typeof(cp.get("level")) not in [TYPE_INT,TYPE_FLOAT]:return false
	for k in ["races","classes","opts"]:
		if not cp.get(k) is Array or cp[k].size()!=4:return false
	for i in 4:
		if int(cp.races[i]) not in range(char_db.races.size()) or int(cp.classes[i]) not in range(char_db.classes.size()):return false
		if not cp.opts[i] is Dictionary or not cp.opts[i].has_all(["name","subclass","gear","feat","stats"]):return false
		if int(cp.opts[i].subclass) not in range(-1,char_db.classes.size()):return false
		if int(cp.opts[i].gear) not in range(char_db.equipment.size()) or int(cp.opts[i].feat) not in range(char_db.feats.size()):return false
		if not cp.opts[i].stats is Array or cp.opts[i].stats.size()!=6:return false
	return true

func save():
	if test_mode:return
	write_save(SAVE)

func write_save(path:String):
	var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if f==null:
		toast("Não foi possível gravar o progresso.")
		return
	f.store_string(JSON.stringify({"version":3,"world":world,"checkpoint":checkpoint,"loadout":loadout,"xp":xp,"coins":coins,"music":mv,"effects":sv,"motion":slow_motion,"history":history}))
	f.flush()
	var ok=f.get_error()==OK
	f.close()
	if not ok or DirAccess.rename_absolute(path+".tmp",path)!=OK:toast("Falha ao atualizar o salvamento.")

func squad_data():
	return {"races":race_ids.duplicate(),"classes":class_ids.duplicate(),"opts":opts.duplicate(true),"level":lv}

func apply_squad(cp):
	for i in 4:
		race_ids[i]=int(cp.races[i])
		class_ids[i]=int(cp.classes[i])
		opts[i]=cp.opts[i].duplicate(true)
		for k in ["subclass","feat","gear"]:opts[i][k]=int(opts[i][k])
		for j in 6:opts[i].stats[j]=int(opts[i].stats[j])
	lv=clampi(int(cp.level),1,30)
	_make_party()

func autosave():
	if not campaign:return
	checkpoint=squad_data()
	checkpoint.merge({"chapter":chapter,"stage":mode,"page":page,"first":first_boon,"approach":approach,"fee":route_fee,"seed":seed_value,"roll":check_roll,"bonus":check_bonus,"dc":check_dc,"actor":check_actor,"note":check_note,"route":check_route,"earned":session_coins})
	save()

func resume_game():
	city=false
	campaign=true
	var cp=checkpoint
	apply_squad(cp)
	chapter=int(cp.chapter)
	page=clampi(int(cp.page),0,DIALOGUE[chapter].size()-1)
	seed_value=int(cp.seed)
	first_boon=cp.first
	approach=cp.approach
	route_fee=int(cp.fee)
	check_roll=int(cp.roll)
	check_bonus=int(cp.bonus)
	check_dc=int(cp.dc)
	check_actor=cp.actor
	check_note=cp.note
	check_route=cp.route
	session_coins=int(cp.earned)
	rng.seed=seed_value+chapter
	if cp.stage=="battle":start_fight()
	else:go(cp.stage)

func harbor_music()->String:
	return "port"

func go(key:String):
	mode=key
	focus=0
	over=""
	clickable_buttons.clear()
	selection=""
	grid_focus=false
	paused_game=false
	pause_page=""
	elapsed=0
	fade=0 if slow_motion or test_mode else .19
	var song="tavern"
	match key:
		"menu","book","credits":song="menu"
		"dialog","check":
			song=["tavern","market","port","boss","victory"][chapter]
		"map","rest","lengths":song="port"
		"hub":song=harbor_music()
		"battle":song="boss" if encounter=="boss" else "battle"
		"end":song="victory" if won else "defeat"
	audio.theme(song)
	queue_redraw()

func setup_group(is_campaign:bool):
	city=false
	reset_squad()
	campaign=is_campaign
	if not campaign and valid_squad(loadout):apply_squad(loadout)
	else:lv=1
	chapter=0
	session_coins=0
	session_xp=0
	first_boon=false
	route_fee=0
	approach=""
	encounter="oneshot"
	_make_party()
	go("setup")

func start_session():
	for i in 4:
		var issue=problems(i)
		if issue!="":
			toast(str(opts[i].name)+" · "+issue)
			return
	_make_party()
	if campaign:
		seed_value=rng.randi_range(1,2147483647)
		page=0
		go("dialog")
		autosave()
	else:
		loadout=squad_data()
		save()
		_create_story()

func _create_story(replay:int=0):
	seed_value=replay if replay>0 else rng.randi_range(1,2147483647)
	rng.seed=seed_value
	encounter="oneshot"
	story=StoryGenerator.new().generate(seed_value)
	session_number+=1
	phase=0
	prepared=false
	session_coins=0
	session_xp=0
	outcome=""
	_make_party()
	go("table")

func check_stat(idx:int,dc:int,skilled:bool=false):
	var best=-99
	check_actor=""
	for u in party:
		var score=int(u.stats[idx])
		if score>best:
			best=score
			check_actor=u.name
	check_roll=rng.randi_range(1,20)
	check_bonus=floori((best-10)/2.0)+(2 if skilled else 0)
	check_dc=dc
	audio.sfx("dice")
	return check_roll+check_bonus>=check_dc

func _decide(kind:String):
	decision=kind
	prepared=check_stat(3 if kind=="investigate" else 5,int(story.dc))
	outcome="Boa pista! Restam três adversários." if prepared else "Chamaram reforços. Cinco oponentes esperam vocês."
	phase=1
	elapsed=0
	focus=0

func travel(next:int):
	chapter=next
	page=0
	go("map")
	autosave()

func advance():
	if page+1<DIALOGUE[chapter].size():
		page+=1
		elapsed=0
		focus=0
		if chapter==0 and page==3:audio.sfx("coin")
		autosave()
		return
	match chapter:
		1,3:start_fight()
		4:_finish_story()

func route(key:String):
	check_route=key
	route_fee=0
	approach="front"
	if chapter==0:
		first_boon=check_stat(3 if key=="clue" else 1,11)
		if first_boon:check_note="Uma moeda confessa que odeia barulho. Batam as canecas antes de lutar! Todos ganham +2 no ataque da feira."
		else:check_note="O tibar escapou. A galinha que corre atrás dele, por sorte, deixa um rastro de penas até o mercado."
	elif key=="deal":
		approach="boat"
		route_fee=2 if check_stat(5,12) else 5
		check_note="Por %d tibares, o barqueiro leva o grupo até a janela. Vocês começam ao lado do Cofre, prontos para cercá-lo."%route_fee
	elif key=="examine":
		if check_stat(3,11):
			approach="weak"
			check_note="A ficha cabe no fecho! A fechadura emperra e a defesa do Cofre cai em 4 pontos."
		else:check_note="A ficha escorrega pelo ralo do cais. Vocês seguem a pé e conservam a recompensa."
	elif key=="pay":
		approach="boat"
		route_fee=5
		check_roll=0
		check_note="O barco encosta na janela do armazém. O grupo vai começar a luta em posição de flanco."
	else:
		check_roll=0
		check_note="Vocês mantêm todos os tibares e entram pela porta principal. O Cofre já está de olho no grupo."
	session_coins-=route_fee
	go("check")
	autosave()

func start_fight():
	_make_party()
	if campaign:
		encounter="market" if chapter==1 else "boss"
		story={"title":"O Troco que Fugiu","terrain":"market" if chapter==1 else "warehouse","location":AREAS[chapter],"goal":"Derrote as três pilhas" if chapter==1 else "Derrube o Cofre Faminto"}
		if first_boon and chapter==1:
			for u in party:u.attack+=2
	rng.seed=seed_value+chapter*701
	board=preload("res://scripts/board.gd").new()
	go("battle")
	_new_battle()
	autosave()

func _fx(a:Vector2i,b:Vector2i,kind:String,amount:String):
	if test_mode:return
	board.fx(self,a,b,kind,amount)
	audio.sfx(kind)

func _finish(win:bool):
	if city:
		city_outcome(win)
		return
	if win:track_encounter()
	won=win
	enemy_pending=false
	if not win:
		stage_message="O grupo recua para recuperar o fôlego. Tente outra formação ou use o terreno para se proteger."
		go("end")
		return
	if campaign:
		if chapter==1:
			lv=2
			session_coins+=12
			_make_party()
			go("rest")
			autosave()
		else:travel(4)
	else:
		session_xp=30+10*enemies.size()
		session_coins=int(story.reward)
		stage_message=story.ending
		xp+=session_xp
		coins+=session_coins
		loadout=squad_data()
		loadout.level=maxi(lv,roster.level_for_xp(xp))
		save()
		go("end")

func _finish_story():
	won=true
	stage_message="Benta recuperou o caixa, o Cofre virou um armário de pratos e a gorjeta ganhou emprego. Agora ela cuida do troco."
	session_coins+=35
	session_xp=200
	xp+=session_xp
	coins+=session_coins
	history["clears"]=int(history.get("clears",0))+1
	checkpoint={}
	save()
	go("end")
