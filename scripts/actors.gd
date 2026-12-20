extends RefCounted
## Art for the cards, portraits, dialogue and isometric encounters.
## Source regions follow silhouettes and foot anchors rather than full atlas cells.
const FACES := preload("res://assets/actors/retratos.png")
const STANDING := preload("res://assets/actors/peoes.png")
const ACTIONS := preload("res://assets/actors/acoes.png")
const CAST := preload("res://assets/actors/elenco.png")
const GEAR := preload("res://assets/actors/armas.png")
const DRAGONS := preload("res://assets/actors/dragoes.png")
const NPC := {"mestre":4, "benta":5, "barqueiro":6, "cofre":7}
const BODY := {
	"humano":0, "goblin":1, "elfo":2, "anao":3,
	"halfling":8, "gnomo":9, "orc":10, "drow":11,
	"demonio":12, "minotauro":13, "draconico":14, "reptil":14,
	"centauro":24, "alado":25, "celestial":25, "inseto":26,
	"constructo":27, "aquatico":28, "fera":29, "fauno":30, "felino":31,
}
const ROLES := [
	"guerreiro","ladino","mago","clerigo",
	"barbaro","bardo","druida","monge",
	"paladino","patrulheiro","feiticeiro","psion",
	"psiguerreiro","soulknife","wilder"
]
const DRAGON_HUES := ["negro","azul","verde","vermelho","branco","latão","bronze","cobre","ouro","prata"]
const VARIANTS := {
	"Couatl":42, "Lillend":42, "Treant":43, "Monte errante":43, "Gárgula":44,
	"Pixie":45, "Pixie dançarina":45, "Grig":45, "Fantasma":46, "Desencarnado":46,
	"Gigante do gelo":47, "Gigante de pedra":47, "Ancião de pedra":47,
	"Gigante da colina":47, "Gigante do fogo":47, "Meio-gigante":47,
}

func _heritage(u:Dictionary) -> Color:
	var trait_name := str(u.get("race","")).to_lower()
	if trait_name.contains("ártico") or trait_name.ends_with(" do ar"): return Color(.78,.95,1.15)
	if trait_name.contains("marés") or trait_name.ends_with(" da água") or trait_name.contains("aquático"): return Color(.67,1,1.16)
	if trait_name.contains("selva") or trait_name.contains("floresta") or trait_name.contains("selvagem"): return Color(.79,1.08,.79)
	if trait_name.contains("deserto") or trait_name.contains(" da terra"): return Color(1.08,.84,.67)
	if trait_name.contains("do fogo") or trait_name=="azer": return Color(1.4,.62,.42)
	if trait_name.begins_with("duergar") or trait_name.contains("profundo") or trait_name=="svirfneblin": return Color(.67,.71,.9)
	if trait_name.contains("azul") and trait_name.contains("goblin"): return Color(.49,.84,1.45)
	if trait_name.contains("pedra"): return Color(.88,.82,.78)
	if trait_name in ["vampiro","lich"]:return Color(.93,.74,.89)
	return Color.WHITE
const BOUNDS := [
	Rect2(47,19,242,282), Rect2(362,36,224,264), Rect2(651,23,253,276), Rect2(953,32,295,265),
	Rect2(31,324,255,291), Rect2(351,325,236,290), Rect2(652,326,232,289), Rect2(963,345,270,270),
	Rect2(44,640,229,290), Rect2(352,641,221,288), Rect2(651,641,278,286), Rect2(963,641,248,291),
	Rect2(40,953,215,290), Rect2(326,947,271,297), Rect2(643,947,237,296), Rect2(959,950,236,296),
	Rect2(37,23,252,268), Rect2(331,34,280,258), Rect2(651,9,274,283), Rect2(977,26,251,265),
	Rect2(16,334,275,285), Rect2(317,323,308,296), Rect2(635,341,298,278), Rect2(948,319,293,300),
	Rect2(4,633,297,297), Rect2(315,637,308,293), Rect2(640,634,296,296), Rect2(949,632,302,296),
	Rect2(18,952,290,294), Rect2(316,953,309,293), Rect2(645,942,261,304), Rect2(947,944,272,302),
	Rect2(8,20,284,272), Rect2(314,17,293,276), Rect2(628,21,301,271), Rect2(947,16,301,280),
	Rect2(4,323,302,284), Rect2(313,326,303,278), Rect2(617,325,313,280), Rect2(940,325,310,278),
	Rect2(6,625,300,298), Rect2(315,635,295,288), Rect2(631,632,293,299), Rect2(940,632,310,294),
	Rect2(0,957,308,286), Rect2(321,945,302,292), Rect2(648,975,260,232), Rect2(925,942,326,305)
]
const FRAMES := [
	Rect2(46,19,230,282), Rect2(358,37,213,264), Rect2(647,24,249,277), Rect2(960,33,269,268),
	Rect2(28,337,289,241), Rect2(330,350,279,228), Rect2(614,341,313,237), Rect2(927,352,314,226),
	Rect2(26,640,246,258), Rect2(326,643,240,256), Rect2(622,643,246,255), Rect2(934,646,281,254),
	Rect2(29,920,244,316), Rect2(347,942,218,294), Rect2(635,925,244,311), Rect2(942,915,263,321)
]

