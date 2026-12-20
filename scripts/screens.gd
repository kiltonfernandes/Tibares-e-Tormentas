extends "res://scripts/sheets.gd"
var trials=preload("res://scripts/trials.gd").new()
var trial_index:=0
var highlighted:=""
var last_focus:=0
var guide_page:=0
var name_keys="ABCDEFGHIJKLMNOPQRSTUVWXYZÁÉÍÓÚÃÇ"
var prev_pause:=""
var saved_grid:=false

func pause_btn():
	button(Rect2(1136,14,126,42),"Pausa","pause",2)

func draw_menu():
	backdrop("hero",.03,9)
	# A hand-placed shade leaves the sunset and all four companions visible.
	for i in 108:
		var alpha=.83*(1.0-smoothstep(0,107,i))
		draw_rect(Rect2(i*6,0,6,720),Color(.017,.063,.092,alpha))
	motes(46)
	var bob=0 if slow_motion else 3*sin(clock*1.4)
	var intro=1.0 if slow_motion else smoothstep(0,.56,elapsed)
	draw_texture_rect(LOGO,Rect2(20,17+bob-12*(1-intro),526,263),false)
	var y=270
	var items=[["Malpetrim","harbor",14],["O Troco que Fugiu","campaign",0],["One-shot","choose_length",1],["Opções","settings",2],["Créditos","credits",14],["Sair","quit",3]]
	if not checkpoint.is_empty():
		items.push_front(["Continuar campanha","continue",12])
	for i in items.size():
		var item=items[i]
		var rt=Rect2(65,y+i*55,403,48)
		var on=hot(rt,item[1])
		var chosen=on or i==0 and mouse_mode and over==""
		var bg=Color("155657f7") if chosen else Color("0b222ce9")
		panel(rt,bg,GOLD if chosen else Color("87744e"))
		icon(item[2],rt.position.x+12,rt.position.y+2,42)
		txt(item[0],rt.position.x+72,rt.position.y+34,24,GOLD if chosen else CREAM,302,0,BOLD)
		if chosen:
			diamond(Vector2(rt.end.x-21,rt.get_center().y),7,GOLD)
			diamond(Vector2(rt.end.x-21,rt.get_center().y),3,DARK)
	tag("V"+str(ProjectSettings.get_setting("application/config/version"))+"    /    "+("A para escolher   ·   View para tela cheia" if gamepad else "Enter para escolher   ·   F11 para tela cheia"),66,690,17,CREAM,463)

func draw_book():
	backdrop("map",.51)
	motes()
	panel(Rect2(94,68,1092,584),Color("0c202af7"),COPPER,true)
	var tr=Rect2(120,96,416,528)
	var tex=background("market")
	draw_texture_rect_region(tex,tr,Rect2(tex.get_size().x*.27,0,tex.get_size().y*tr.size.x/tr.size.y,tex.get_size().y))
	draw_rect(tr,GOLD,false,2)
	tag("CAMPANHA 1    /    MALPETRIM",584,151,19,MINT)
	title("O Troco que Fugiu",582,216,51,GOLD,548)
	line_gold(584,241,550)
	prose("Na taverna da Benta, a gorjeta criou pernas. Agora quatro aventureiros têm até o fim da feira para recuperar o caixa e descobrir quem está chamando o dinheiro da cidade.",584,293,534,24,CREAM,5)
	icon(1,578,429,44)
	tag("Iniciante    ·    Cerca de 20 min    ·    2 combates",633,460,20,MINT,506)
	if not checkpoint.is_empty():
		txt("A nova sessão substituirá o progresso ao começar.",583,510,18,RED,553)
	button(Rect2(797,544,338,59),"Montar o grupo","prepare",0,true)
	button(Rect2(583,544,195,59),"Voltar","back")

