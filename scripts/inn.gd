extends RefCounted
## A ficha inteira acompanha o herói, incluindo estudo, condições e bolsa.
const GUESTS := [
	["Dandara",0,9,"Eu achava os barcos perdidos pelo canto das gaivotas. Hoje as danadas cobram pedágio."],
	["Neco",4,5,"Toco de graça. Pra parar, cobro o dobro."],
	["Jandira",1,8,"Tenho um escudo com quatro marcas de dentada. Três são de dragão. A última prefiro esquecer."],
	["Lua",5,6,"A mangueira do pátio me pediu para investigar o sumiço de três mangas. Vocês têm um álibi?"],
	["Zico",7,7,"Comprei uma bota que anda sozinha. Falta encontrar quem vendeu o outro pé."],
	["Coral",2,10,"Faço uma chuva de faíscas tão bonita que a guarda já me multou duas vezes."],
	["Pedrão",6,4,"Fui estivador dez anos. Se a coisa tem alça, eu levanto. Sem alça também."],
	["Pipa",3,1,"Devolvi todas as carteiras que achei no baile. Então por que o guarda quer saber onde eu achei?"]
]
# Primeira fala, duas réplicas, dois desfechos.
const TALK := [
	["A Benta disse que quem lavar os pratos ganha o jantar. Quem topa?",
	"Eu seco, você lava.","Vamos encantar a louça.",
	"O grupo recebe uma salva de palmas dos cozinheiros.","Um prato se alista na guarda. Benta embrulha o peixe que sobrou."],
	["O barqueiro jura ter visto uma sereia no canal. A gente avisa a guarda?",
	"Melhor conferir a história.","Vamos levar uma isca.",
	"A voz era do próprio barqueiro ensaiando um dueto. Ele agradece a discrição.","A isca atrai um peixe tão curioso que ele pede a receita."],
	["Tem uma corrida de caranguejos na praça. Qual vai ser o nosso?",
	"O que anda de frente.","O que fugiu da panela.",
	"O juiz inventa o prêmio de originalidade.","O caranguejo tem um mapa dos melhores pesqueiros do porto."],
	["Amanhã é dia de feira. Quer fazer uma surpresa pra Benta?",
	"Vou pintar o letreiro.","Vou cuidar do almoço.",
	"A vizinhança aparece para ver a placa e acaba ficando para o café.","O pescador deixa uma amostra do peixe da manhã."],
	["Uma moeda me pediu direções até a praça. O que você faria?",
	"Acompanhava até lá.","Levava pra conhecer o cais.",
	"A moeda apresenta a turma à associação dos pequenos trocos.","Um peixe confunde o brilho da moeda com uma mosca e pula dentro da canoa."],
	["Tão pagando uma rodada pra quem adivinhar a idade da figueira.",
	"Vamos chamar o jardineiro.","A gente conta os anéis?",
	"O jardineiro revela que plantou a árvore no aniversário da cidade. A mesa toda brinda.","A figueira se ofende e derruba um cesto de pesca."],
]
func setup(c):
	if not c.world.has("lodging"):
		c.world.lodging={"bench":[],"hired":[],"talk_day":-1,"last_line":""}

func _rank(c)->int:
	return c.modules.town.level(c,"inn") if c.modules.has("town") else 1

func rate(c)->int:
	return 22-2*_rank(c)

func _card(id:int)->Dictionary:
	var line:Array=GUESTS[id]
	return {"race":line[1],"job":line[2],"opts":{"name":line[0],"gear":0,"feat":0,"subclass":-1,"stats":[0,0,0,0,0,0],"pouch":{},"equipped":{}}}

func _eligible(c,unit:Dictionary)->bool:
	return c.roster.requirement(int(unit.race),int(unit.job),c.lv,int(unit.opts.subclass))==""

func available(c)->Array:
	var free=[]
	for k in GUESTS.size():
		var id=posmod(int(c.world.day)-1+k,GUESTS.size())
		if str(id) in c.world.lodging.hired:continue
		if _eligible(c,_card(id)):free.append(id)
		if free.size()>=3+_rank(c):break
	return free

func recruit(c,id:int)->bool:
	if id not in available(c) or c.coins<rate(c):return false
	var card:=_card(id)
	c.coins-=rate(c)
	c.world.lodging.hired.append(str(id))
	c.world.lodging.bench.append(card)
	c.note("%s entrou para a reserva.  −%d T"%[card.opts.name,rate(c)])
	return true

func substitute(c,bench:int,slot:int)->bool:
	var reserves:Array=c.world.lodging.bench
	if bench<0 or bench>=reserves.size() or slot<0 or slot>=4:return false
	var incoming:Dictionary=reserves[bench]
	if not _eligible(c,incoming):return false
	var outgoing={"race":c.race_ids[slot],"job":c.class_ids[slot],"opts":c.opts[slot].duplicate(true)}
	reserves[bench]=outgoing
	c.race_ids[slot]=int(incoming.race)
	c.class_ids[slot]=int(incoming.job)
	c.opts[slot]=incoming.opts.duplicate(true)
	for k in ["feat","gear","subclass"]:c.opts[slot][k]=int(c.opts[slot][k])
	for j in 6:c.opts[slot].stats[j]=int(c.opts[slot].stats[j])
	c._make_party()
	c.note("%s assumiu o lugar de %s."%[incoming.opts.name,outgoing.opts.name])
	return true