func _body_id(u:Dictionary) -> int:
	if u.has("bestiary_sprite"): return clampi(int(u.bestiary_sprite),0,BOUNDS.size()-1)
	var npc := str(u.get("npc", "")).to_lower()
	if NPC.has(npc): return NPC[npc]
	if u.get("is_boss", false): return 7
	var job := int(u.get("class_id",0))
	if u.get("is_coin", false):
		var label := str(u.get("name",""))
		if label.contains("Gorjeta"): return 17
		if label.contains("Cobre"): return 19
		if label.contains("Troco"): return 16
		return 18
	if u.get("is_enemy",false):
		var name := str(u.get("name","")).to_lower()
		if name in ["chefe", "capitão", "mestre de jaulas", "líder", "feitor"]: return 23
		if int(u.get("range",1))>1: return 22
		return [20,21,15][posmod(job,3)]
	var body := str(u.get("body", ""))
	var ancestry := str(u.get("race", ""))
	if VARIANTS.has(ancestry): return VARIANTS[ancestry]
	if ancestry.begins_with("Dragão ") or ancestry=="Pseudodragão":
		for i in DRAGON_HUES.size():
			if ancestry.contains(DRAGON_HUES[i]):return 32+i
		return 35
	if body in BODY: return BODY[body]
	var race := str(u.get("race","")).to_lower()
	for label in ["anão", "gnomo", "orc", "goblin", "elfo", "elfa", "halfling", "drow", "minotauro", "tiefling", "aasimar", "kobold", "centauro"]:
		if race.contains(label):
			return {"anão":3,"gnomo":9,"orc":10,"goblin":1,"elfo":2,"elfa":2,"halfling":8,"drow":11,"minotauro":13,"tiefling":12,"aasimar":25,"kobold":14,"centauro":24}[label]
	return 0

func portrait(c:Control, unit:Dictionary, r:Rect2) -> void:
	var idx := _body_id(unit)
	if idx < 16:
		var step := FACES.get_size() / 4.0
		var p := Vector2(idx%4, floori(idx/4.0))*step
		c.draw_texture_rect_region(FACES, r, Rect2(p,step).grow(-3),_heritage(unit))
		return
	# A close-up of the actual enemy avoids mixing up coins and bandits.
	var enemy:bool = unit.get("is_enemy",false)
	c.draw_rect(r,Color("522431") if enemy else Color("0e3846"))
	var source:Rect2 = BOUNDS[idx]
	var profile := (idx>=32 and idx<=42) or idx in [24,44]
	var crop := minf(source.size.x, source.size.y * (.92 if idx < 20 else .8 if profile else .68))
	source.position.x += (source.size.x-crop) * (1.0 if profile else .62)
	source.size = Vector2.ONE * crop
	c.draw_texture_rect_region(DRAGONS if idx>=32 else CAST,r,source,_heritage(unit))

func _weapon_id(unit:Dictionary) -> int:
	var role := ROLES.find(str(unit.get("role","")))
	if role < 0:
		role = posmod(int(unit.get("class_id",0)),15)
	return role

func equipment(c:Control, unit:Dictionary, r:Rect2) -> void:
	_gear(c,_weapon_id(unit),r,Color.WHITE)

