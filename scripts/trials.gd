extends RefCounted
## Two short, optional puzzles. The local seed never advances the campaign RNG.
const COLS := 7
const ROWS := 5
const N := COLS * ROWS
const ROUTES := [
	[0,1,8,15,14,21,28,29,30,23,16,17,10,3,4,5,12,11,18,25,26,33,34],
	[28,21,22,15,14,7,0,1,2,9,10,17,24,23,30,31,32,25,18,19,12,5,6,13,20],
	[0,7,14,21,28,29,22,23,16,15,8,1,2,3,10,11,18,25,26,27,20,13,6],
	[14,7,0,1,8,9,16,15,22,29,30,31,24,25,18,11,10,3,4,5,6,13,20,27,34]
]
var index := 0
var route: Array[int] = []
var track: Array[int] = []
var marks: Array[int] = []
var gen := RandomNumberGenerator.new()
var lock := 0
var code: Array[int] = []
var picks: Array[int] = []
var note := ""
var hint := -1
var solved := false

func begin(which: int, seed_value: int) -> void:
	index = which
	solved = false
	gen.seed = seed_value + 12671 * (which + 1)
	note = ""
	hint = -1
	if index == 0:
		route.clear()
		var mirror_x := gen.randi_range(0,1)
		var mirror_y := gen.randi_range(0,1)
		for cell in ROUTES[gen.randi_range(0, ROUTES.size()-1)]:
			var x := int(cell) % COLS
			var y := int(cell) / COLS
			if mirror_x: x = COLS - 1 - x
			if mirror_y: y = ROWS - 1 - y
			route.append(y * COLS + x)
		if gen.randi_range(0,1): route.reverse()
		track = [route.front()]
		marks = [route[gen.randi_range(3,6)], route[gen.randi_range(10,13)], route[gen.randi_range(17,20)]]
	else:
		lock = 1
		_next_lock()

func _next_lock() -> void:
	picks.clear()
	code.clear()
	var bag := [1,2,3,4,5]
	for i in 3:
		code.append(bag.pop_at(gen.randi_range(0,bag.size()-1)))

func _coins() -> int:
	var n := 0
	for value in marks:
		if value in track: n += 1
	return n

func _near(a:int, b:int) -> bool:
	return absi(a%COLS - b%COLS) + absi(a/COLS - b/COLS) == 1

func _legal(cell:int) -> bool:
	if not cell in route or cell in track or not _near(track.back(),cell):
		return false
	return cell != route.back() or _coins() == 3

func _suggest() -> void:
	# The constructed path always solves the puzzle. Offer a rewind only if off-route.
	note = "A próxima tábua tem um losango azul."
	for i in track.size():
		if track[i] != route[i]:
			track.resize(i)
			note = "Voltei ao último trecho seguro. Siga o losango azul."
			break
	hint = route[track.size()]

func act(c, action:String) -> int:
	if solved or not action.begins_with("trial_"):
		return 0
	c.focus = 0
	note = ""
	hint = -1
	if action == "trial_skip":
		solved = true
		return 2
	if index == 0:
		if action == "trial_back" and track.size()>1:
			track.pop_back()
		elif action == "trial_reset":
			track.resize(1)
		elif action == "trial_hint":
			_suggest()
		elif action.begins_with("trial_walk_"):
			var cell := action.trim_prefix("trial_walk_").to_int()
			if _legal(cell):
				track.append(cell)
				if cell == route.back():
					solved = true
					return 1
				if cell in marks:
					c.audio.sfx("coin")
					note = ["","Uma já foi. Essa tentou se esconder na minha bota.","Duas moedas. A terceira está fingindo que é botão.","Pegamos as três! Agora vá até a bandeira."][_coins()]
				else:
					c.audio.sfx("move")
	else:
		if action == "trial_back" and picks.size()>0:
			picks.pop_back()
		elif action == "trial_reset":
			picks.clear()
		elif action == "trial_hint":
			var i := 0
			while i<picks.size() and picks[i]==code[i]: i += 1
			if i==3:
				note = "Boa! Agora gire a chave."
			else:
				picks.resize(i)
				hint = code[i]
				note = "Deixei os encaixes certos. Use a moeda de valor %d." % hint
		elif action.begins_with("trial_coin_"):
			var value := action.trim_prefix("trial_coin_").to_int()
			if value >= 1 and value <= 5 and value not in picks and picks.size()<3:
				picks.append(value)
				c.audio.sfx("coin")
		elif action == "trial_test" and picks.size()==3:
			if picks==code:
				if lock==2:
					solved = true
					return 1
				lock = 2
				_next_lock()
				c.audio.sfx("guard")
				note = "Primeiro trinco aberto! O segundo faz conta de cabeça."
			else:
				var hits := 0
				for i in 3:
					if picks[i]==code[i]: hits+=1
				note = "Você acertou %d de 3 posições. Tente outra combinação." % hits
				c.audio.sfx("miss")
				picks.clear()
	return 0

