extends Control

# Shared battle and session state for the game UI.
const GRID := 8
const MAX_ROUNDS := 30
const StoryGenerator = preload("res://scripts/story_generator.gd")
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

var encounter: String = "oneshot"
var approach: String = ""
var paused_game := false
var danger_cells: Array[Vector2i] = []
var boss_hint := ""
var traps: Dictionary = {}
var floor_effects: Dictionary = {}
var _ai_wait := 0.0
var _ai_stage := 0
var _vault_turn := 0
var _last_coin := 0

const DIRECTIONS := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
const AUTO_HITS := ["magic", "area", "drain", "fire", "frost", "slow"]
const SUPPORT := ["heal", "guard", "shield", "summon", "rally"]

# UI hooks. Effects never drive simulation, so tests and enemy turns are deterministic.
func _fx(_from_cell: Vector2i, _to_cell: Vector2i, _kind: String, _label: String) -> void:
	pass

func _finish(win: bool) -> void:
	mode = "end"
	won = win
	grid_focus = false
	focus = 0

# Extension point for the bestiary. Stats are final by the time this runs.
func _foe_ready(_foe:Dictionary) -> void:
	pass

func _new_battle() -> void:
	mode = "battle"
	selection = ""
	round_number = 1
	turn_index = 0
	paused_game = false
	enemy_pending = false
	_ai_wait = 0
	_ai_stage = 0
	_vault_turn = 0
	_last_coin = 0
	boss_hint = ""
	danger_cells.clear()
	log_lines.clear()
	cells.clear()
	obstacles.clear()
	traps.clear()
	floor_effects.clear()
	enemies.clear()
	initiative.clear()
	_build_grid()
	for i in range(party.size()):
		var hero := party[i]
		hero.hp = clampi(int(hero.get("hp",hero.max_hp)),0,hero.max_hp) if encounter=="city" else hero.max_hp
		hero.mp = clampi(int(hero.get("mp",hero.max_mp)),0,hero.max_mp) if encounter=="city" else hero.max_mp
		hero.position = Vector2i(0, 2 + i)
		hero.moved = false
		hero.acted = false
		hero.is_boss = false
		hero.is_coin = false
		hero.shield_source = ""
		for key in ["rooted", "slow", "shield", "poison", "burn", "mark", "rally", "summon", "stride"]:
			hero[key] = 0
		if encounter=="city" and hero.get("sick",false):
			hero.poison = 2
	if encounter == "market":
		_spawn_foe("Troco", Vector2i(4, 3), 15, 11, 3, 5, 3, 1, true)
		_spawn_foe("Gorjeta", Vector2i(6, 5), 18, 11, 4, 5, 3, 1, true)
		_spawn_foe("Cobre", Vector2i(6, 2), 15, 10, 3, 4, 3, 3, true)
		_log("Cerque as três pilhas de moedas. Mova e ataque em qualquer ordem.")
	elif encounter == "boss":
		if approach == "boat":
			for i in range(party.size()):
				party[i].position = [Vector2i(4, 3), Vector2i(6, 3), Vector2i(2, 4), Vector2i(3, 4)][i]
		_spawn_foe("Cofre Faminto", Vector2i(5, 3), 92, 9 if approach == "weak" else 13, 6, 8, 2, 1, false, true)
		if approach != "weak":
			enemies[0].resistances = ["fire"]
		_spawn_foe("Troco", Vector2i(6, 6), 13, 11, 3, 5, 3, 1, true)
		_spawn_foe("Gorjeta", Vector2i(6, 1), 13, 11, 3, 5, 3, 1, true)
		_log("O fecho está solto! O Cofre perde 4 de CA." if approach == "weak" else ("O barqueiro deixou o grupo em posição de flanco." if approach == "boat" else "O Cofre avista vocês na porta. Vigiem o chão!"))
	elif encounter=="city":
		var rank := maxi(0, int(party[0].level)-1)
		var threat := clampi(int(story.get("difficulty",1)),1,5)-1
		for i in mini(5,story.foes.size()):
			var leader:bool = i==0 and story.get("boss",false)
			var shoot:bool = not leader and i%3==0
			_spawn_foe(story.foes[i], Vector2i(6+i%2,1+i), 10 + 2*i + rank + threat*3 + (18+rank if leader else 0),
				10 + rank/4 + i%3 + threat/2, 3 + rank/4 + threat/2, 4 + rank/3 + threat + int(leader),
				3, 3 if shoot else 1)
			var unit:=enemies.back() as Dictionary
			unit.level = rank + 1 + threat
			unit.elite = leader
			unit.initiative += rank/5
			if leader:
				unit["class"] = "Chefe"
		_log("Ameaça %d · %s" % [threat+1,story.get("goal","Vença os inimigos.")])
	else:
		# One-shot tiers mirror player level without scaling away gear or racial bonuses.
		var level := clampi(int(party[0].get("level", 1)), 1, 30)
		var growth := level - 1
		for i in range(3 if prepared else 5):
			_spawn_foe(story.foes[i], Vector2i(6 + i % 2, 1 + i),
				12 + 2 * i + floori(growth * 1.4), 12 + i % 3 + growth / 3,
				4 + i % 2 + growth / 4, 6 + i % 3 + growth / 2, 3, 3 if i % 3 == 0 else 1)
			enemies.back().initiative += growth / 5
			enemies.back().level = level
			if i == 1 and level >= 5:
				enemies.back().resistances = ["frost"]
			if i == 2 and level >= 10:
				enemies.back().resistances = ["poison"]
		_log("Iniciativa rolada. " + str(story.get("goal", "Vença os inimigos.")))
	for foe in enemies:
		_foe_ready(foe)
	for actor in party + enemies:
		actor.roll = rng.randi_range(1, 20) + int(actor.initiative)
		# The learning fight opens on a hero, with a guaranteed route to the first target.
		if encounter == "market" and actor.id == "hero0":
			actor.roll += 30
		initiative.append(actor)
	initiative.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return a.roll > b.roll if a.roll != b.roll else a.id < b.id)
	_begin_turn()

