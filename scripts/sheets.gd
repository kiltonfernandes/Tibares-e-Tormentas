extends "res://scripts/session.gd"

const ATTR=["FOR","DES","CON","INT","SAB","CAR"]
const KEYS=["race","class","subclass","gear","feat"]
const LABELS=["Raça","Classe","Multiclasse","Equipamento","Talento"]
var after_edit:="setup"
var inspecting:=false
var sort_mode:="Todos"
var edit_source:="setup"
var read_only:=false

func header(s:String,right:String):
	band(0,82)
	title(s,38,54,39,CREAM,730)
	tag(right,1242,49,20,GOLD,460,2)

func draw_setup():
	backdrop("tavern",.68)
	header("Monte o grupo" if mode=="setup" else "Recompensa da feira",("O Troco que Fugiu" if campaign else "One-shot")+"   /   Nível "+str(lv))
	var rest=mode=="rest"
	var issue=""
	for i in 4:
		if problems(i)!="":issue=problems(i)
	if rest:
		txt("Nível 2! A turma recuperou os PV e PM. Escolha equipamento, talento ou multiclasse antes de ir ao cais.",42,121,22,CREAM,1190)
	elif issue!="":
		txt(issue,42,121,21,RED,1180)
	else:
		txt("Comece com o grupo da capa ou abra uma ficha para personalizar o personagem.",42,121,21,CREAM,1190)
	# Starting is the default gamepad action for a valid group.
	button(Rect2(923,588,316,55),"Rumo ao cais" if rest else "Começar sessão","depart" if rest else "session",14 if rest else 0,true,issue=="")
	for i in 4:
		var x=40+i*304
		var u=party[i]
		var r=Rect2(x,151,288,407)
		var on=hot(r,"edit"+str(i))
		var edge=GOLD if on else (RED if problems(i)!="" else RIM)
		panel(r,Color("133441") if on else Color("0d232df9"),edge,true)
		var cx=x+144
		face(u,Rect2(cx-72,176,144,144),edge)
		title(u.name,cx,360,34,CREAM,245,1)
		tag(u.race,cx,387,18,MUTED,240,1)
		tag(u["class"]+(" + "+u.subclass_name if u.subclass>=0 else ""),cx,414,22,GOLD,242,1)
		line_gold(x+25,433,238)
		tag("%d PV    %d PM    %d CA"%[u.max_hp,u.max_mp,u.ac],cx,467,19,MINT,248,1)
		draw_rect(Rect2(x+18,491,252,46),Color("236365") if on else Color("173842"))
		tag("Ajustar ficha",cx,521,20,GOLD if on else CREAM,220,1)
	button(Rect2(40,588,175,55),"Pausa" if rest else "Voltar","back",3)
	if campaign:
		if rest:tag("%d tibares recuperados"%session_coins,268,623,21,GOLD)
		else:tag("Grupo sugerido",265,622,20,MINT)
		button(Rect2(611,588,267,55),"Restaurar grupo","reset_group")
	else:
		button(Rect2(245,588,64,55),"-","lv_down",-1,false,lv>1)
		tag("Nível %d"%lv,394,621,21,CREAM,160,1)
		button(Rect2(480,588,64,55),"+","lv_up",-1,false,lv<30)
		button(Rect2(564,588,134,55),"Nível 30","maxlv")
		button(Rect2(713,588,185,55),"Restaurar","reset_group")
	prompt("Direcional para escolher   ·   A / Enter para confirmar   ·   B / Esc para voltar" if campaign else "Ajuste o nível de 1 a 30 para experimentar as opções avançadas. A força dos inimigos acompanha o grupo.")

func edit(i:int):
	slot=i
	old_state=squad_data()
	after_edit=mode
	go("sheet")

func remaining():
	var n=4
	for v in opts[slot].stats:n-=v
	return n

