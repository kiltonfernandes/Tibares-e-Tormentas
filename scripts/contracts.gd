extends RefCounted
## Each slot owns a seeded sequence. An offer remains stable until closed.
const Master=preload("res://scripts/story_generator.gd")
const LABELS=["Principal","Caça","Coleta","Investigação","Escolta","Resgate","Secreta"]
const ACTIONS=["Armar uma tocaia","Colher uma amostra","Ouvir a testemunha","Escolher o desvio","Distrair a sentinela"]
const STATS=[1,4,3,0,5]
const ABBR=["FOR","DES","CON","INT","SAB","CAR"]
var master=Master.new()

func setup(c):
	if not c.world.has("contracts"):
		c.world.contracts={"seed":c.rng.randi_range(1,90000000),"offers":[],"archive":[],"rumor":false}
	var b=c.world.contracts
	while b.offers.size()<7:b.offers.append(_issue(b,b.offers.size(),{}))

func _issue(b,i:int,old:Dictionary):
	var number=int(old.get("number",0))+1
	var linked=i==0 and (number-1)%3!=0
	var kind=Master.KINDS[i-1] if i>0 and i<6 else ""
	var key=int(b.seed)+number*731+i*104729
	# Never offer a second copy of an open plot, including the one just paid.
	var reserved={}
	for existing in b.offers:reserved[existing.title]=true
	var q={}
	for attempt in 64:
		q=master.generate(key+attempt,kind,old.client if linked else "",key%16 if i==6 else key%6,old.title if linked else "")
		if not reserved.has(q.title):break
	q.merge({"number":number,"stage":0,"extra":false,"roll":"","route":"","packs":0,"danger":2 if i==6 else 1})
	return q

func _visible(c,i:int):
	return i<6 or c.world.contracts.rumor or c.world.get("chart",{}).get("secrets",[]).size()>0

func _gold(c,q):
	var guild=c.modules.town.level(c,"guild") if c.modules.has("town") else 1
	return int(q.reward)+2*(guild-1)+int(q.danger)*5+(12 if q.extra else 0)

func view(c,p:String):
	var b=c.world.contracts
	if p=="journal":
		c.hpage("Diário de bordo","Missões em curso e relatos de Malpetrim","Acompanhe as decisões do grupo. As páginas mais recentes aparecem primeiro.\n\nA guilda guarda os últimos 40 relatos concluídos.",14,"tavern")
		for i in 7:
			var q=b.offers[i]
			if q.stage>0:c.option("Em curso  ·  "+q.title,"read"+str(i),0)
		c.option("Consultar mural","board",14)
		for i in b.archive.size():c.option("Concluída  ·  "+b.archive[i].title,"past"+str(i),15)
		return
	if p.begins_with("past"):
		var n=p.trim_prefix("past").to_int()
		if n<b.archive.size():
			var log_entry=b.archive[n]
			c.hpage(log_entry.title,log_entry.client,log_entry.text,15,"ending")
			c.option("Voltar ao diário","journal",14)
			return
	if not p.begins_with("read"):
		c.hpage("Mural de contratos","Guilda de Malpetrim  /  %d entregas"%int(b.get("completed",0)),"A missão principal segue o mesmo contratante por três episódios. Os trabalhos paralelos podem ser aceitos juntos.\n\nCumpra um objetivo opcional ou encontre um segredo na cidade para revelar o bilhete lacrado.",0,"tavern")
		for i in 7:
			var q=b.offers[i]
			if _visible(c,i):
				c.option(("%s  ·  "%LABELS[i])+q.title,"read"+str(i),12 if q.stage else 0,true,("Em curso  •  " if q.stage else "")+q.location+"  /  "+q.goal)
			else:c.option("Bilhete lacrado","locked",2,false)
		c.option("Diário de bordo","journal",14)
		return
	var i=p.trim_prefix("read").to_int()
	var q=b.offers[i]
	var kind=Master.KINDS.find(q.kind)
	var at=int(c.world.place)==int(q.place)
	var info=q.client+"\n"+q.hook+"\n"+q.motive+".\n\n"+q.complication
	if q.stage>=2:info=q.roll+"\n"+q.twist+"\n\nObjetivo  ·  "+q.goal+"."
	var pay="\n\n%d tibares  ·  %d XP"%[_gold(c,q),30+10*int(q.danger)]
	if q.extra:pay+="  •  Extra incluso"
	var sub=LABELS[i]+(" %d/3"%((int(q.number)-1)%3+1) if i==0 else "")+"   /   "+q.location
	if i==0 or i==6:sub+="   /   "+q.kind.capitalize()
	c.hpage(q.title,sub,info+pay,14,"port" if q.terrain=="dock" else "tavern")
	if q.stage==0:
		c.option("Aceitar  ·  "+q.goal,"accept",0)
	elif q.stage==4:
		c.option("Entregar e receber a recompensa","finish",15)
	elif not at:
		c.option("Viajar  ·  "+q.location,"travel",4,true,"Confirme o destino no mapa e volte ao contrato depois da viagem.")
	elif q.stage==1:
		c.option(q.step+"  ·  "+ABBR[STATS[kind]],"trace",14,true,"Rolar d20 contra CD %d. Sucesso reduz a oposição."%int(q.dc))
		c.option("Comprar uma pista  ·  6 tibares","buy",12,c.coins>=6,"A pista reduz a oposição sem precisar de um teste.")
	else:
		if not q.extra:c.option("Extra  ·  "+ACTIONS[kind],"extra",1,true,"Assuma um risco maior por mais 12 tibares. A pista revela um contrato secreto.")
		if q.kind=="coleta":c.option("Reunir as peças  ·  %d/2"%int(q.packs),"gather",10)
		elif q.kind=="investigação" and q.route!="falha":c.option("Apresentar as provas à guarda","evidence",14)
		elif q.kind=="escolta" and q.stage==2:c.option("Conduzir a comitiva até a saída","escort",4)
		else:c.option("Enfrentar  ·  "+str(q.foes[0]),"fight",5,true,"%d oponentes. Dificuldade %d."%[_count(q),int(q.danger)])
	c.option("Diário de bordo","journal",14)

