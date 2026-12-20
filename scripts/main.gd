extends Control

# One-shot prototype. The title uses key art; tactical imagery is drawn with CanvasItem.
const WIDTH := 960
const HEIGHT := 540
const TILE_W := 62.0
const TILE_H := 30.0
const GRID := 8
const MAX_ROUNDS := 30
const INK := Color("131321")
const PANEL := Color("20273d")
const GOLD := Color("e8bd70")
const CREAM := Color("f5dfbb")
const HERO_COLORS := [Color("59c6ca"), Color("e2b55b"), Color("b987f6"), Color("8ad18f")]
const StoryGenerator = preload("res://scripts/story_generator.gd")
const TITLE_HERO = preload("res://assets/branding/hero-landscape.png")
const TITLE_LOGO = preload("res://assets/branding/logo.png")
const CLASSES := ["Guerreiro", "Ladino", "Mago", "Clérigo"]
const SKILLS := ["Golpe Poderoso", "Ataque Furtivo", "Raio Arcano", "Cura"]
var rng := RandomNumberGenerator.new()
var mode := "menu"
var story: Dictionary = {}
var seed_value := 0
var party: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var cells: Array = []
var initiative: Array[Dictionary] = []
var turn_index := 0
var round_number := 1
var selection := ""
var hovered_cell := Vector2i(-1, -1)
var log_lines: Array[String] = []
var phase := 0
var xp := 0
var coins := 0
var session_number := 0
var clickable_buttons: Array[Dictionary] = []
var stage_message := ""
var char_db: Dictionary = {}
var race_ids := [0, 3, 2, 1]
var class_ids := [0, 1, 2, 3]
var decision := ""
var outcome := ""
var prepared := false
var won := false
var obstacles: Dictionary = {}
var focus := 0
var grid_focus := false
var reachable_cache: Dictionary = {}
var enemy_pending := false
var test_mode := false
var session_xp := 0
var session_coins := 0

func _ready() -> void:
	char_db = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters.json"))
	rng.randomize()
	set_process_input(true)
	queue_redraw()

func _draw() -> void:
	clickable_buttons.clear()
	draw_rect(Rect2(Vector2.ZERO, size), INK)
	_draw_stars()
	if mode == "menu":
		_draw_menu()
	elif mode == "setup":
		_draw_setup()
	elif mode == "table":
		_draw_table()
	elif mode == "battle":
		_draw_battle()
	elif mode == "end":
		_draw_end()

func _draw_stars() -> void:
	var star_rng := RandomNumberGenerator.new()
	star_rng.seed = 5129
	for i in range(70):
		var pos := Vector2(star_rng.randf_range(0, WIDTH), star_rng.randf_range(0, HEIGHT))
		draw_circle(pos, 1.0, Color(0.35, 0.4, 0.55, 0.28))

func _label(value: String, p: Vector2, font_size: int = 16, color: Color = CREAM, align: int = HORIZONTAL_ALIGNMENT_LEFT, max_width: float = -1) -> void:
	var font = ThemeDB.fallback_font
	var w = font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var start = p
	if align == HORIZONTAL_ALIGNMENT_CENTER:
		start.x -= minf(w, max_width if max_width > 0 else w) / 2.0
	elif align == HORIZONTAL_ALIGNMENT_RIGHT:
		start.x -= minf(w, max_width if max_width > 0 else w)
	draw_string(font, start, value, HORIZONTAL_ALIGNMENT_LEFT, max_width, font_size, color)

