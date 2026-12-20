extends RefCounted

# As posições das quatro primeiras opções são estáveis para fichas da Alpha.
const SOURCE := "res://data/characters.json"
const MAX_LEVEL := 30
const NAMES := ["Brina", "Téo", "Lina", "Eron"]
const FAMILIES := {
	"anao": "anão", "elfo": "elfo", "meio-elfo": "meio-elfo", "drow": "drow",
	"duergar": "duergar", "meio-orc": "meio-orc", "humano": "humano", "gnomo": "gnomo",
	"halfling": "halfling", "meio-dragao": "meio-dragão", "orc": "orc", "tiefling": "tiefling"
}
const RESIST_NAMES := {"fire": "fogo", "frost": "gelo", "poison": "veneno"}
const TRAINING := {
	"guerreiro": ["Guarda firme", "ac", 1],
	"ladino": ["Reflexos", "initiative", 2],
	"mago": ["Concentração", "mp", 2],
	"clerigo": ["Vigor sagrado", "hp", 3],
	"barbaro": ["Ira crescente", "damage", 1],
	"bardo": ["Fôlego", "mp", 2],
	"druida": ["Casca de árvore", "ac", 1],
	"monge": ["Mente calma", "attack", 1],
	"paladino": ["Fé inabalável", "hp", 3],
	"patrulheiro": ["Olho de águia", "attack", 1],
	"feiticeiro": ["Sangue de fogo", "damage", 1],
	"psion": ["Mente vasta", "mp", 2],
	"psiguerreiro": ["Barreira", "ac", 1],
	"soulknife": ["Lâmina afiada", "attack", 1],
	"wilder": ["Surto", "damage", 1]
}

# Uma linhagem concede uma manobra situacional além dos ajustes individuais.
# A chave segue a família ou, para variantes monstruosas, a forma corporal.
const HERITAGE := {
	"humano":"Adaptação · +1 no acerto depois de mover.",
	"anao":"Pés de pedra · ignora empurrões e reduz o dano de espinhos em 2.",
	"elfo":"Vista longa · +2 no acerto de longe ao atacar do alto.",
	"meio-elfo":"Mediação · curas e escudos também limpam veneno.",
	"meio-orc":"Revide · +2 de dano abaixo de metade dos PV.",
	"goblin":"Escapada · sair de perto de um inimigo não provoca reação.",
	"gnomo":"Engenho · desarma espinhos ao pisar neles.",
	"halfling":"Pequeno alvo · +2 CA contra tiros se tiver cobertura.",
	"orc":"Investida · +2 de dano ao avançar três casas.",
	"demonio":"Fumaça · imune ao piso em chamas.",
	"draconico":"Sopro antigo · +2 de dano com fogo e gelo.",
	"reptil":"Escamas · sofre 1 de dano a menos ao ser flanqueado.",
	"alado":"Voo baixo · ignora espinhos e gelo no piso.",
	"celestial":"Amparo · +2 PV em curas lançadas.",
	"fera":"Caçada · +2 de dano contra inimigos feridos pela metade.",
	"aquatico":"Maré · imune ao piso em chamas.",
	"inseto":"Ferrão · o veneno dura mais um turno.",
	"felino":"Emboscada · +2 de dano ao flanquear.",
	"drow":"Sol negro · ignora a cobertura ao atacar de longe.",
	"constructo":"Estrutura · imune a empurrões.",
	"centauro":"Galope · +2 de dano ao avançar três casas.",
	"minotauro":"Chifres · empurra uma casa extra.",
	"fauno":"Encanto · curas e escudos também limpam lentidão."
}

var db: Dictionary

func _init() -> void:
	db = JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
	for race in db.races:
		race["lineage"] = race.family if HERITAGE.has(race.family) else race.body
		race["heritage"] = HERITAGE[race.lineage]
		race.desc += "  " + race.heritage
		race["resistances"] = race.get("resistances", [])
		for tag in race.resistances:
			race.desc += "  Res. " + RESIST_NAMES[tag]

func level_for_xp(xp: int) -> int:
	return clampi(1 + floori(xp / 100.0), 1, MAX_LEVEL)

func requirement(race_id: int, class_id: int, level: int, subclass: int = -1) -> String:
	if race_id < 0 or race_id >= db.races.size():
		return "Escolha uma raça."
	if class_id < 0 or class_id >= db.classes.size() or subclass >= db.classes.size() or subclass < -1:
		return "Escolha uma classe."
	var race: Dictionary = db.races[race_id]
	if level < int(race.level):
		return "%s requer nível %d." % [race.name, int(race.level)]
	if subclass >= 0:
		if level < 2:
			return "Multiclasse a partir do nível 2."
		if subclass == class_id:
			return "A classe secundária precisa ser diferente."
	for idx in [class_id, subclass]:
		if idx < 0:
			continue
		var archetype: Dictionary = db.classes[idx]
		if level < int(archetype.level):
			return "%s requer nível %d." % [archetype.name, int(archetype.level)]
		if not archetype.requires.is_empty() and not archetype.requires.has(race.family):
			var allowed := PackedStringArray()
			for key in archetype.requires:
				allowed.append(FAMILIES.get(key, key))
			return "Requer " + " ou ".join(allowed) + "."
	return ""