func _build_grid() -> void:
	for y in range(GRID):
		var row: Array = []
		for x in range(GRID):
			var h := 0
			if encounter == "market":
				h = int(y <= 1 and x >= 3 or y >= 6 and x <= 3)
			elif encounter == "boss":
				h = int(x >= 5 and y >= 2 and y <= 4)
			elif x >= 2 and x <= 5 and y not in [0, 3, 4, 7]:
				h = rng.randi_range(0, 1)
				if x in [3, 4] and rng.randf() < 0.32:
					obstacles[Vector2i(x, y)] = true
			row.append(h)
		cells.append(row)
	if encounter == "market":
		for p in [Vector2i(2, 1), Vector2i(3, 5), Vector2i(5, 2)]:
			obstacles[p] = true
	elif encounter == "boss":
		for p in [Vector2i(2, 1), Vector2i(2, 6), Vector2i(4, 5), Vector2i(4, 1)]:
			obstacles[p] = true
		for p in [Vector2i(3, 2), Vector2i(5, 5)]:
			traps[p] = true
	else:
		for p in [Vector2i(2, 2), Vector2i(5, 5)]:
			traps[p] = true

func _spawn_foe(title: String, pos: Vector2i, life: int, armor: int, aim: int, power: int, pace: int, reach: int, coin: bool = false, vault: bool = false) -> void:
	var index := enemies.size()
	var actor := {
		"id":"enemy%d" % index, "name":title, "class":"Cofre" if vault else ("Tibares" if coin else "Inimigo"),
		"class_id":index % 4, "hp":life, "max_hp":life, "ac":armor, "attack":aim,
		"damage":power, "speed":pace, "range":reach, "initiative":1 + index % 3, "mp":0, "max_mp":0,
		"moved":false, "acted":false, "position":pos, "is_enemy":true, "is_coin":coin, "is_boss":vault,
		"poison":0, "slow":0, "shield":0, "rooted":0, "burn":0, "rally":0, "mark":0, "summon":0,
		"elite":false, "enraged":false, "vulnerabilities":[], "stride":0, "skills":[], "resistances":[], "roll":0, "level":2 if encounter == "boss" else 1
	}
	enemies.append(actor)

func _actor() -> Dictionary:
	if initiative.is_empty() or turn_index >= initiative.size():
		return {}
	return initiative[turn_index]

func _alive(actor: Dictionary) -> bool:
	return int(actor.get("hp", 0)) > 0

func _advance_index() -> void:
	turn_index += 1
	if turn_index >= initiative.size():
		turn_index = 0
		round_number += 1
		for p in floor_effects.keys():
			if floor_effects[p].expiry < round_number:
				floor_effects.erase(p)