func draw_map():
	backdrop("map",.075,0)
	var points=[Vector2(330,308),Vector2(655,235),Vector2(688,449),Vector2(1004,304),Vector2(330,308)]
	for i in range(1,chapter+1):
		var last:Vector2=points[i-1]
		var p:Vector2=points[i]
		var n=ceili(last.distance_to(p)/17)
		for j in n:
			var dot=last.lerp(p,float(j)/n)
			draw_circle(dot,5,INK)
			draw_circle(dot,3,CREAM if i<chapter else GOLD)
	for i in range(4):
		var p:Vector2=points[i]
		var current=i==chapter%4
		draw_circle(p,26 if current else 15,DARK)
		draw_arc(p,25 if current else 14,0,TAU,40,GOLD if current else CREAM,3,true)
		if current:
			diamond(p,10+sin(clock*3)*2,GOLD)
			art.pawn(self,party[0],p+Vector2(0,-25),79,clock,"move" if not slow_motion else "idle")
		else:diamond(p,5,CREAM)
	band(0,70)
	title("Malpetrim",32,47,34)
	tag("O Troco que Fugiu    /    Ato %d de 5"%(chapter+1),380,43,19,GOLD)
	# Pause button is painted after the primary controls.
	panel(Rect2(82,549,1116,132),Color("0b202bf5"),COPPER,true)
	tag("PRÓXIMA PARADA",118,591,17,MINT)
	title(AREAS[chapter],118,639,38,GOLD,650)
	button(Rect2(824,585,333,61),"Ir até lá","arrive",14,true)

func draw_dialog():
	backdrop(ART[chapter],0.02,5)
	motes(18)
	panel(Rect2(25,18,450,54),Color("0a202cee"),COPPER)
	tag("ATO %d    /    %s"%[chapter+1,TITLES[chapter]],50,53,20,GOLD,403)
	# Pause button is painted after the primary controls.
	var d=DIALOGUE[chapter][page]
	var who=d[0]
	var u:Dictionary
	if who.is_valid_int():u=party[int(who)]
	elif who=="moeda":u={"name":"A gorjeta","is_coin":true}
	else:u={"npc":who,"name":{"mestre":"Mestre da mesa","benta":"Benta","barqueiro":"Seu Dito","cofre":"Cofre Faminto"}[who]}
	var last=page==DIALOGUE[chapter].size()-1
	var multi=last and chapter in [0,2]
	var top=436 if multi else 484
	panel(Rect2(32,top,1216,691-top),Color("081d28fa"),COPPER,true)
	face(u,Rect2(60,top+25,132,132))
	title(u.name,222,top+48,32,GOLD,730)
	tag("%d / %d"%[page+1,DIALOGUE[chapter].size()],1216,top+43,18,MUTED,95,2)
	prose(d[1],222,top+85,963,24,CREAM,3,28)
	if multi:
		if chapter==0:
			button(Rect2(217,604,468,58),"Examinar a fuligem  ·  INT","clue",14,true)
			button(Rect2(704,604,504,58),"Agarrar uma moeda  ·  DES","catch",12)
		else:
			button(Rect2(65,603,268,60),"Pagar 5 tibares","pay",12,true)
			button(Rect2(348,603,270,60),"Negociar · CAR","deal",1)
			button(Rect2(633,603,282,60),"Investigar · INT","examine",14)
			button(Rect2(930,603,284,60),"Ir pela frente","front",3)
	else:
		var action_text="Continuar"
		if last:action_text="Enfrentar o Cofre" if chapter==3 else ("Encerrar sessão" if chapter==4 else "Entrar na feira")
		button(Rect2(898,621,313,48),action_text,"advance",5 if last and chapter!=4 else -1,true)
		if page>0:button(Rect2(220,625,158,41),"Reler","reread")

func draw_check():
	backdrop(ART[chapter],.59)
	panel(Rect2(161,136,958,454),Color("0a1e29f8"),COPPER,true)
	var rolling=elapsed<.75 and not slow_motion and not test_mode and check_roll!=0
	if check_roll!=0:
		die(Vector2(302,323),check_roll,rolling,91)
		var good=check_roll+check_bonus>=check_dc
		tag("TESTE DE "+({"clue":"INTELIGÊNCIA","catch":"DESTREZA","examine":"INTELIGÊNCIA","deal":"CARISMA"}[check_route]),439,206,19,GOLD)
		title("Rolando o dado…" if rolling else ("Sucesso!" if good else "A mesa improvisa"),437,271,48,MINT if good or rolling else RED)
		if not rolling:
			tag("%s   /   d20  %d  %+d  =  %d     ·     CD %d"%[check_actor,check_roll,check_bonus,check_roll+check_bonus,check_dc],439,315,22,CREAM,634)
	else:
		icon(14,207,225,172)
		title("Pela janela" if approach=="boat" else "Pela entrada principal",438,275,44,GOLD,625)
	if not rolling:
		prose(check_note,439,373,620,24,CREAM,4)
		button(Rect2(437,485,623,62),"Seguir as moedas" if chapter==0 else "Procurar o armazém","travel",14,true)
	if chapter==2:tag("Bolsa · %d tibares"%session_coins,303,516,20,GOLD,208,1)