func draw_sheet():
	backdrop("tavern",.8)
	var u=party[slot]
	var err=problems(slot)
	header("Ficha de "+u.name,"Nível %d    /    %s"%( [lv, "Companhia" if city else ("Campanha" if campaign else "One-shot")] ))
	panel(Rect2(34,101,369,526),DARK,COPPER,true)
	face(u,Rect2(78,139,122,122))
	art.pawn(self,u,Vector2(299,262),126,clock)
	title(u.name,219,306,33,CREAM,304,1)
	tag(u.race+" · "+u["class"],219,336,20,GOLD,307,1)
	line_gold(65,356,304)
	for j in 2:
		var sk=u.skills[j]
		icon(skill_icon(sk.kind),54,371+j*108,44)
		tag(sk.name,103,392+j*108,20,GOLD,266)
		txt("%d PM   ·   Alcance %d"%[sk.cost,sk.range],103,417+j*108,17,MINT)
		prose(sk.description,65,446+j*108,308,17,CREAM,2,20)
	var names=[u.race,u["class"],u.subclass_name if u.subclass>=0 else "Nenhuma",u.equipment,u.feat_name]
	for j in 5:
		var x=425
		var y=101+j*78
		var rect=Rect2(x,y,395,70)
		var on=hot(rect,KEYS[j])
		panel(rect,Color("215057") if on else DARK,GOLD if on else RIM)
		tag(LABELS[j],x+18,y+24,16,MINT)
		tag(names[j],x+18,y+52,22,CREAM,345)
		diamond(Vector2(x+372,y+36),5,GOLD)
	button(Rect2(425,501,395,53),"Mudar nome","rename")
	button(Rect2(425,568,395,59),"Confirmar ficha","apply",-1,true,err=="")
	panel(Rect2(842,101,404,526),DARK,RIM)
	tag("ATRIBUTOS",866,140,19,GOLD)
	tag("%d pontos livres"%remaining(),1219,140,18,MINT,200,2)
	for i in 6:
		var y=161+i*54
		tag(ATTR[i],866,y+29,19,MUTED)
		tag(str(u.stats[i]),971,y+30,23,CREAM,70,1)
		button(Rect2(1036,y,77,42),"-","minus"+str(i),-1,false,opts[slot].stats[i]>0)
		button(Rect2(1132,y,77,42),"+","plus"+str(i),-1,false,remaining()>0)
	line_gold(870,494,345)
	tag("PV %d    PM %d    CA %d"%[u.max_hp,u.max_mp,u.ac],868,530,21,CREAM,348)
	txt("Ataque +%d   ·   Dano até %d"%[u.attack,u.damage],868,564,19,MUTED,348)
	txt("Movimento %d   ·   Alcance %d"%[u.speed,u.range],868,596,19,MUTED,348)
	button(Rect2(34,647,180,48),"Cancelar","back")
	txt(err if err!="" else "Treino de classe · "+u.training+"   /   Grau "+str(u.training_rank),241,679,20,RED if err!="" else MUTED,993)

func skill_icon(kind:String):
	return {"summon":9,"mark":11,"rally":6,"heal":7,"shield":6,"fire":8,"magic":9,"area":8,"frost":9,"push":6,"slow":9,"thrust":11,"poison":10,"sneak":10,"drain":10,"stun":5}.get(kind,5)

func collection()->Array:
	match field:
		"race":return char_db.races
		"gear":return char_db.equipment
		"feat":return char_db.feats
	return char_db.classes

func groups():
	match field:
		"race":return ["Todos","Básicas","Psiônicas","Monstruosas","Sub-raças","Variantes"]
		"class","subclass":return ["Todos","Básicas","Psiônicas","Prestígio","Épicas","NPC","Variantes"]
	return []

func refresh_catalog():
	catalog_ids=[]
	if field=="subclass" and category=="Todos" and search.is_empty():catalog_ids.append(-1)
	var data=collection()
	for i in data.size():
		var entry=data[i]
		if category!="Todos" and entry.group!=category:continue
		if search!="" and not str(entry.name).to_lower().contains(search.to_lower()):continue
		catalog_ids.append(i)
	catalog_page=0
	candidate=catalog_ids[0] if not catalog_ids.is_empty() else -1
	focus=0
	over=""