func paint(c) -> void:
	c.backdrop("market" if index == 0 else "port",.60)
	c.motes(18)
	c.band(0,100)
	c.tag("O TROCO QUE FUGIU    /    " + ("MERCADO" if index==0 else "CAIS"),48,32,16,c.GOLD)
	c.title("Rastro de cobre" if index==0 else "O segredo do cais",46,79,40)
	c.tag("DESAFIO OPCIONAL",1230,39,16,c.MUTED,260,2)
	c.txt("+3 tibares ao resolver",1230,74,23,c.MINT,330,2,c.BOLD)
	c.panel(Rect2(42,128,695,508),Color("0b242af8"),c.COPPER,true)
	c.panel(Rect2(759,128,479,508),Color("0c2029fa"),c.RIM,true)
	c.face({"npc":"mestre" if index==0 else "barqueiro"},Rect2(789,154,72,72))
	c.tag("O MESTRE" if index==0 else "O BARQUEIRO",885,178,16,c.GOLD)
	c.txt("Tábuas soltas" if index==0 else "Trinco %d de 2"%lock,885,211,25,c.CREAM,325,0,c.BOLD)
	c.line_gold(789,246,420)
	if index==0:
		_paint_path(c)
	else:
		_paint_code(c)
	c.button(Rect2(787,495,201,50),"Desfazer","trial_back",-1,false,track.size()>1 if index==0 else not picks.is_empty())
	c.button(Rect2(1004,495,204,50),"Recomeçar","trial_reset")
	c.button(Rect2(787,558,201,50),"Pedir dica","trial_hint",-1,true)
	c.button(Rect2(1004,558,204,50),"Pular","trial_skip")
	c.prompt("Escolha uma casa iluminada   •   A / Enter para avançar   •   Desfazer recupera a última tábua" if index==0 else "Escolha as moedas da esquerda para a direita   •   A / Enter confirma   •   Sem limite de tentativas")

func _stamp(c, pos:Vector2, size:float, value:int=0, faded:bool=false) -> void:
	var fill := Color("736353") if faded else Color("eea337")
	var edge := Color("a38e6b") if faded else Color("ffde85")
	var shade := Color("322a27") if faded else Color("73381b")
	for layer in [[size+2,3,Color("061623")],[size,3,shade],[size,0,edge],[size-3,0,shade],[size-5,0,fill]]:
		var points := PackedVector2Array()
		for i in 8:
			points.append((pos+Vector2.DOWN*float(layer[1])+Vector2.from_angle((i+.5)*PI/4)*float(layer[0])).round())
		c.draw_colored_polygon(points,layer[2])
	if value>0:
		c.tag(str(value),pos.x,pos.y+10,31,shade,size*1.5,1)
	else:
		c.diamond(pos,size*.46,shade)
		c.diamond(pos+Vector2.UP,size*.23,edge)
	if not faded:
		c.draw_rect(Rect2(pos+Vector2(-size*.52,-size*.7),Vector2(size*.5,3)),Color("fff7c8"))