func _begin_turn() -> void:
	enemy_pending = false
	if mode != "battle" or _check_end():
		return
	while true:
		if round_number > MAX_ROUNDS:
			_finish(false)
			return
		var next := _actor()
		for ally in party:
			if ally.shield_source == next.id:
				ally.shield = 0
				ally.shield_source = ""
		if _alive(next):
			if next.burn > 0:
				next.burn -= 1
				_apply_loss(next, 2, next.position, "fire", "Chamas")
				if _check_end():return
			if _alive(next) and next.poison > 0:
				next.poison -= 1
				_apply_loss(next, 2, next.position, "poison", "Veneno")
				if _check_end():
					return
			if _alive(next):
				break
		_advance_index()
	var actor := _actor()
	actor.stride = 0
	actor.moved = actor.rooted > 0
	actor.acted = false
	selection = ""
	focus = 0
	grid_focus = false
	hovered_cell = actor.position
	reachable_cache = {} if actor.moved else _reachable(actor)
	if actor.is_enemy:
		if test_mode:
			_enemy_ai()
		else:
			enemy_pending = true
			_ai_stage = 0
			_ai_wait = 0.54
	queue_redraw()

# A single clock belongs to this battle. Opening pause freezes it and leaving discards it.
func _physics_process(delta: float) -> void:
	if not enemy_pending or paused_game or test_mode:
		return
	if mode != "battle" or not _actor().get("is_enemy", false):
		enemy_pending = false
		return
	_ai_wait -= delta
	if _ai_wait > 0.0:
		return
	match _ai_stage:
		0:
			var moved := _enemy_move(_actor())
			if _check_end():
				return
			_ai_stage = 1
			_ai_wait = 0.36 if moved else 0.04
		1:
			if _alive(_actor()):
				_enemy_action(_actor())
			if _check_end():
				return
			_ai_stage = 2
			_ai_wait = 0.45
		2:
			_end_turn()
	queue_redraw()

func _end_turn() -> void:
	if mode != "battle" or paused_game:
		return
	var actor := _actor()
	if _alive(actor) and int(actor.get("summon",0))>0:
		_wisp_action(actor)
		if _check_end():return
	for status in ["rooted", "slow", "mark", "rally"]:
		actor[status] = maxi(0, int(actor[status]) - 1)
	_advance_index()
	_begin_turn()

func _wisp_action(owner:Dictionary) -> void:
	owner.summon -= 1
	var target := {}
	var distance := 6
	for foe in enemies:
		if not _alive(foe):continue
		var d:=_distance(foe.position,owner.position)
		if d < distance and _los(owner.position,foe.position):
			distance=d
			target=foe
	if not target.is_empty():
		_apply_loss(target,4+int(owner.level)/6,owner.position,"magic","Lume de "+str(owner.name))
	else:
		_heal(owner,owner,3)

# Complete an external action such as drinking a potion.
func _spend_action() -> void:
	if mode!="battle" or paused_game or _actor().is_enemy or _actor().acted:return
	_actor().acted=true
	selection=""
	grid_focus=false
	focus=0
	if _actor().moved:_end_turn()
	else:reachable_cache=_reachable(_actor())
	queue_redraw()

func _check_end() -> bool:
	if mode != "battle":
		return true
	var victory := enemies.all(func(a: Dictionary) -> bool: return not _alive(a))
	if encounter == "boss" and not enemies.is_empty() and not _alive(enemies[0]):
		victory = true
	if victory or party.all(func(a: Dictionary) -> bool: return not _alive(a)):
		enemy_pending = false
		danger_cells.clear()
		boss_hint = ""
		_finish(victory)
		return true
	return false

func _height(cell: Vector2i) -> int:
	return int(cells[cell.y][cell.x]) if _inside(cell) and cells.size() == GRID else 0

func _distance(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)

func _occupant(cell: Vector2i) -> Dictionary:
	for actor in party + enemies:
		if _alive(actor) and actor.position == cell:
			return actor
	return {}

func _inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < GRID and cell.y < GRID

func _reachable(actor: Dictionary) -> Dictionary:
	var pace := maxi(1, int(actor.speed) - (2 if actor.get("slow", 0) > 0 else 0))
	if actor.get("rooted", 0) > 0:
		return {}
	var origin: Vector2i = actor.position
	var dist := {origin:0}
	var pending := [origin]
	while not pending.is_empty():
		var current: Vector2i = pending.pop_front()
		if dist[current] >= pace:
			continue
		for direction in DIRECTIONS:
			var n: Vector2i = current + direction
			if not _inside(n) or dist.has(n) or obstacles.has(n) or not _occupant(n).is_empty() or absi(_height(n) - _height(current)) > 1:
				continue
			dist[n] = dist[current] + 1
			pending.append(n)
	dist.erase(origin)
	return dist