func _count(q):
	return mini(5,(4 if q.route=="falha" else 2)+(1 if q.extra else 0))

func act(c,a:String):
	var b=c.world.contracts
	if a=="board":c.hreplace("contracts");return
	if a=="journal" or a.begins_with("past") or a.begins_with("read"):
		if a.begins_with("read") and not _visible(c,a.trim_prefix("read").to_int()):return
		c.hopen("contracts",a)
		return
	if not c.hsub.begins_with("read"):return
	var i=c.hsub.trim_prefix("read").to_int()
	var q=b.offers[i]
	if a=="accept" and q.stage==0:
		q.stage=1
		c.note("Contrato aceito · "+q.title+" / "+q.location)
		return
	if a=="finish" and q.stage==4:
		var pay=_gold(c,q)
		c.earn(pay,30+int(q.danger)*10,2 if q.extra else 1)
		var summary=q.roll+"\n"+q.ending+"\n\nRecebidos %d tibares."%pay
		if q.extra:summary+=" O bilhete lacrado foi aberto."
		b.archive.push_front({"title":q.title,"client":q.client,"text":summary,"route":q.route,"extra":q.extra})
		if b.archive.size()>40:b.archive.pop_back()
		b.completed=int(b.get("completed",0))+1
		b.offers[i]=_issue(b,i,q)
		c.note(q.title+" · +%d tibares"%pay)
		c.hreplace("contracts","past0")
		return
	if q.stage<1 or q.stage>3:return
	if a=="travel":
		if c.modules.has("explore"):
			c.modules.explore.focus_place(c,int(q.place))
			c.hopen("explore")
		else:
			c.world.place=int(q.place)
			c.advance_time()
		return
	if int(c.world.place)!=int(q.place):return
	if q.stage==1:
		if a=="buy" and c.coins>=6:
			c.coins-=6
			q.route="compra"
			q.roll="Informante pago. A rota está livre."
		elif a=="trace":
			var skill=STATS[Master.KINDS.find(q.kind)]
			var best=0
			for j in c.party.size():
				if not c.opts[j].get("fallen",false):best=maxi(best,int(c.party[j].stats[skill]))
			var d=c.rng.randi_range(1,20)
			var mod=floori((best-10)/2.0)
			q.route="sucesso" if d+mod>=int(q.dc) else "falha"
			q.roll="d20 %d %+d / CD %d · %s."%[d,mod,int(q.dc),q.route]
			c.audio.sfx("dice")
			if q.route=="falha":q.danger+=1
		else:return
		q.stage=2
		return
	match a:
		"extra":
			if not q.extra:
				q.extra=true
				q.danger+=1
				b.rumor=true
				c.advance_time()
				c.note(ACTIONS[Master.KINDS.find(q.kind)]+" · Bilhete revelado!")
		"gather":
			if q.kind=="coleta":
				q.packs+=1
				c.advance_time()
				if q.packs==2:q.stage=4
		"evidence":
			if q.kind=="investigação" and q.route!="falha":q.stage=4
		"escort":
			if q.kind=="escolta" and q.stage==2:
				q.stage=3
				c.advance_time()
				c.note("A comitiva chegou à saída. O caminho está bloqueado!")
		"fight":
			if q.kind=="coleta" or (q.kind=="escolta" and q.stage!=3):return
			c.fight(str(i),q.title,q.terrain,q.foes.slice(0,_count(q)),int(q.danger),i==6)

func result(c,token:String,win:bool):
	var q=c.world.contracts.offers[token.to_int()]
	if win and int(q.stage) in [2,3]:q.stage=4