func _paragraph(value: String, p: Vector2, width: float, font_size: int = 18, color: Color = CREAM) -> void:
	var font = ThemeDB.fallback_font
	var line := ""
	var y = p.y
	for word in value.split(" "):
		var test = word if line.is_empty() else line + " " + word
		if font.get_string_size(test, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > width and not line.is_empty():
			_label(line, Vector2(p.x, y), font_size, color)
			y += font_size + 5
			line = word
		else:
			line = test
	_label(line, Vector2(p.x, y), font_size, color)

func _panel(rect: Rect2, color: Color = PANEL) -> void:
	draw_rect(rect, color)
	draw_rect(rect, GOLD.darkened(0.5), false, 2)

func _button(rect: Rect2, label: String, action: String, active: bool = true) -> void:
	var color := Color("415b66") if active else Color("343a4d")
	if active and action == selection:
		color = Color("82673e")
	draw_rect(rect, color)
	draw_rect(rect, GOLD if active else Color("6a6e83"), false, 2)
	if active and clickable_buttons.size() == focus and not grid_focus:
		draw_rect(rect.grow(3), Color("fff5c6"), false, 2)
	_label(label, Vector2(rect.position.x + rect.size.x / 2.0, rect.position.y + rect.size.y / 2.0 + 6), 16, CREAM if active else Color("9a9bac"), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 6)
	if active:
		clickable_buttons.append({"rect": rect, "action": action})

func _draw_menu() -> void:
	draw_texture_rect(TITLE_HERO, Rect2(0, 0, WIDTH, HEIGHT), false)
	draw_rect(Rect2(0, 0, 408, HEIGHT), Color(0.025, 0.075, 0.09, 0.84))
	draw_texture_rect(TITLE_LOGO, Rect2(20, 27, 368, 184), false)
	_button(Rect2(42, 240, 324, 50), "JOGAR ONE-SHOT", "start")
	_button(Rect2(42, 307, 324, 45), "CAMPANHA · expansão futura", "campaign", false)
	_button(Rect2(42, 369, 324, 45), "SAIR", "quit")
	_label("V1.0 alpha.4", Vector2(204, 470), 14, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	_label("F11 / View: tela cheia", Vector2(204, 497), 14, CREAM, HORIZONTAL_ALIGNMENT_CENTER)

func _city_backdrop() -> void:
	draw_rect(Rect2(0,0,960,540), Color("20233c"))
	draw_rect(Rect2(0,284,960,256), Color("252d3c"))
	draw_circle(Vector2(795,79), 32, Color("e3ce96"))
	for i in range(10):
		var x = i * 104.0
		var roof = 165.0 + (i%3)*25
		draw_rect(Rect2(x,roof+50,94,210), Color("394252"))
		_poly(PackedVector2Array([Vector2(x-5,roof+52),Vector2(x+47,roof),Vector2(x+99,roof+52)]),Color("6d4750"))
		for j in range(2):
			draw_rect(Rect2(x+14+j*44,roof+72,18,26), Color("c68b55"))
			draw_rect(Rect2(x+21+j*44,roof+72,4,26), Color("394252"))
		draw_rect(Rect2(x+36,roof+121,26,70), Color("202333"))

func _draw_setup() -> void:
	_label("MONTE O GRUPO", Vector2(40,45), 30,GOLD)
	_label("Quatro aventureiros. Atributos apenas dos personagens.", Vector2(40,76),17)
	for i in range(4):
		var x = 25.0+i*233
		var race = char_db.races[race_ids[i]]
		var role = char_db.classes[class_ids[i]]
		_panel(Rect2(x,100,216,345))
		_pixel_person(Vector2(x+108,190),HERO_COLORS[i],class_ids[i],false,2)
		_label(["Brina","Téo","Lina","Eron"][i],Vector2(x+108,213),20,CREAM,HORIZONTAL_ALIGNMENT_CENTER)
		_button(Rect2(x+10,230,196,39), "Raça: "+race.name, "race"+str(i))
		_button(Rect2(x+10,277,196,39), "Classe: "+role.name, "class"+str(i))
		_label("PV %d  CA %d  MOV %d" % [int(role.hp+race.hp),int(role.ac+race.ac),int(role.speed+race.speed)],Vector2(x+12,338),15,GOLD)
		var stats: Array = role.stats
		_label("FOR %d  DES %d  CON %d" %[int(stats[0]+race.stats[0]),int(stats[1]+race.stats[1]),int(stats[2]+race.stats[2])],Vector2(x+12,365),13)
		_label("INT %d  SAB %d  CAR %d" %[int(stats[3]+race.stats[3]),int(stats[4]+race.stats[4]),int(stats[5]+race.stats[5])],Vector2(x+12,390),13)
		_label("PM %d · alcance %d" %[role.mp,role.range],Vector2(x+12,418),14)
	_button(Rect2(26,465,148,45),"Voltar","menu")
	_button(Rect2(327,465,306,45),"COMEÇAR SESSÃO","session")
	_label("Clique para alternar raça e classe.",Vector2(930,500),13,CREAM,HORIZONTAL_ALIGNMENT_RIGHT)

func _create_story(replay: int = 0) -> void:
	seed_value = replay if replay > 0 else int(rng.randi_range(1,2147483647))
	rng.seed = seed_value
	story = StoryGenerator.new().generate(seed_value)
	session_number += 1
	phase = 0
	prepared = false
	decision = ""
	outcome = ""
	session_xp = 0
	session_coins = 0
	_make_party()

func _make_party() -> void:
	party.clear()
	for i in range(4):
		var c = char_db.classes[class_ids[i]]
		var r = char_db.races[race_ids[i]]
		var stats = []
		for j in range(6):
			stats.append(int(c.stats[j]+r.stats[j]))
		party.append({"id":"hero%d"%i,"name":["Brina","Téo","Lina","Eron"][i],"class":c.name,"class_id":class_ids[i],"race":r.name,"skills":c.skills,"stats":stats,"hp":int(c.hp+r.hp),"max_hp":int(c.hp+r.hp),"ac":int(c.ac+r.ac),"attack":int(c.attack+r.attack),"damage":int(c.damage),"speed":int(c.speed+r.speed),"range":int(c.range),"initiative":int(c.initiative+r.initiative),"mp":int(c.mp),"max_mp":int(c.mp),"moved":false,"acted":false,"position":Vector2i(0,i+2),"is_enemy":false})

func _draw_table() -> void:
	_label(story.title, Vector2(26,38), 28,GOLD)
	_label("Malpetrim  |  sessão %d  |  semente %d" % [session_number,seed_value],Vector2(28,64),14)
	_panel(Rect2(26,82,908,192),Color("2b3743"))
	draw_rect(Rect2(82,138,798,101),Color("654935"))
	draw_rect(Rect2(82,138,798,6),Color("b28a5f"))
	for i in range(4):
		var x = 195.0+i*190
		_pixel_person(Vector2(x,223),HERO_COLORS[i],class_ids[i],false,1.5)
		_label(party[i].name+" · "+party[i]["class"],Vector2(x,260),13,CREAM,HORIZONTAL_ALIGNMENT_CENTER)
	_pixel_person(Vector2(480,143),Color("b48764"),2,false,1.6)
	_label("Mestre",Vector2(480,105),14,GOLD,HORIZONTAL_ALIGNMENT_CENTER)
	_panel(Rect2(26,286,908,239))
	if phase == 0:
		_label(story.client+"  •  "+story.location,Vector2(48,316),17,GOLD)
		_paragraph(story.hook+" "+story.detail,Vector2(48,346),855,19)
		_paragraph(story.complication,Vector2(48,397),855,16)
		_button(Rect2(48,456,420,46),"Investigar pistas (INT)","investigate")
		_button(Rect2(490,456,420,46),"Negociar informações (CAR)","negotiate")
	else:
		_label("O mestre revela a complicação",Vector2(48,316),18,GOLD)
		_paragraph(outcome,Vector2(48,346),855,17)
		_paragraph(story.twist,Vector2(48,393),855,18)
		_label("Objetivo: "+story.goal,Vector2(48,445),16,GOLD)
		_button(Rect2(650,459,260,45),"ENTRAR EM COMBATE","battle")

func _decide(kind: String) -> void:
	decision = kind
	var stat_index = 3 if kind == "investigate" else 5
	var best := 10
	for hero in party:
		best = maxi(best,int(hero.stats[stat_index]))
	var roll = rng.randi_range(1,20)
	var mod = floori((best-10)/2.0)
	prepared = roll + mod >= int(story.dc)
	outcome = "%s: d20 %d + %d = %d (CD %d). %s" % ["Investigação" if kind=="investigate" else "Negociação",roll,mod,roll+mod,story.dc,"O grupo chega preparado: um inimigo a menos." if prepared else "O grupo foi descoberto: haverá reforço."]
	phase = 1
	focus = 0

func _new_battle() -> void:
	mode = "battle"
	selection = ""
	round_number = 1
	turn_index = 0
	log_lines.clear()
	cells.clear()
	obstacles.clear()
	for y in range(GRID):
		var row: Array = []
		for x in range(GRID):
			var h = 0 if x<2 or x>5 or y in [0,3,4,7] else rng.randi_range(0,1)
			row.append(h)
			if x in [3,4] and y in [1,2,5,6] and rng.randf()<0.32:
				obstacles[Vector2i(x,y)] = true
		cells.append(row)
	enemies.clear()
	var count = 3 if prepared else 5
	for i in range(count):
		var hp = 12+2*i
		enemies.append({"id":"enemy%d"%i,"name":story.foes[i],"class":"Inimigo","class_id":i%4,"hp":hp,"max_hp":hp,"ac":12+i%3,"attack":4+i%2,"damage":6+i%3,"speed":3,"range":3 if i%3==0 else 1,"initiative":1+i%3,"mp":0,"max_mp":0,"moved":false,"acted":false,"position":Vector2i(6+i%2,1+i),"is_enemy":true})
	for i in range(party.size()):
		party[i]["hp"] = party[i]["max_hp"]
		party[i]["position"] = Vector2i(0,2+i)
		party[i]["mp"] = party[i]["max_mp"]
	var combined: Array[Dictionary] = []
	for actor in party + enemies:
		actor["roll"] = rng.randi_range(1,20)+actor["initiative"]
		combined.append(actor)
	combined.sort_custom(func(a: Dictionary,b: Dictionary)->bool: return a.roll>b.roll if a.roll!=b.roll else a.id<b.id)
	initiative = combined
	_log("Iniciativa rolada. "+story.goal)
	_begin_turn()

func _actor() -> Dictionary:
	return initiative[turn_index]

func _alive(a: Dictionary) -> bool:
	return int(a["hp"]) > 0

func _begin_turn() -> void:
	if mode != "battle" or _check_end():
		return
	while not _alive(_actor()):
		turn_index += 1
		if turn_index >= initiative.size():
			turn_index=0
			round_number+=1
		if round_number>MAX_ROUNDS:
			_finish(false)
			return
	_actor()["moved"]=false
	_actor()["acted"]=false
	selection=""
	focus=0
	grid_focus=false
	hovered_cell=_actor().position
	reachable_cache=_reachable(_actor())
	if _actor().is_enemy:
		if test_mode:
			_enemy_ai()
		else:
			enemy_pending=true
			await get_tree().create_timer(0.30).timeout
			enemy_pending=false
			if mode=="battle" and _actor().is_enemy:
				_enemy_ai()
	queue_redraw()

func _end_turn() -> void:
	if mode!="battle":
		return
	turn_index+=1
	if turn_index>=initiative.size():
		turn_index=0
		round_number+=1
	if round_number>MAX_ROUNDS:
		_finish(false)
	else:
		_begin_turn()

func _check_end() -> bool:
	if enemies.all(func(a: Dictionary) -> bool: return not _alive(a)):
		_finish(true)
		return true
	if party.all(func(a: Dictionary) -> bool: return not _alive(a)):
		_finish(false)
		return true
	return false

func _finish(win: bool) -> void:
	mode="end"
	won=win
	grid_focus=false
	focus=0
	if win:
		session_xp=30+enemies.size()*10
		session_coins=int(story.reward)
		xp+=session_xp
		coins+=session_coins
		stage_message=story.ending
	else:
		stage_message="O grupo recua sem completar a missão. O mestre promete que a cidade terá outras histórias."
	queue_redraw()

func _draw_end() -> void:
	_city_backdrop()
	_label("VITÓRIA" if won else "RECUADA",Vector2(480,105),40,GOLD,HORIZONTAL_ALIGNMENT_CENTER)
	_panel(Rect2(118,145,724,355))
	_label(story.title,Vector2(480,182),25,GOLD,HORIZONTAL_ALIGNMENT_CENTER)
	_paragraph(stage_message,Vector2(145,224),670,19)
	_label("Sessão: +%d XP  |  +%d tibares" %[session_xp,session_coins],Vector2(480,302),19,GOLD,HORIZONTAL_ALIGNMENT_CENTER)
	_label("Semente %d  |  Total nesta execução: %d XP" %[seed_value,xp],Vector2(480,335),15,CREAM,HORIZONTAL_ALIGNMENT_CENTER)
	_button(Rect2(145,370,318,45),"Nova one-shot","start")
	_button(Rect2(494,370,320,45),"Repetir semente","replay")
	_button(Rect2(340,438,280,42),"Menu principal","menu")

func _iso(cell: Vector2i) -> Vector2:
	return Vector2(377 + (cell.x - cell.y) * TILE_W / 2.0, 200 + (cell.x + cell.y) * TILE_H / 2.0 - _height(cell) * 12)

func _height(cell: Vector2i) -> int:
	return int(cells[cell.y][cell.x]) if cell.x >= 0 and cell.y >= 0 and cell.x < GRID and cell.y < GRID else 0

func _poly(points: PackedVector2Array, c: Color) -> void:
	draw_colored_polygon(points, c)

func _draw_tile(cell: Vector2i) -> void:
	var p := _iso(cell)
	var h := _height(cell)
	var top := PackedVector2Array([p + Vector2(0, -TILE_H / 2), p + Vector2(TILE_W / 2, 0), p + Vector2(0, TILE_H / 2), p + Vector2(-TILE_W / 2, 0)])
	var palettes = {"dock":["695c48","796a50"],"market":["77624e","826c55"],"alley":["586274","646b78"],"courtyard":["526d62","5c786a"],"warehouse":["69584e","746052"],"stairs":["666679","737286"]}
	var palette = palettes.get(story.terrain,["526d62","5c786a"])
	var color = Color(palette[(cell.x+cell.y)%2])
	if cell == hovered_cell:
		color = Color("9b9e67")
	if h > 0:
		_poly(PackedVector2Array([top[1], top[2], top[2] + Vector2(0, h*12), top[1] + Vector2(0, h*12)]), Color("384b45"))
		_poly(PackedVector2Array([top[2], top[3], top[3] + Vector2(0, h*12), top[2] + Vector2(0, h*12)]), Color("2b413d"))
	_poly(top, color)
	for i in range(4):
		draw_line(top[i], top[(i + 1) % 4], Color("243e3e"), 1.2)
	if obstacles.has(cell):
		draw_rect(Rect2(p+Vector2(-13,-22),Vector2(26,22)),Color("70533d"))
		draw_rect(Rect2(p+Vector2(-13,-22),Vector2(26,22)),Color("d4a16d"),false,2)
	if selection != "" and not _actor()["is_enemy"]:
		var valid := _can_target(cell, selection)
		if valid:
			_poly(top, Color(0.2, 0.7, 0.8, 0.22) if selection == "move" else Color(1.0, 0.3, 0.3, 0.25))

func _pixel_person(p: Vector2,c: Color,role: int,enemy: bool,scale_factor: float=1.0) -> void:
	# Original, chunky articulated pixel shapes. P is the foot position.
	var shapes = [
		[-8,-10,6,10,Color("171b2d")], [2,-10,6,10,Color("171b2d")],
		[-11,-28,22,19,c.darkened(.18)], [-8,-27,16,13,c],
		[-8,-41,16,15,Color("201e2a")], [-6,-38,12,10,Color("e0b287")],
		[-5,-34,2,3,Color("222238")], [3,-34,2,3,Color("222238")],
		[-14,-24,5,12,c.lightened(.15)], [9,-24,5,12,c.darkened(.22)]
	]
	for d in shapes:
		draw_rect(Rect2(p+Vector2(d[0],d[1])*scale_factor,Vector2(d[2],d[3])*scale_factor),d[4])
	match role:
		0:
			draw_rect(Rect2(p+Vector2(14,-30)*scale_factor,Vector2(3,27)*scale_factor),Color("d8d7ba"))
			draw_rect(Rect2(p+Vector2(-16,-22)*scale_factor,Vector2(9,13)*scale_factor),Color("a68b63"))
		1:
			draw_rect(Rect2(p+Vector2(-9,-42)*scale_factor,Vector2(18,8)*scale_factor),c.darkened(.5))
		2:
			draw_rect(Rect2(p+Vector2(14,-41)*scale_factor,Vector2(3,36)*scale_factor),Color("bba16e"))
			draw_rect(Rect2(p+Vector2(11,-46)*scale_factor,Vector2(9,9)*scale_factor),c.lightened(.45))
		3:
			draw_rect(Rect2(p+Vector2(14,-30)*scale_factor,Vector2(3,25)*scale_factor),Color("bdad8b"))
			draw_rect(Rect2(p+Vector2(9,-35)*scale_factor,Vector2(13,9)*scale_factor),Color("d4bd7f"))
	if enemy:
		draw_rect(Rect2(p+Vector2(-8,-40)*scale_factor,Vector2(16,6)*scale_factor),Color("7a3541"))

func _draw_actor(unit: Dictionary) -> void:
	if not _alive(unit):
		return
	var p = _iso(unit.position)
	var c: Color = Color("d76c72") if unit.is_enemy else HERO_COLORS[int(str(unit.id).right(1))]
	draw_ellipse_custom(p+Vector2(0,4),14,5,Color(0,0,0,.42))
	if unit==_actor():
		draw_arc(p+Vector2(0,4),18,0,TAU,32,GOLD,2)
	_pixel_person(p,c,int(unit.class_id),bool(unit.is_enemy),.78)
	draw_rect(Rect2(p+Vector2(-15,-44),Vector2(30,4)),Color("421f28"))
	draw_rect(Rect2(p+Vector2(-15,-44),Vector2(30*float(unit.hp)/float(unit.max_hp),4)),Color("8ed18f"))

func draw_ellipse_custom(mid: Vector2, rx: float, ry: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(17):
		var angle := TAU * i / 16.0
		points.append(mid + Vector2(cos(angle) * rx, sin(angle) * ry))
	_poly(points, color)

func _draw_battle() -> void:
	_label(story.location,Vector2(22,31),23,GOLD)
	_label("Rodada %d · %s" %[round_number,story.goal],Vector2(22,57),15)
	_panel(Rect2(12,77,680,392),Color("172b34"))
	for layer in range(GRID*2-1):
		for x in range(GRID):
			var y=layer-x
			if y>=0 and y<GRID:
				_draw_tile(Vector2i(x,y))
	var sorted = (party+enemies).duplicate()
	sorted.sort_custom(func(a,b): return a.position.x+a.position.y<b.position.x+b.position.y)
	for unit in sorted:
		_draw_actor(unit)
	_panel(Rect2(705,15,244,511))
	var act=_actor()
	_label("INICIATIVA",Vector2(721,38),15,GOLD)
	var y=57
	for j in range(initiative.size()):
		var a=initiative[(turn_index+j)%initiative.size()]
		if _alive(a):
			_label(("%s  %d/%d" %[a.name,a.hp,a.max_hp]),Vector2(720,y),13,GOLD if j==0 else CREAM)
			y+=16
	_label(act.name+" · "+act["class"],Vector2(720,223),17,GOLD)
	_label("PV %d/%d   PM %d/%d" %[act.hp,act.max_hp,act.mp,act.max_mp],Vector2(720,245),14)
	_label("CA %d · MOV %d · Alcance %d" %[act.ac,act.speed,act.range],Vector2(720,265),13)
	if not act.is_enemy:
		_button(Rect2(718,277,108,34),"Mover","move",not act.moved)
		_button(Rect2(831,277,106,34),"Atacar","attack",not act.acted)
		for i in range(2):
			var sk=act.skills[i]
			_button(Rect2(718,318+40*i,219,35),sk.name+" (%d PM)"%sk.cost,"skill"+str(i),not act.acted and act.mp>=sk.cost)
		_button(Rect2(718,401,219,35),"Encerrar turno","endturn")
		if selection.begins_with("skill"):
			_paragraph(_skill(act,selection).description,Vector2(720,458),210,13,GOLD)
		else:
			var target=_occupant(hovered_cell)
			if not target.is_empty():
				_label(target.name+" · PV %d/%d" %[target.hp,target.max_hp],Vector2(720,458),13,GOLD)
				_label("CA %d · distância %d" %[target.ac,_distance(act.position,target.position)],Vector2(720,477),13)
				if target.is_enemy:
					var bonus = int(act.attack) + _height(act.position) - _height(target.position) + (2 if _flank(act,target) else 0)
					var chance = clampi(21 + bonus - int(target.ac), 1, 19) * 5
					_label("Acerto básico: %d%%" % chance,Vector2(720,497),13,GOLD)
	else:
		_label("Inimigo agindo...",Vector2(720,300),14)
	_label("REGISTRO",Vector2(22,489),13,GOLD)
	for i in range(mini(2,log_lines.size())):
		_label(log_lines[log_lines.size()-1-i],Vector2(100,490+i*19),13,CREAM,HORIZONTAL_ALIGNMENT_LEFT,585)
	_label("Setas / D-pad: cursor   Enter / A: confirmar   Esc / B: voltar",Vector2(21,532),12)

func _distance(a: Vector2i, b: Vector2i) -> int:
	return abs(a.x - b.x) + abs(a.y - b.y)

func _occupant(cell: Vector2i) -> Dictionary:
	for actor in party + enemies:
		if _alive(actor) and actor["position"] == cell:
			return actor
	return {}

func _inside(cell:Vector2i)->bool:
	return cell.x>=0 and cell.y>=0 and cell.x<GRID and cell.y<GRID

func _reachable(act: Dictionary)->Dictionary:
	var origin: Vector2i = act.position
	var dist={origin:0}
	var pending=[origin]
	while not pending.is_empty():
		var current:Vector2i=pending.pop_front()
		if dist[current]>=act.speed:
			continue
		for direction in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var n:Vector2i=current+direction
			if not _inside(n) or dist.has(n) or obstacles.has(n) or not _occupant(n).is_empty() or absi(_height(n)-_height(current))>1:
				continue
			dist[n]=dist[current]+1
			pending.append(n)
	dist.erase(origin)
	return dist

func _los(a:Vector2i,b:Vector2i)->bool:
	var steps=maxi(absi(a.x-b.x),absi(a.y-b.y))
	for i in range(1,steps):
		var q=Vector2i(Vector2(a).lerp(Vector2(b),float(i)/steps).round())
		if obstacles.has(q) or _height(q)>maxi(_height(a),_height(b)):
			return false
	return true

func _skill(act:Dictionary,kind:String)->Dictionary:
	if kind.begins_with("skill"):
		return act.skills[int(kind.right(1))]
	return {"kind":"basic","range":act.range,"cost":0,"name":"Ataque"}

func _can_target(cell:Vector2i,kind:String)->bool:
	if not _inside(cell) or kind=="":
		return false
	var act=_actor()
	if kind=="move":
		return not act.moved and reachable_cache.has(cell)
	if act.acted:
		return false
	var spec=_skill(act,kind)
	if act.mp<spec.cost:
		return false
	var target=_occupant(cell)
	if target.is_empty():
		return false
	if spec.kind=="heal":
		if target.is_enemy!=act.is_enemy or target.hp>=target.max_hp:
			return false
	elif target.is_enemy==act.is_enemy:
		return false
	return _distance(act.position,cell)<=spec.range and absi(_height(act.position)-_height(cell))<=1 and _los(act.position,cell)

func _flank(attacker:Dictionary,target:Dictionary)->bool:
	if _distance(attacker.position,target.position)!=1:
		return false
	var other=_occupant(target.position+(target.position-attacker.position))
	return not other.is_empty() and other.is_enemy==attacker.is_enemy

func _hit(attacker:Dictionary,target:Dictionary,spec:Dictionary)->void:
	var roll=rng.randi_range(1,20)
	var bonus=int(attacker.attack)+(_height(attacker.position)-_height(target.position))
	if _flank(attacker,target):
		bonus+=2
	if spec.kind=="heavy":
		bonus+=2
	var guaranteed=spec.kind in ["magic","area"]
	if not guaranteed and (roll==1 or (roll!=20 and roll+bonus<int(target.ac))):
		_log("%s errou %s (d20 %d)." %[attacker.name,target.name,roll])
		return
	var damage=rng.randi_range(2,int(attacker.damage))
	match spec.kind:
		"heavy": damage+=5
		"sneak": damage+=7 if _flank(attacker,target) else 3
		"magic": damage+=4
		"area": damage+=2
	if roll==20 and not guaranteed: damage*=2
	target.hp=maxi(0,int(target.hp)-damage)
	_log("%s → %s: %d dano%s" %[attacker.name,target.name,damage," (crítico)" if roll==20 and not guaranteed else ""])

func _act_on(cell:Vector2i)->void:
	if not _can_target(cell,selection):
		return
	var act=_actor()
	if selection=="move":
		act.position=cell
		act.moved=true
		reachable_cache={}
		_log(act.name+" se moveu.")
	else:
		var target=_occupant(cell)
		var spec=_skill(act,selection)
		act.mp-=spec.cost
		act.acted=true
		if spec.kind=="heal":
			var amount=mini(int(target.max_hp-target.hp),rng.randi_range(1,8)+4)
			target.hp+=amount
			_log("Cura em %s: +%d PV" %[target.name,amount])
		elif spec.kind=="area":
			for foe in enemies:
				if _alive(foe) and _distance(foe.position,cell)<=1:
					_hit(act,foe,spec)
		else:
			_hit(act,target,spec)
		if _check_end(): return
	grid_focus=false
	selection=""
	focus=0
	if act.acted and act.moved:
		_end_turn()
	queue_redraw()

func _enemy_ai()->void:
	var enemy=_actor()
	var candidates=party.filter(func(a):return _alive(a))
	if candidates.is_empty():
		_check_end()
		return
	candidates.sort_custom(func(a,b):return _distance(enemy.position,a.position)<_distance(enemy.position,b.position))
	var target:Dictionary=candidates[0]
	var can_hit=func(pos:Vector2i,t:Dictionary):return _distance(pos,t.position)<=enemy.range and _los(pos,t.position)
	if not can_hit.call(enemy.position,target):
		var best:Vector2i=enemy.position
		var score=10000
		for pos in _reachable(enemy):
			var v=_distance(pos,target.position)*3
			if can_hit.call(pos,target): v-=20
			if v<score: 
				best=pos
				score=v
		enemy.position=best
	for hero in candidates:
		if can_hit.call(enemy.position,hero):
			_hit(enemy,hero,{"kind":"basic"})
			if not _check_end(): _end_turn()
			return
	_log(enemy.name+" avançou.")
	if not _check_end(): _end_turn()

func _log(s: String) -> void:
	log_lines.append(s)
	if log_lines.size() > 30:
		log_lines.pop_front()

func _cell_at(p: Vector2) -> Vector2i:
	var best := Vector2i(-1, -1)
	var nearest := 1e9
	for y in range(GRID):
		for x in range(GRID):
			var cell := Vector2i(x, y)
			var delta := p - _iso(cell)
			var metric: float = abs(delta.x) / (TILE_W / 2.0) + abs(delta.y) / (TILE_H / 2.0)
			if metric <= 1.0 and metric < nearest:
				nearest = metric
				best = cell
	return best

func _input(event:InputEvent)->void:
	if event is InputEventMouseMotion and mode=="battle":
		hovered_cell=_cell_at(event.position)
		queue_redraw()
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		for b in clickable_buttons:
			if b.rect.has_point(event.position):
				_on_button(b.action)
				return
		if mode=="battle" and not _actor().is_enemy:
			_act_on(_cell_at(event.position))
	var key=0
	if event is InputEventKey and event.pressed and not event.echo:
		key=event.keycode
	elif event is InputEventJoypadButton and event.pressed:
		key={JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_BACK:KEY_F11,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT}.get(event.button_index,0)
	if key==0:return
	if key==KEY_F11:
		var fullscreen := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if fullscreen else DisplayServer.WINDOW_MODE_FULLSCREEN)
		queue_redraw()
		return
	if key==KEY_ESCAPE:
		if grid_focus:
			grid_focus=false
			selection=""
		elif mode in ["setup","end"]:
			_on_button("menu")
	elif key==KEY_ENTER or key==KEY_SPACE:
		if grid_focus and mode=="battle" and not _actor().is_enemy:
			_act_on(hovered_cell)
		elif not clickable_buttons.is_empty():
			_on_button(clickable_buttons[clampi(focus,0,clickable_buttons.size()-1)].action)
	elif key in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT]:
		if grid_focus:
			var delta:Vector2i={KEY_UP:Vector2i.UP,KEY_DOWN:Vector2i.DOWN,KEY_LEFT:Vector2i.LEFT,KEY_RIGHT:Vector2i.RIGHT}[key]
			hovered_cell=Vector2i(clampi(hovered_cell.x+delta.x,0,GRID-1),clampi(hovered_cell.y+delta.y,0,GRID-1))
		elif not clickable_buttons.is_empty():
			focus=posmod(focus+(1 if key in [KEY_DOWN,KEY_RIGHT] else -1),clickable_buttons.size())
	queue_redraw()

func _on_button(action:String)->void:
	if action.begins_with("race"):
		var i=int(action.right(1))
		race_ids[i]=(race_ids[i]+1)%char_db.races.size()
	elif action.begins_with("class"):
		var i=int(action.right(1))
		class_ids[i]=(class_ids[i]+1)%char_db.classes.size()
	else:
		focus=0
		match action:
			"start": mode="setup"
			"session":
				_create_story()
				mode="table"
			"replay":
				_create_story(seed_value)
				mode="table"
			"menu": mode="menu"
			"quit": get_tree().quit()
			"investigate","negotiate": _decide(action)
			"battle": _new_battle()
			"move","attack","skill0","skill1":
				if mode=="battle" and not _actor().is_enemy:
					if action=="move" and _actor().moved: return
					if action!="move" and _actor().acted: return
					selection=action
					grid_focus=true
					hovered_cell=_actor().position
			"endturn":
				if mode=="battle" and not _actor().is_enemy: _end_turn()
	queue_redraw()