func _los(a: Vector2i, b: Vector2i) -> bool:
	var steps := maxi(absi(a.x - b.x), absi(a.y - b.y))
	for i in range(1, steps):
		var q := Vector2i(Vector2(a).lerp(Vector2(b), float(i) / steps).round())
		if obstacles.has(q) or _height(q) > maxi(_height(a), _height(b)):
			return false
	return true

func _cover(src: Vector2i, dst: Vector2i) -> int:
	if _distance(src, dst) <= 1 or _height(src) > _height(dst):
		return 0
	for direction in DIRECTIONS:
		var p: Vector2i = dst + direction
		if obstacles.has(p) and _distance(src, p) < _distance(src, dst):
			return 2
	return 0

func _skill(actor: Dictionary, kind: String) -> Dictionary:
	if kind.begins_with("skill"):
		var idx := kind.substr(5).to_int()
		if idx >= 0 and idx < actor.get("skills", []).size():
			return actor.skills[idx]
		return {"name":"Indisponível", "kind":"invalid", "range":0, "cost":999, "description":""}
	return {"kind":"basic", "range":actor.range, "cost":0, "name":"Ataque", "description":"Ataque básico sem gasto de PM."}

func _in_range(cell: Vector2i, kind: String) -> bool:
	if not _inside(cell) or kind.is_empty() or mode != "battle":
		return false
	var actor := _actor()
	if kind == "move":
		return not actor.moved and reachable_cache.has(cell)
	if actor.acted or (kind != "attack" and not kind.begins_with("skill")):
		return false
	var spec := _skill(actor, kind)
	return actor.mp >= spec.cost and _distance(actor.position, cell) <= spec.range and absi(_height(actor.position) - _height(cell)) <= 1 and _los(actor.position, cell)

func _can_target(cell: Vector2i, kind: String) -> bool:
	if not _in_range(cell, kind):
		return false
	if kind == "move":
		return true
	var actor := _actor()
	if kind == "attack" and obstacles.has(cell):
		return true
	var target := _occupant(cell)
	if target.is_empty():
		return false
	var spec := _skill(actor, kind)
	if spec.kind in ["summon","rally"]:
		return not target.is_enemy and target[spec.kind] == 0
	if spec.kind in SUPPORT:
		return target.is_enemy == actor.is_enemy and (target.hp < target.max_hp if spec.kind == "heal" else target.shield == 0)
	return target.is_enemy != actor.is_enemy

func _flank(attacker: Dictionary, target: Dictionary) -> bool:
	if _distance(attacker.position, target.position) != 1:
		return false
	var other := _occupant(target.position + (target.position - attacker.position))
	return not other.is_empty() and other.is_enemy == attacker.is_enemy

func _status(actor: Dictionary) -> String:
	if actor.get("burn",0)>0: return "Chamas"
	if actor.get("mark",0)>0: return "Marcado"
	if actor.get("rally",0)>0: return "Brio"
	if actor.get("summon",0)>0: return "Lume"
	if actor.get("enraged",false):return "Fúria"
	if actor.get("rooted", 0) > 0: return "Imóvel"
	if actor.get("poison", 0) > 0: return "Veneno"
	if actor.get("slow", 0) > 0: return "Lento"
	if actor.get("shield", 0) > 0: return "Escudo"
	if actor.get("is_enemy", false):
		if "fire" in actor.get("resistances", []): return "Res. fogo"
		if "frost" in actor.get("resistances", []): return "Res. gelo"
		if "poison" in actor.get("resistances", []): return "Imune"
	return ""

func _opportunity(actor: Dictionary, dst: Vector2i) -> Dictionary:
	if encounter == "market" or actor.get("lineage","")=="goblin":
		return {}
	var foes := party if actor.is_enemy else enemies
	for foe in foes:
		if _alive(foe) and int(foe.range) == 1 and _distance(actor.position, foe.position) == 1 and _distance(dst, foe.position) > 1:
			return foe
	return {}