func _speaker(c)->int:return posmod(int(c.world.day)-1,4)
func _topic(c)->Array:return TALK[posmod(int(c.world.day)-1,TALK.size())]

func chat(c,answer:int)->bool:
	var home:Dictionary=c.world.lodging
	if int(home.talk_day)==int(c.world.day) or answer not in [0,1]:return false
	var tale=_topic(c)
	home.talk_day=int(c.world.day)
	home.last_line=tale[3+answer]+("  +1 de reputação." if answer==0 else "  +1 peixe no baú.")
	if answer==0:c.earn(0,0,1)
	else:c.give("fish",1)
	c.note("%s e %s conversaram na taverna. %s"%[c.party[_speaker(c)].name,c.party[(_speaker(c)+1)%4].name,home.last_line])
	return true

func _candidate(c,person:Dictionary)->Dictionary:
	var o:Dictionary=person.opts.duplicate(true)
	o.level=c.lv
	return c.roster.hero(0,int(person.race),int(person.job),o)

func _short(c,card:Dictionary)->String:
	return "%s   ·   %s   ·   %s"%[card.opts.name,c.char_db.races[int(card.race)].name,c.char_db.classes[int(card.job)].name]

func view(c,p:String):
	var bench:Array=c.world.lodging.bench
	var services:bool=c.modules.has("town")
	if p=="chat":
		var done:=int(c.world.lodging.talk_day)==int(c.world.day)
		var lead:=_speaker(c)
		var topic:=_topic(c)
		var msg=c.world.lodging.last_line if done else c.party[lead].name+" pergunta a "+c.party[(lead+1)%4].name+"\n\n"+topic[0]
		c.hpage("Conversa na taverna","Uma história a cada dia",msg,0,"tavern")
		if done:c.option("Voltar ao salão","back",3)
		else:
			c.option(topic[1],"reply/0",0,true,"O pessoal do bairro vai gostar.  +1 de reputação")
			c.option(topic[2],"reply/1",12,true,"A história termina com um peixe no baú.")
		return
	if p=="recruit":
		var ids:=available(c)
		var subtitle:="Contrate para a reserva e depois escolha quem entra na formação."
		if ids.is_empty():subtitle="Todos os hóspedes já fazem parte da sua companhia."
		c.hpage("Gente nova","Taverna   /   %d tibares por contratação"%rate(c),subtitle,13,"tavern")
		c.canvas=true
		for k in ids:c.option(_short(c,_card(k)),"invite/"+str(k),13,true,"Conheça a história e os poderes antes de contratar.")
		if ids.is_empty():c.option("Voltar ao salão","back",3)
		return
	if p.begins_with("invite/"):
		var n:=int(p.get_slice("/",1))
		if n in available(c):
			c.hpage("Proposta de trabalho",_short(c,_card(n)),"Ao aceitar, %s fica na reserva até você escolher uma vaga."%GUESTS[n][0],0,"tavern")
			c.canvas=true
			c.option("Contratar  ·  %d T"%rate(c),"hire/"+str(n),12,c.coins>=rate(c),"O pagamento sai do caixa da companhia.")
			c.option("Ver outros candidatos","back",3)
			return
	if p=="bench":
		c.hpage("Reserva","%d na reserva   /   4 em atividade"%bench.size(),"O equipamento, a bolsa, as condições e o treinamento acompanham quem sai. Selecione o herói que vai entrar.",13,"tavern")
		c.canvas=true
		for i in bench.size():
			c.option(_short(c,bench[i]),"swap/"+str(i),13,_eligible(c,bench[i]),"Escolha a vaga na próxima tela.")
		if bench.is_empty():c.option("Conhecer os hóspedes","recruit",13)
		return
	if p.begins_with("swap/"):
		var i:=int(p.get_slice("/",1))
		if i>=0 and i<bench.size():
			c.hpage("Troca de formação",_short(c,bench[i]),"Quem vai dar lugar a %s?"%bench[i].opts.name,13,"tavern")
			c.canvas=true
			for j in 4:c.option("Substituir "+c.party[j].name,"field/%d/%d"%[i,j],13)
			return
	c.hpage("Taverna da Benta","Nível %d   /   %d na reserva"%[_rank(c),bench.size()],"Um caldo quente, uma boa história e quatro lugares na mesa. O salão recebe gente nova ao amanhecer.",0,"tavern")
	c.canvas=true
	c.option("Contratar aventureiros","recruit",13)
	c.option("Trocar integrantes","bench",6)
	c.option("Conversar à mesa","chat",0)
	if services:
		var charge:int=c.modules.town.room_rate(c)
		c.option("Dormir até amanhã  ·  %d T"%charge,"rest",7,c.coins>=charge,"Recupera PV e PM do grupo ativo. O templo atende feridos e caídos.")
		c.option("Tratamento e ressurreição","care",9)
	if c.modules.has("items"):c.option("Baú compartilhado","vault",12)
	if c.modules.has("contracts"):c.option("Mural de contratos","contracts",14)
	if services:c.option("Reformar a taverna","upgrade",2)