func draw_table():
	var k=story.terrain
	if phase==0:backdrop("tavern")
	elif k in ["alley","courtyard","stairs","warehouse"] and backgrounds.has("districts"):
		var n=["alley","courtyard","stairs","warehouse"].find(k)
		var atlas=background("districts")
		var unit=atlas.get_size()/2
		draw_texture_rect_region(atlas,SCREEN,Rect2(Vector2(n%2,n/2)*unit,unit).grow(-3))
	else:backdrop("port" if k=="dock" else k)
	motes(26)
	panel(Rect2(22,18,551,54),Color("091e28ef"),COPPER)
	tag("ONE-SHOT    /    "+story.location,45,53,20,GOLD,510)
	# Pause button is painted after the primary controls.
	panel(Rect2(32,382,1216,309),Color("081d28fa"),COPPER,true)
	title(story.title,67,439,38,GOLD,817)
	tag("Semente %d"%seed_value,1208,433,17,MUTED,276,2)
	if phase==0:
		face({"npc":"mestre"},Rect2(71,467,116,116))
		tag(story.client,216,483,20,MINT)
		prose(story.hook+" "+story.detail+" "+story.complication,216,520,984,22,CREAM,3)
		button(Rect2(214,603,479,59),"Investigar pistas  ·  INT","investigate",14,true)
		button(Rect2(715,603,488,59),"Negociar  ·  CAR","negotiate",12)
	else:
		var rolling=elapsed<.75 and not slow_motion
		die(Vector2(137,530),check_roll,rolling,58)
		if not rolling:
			tag("%s    /    %d %+d  contra CD %d    /    %s"%[check_actor,check_roll,check_bonus,check_dc,outcome],223,484,21,MINT if prepared else RED,966)
			prose(story.twist,223,526,956,23,CREAM,2)
			txt("Missão · "+story.goal,223,586,22,GOLD,900)
			button(Rect2(838,609,362,56),"Entrar em combate","battle",5,true)

func draw_end():
	backdrop(("ending" if campaign else "map") if won else ("warehouse" if encounter=="boss" else "port"),.38)
	if won:motes()
	panel(Rect2(87,350,1106,323),Color("091e2af9"),COPPER,true)
	icon(15 if won else 6,120,380,82)
	title("Fim da campanha" if won and campaign else ("Missão cumprida" if won else "O grupo recuou"),221,419,42,GOLD if won else RED)
	tag("O Troco que Fugiu" if campaign else story.title,221,454,21,MINT)
	prose(stage_message,126,505,1026,22,CREAM,2)
	if won:tag("+%d XP      +%d tibares     /     Total na mesa   %d XP   ·   %d tibares"%[session_xp,session_coins,xp,coins],126,567,20,GOLD,1000)
	if not won:button(Rect2(126,592,325,52),"Tentar de novo","retry",5,true)
	elif campaign:button(Rect2(126,592,325,52),"Ver créditos","credits",15,true)
	else:button(Rect2(126,592,325,52),"Repetir semente","replay",1,true)
	if encounter=="city":
		button(Rect2(470,592,329,52),"Voltar à cidade","habandon",3)
		return
	button(Rect2(470,592,329,52),"Nova one-shot","choose_length",0)
	button(Rect2(818,592,332,52),"Menu principal","menu",3)