# Preview and resolution share modifiers. Natural 1 always misses, natural 20 always crits.
func _odds(attacker: Dictionary, target: Dictionary, spec: Dictionary) -> Dictionary:
	var bonus := int(attacker.attack) + _height(attacker.position) - _height(target.position)
	var flank := _flank(attacker, target)
	if flank:
		bonus += 2
	var cover := _cover(attacker.position, target.position)
	var lineage:String = attacker.get("lineage","")
	if lineage=="elfo" and _height(attacker.position)>_height(target.position) and _distance(attacker.position,target.position)>1:bonus+=2
	if lineage=="humano" and attacker.get("stride",0)>0:bonus+=1
	if lineage=="drow":cover=0
	if target.get("lineage","")=="halfling" and cover>0:cover+=2
	var armor := int(target.ac) + cover
	if target.get("shield", 0) > 0:
		armor += 4
	var extra := 0
	match spec.kind:
		"heavy":
			extra = 5
			bonus += 2
		"thrust", "area", "stun", "drain", "slow", "push":
			extra = 2
		"sneak":
			extra = 7 if flank else 3
		"magic", "fire":
			extra = 4
		"frost":
			extra = 3
	var element: String = spec.get("element", spec.kind)
	if element in ["fire", "frost", "magic"] and element in target.get("resistances", []):
		extra -= 3
	if element in target.get("vulnerabilities",[]) and element not in target.get("resistances",[]):extra+=3
	if element in ["fire","frost"] and lineage=="draconico":extra+=2
	if lineage=="felino" and flank:extra+=2
	if target.get("lineage","")=="reptil" and flank:extra-=1
	if lineage in ["centauro","orc"] and attacker.get("stride",0)>=3:extra+=2
	if lineage=="meio-orc" and attacker.hp*2 < attacker.max_hp:extra+=2
	if lineage=="fera" and target.hp*2 <= target.max_hp:extra+=2
	if attacker.get("rally",0)>0:
		bonus+=2
		extra+=2
	if target.get("mark",0)>0:extra+=3
	if spec.kind in ["heavy","push"] and target.get("slow",0)>0:extra+=4
	if element=="fire" and target.get("poison",0)>0:extra+=4
	extra+=int(spec.get("mastery",0))
	var guaranteed: bool = spec.kind in AUTO_HITS
	var chance := 100 if guaranteed else clampi(21 + bonus - armor, 1, 19) * 5
	return {"roll_needed":armor - bonus, "chance":chance, "min":maxi(1, 2 + extra), "max":maxi(1, int(attacker.damage) + extra)}

func _preview(cell: Vector2i, kind: String) -> String:
	if mode != "battle" or not _inside(cell):
		return ""
	var actor := _actor()
	if actor.is_enemy:
		return boss_hint
	var target := _occupant(cell)
	if kind == "":
		if target.is_empty() or not target.is_enemy:
			if floor_effects.has(cell):return "Brasa · 3 de dano" if floor_effects[cell].kind=="fire" else "Gelo · lentidão"
			return "Espinhos · %d de dano" % _trap_cost(actor) if traps.has(cell) else ""
		kind = "attack"
	if kind == "move":
		if not reachable_cache.has(cell):
			return "Destino indisponível"
		var harm := (_trap_cost(actor) if traps.has(cell) else 0) + (2 if not _opportunity(actor, cell).is_empty() else 0)
		if floor_effects.has(cell):
			if floor_effects[cell].kind=="fire" and _scorch(actor):harm+=3
			if floor_effects[cell].kind=="frost" and _chill(actor):return "Gelo · lentidão" + (" e %d dano" % harm if harm else "")
		if harm > 0:
			return "Risco de perder %d PV" % harm
		if cell in danger_cells:
			return "Zona de investida!"
		return "Mover · %d casas" % reachable_cache[cell]
	if not _can_target(cell, kind):
		if actor.acted:
			return "Ação já gasta"
		if target.is_empty():
			return "Selecione um alvo"
		var sk := _skill(actor, kind)
		if actor.mp < sk.cost: return "PM insuficientes"
		if _distance(actor.position, cell) > sk.range: return "Fora de alcance"
		if not _los(actor.position, cell): return "Visão bloqueada"
		if sk.kind == "heal" and target.hp >= target.max_hp: return "PV completos"
		return "Alvo inválido"
	if obstacles.has(cell):
		return "Quebrar caixa"
	var spec := _skill(actor, kind)
	if spec.kind == "heal":
		var boost:=_cure_bonus(actor,spec)
		return "Cura de %d a %d PV" % [5+boost,12+boost]
	if spec.kind=="summon":return "Lume · 3 turnos"
	if spec.kind=="rally":return "Brio · +2 acerto e dano"
	if spec.kind in ["shield", "guard"]:
		return "Escudo · +4 CA"
	var stats := _odds(actor, target, spec)
	var note := ""
	if spec.kind in ["heavy","push"] and target.slow>0:note=" · Quebra +4"
	if spec.kind=="fire" and target.poison>0:note=" · Ignição +4"
	if spec.kind in target.get("vulnerabilities",[]) and spec.kind not in target.get("resistances",[]):note+=" · Fraqueza"
	return "%d%% · %d a %d PV" % [stats.chance, stats.min, stats.max] + note