# O editor pode solicitar uma prévia com requisitos pendentes. Confira
# requirement() antes de confirmar a montagem da mesa.
func hero(slot: int, race_id: int, class_id: int, opts: Dictionary = {}) -> Dictionary:
	var rid := clampi(race_id, 0, db.races.size() - 1)
	var cid := clampi(class_id, 0, db.classes.size() - 1)
	var race: Dictionary = db.races[rid]
	var archetype: Dictionary = db.classes[cid]
	var level := clampi(int(opts.get("level", 1)), 1, MAX_LEVEL)
	var secondary := int(opts.get("subclass", -1))
	if secondary < 0 or secondary >= db.classes.size() or secondary == cid or level < 2:
		secondary = -1
	var kit_id := clampi(int(opts.get("gear", 0)), 0, db.equipment.size() - 1)
	var feat_id := clampi(int(opts.get("feat", 0)), 0, db.feats.size() - 1)
	var kit: Dictionary = db.equipment[kit_id]
	var feat: Dictionary = db.feats[feat_id]
	var delta: Array = opts.get("stats", [])
	var stats := []
	var adjustment := []
	for i in range(6):
		var custom := clampi(int(delta[i]), -4, 6) if delta.size() == 6 else 0
		var racial := int(race.stats[i])
		var learned := int(feat.stats[i]) if feat.has("stats") else 0
		stats.append(maxi(1, int(archetype.stats[i]) + racial + learned + custom))
		# A ficha mostra o valor racial completo. O campo 8x8 limita os bônus de combate.
		adjustment.append(clampi(floori((racial + learned + custom) / 2.0), -3, 4))
	var skills: Array = archetype.skills.duplicate(true)
	var skill_name := ""
	var base := {}
	for field in ["hp", "ac", "attack", "damage", "speed", "range", "initiative", "mp"]:
		base[field] = int(archetype[field]) + int(race.get(field, 0)) + int(kit.get(field, 0)) + int(feat.get(field, 0))
	if secondary >= 0:
		var other: Dictionary = db.classes[secondary]
		skill_name = other.name
		var second_index := 1 if other.skills[0].kind == skills[0].kind else 0
		skills[1] = other.skills[second_index].duplicate(true)
		# Treino compartilhado reduz a especialização em troca de versatilidade.
		for field in ["hp", "mp", "attack", "damage", "ac"]:
			base[field] += roundi((int(other[field]) - int(archetype[field])) / 3.0)
	var rank := level - 1
	var training: Array = TRAINING[archetype.role]
	var training_rank := floori((level + 1) / 4.0)
	base[training[1]] += training_rank * int(training[2])
	base.hp = maxi(8, int(base.hp) + rank * 2 + 2 * int(adjustment[2]))
	base.ac += floori(rank / 4.0) + clampi(int(adjustment[1]), -1, 2)
	base.initiative += floori(rank / 5.0) + int(adjustment[1])
	base.attack += floori(rank / 3.0) + clampi(int(adjustment[1 if base.range > 1 else 0]), -2, 2)
	base.damage = maxi(4, int(base.damage) + floori(rank / 2.0) + clampi(int(adjustment[0]), -1, 2))
	base.mp = maxi(3, int(base.mp) + floori(rank / 3.0) + maxi(int(adjustment[3]), maxi(int(adjustment[4]), int(adjustment[5]))))
	base.speed = clampi(int(base.speed), 2, 8)
	var hero_name := str(opts.get("name", "")).strip_edges().left(16)
	if hero_name.is_empty():
		hero_name = NAMES[posmod(slot, 4)]
	base.merge({
		"id": "hero%d" % slot, "name": hero_name, "class": archetype.name, "class_id": cid, "race": race.name,
		"race_id": rid, "subclass": secondary, "subclass_name": skill_name, "body": race.body, "role": archetype.role,
		"lineage":race.lineage, "heritage":race.heritage,
		"level": level, "training": training[0], "training_rank": training_rank, "gear": kit_id, "feat": feat_id,
		"equipment": kit.name, "feat_name": feat.name, "stats": stats, "skills": skills,
		"resistances": race.resistances.duplicate(), "max_hp": base.hp, "max_mp": base.mp,
		"position": Vector2i(0, 2 + slot), "moved": false, "acted": false, "is_enemy": false
	})
	return base