func _paint_path(c) -> void:
	c.tag("COLETE AS TRÊS MOEDAS",72,170,17,c.GOLD)
	c.tag("%d / 3"%_coins(),700,170,21,c.MINT,100,2)
	var can_move := false
	for cell in N:
		var x := 76 + (cell%COLS)*90
		var y := 190 + (cell/COLS)*83
		var r := Rect2(x,y,86,78)
		var p := r.get_center()
		var current: bool = track.back()==cell
		var touched: bool = cell in track
		var open := _legal(cell)
		var selected: bool = open and c.hot(r,"trial_walk_%d"%cell)
		can_move = can_move or open
		if cell not in route or (touched and not current):
			c.draw_rect(r,Color("113845"))
			for j in 3:
				var phase: float = 0 if c.slow_motion else c.clock*.95
				var wave := sin(phase+cell*3.0+j)
				c.draw_rect(Rect2(x+18+wave*8+j*9,y+22+j*15,20-j*4,2),Color("33636b"))
			if touched:
				c.diamond(p,5,Color("a9926c"))
			continue
		c.draw_rect(r,Color("452e28"))
		var tint := Color("1c786d") if current else Color("3a6766") if open else Color("83573e")
		for j in 3:
			c.draw_rect(Rect2(x+3,y+3+24*j,80,22),tint.lightened(.05*j))
			c.draw_rect(Rect2(x+3,y+3+24*j,80,2),tint.lightened(.23))
			c.draw_rect(Rect2(x+7+(cell+j)*13%25,y+11+24*j,33,2),tint.darkened(.13))
			for dx in [7,75]:
				c.draw_rect(Rect2(x+dx,y+12+24*j,4,4),Color("392f24"))
		var glow := cell==hint
		if open or current:
			c.draw_rect(r.grow(-1),c.GOLD if selected else c.SKY if glow else c.MINT, false,4 if selected or glow else 2)
			if selected:
				c.diamond(r.position+Vector2(10,10),7,c.GOLD)
		if current:
			c.face(c.party[0] if not c.party.is_empty() else {"npc":"mestre"},Rect2(p.x-27,p.y-27,54,54),c.MINT)
		elif cell==route.back():
			var col:Color = c.MINT if _coins()==3 else c.CREAM
			c.draw_rect(Rect2(p.x-14,p.y-24,4,48),col)
			c.draw_colored_polygon(PackedVector2Array([p+Vector2(-10,-22),p+Vector2(21,-11),p+Vector2(-10,0)]),col)
		elif cell in marks:
			_stamp(c,p,22)
		elif open:
			c.diamond(p,7,c.CREAM if selected else c.MINT)
		if glow:
			c.diamond(p+Vector2(0,-30),9,c.SKY)
	c.prose("Pegue as três moedas e chegue à bandeira. As tábuas caem quando você sai delas. Só dá para andar de lado, para cima ou para baixo.",789,280,415,19,c.CREAM,5,25)
	var words := note
	if not can_move:
		words = "Sem saída! Desfaça um passo ou peça uma dica."
	elif words.is_empty():
		words = "O carpinteiro aceitou pagamento em promessas. Deu nisso."
	c.prose(words,789,423,415,18,c.MINT if can_move else c.RED,3,22)

func _paint_code(c) -> void:
	c.tag("SEGREDO DE TRÊS MOEDAS",74,172,17,c.GOLD)
	c.tag("SOMA   %d" % [picks.reduce(func(a,b):return a+b,0)],701,172,18,c.MINT,165,2)
	c.panel(Rect2(136,201,507,146),Color("492e26"),c.COPPER,true)
	for i in 3:
		var center := Vector2(236+154*i,274)
		c.draw_circle(center,51,Color("201c1d"))
		c.draw_arc(center,50,0,TAU,32,c.MINT if i==picks.size() else c.COPPER,3)
		if i<picks.size():
			_stamp(c,center,44,picks[i])
		else:
			c.tag(["I","II","III"][i],center.x,center.y+9,24,c.MINT if i==picks.size() else c.MUTED,80,1)
	for value in range(1,6):
		var p := Vector2(151+119*(value-1),436)
		var r := Rect2(p-Vector2(50,54),Vector2(100,108))
		var taken := value in picks
		var selected: bool = c.hot(r,"trial_coin_%d"%value,not taken and picks.size()<3)
		if selected or hint==value:
			c.panel(r,Color("23575a"),c.SKY if hint==value else c.GOLD)
		_stamp(c,p,41,value,taken)
	c.button(Rect2(149,533,480,62),"Girar a chave","trial_test",-1,true,picks.size()==3)
	# The sum and one known pair fix the third value. A second relation orders the pair.
	var total := code[0]+code[1]+code[2]
	var clues := ["As três moedas somam %d."%total]
	if lock==1:
		clues.append("A moeda da direita vale %d."%code[2])
		clues.append("A moeda do meio vale %d a %s que a da esquerda."%[absi(code[1]-code[0]),"mais" if code[1]>code[0] else "menos"])
	else:
		clues.append("As duas primeiras somam %d."%(code[0]+code[1]))
		clues.append("A moeda da esquerda vale %d a %s que a da direita."%[absi(code[0]-code[2]),"mais" if code[0]>code[2] else "menos"])
	var top := 280
	for clue in clues:
		c.diamond(Vector2(793,top-6),5,c.GOLD)
		c.prose(clue,811,top,397,19,c.CREAM,2,24)
		top += 27*mini(2,c.lines(clue,397,19).size())
	c.prose(note if not note.is_empty() else "O fabricante cobrou por trinco. O dono foi lá e pediu dois.",789,423,415,18,c.MINT,3,22)