func _apply_loss(target: Dictionary, amount: int, src: Vector2i, kind: String, source: String, crit: bool = false) -> void:
	var loss := mini(int(target.hp), amount)
	target.hp -= loss
	if (target.get("elite",false) or target.get("is_boss",false)) and not target.get("enraged",false) and target.hp>0 and target.hp*2<=target.max_hp:
		target.enraged=true
		target.speed+=1
		target.attack+=1
		target.damage+=2
		target.ac=maxi(6,target.ac-2)
		_log(target.name + " entrou em fúria! Mais dano, menos defesa.")
		_fx(src,target.position,"warning","Fúria!")
	_fx(src, target.position, kind, "%s-%d" % ["Crítico! " if crit else "", loss])
	_log("%s → %s: %d dano%s" % [source, target.name, loss, " (crítico)" if crit else ""])

func _heal(actor: Dictionary, target: Dictionary, amount: int) -> void:
	var gain := mini(int(target.max_hp - target.hp), amount)
	if gain > 0:
		target.hp += gain
		_fx(actor.position, target.position, "heal", "+%d" % gain)
		_log("%s recuperou %d PV." % [target.name, gain])

func _trap_cost(actor:Dictionary) -> int:
	match actor.get("lineage",""):
		"gnomo","alado":return 0
		"anao":return 2
	return 4

func _scorch(actor:Dictionary) -> bool:
	return actor.get("lineage","") not in ["demonio","aquatico"] and "fire" not in actor.resistances

func _chill(actor:Dictionary) -> bool:
	return actor.get("lineage","")!="alado" and "frost" not in actor.resistances

func _cure_bonus(actor:Dictionary,spec:Dictionary)->int:
	return (2 if actor.get("lineage","")=="celestial" else 0)+int(spec.get("mastery",0))

func _relocate(actor: Dictionary, dst: Vector2i, forced: bool = false) -> void:
	var src: Vector2i = actor.position
	if src == dst:
		return
	if not forced:
		actor.stride = _distance(actor.position,dst)
		var threat := _opportunity(actor, dst)
		if not threat.is_empty():
			_apply_loss(actor, 2, threat.position, "hit", "Oportunidade de " + str(threat.name))
			if not _alive(actor):
				return
	actor.position = dst
	_fx(src, dst, "move", "")
	if traps.has(dst):
		if actor.get("lineage","")!="alado":traps.erase(dst)
		if _trap_cost(actor)>0:_apply_loss(actor, _trap_cost(actor), dst, "trap", "Espinhos")
	if _alive(actor) and floor_effects.has(dst):
		if floor_effects[dst].kind=="fire" and _scorch(actor):
			_apply_loss(actor,3,dst,"fire","Brasa")
		if floor_effects[dst].kind=="frost" and _chill(actor):
			actor.slow=2 if actor==_actor() else 1