func _preview(c)->Dictionary:
	if c.hsub=="recruit" or c.hsub.begins_with("invite/"):
		var ids:=available(c)
		if ids.is_empty():return {}
		var id:int=ids[0]
		for src in [c.hsub,c.hint]:
			if src.begins_with("invite/") and int(src.get_slice("/",1)) in ids:id=int(src.get_slice("/",1))
		var card:=_card(id)
		card.bio=GUESTS[id][3]
		return card
	if c.hsub=="bench" and not c.world.lodging.bench.is_empty():
		var n:=0
		if c.hint.begins_with("swap/"):n=int(c.hint.get_slice("/",1))
		return c.world.lodging.bench[clampi(n,0,c.world.lodging.bench.size()-1)]
	return {}

func paint(c,r:Rect2):
	var card:=_preview(c)
	var x:=r.position.x
	var y:=r.position.y
	if not card.is_empty():
		var u:=_candidate(c,card)
		c.panel(r,c.DARK,c.COPPER,true)
		c.face(u,Rect2(x+31,y+32,156,156))
		c.title(u.name,x+212,y+81,40,c.GOLD,439)
		c.tag(u.race+"   ·   "+u["class"],x+214,y+115,21,c.MINT,428)
		c.txt("%d PV básicos   ·   %d PM básicos"%[u.max_hp,u.max_mp],x+215,y+152,20,c.CREAM,440)
		var xp:=int(card.opts.get("study",{}).get("xp",0))
		var state:="Caído" if card.opts.get("fallen",false) else ("Envenenado" if card.opts.get("ailment","")!="" else "Na reserva")
		var note:=str(card.get("bio","%s  ·  %d XP individuais  ·  %d peças equipadas."%[state,xp,card.opts.get("equipped",{}).size()]))
		c.prose(note,x+35,y+236,r.size.x-70,22,c.CREAM,3,27)
		c.line_gold(x+34,y+310,r.size.x-68)
		c.tag("PODERES DE CLASSE",x+34,y+344,17,c.MUTED)
		for j in 2:
			var xx=x+35+315*j
			c.icon(c.skill_icon(u.skills[j].kind),xx,y+363,48)
			c.tag(u.skills[j].name,xx+54,y+387,20,c.GOLD,251)
			c.txt("%d PM   ·   Alcance %d"%[u.skills[j].cost,u.skills[j].range],xx+54,y+412,17,c.MUTED,245)
		return
	for i in 4:
		var a=c.party[i]
		var xx=x+4+(i%2)*346
		var yy=y+4+(i/2)*225
		var on:bool=c.hint=="field/"+str(c.hsub.get_slice("/",1))+"/"+str(i)
		c.panel(Rect2(xx,yy,337,216),c.DARK,c.GOLD if on else c.RIM,true)
		c.face(a,Rect2(xx+20,yy+26,96,96))
		c.title(a.name,xx+132,yy+57,27,c.GOLD,185)
		c.tag(a["class"],xx+132,yy+89,19,c.MINT,181)
		c.txt(a.race,xx+132,yy+115,17,c.MUTED,183)
		c.bar(xx+23,yy+145,286,8,a.hp,a.max_hp,c.MINT)
		var detail:="Caído" if a.hp==0 else ("Veneno" if a.get("sick",false) else "%d/%d PV"%[a.hp,a.max_hp])
		c.tag(detail+"   ·   %d/%d PM"%[a.mp,a.max_mp],xx+23,yy+186,18,c.CREAM,285)

func act(c,a:String):
	var cmd:=a.get_slice("/",0)
	var arg:=int(a.get_slice("/",1)) if a.contains("/") else -1
	match cmd:
		"back":c.hback()
		"recruit","chat","bench","invite","swap":c.hopen("inn",a)
		"hire":
			if recruit(c,arg):c.hreplace("inn","swap/"+str(c.world.lodging.bench.size()-1))
			else:c.toast("Saldo insuficiente ou hóspede indisponível.")
		"field":
			if a.count("/")==2 and substitute(c,arg,int(a.get_slice("/",2))):c.hback()
		"rest":
			if c.modules.has("town"):c.modules.town.rest(c)
		"care":c.hopen("town","care")
		"contracts":c.hopen("contracts")
		"vault":c.hopen("items","vault")
		"upgrade":c.hopen("town","inn")
		"reply":chat(c,arg)