func choose(k:String):
	field=k
	category="Todos"
	search=""
	refresh_catalog()
	go("catalog")

func draw_catalog():
	backdrop("map",.81)
	var data=collection()
	var kind=LABELS[KEYS.find(field)]
	header(kind+" de "+opts[slot].name,"%d opções   /   Nível %d"%[data.size(),lv])
	var cats=groups()
	if not cats.is_empty():
		var w=1210.0/cats.size()
		for i in cats.size():
			button(Rect2(35+i*w,97,w-7,43),cats[i],"group"+str(i),-1,cats[i]==category)
	else:
		txt("Selecione para aplicar à ficha.",39,130,21,MUTED)
	var start=catalog_page*12
	var ids=catalog_ids.slice(start,start+12)
	for i in ids.size():
		var id=ids[i]
		var item=data[id] if id>=0 else {"name":"Sem multiclasse"}
		var level=int(item.get("level",1))
		var r=Rect2(35+int(i/6)*371,163+(i%6)*67,360,58)
		var on=hot(r,"pick"+str(id))
		if on:candidate=id
		panel(r,Color("1c565c") if on else DARK,GOLD if on else RIM)
		tag(item.name,r.position.x+16,r.position.y+36,20,CREAM,267)
		if item.has("level"):tag("Nv. %d"%level,r.end.x-14,r.position.y+36,16,MINT if level<=lv else RED,65,2)
	if ids.is_empty():txt("Nenhum resultado. Apague a busca com Backspace.",47,224)
	var pages=maxi(1,ceili(catalog_ids.size()/12.0))
	button(Rect2(36,581,207,52),"Anterior","prev",-1,false,catalog_page>0)
	tag("Página %d / %d"%[catalog_page+1,pages],405,614,20,CREAM,272,1)
	button(Rect2(559,581,207,52),"Próxima","next",-1,false,catalog_page+1<pages)
	panel(Rect2(790,162,455,471),DARK,COPPER,true)
	var u=party[slot]
	if not ids.is_empty():
		var entry=data[candidate] if candidate>=0 else {"name":"Sem multiclasse","desc":"Use os dois poderes da sua classe principal."}
		var op=opts[slot].duplicate(true)
		op.level=lv
		if field in ["gear","subclass","feat"]:op[field]=candidate
		var rid=candidate if field=="race" else race_ids[slot]
		var cid=candidate if field=="class" else class_ids[slot]
		u=roster.hero(slot,rid,cid,op)
		var msg=roster.requirement(rid,cid,lv,op.subclass)
		art.pawn(self,u,Vector2(1018,309),113,clock)
		title(entry.name,1018,355,30,GOLD,394,1)
		prose(entry.desc,822,392,385,19,CREAM,3)
		tag("PV %d    PM %d    CA %d    MOV %d"%[u.max_hp,u.max_mp,u.ac,u.speed],823,476,19,MINT,390)
		if entry.has("skills"):
			for j in 2:
				icon(skill_icon(entry.skills[j].kind),821,490+34*j,30)
				txt(entry.skills[j].name,858,514+34*j,18,CREAM,350)
		elif entry.has("stats"):
			var arr=[]
			for j in 6:
				if entry.stats[j]!=0:arr.append(ATTR[j]+" %+d"%int(entry.stats[j]))
			prose("    ".join(arr),823,518,384,18,MUTED,2)
		prose(msg if msg!="" else "Compatível com o grupo",823,583,386,18,RED if msg!="" else MINT,2)
	button(Rect2(35,651,205,48),"Voltar à ficha","back")
	txt("Busca · "+search if search!="" else "Digite para buscar   ·   LB / RB para virar a página",273,682,19,MUTED,955)