func _gear(c:Control, role:int, r:Rect2, tint:Color) -> void:
	var step := GEAR.get_size()/4.0
	var origin := Vector2(role%4, floori(role/4.0))*step
	c.draw_texture_rect_region(GEAR,r,Rect2(origin,step).grow(-4),tint)

func pawn(c:Control, unit:Dictionary, foot:Vector2, h:float, t:float, pose:String="idle", flip:bool=false) -> void:
	if h<=1.0: return
	var idx := _body_id(unit)
	var phase := t * 3.2 + idx * .83
	var bob := sin(phase)
	var source:Rect2 = BOUNDS[idx]
	var sheet:Texture2D = STANDING if idx < 16 else CAST
	if idx>=32:sheet=DRAGONS
	var dir := -1.0 if flip else 1.0
	var color := _heritage(unit)
	var role := _weapon_id(unit)
	var is_hero:bool = not unit.get("is_enemy",false) and not NPC.has(unit.get("npc","")) and not idx in [4,5,6,7,15,16,17,18,19,20,21,22,23]
	var equip:bool = is_hero and (idx>=4 or role!=idx) and (unit.has("role") or unit.has("class_id"))
	var speed := t * 13.0
	var swinging := pose in ["attack","cast","skill","heavy","magic","area","heal"]
	var moving := pose in ["move","walk","run"]
	var hurt := pose in ["hurt","hit","damaged"]
	var fallen := pose in ["down","dead","ko"]
	var cheering := pose in ["victory","win","cheer"]
	if idx < 4:
		var frame := -1
		if moving and cos(speed)>-.2: frame=0
		elif swinging: frame=1
		elif hurt or fallen: frame=2
		elif cheering: frame=3
		if frame>=0:
			sheet=ACTIONS
			source=FRAMES[frame*4+idx]
	var height := h
	if moving:
		foot.y -= h*.085*absf(sin(speed))
		foot.x += h*.026*cos(speed)
	elif hurt:
		foot.x += h*.04*sin(t*62)
		color=Color(1.35,.64,.66)
	elif swinging:
		foot.x += h*.075*dir
		if idx<4:height*=.9
	elif cheering:
		foot.y -= h * .13 * maxf(0,sin(t*9.0))
	elif fallen:
		color=Color(.58,.64,.75,.78)
	else:
		height += h*.017*bob
		if idx>=16 and idx<20:foot.y -= h*.09*absf(sin(t*5.7+idx))
		if idx in [25,26,42,45,46]:foot.y -= h*(.06+.045*sin(phase))
	var width := height*source.size.x/source.size.y
	var dest := Rect2(-roundf(width*.5),-roundf(height),roundf(width),roundf(height))
	var local_scale := Vector2(dir,1)
	if fallen:
		foot.y -= width*.45
		foot.x += height*.45*dir
	c.draw_set_transform(foot.round(),-dir*PI*.45 if fallen else 0.0,local_scale)
	c.draw_texture_rect_region(sheet,dest,source,color)
	# Custom parties carry their class item on the free hand. Keep the
	# standard party's weapons as drawn to preserve the cover silhouettes.
	if equip:
		var side := roundf(height * (.56 if swinging else .45))
		var x := width*.10 if swinging else -width*.57
		var y := height*(-.71 if swinging else -.57)
		var gear_rect := Rect2(Vector2(x,y).round(),Vector2.ONE*side)
		_gear(c,role,gear_rect,color)
	# Small pixel glints for the treasure and for active casters.
	if not fallen and (idx==7 or (idx>=16 and idx<=19) or pose=="cast"):
		var glint_step := maxf(1,roundf(h/36.0))
		var position := Vector2(width*.23,-height*.9)
		var sparkle := (sin(phase*1.5)+1.0)*.5
		if sparkle > .55:
			var tint := Color("fff7bb") if pose!="cast" else Color("b1f9ff")
			c.draw_rect(Rect2(position.round()-Vector2(2,0)*glint_step,Vector2(5,1)*glint_step),tint)
			c.draw_rect(Rect2(position.round()-Vector2(0,2)*glint_step,Vector2(1,5)*glint_step),tint)
	c.draw_set_transform(Vector2.ZERO)