func _hit(attacker: Dictionary, target: Dictionary, spec: Dictionary) -> void:
	var odds := _odds(attacker, target, spec)
	var roll := rng.randi_range(1, 20)
	if odds.chance < 100 and (roll == 1 or (roll != 20 and roll < odds.roll_needed)):
		_fx(attacker.position, target.position, "miss", "Errou")
		_log("%s errou %s (d20 %d)." % [attacker.name, target.name, roll])
		return
	var critical: bool = roll == 20 and odds.chance < 100
	var amount := rng.randi_range(odds.min, odds.max) * (2 if critical else 1)
	var effect: String = spec.get("element", "hit" if spec.kind == "basic" else str(spec.kind))
	if spec.kind in ["fire","frost"]:
		floor_effects[target.position]={"kind":spec.kind,"expiry":round_number+2}
		if spec.kind=="fire":
			target.poison=0
			if _scorch(target):target.burn=1
		else:target.burn=0
	if spec.kind in ["heavy","push"] and target.slow>0:target.slow=0
	var actual := mini(int(target.hp), amount)
	_apply_loss(target, amount, attacker.position, effect, str(attacker.name), critical)
	if spec.kind == "drain":
		_heal(attacker, attacker, maxi(1, actual / 2))
	if not _alive(target):
		return
	match spec.kind:
		"stun":
			target.rooted = 1
		"poison":
			if "poison" not in target.get("resistances", []):
				target.poison = 3 if attacker.get("lineage","")=="inseto" else 2
		"mark":
			target.mark=2
		"slow", "frost":
			if spec.kind != "frost" or "frost" not in target.get("resistances", []):
				target.slow = 1
		"push":
			if target.get("lineage","") in ["anao","constructo"]:return
			var offset: Vector2i = target.position - attacker.position
			var step := Vector2i(signi(offset.x), 0) if absi(offset.x) >= absi(offset.y) else Vector2i(0, signi(offset.y))
			var dst: Vector2i = target.position
			for _i in (3 if attacker.get("lineage","")=="minotauro" else 2):
				var nxt := dst + step
				if not _inside(nxt) or obstacles.has(nxt) or not _occupant(nxt).is_empty():
					break
				dst = nxt
				if traps.has(nxt):
					break
			_relocate(target, dst, true)

func _act_on(cell: Vector2i) -> void:
	if paused_game or mode != "battle" or _actor().is_enemy or not _can_target(cell, selection):
		return
	var actor := _actor()
	if selection == "move":
		actor.moved = true
		_log(actor.name + " se moveu.")
		_relocate(actor, cell)
		reachable_cache.clear()
	else:
		var target := _occupant(cell)
		var spec := _skill(actor, selection)
		actor.mp -= spec.cost
		actor.acted = true
		if spec.kind in SUPPORT:
			if actor.get("lineage","")=="meio-elfo":target.poison=0
			if actor.get("lineage","")=="fauno":target.slow=0
		if obstacles.has(cell):
			obstacles.erase(cell)
			_fx(actor.position, cell, "hit", "Quebrou!")
			_log(actor.name + " abriu caminho.")
		elif spec.kind == "heal":
			_heal(actor, target, rng.randi_range(5, 12)+_cure_bonus(actor,spec))
		elif spec.kind in ["summon","rally"]:
			target[spec.kind]=3 if spec.kind=="summon" else 2
			_fx(actor.position,cell,"summon",spec.name)
			_log("%s recebeu %s." % [target.name,spec.name])
		elif spec.kind in ["guard", "shield"]:
			target.shield = 1
			target.shield_source = actor.id
			_fx(actor.position, cell, "shield", "+4 CA")
			_log(target.name + " ganhou um escudo.")
		elif spec.kind == "area":
			for foe in enemies:
				if _alive(foe) and _distance(foe.position, cell) <= 1:
					_hit(actor, foe, spec)
		else:
			_hit(actor, target, spec)
		if not actor.moved:
			reachable_cache = _reachable(actor)
	grid_focus = false
	selection = ""
	focus = 0
	if _check_end():
		return
	if not _alive(actor) or (actor.acted and actor.moved):
		_end_turn()
	queue_redraw()

func _living_targets(enemy: Dictionary) -> Array:
	var targets := party.filter(func(a): return _alive(a))
	targets.sort_custom(func(a, b):
		if encounter=="city" and enemy.range>1:
			var da:=_distance(enemy.position,a.position)
			var db:=_distance(enemy.position,b.position)
			# Archers prioritize exposed wounded units within striking distance.
			var pa:=maxi(0,da-int(enemy.range))*20 + int(a.hp)*10/int(a.max_hp) + _cover(enemy.position,a.position)
			var pb:=maxi(0,db-int(enemy.range))*20 + int(b.hp)*10/int(b.max_hp) + _cover(enemy.position,b.position)
			if pa!=pb:return pa<pb
		var diff := _distance(enemy.position, a.position) - _distance(enemy.position, b.position)
		return diff < 0 if diff != 0 else int(a.hp) < int(b.hp))
	return targets