func draw_battle():
	board.paint(self,clock)
	band(0,66)
	var actor=_actor()
	title(story.location,20,31,26,CREAM,409)
	tag("Rodada %d   /   %s"%[round_number,story.goal.capitalize()],21,54,16,GOLD,428)
	var index=0
	for i in initiative.size():
		var u=initiative[(i+turn_index)%initiative.size()]
		if not _alive(u):continue
		var xx=464+index*58
		face(u,Rect2(xx,11,43,43),GOLD if index==0 else RED if u.is_enemy else MINT)
		if index==0:diamond(Vector2(xx+21,59),5,GOLD)
		index+=1
	# Pause button is painted after the primary controls.
	panel(Rect2(974,66,306,549),Color("0c222c"),Color("486662"))
	face(actor,Rect2(993,88,75,75),RED if actor.is_enemy else GOLD)
	title(actor.name,1083,118,25,GOLD,177)
	tag(actor["class"],1083,143,16,MUTED,174)
	tag("CA %d   MOV %d"%[actor.ac,actor.speed],1083,166,16,MUTED,173)
	for i in 2:
		var v=actor.hp if i==0 else actor.mp
		var m=actor.max_hp if i==0 else actor.max_mp
		tag(("PV " if i==0 else "PM ")+"%d/%d"%[v,m],993,197+25*i,16,CREAM,98)
		bar(1097,184+25*i,161,13,v,m,MINT if i==0 else SKY)
	line_gold(993,238,265)
	if actor.is_enemy:
		title("Turno inimigo",1126,324,27,RED,267,1)
		art.pawn(self,actor,Vector2(1126,465),108,clock,"attack")
	else:
		button(Rect2(991,255,129,51),"Mover","move",4,selection=="move",not actor.moved and not reachable_cache.is_empty())
		button(Rect2(1129,255,133,51),"Atacar","attack",5,selection=="attack",not actor.acted)
		for j in 2:
			var sk=actor.skills[j]
			button(Rect2(991,317+j*62,271,54),sk.name+"  ·  %d"%sk.cost,"skill"+str(j),skill_icon(sk.kind),selection=="skill"+str(j),not actor.acted and actor.mp>=sk.cost)
		button(Rect2(991,446,118,49),"Bolsa","pack",12,false,not actor.acted)
		button(Rect2(1116,446,146,49),"Fim do turno","endturn")
		var info="Mova e ataque na ordem que preferir."
		var sel=selection if selection!="" else highlighted
		if sel=="pack":info="Use uma poção, éter ou antídoto. Custa uma ação."
		if sel.begins_with("skill"):
			var sk=_skill(actor,sel)
			info="%d PM · Alcance %d. %s"%[sk.cost,sk.range,sk.description]
		elif sel=="attack":info="Alcance %d. Escolha um inimigo ou uma caixa."%actor.range
		elif actor.acted:info="Ação usada. Mova ou encerre o turno."
		elif actor.moved:info="Escolha um ataque ou poder. Sem alvos? Encerre o turno."
		elif sel=="move":info="Escolha uma casa azul. O caminho aparece no chão."
		prose(info,995,528,264,18,CREAM,4,21)
	band(615,105)
	var dest=_occupant(hovered_cell)
	var pred=_preview(hovered_cell,selection)
	var warning=boss_hint if encounter=="boss" else ""
	if warning!="":
		panel(Rect2(18,80,413,45),Color("4a2132f3"),RED)
		tag(warning,35,110,18,CREAM,382)
	if grid_focus or not dest.is_empty() and dest.is_enemy:
		var who=(dest.name+"    "+str(dest.hp)+"/"+str(dest.max_hp)+" PV    "+_status(dest)) if not dest.is_empty() else "Destino"
		tag(who,24,649,20,CREAM,404)
		tag(pred,447,649,22,MINT if _can_target(hovered_cell,selection) else GOLD,480)
	else:
		tag(log_lines.back() if not log_lines.is_empty() else story.goal,24,649,20,CREAM,912)
	var help="LB / RB troca alvo     ·     A / Enter confirma     ·     B / Esc cancela" if grid_focus else "Direcional para escolher   ·   A / Enter confirma   ·   Start / Esc pausa"
	txt(help,24,692,18,MUTED,916)
	if grid_focus:button(Rect2(989,641,273,55),"Cancelar","cancel")
	else:button(Rect2(989,641,273,55),"Diário de combate","log",0)