func _enemy_move(enemy: Dictionary) -> bool:
	if enemy.rooted > 0 or (enemy.is_boss and not danger_cells.is_empty()):
		return false
	var candidates := _living_targets(enemy)
	if candidates.is_empty():
		return false
	var target: Dictionary = candidates[0]
	if _distance(enemy.position, target.position) <= enemy.range and _los(enemy.position, target.position):
		return false
	var best: Vector2i = enemy.position
	var best_score := 9999
	var moves := _reachable(enemy)
	for pos in moves:
		var dist := _distance(pos, target.position)
		var score := dist * 4 + int(moves[pos]) + (20 if traps.has(pos) else 0)
		if floor_effects.has(pos):score+=10
		if dist <= enemy.range and _los(pos, target.position):
			if encounter=="city":
				if enemy.range>1:score -= dist*6 + _height(pos)*3
				else:
					var ally:=_occupant(target.position+(target.position-pos))
					if ally.get("is_enemy",false):score-=8
			score -= 30 + _cover(target.position, pos)
		if score < best_score:
			best_score = score
			best = pos
	if best == enemy.position:
		return false
	_relocate(enemy, best)
	return true

func _enemy_action(enemy: Dictionary) -> void:
	var candidates := _living_targets(enemy)
	if candidates.is_empty():
		return
	if enemy.is_boss:
		_vault_action(enemy, candidates)
		return
	for hero in candidates:
		if _distance(enemy.position, hero.position) <= enemy.range and _los(enemy.position, hero.position):
			var move := {"kind":"basic"}
			if encounter=="city" and enemy.get("enraged",false):
				move.kind="heavy" if round_number%2==1 else "push"
			elif encounter=="city" and enemy.class_id==2 and round_number%2==1:
				move.kind="mark"
			elif encounter in ["oneshot","city"]:
				if enemy.range > 1:
					move.element = "fire" if round_number % 2 else "frost"
				elif enemy.class_id == 1 and round_number % 3 == 0:
					move.kind = "poison"
			_hit(enemy, hero, move)
			return
	_log(enemy.name + " vigia o grupo.")

func _vault_action(vault: Dictionary, targets: Array) -> void:
	# All living heroes take one complete turn between the warning and the impact.
	var target: Dictionary = targets[0]
	var step := _vault_turn % 6
	_vault_turn += 1
	boss_hint = ""
	match step:
		0:
			danger_cells.clear()
			for y in GRID:
				for x in GRID:
					var cell := Vector2i(x, y)
					if _distance(cell, target.position) <= 1 and not obstacles.has(cell):
						danger_cells.append(cell)
			boss_hint = "Investida! Saia da área marcada."
			_fx(vault.position, target.position, "warning", "Perigo!")
			_log(boss_hint)
		1:
			var caught := 0
			for hero in targets:
				if hero.position in danger_cells:
					caught += 1
					_apply_loss(hero, (7 if hero.shield == 0 else 3)+2*int(vault.enraged), vault.position, "area", "Investida")
			danger_cells.clear()
			if caught == 0:
				_log("O grupo escapou da investida!")
		2:
			_log("O Cofre prepara a Mordida de Ouro.")
			if _distance(vault.position, target.position) <= 2:
				_hit(vault, target, {"kind":"heavy"})
			else:
				_log("Mordida de Ouro fora de alcance!")
		3:
			for hero in targets:
				if _distance(hero.position, target.position) <= 2:
					_apply_loss(hero, 4 if hero.shield == 0 else 2, vault.position, "area", "Chuva de tibares")
		4:
			for hero in targets:
				if hero.mp > target.mp:
					target = hero
			target.mp = maxi(0, int(target.mp) - 2)
			_apply_loss(target, 3, vault.position, "drain", "Juros abusivos")
			_heal(vault, vault, 3)
		5:
			if enemies.filter(func(e): return _alive(e)).size() < 4:
				for direction in DIRECTIONS:
					var p: Vector2i = vault.position + direction
					if _inside(p) and _occupant(p).is_empty() and not obstacles.has(p) and not traps.has(p):
						_last_coin += 1
						_spawn_foe("Tibar %d" % _last_coin, p, 10, 10, 3, 4, 3, 1, true)
						_foe_ready(enemies.back())
						initiative.append(enemies.back())
						_fx(vault.position, p, "summon", "Tibar!")
						_log("Capital de giro! Outra moeda se juntou ao Cofre.")
						return
			_log("Capital de giro! O Cofre recolheu suas reservas.")
			_heal(vault, vault, 5)

# Synchronous path used by automated battle simulations.
func _enemy_ai() -> void:
	var actor := _actor()
	_enemy_move(actor)
	if _alive(actor):
		_enemy_action(actor)
	if not _check_end():
		_end_turn()

func _log(s: String) -> void:
	log_lines.append(s)
	if log_lines.size() > 30:
		log_lines.pop_front()
