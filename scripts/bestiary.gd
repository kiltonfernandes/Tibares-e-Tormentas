extends RefCounted
## Os nomes anotados na mesa devem continuar legíveis depois de salvar.
## O registro guarda os atributos da última luta, já com nível e terreno.

const TYPES = {
	"Maré": ["fish","pearl","dock","Cais do Coral"],
	"Colônia": ["herb","wood","courtyard","Horta dos Sinos"],
	"Pedra": ["ore","crystal","stairs","Pedreira Velha"],
	"Sombra": ["wood","crystal","warehouse","Galpão das Velas"],
	"Escama": ["hide","scale","alley","Beco das Cascas"],
	"Moeda": ["ore","pearl","market","Mercado do Sino"],
	"Bando": ["hide","ore","alley","Rua do Vidro"]
}
const ELEMENT = {"fire":"fogo","frost":"gelo","poison":"veneno","magic":"magia"}
# Família, miniatura, resistência, fraqueza, deslocamento, alcance e nota de campo.
const FAUNA = {
	"Arpoador de sal":["Maré",28,"frost","fire",3,3,"Atira com arpões feitos de sal. Em dia de chuva, só leva o cabo."],
	"Enguia alada":["Maré",42,"poison","frost",5,1,"Espera a maré virar para voar de volta ao ninho."],
	"Vigia do recife":["Maré",14,"fire","frost",3,2,"Avisa os barcos de um recife cobrando pedágio."],
	"Garça de prata":["Maré",25,"magic","poison",4,3,"Faz o ninho com anzóis. O brilho denuncia o par a três léguas."],
	"Vespa de brejo":["Colônia",26,"poison","fire",5,1,"Guarda o favo mesmo no inverno. Detesta fumaça de lareira."],
	"Raiz de ronda":["Colônia",43,"frost","fire",2,2,"Troca de canteiro à noite e confunde o jardineiro de dia."],
	"Fada do mofo":["Colônia",45,"poison","frost",3,3,"Canta até o pão criar pernas. A padaria já pediu silêncio."],
	"Onça de folha":["Colônia",31,"fire","magic",5,1,"A pele imita folhas ao vento. O espirro costuma entregá-la."],
	"Casco de cobre":["Pedra",27,"poison","magic",2,1,"O casco retine como uma panela depois de um golpe forte."],
	"Gárgula de cal":["Pedra",44,"fire","frost",3,1,"Vigiar é fácil. Difícil é ficar parada com uma pomba na cabeça."],
	"Talha-rocha":["Pedra",47,"frost","magic",2,2,"Enterra no chão os fragmentos que arranca das paredes."],
	"Touro de basalto":["Pedra",13,"fire","poison",4,1,"Já derrubou três muros e uma tabuleta de entrada proibida."],
	"Vulto da salga":["Sombra",46,"poison","fire",4,1,"O rastro cheira a sardinha. Foi assim que acharam a toca."],
	"Ladra de luz":["Sombra",11,"magic","frost",4,2,"Torce o pavio de cada vela que encontra."],
	"Fagulha roxa":["Sombra",12,"fire","frost",3,3,"Imita um lampião para atrair vigias distraídos."],
	"Égide da bruma":["Sombra",44,"frost","magic",3,2,"Um velho escudo que ainda procura o braço de seu dono."],
	"Rasga-rede":["Escama",14,"poison","frost",4,1,"Morde as cordas do cais para afiar a dentição."],
	"Draco do telhado":["Escama",36,"frost","fire",3,2,"Gela as telhas e observa os gatos escorregarem."],
	"Brasa de barro":["Escama",35,"fire","frost",3,3,"Nasceu na olaria e ainda dorme dentro de um forno."],
	"Serpe de ouro":["Escama",40,"magic","poison",4,2,"As placas douradas perdem a cor fora da cidade."],
}
const BROODS = ["Maré","Colônia","Pedra","Sombra","Escama"]
const ELITE = "Veterano · "
const RARE = "Raro · "
func pack(family:String, seed_value:int, tier:int=0) -> Array:
	var stock=[]
	for label in FAUNA:
		if FAUNA[label][0]==family:stock.append(label)
	if stock.is_empty():stock=["Batedor","Fundeiro","Vigia","Capitão"]
	var units=[]
	for i in 5:units.append(stock[posmod(seed_value+i,stock.size())])
	if tier>0:units[1]=ELITE+stock[2]
	if tier>=2:units[0]=RARE+stock[3]
	return units

func base_name(label:String) -> String:
	if label.begins_with("Tibar "):return "Tibar"
	return label.trim_prefix(ELITE).trim_prefix(RARE)

func prepare(_c, actor:Dictionary):
	var label=str(actor.name)
	var species=base_name(label)
	var entry=FAUNA.get(species,[])
	if GUARDS.has(species):actor.bestiary_sprite=GUARDS[species][1]
	if not entry.is_empty():
		actor.bestiary_sprite=entry[1]
		actor.resistances=[entry[2]]
		actor.vulnerabilities=[entry[3]]
		actor.speed=entry[4]
		actor.range=entry[5]
		if entry[4]==2:actor.ac+=1
	if label.begins_with(ELITE) or label.begins_with(RARE):
		var rare=label.begins_with(RARE)
		actor.elite=true
		actor.max_hp+=10 if rare else 6
		actor.hp=actor.max_hp
		actor.attack+=1
		actor.damage+=2 if rare else 1
		actor["class"]="Raro" if rare else "Veterano"

const NAMES={"ore":"minério","fish":"peixe","pearl":"pérola","herb":"erva","wood":"madeira","crystal":"cristal","hide":"couro","scale":"escama"}
const GUARDS={
	"Enguia de bronze":["Maré",42],
	"Coveiro de sal":["Pedra",47],
	"Rainha do recife":["Maré",28]
}
func setup(c):
	if not c.world.has("codex"):
		c.world.codex={"seen":{},"drops":{},"bounty":"","quota":0,"count":0,"won":0,"last":[]}

func family_of(actor:Dictionary) -> String:
	var species=base_name(actor.name)
	if FAUNA.has(species):return FAUNA[species][0]
	if GUARDS.has(species):return GUARDS[species][0]
	if actor.get("is_coin",false) or actor.name=="Cofre Faminto":return "Moeda"
	return "Bando"

func _drop(c,entry,material:String,amount:int):
	c.give(material,amount)
	for ledger in [entry.loot,c.world.codex.drops]:
		ledger[material]=int(ledger.get(material,0))+amount

func record(c,enemy:Dictionary,killed:bool):
	var codex=c.world.codex
	var label=str(enemy.name)
	if label.begins_with("Tibar "):label="Tibar"
	var family=family_of(enemy)
	var entry=codex.seen.get(label,{"kills":0,"met":0,"family":family,"loot":{}})
	entry.met+=1
	entry.unit={}
	for key in ["is_enemy","is_coin","is_boss","class_id","bestiary_sprite","name","elite","range","max_hp","damage","attack","ac","speed","level","resistances","vulnerabilities"]:
		if enemy.has(key):entry.unit[key]=enemy[key]
	codex.seen[label]=entry
	if not killed:return
	entry.kills+=1
	if entry.kills==1:
		# Materiais bônus na primeira vitória. A carteira da campanha continua separada.
		_drop(c,entry,TYPES[family][1],1)
		codex.last.push_front(label)
		if codex.last.size()>5:codex.last.pop_back()
	var rich=label.begins_with(RARE) or enemy.get("is_boss",false)
	var elite=enemy.get("elite",false)
	var rare=rich or posmod(label.hash()+int(entry.kills),3 if elite else 6)==0
	_drop(c,entry,TYPES[family][int(rare)],2 if elite or rich else 1)
	if codex.bounty==family:codex.count=mini(int(codex.count)+1,int(codex.quota))

func _report(table) -> String:
	var parts=[]
	for id in table:parts.append("%s ×%d"%[NAMES[id],table[id]])
	return ", ".join(parts)

func _traits(table) -> String:
	var parts=[]
	for id in table:parts.append(ELEMENT.get(id,id))
	return ", ".join(parts) if parts else "nenhuma"

func _family_rows(c,family):
	var rows=[]
	for label in c.world.codex.seen:
		if c.world.codex.seen[label].family==family:rows.append(label)
	rows.sort()
	return rows

func _pay(codex):
	return 12+5*int(codex.quota)

func _bounty(codex):
	if codex.bounty=="":return "A guilda aceita um contrato por vez. Escolha uma família para rastrear."
	return "Contrato de %s · %d/%d\nPrêmio de %d tibares e 1 de reputação."%[codex.bounty,codex.count,codex.quota,_pay(codex)]

func view(c,p:String):
	var book=c.world.codex
	if p.begins_with("entry/") and book.seen.has(p.substr(6)):
		var label=p.substr(6)
		var e=book.seen[label]
		c.hpage(label,e.family+"   /   Caderno de campo",_bounty(book),14,"warehouse")
		c.canvas=true
		c.option("Ver família · "+e.family,"family/"+e.family,13)
		c.option("Materiais coletados","loot",12)
		return
	if p=="loot":
		c.hpage("Espólios","Registro de todas as caçadas","O caderno conta tudo que veio dos inimigos, inclusive os materiais vendidos ou usados em receitas.\n\n"+(_report(book.drops) if not book.drops.is_empty() else "Ainda sem coletas.")+"\n\nPrimeiras vitórias recentes\n"+", ".join(book.last),12,"market")
		c.option("Consultar a mochila","items",12,c.modules.has("items"))
		c.option("Abrir o bestiário","book",14)
		return
	if p.begins_with("family/") and TYPES.has(p.substr(7)):
		var family=p.substr(7)
		var list=_family_rows(c,family)
		var breed=TYPES[family]
		var bio="Coleta · %s e %s.\n\n"%[NAMES[breed[0]],NAMES[breed[1]]]
		if family in BROODS:
			bio+="Rastro em %s. Em toda terceira patrulha há um veterano. Em toda quinta, uma criatura rara.\n\n"%breed[3]
		elif family=="Moeda":bio+="Procure as moedas animadas na campanha O Troco que Fugiu.\n\n"
		else:bio+="Patrulhe as ruelas para procurar os bandos locais.\n\n"
		c.hpage(family,"%d registro%s"%[list.size(),"" if list.size()==1 else "s"],bio+_bounty(book),5,"port")
		if book.bounty=="" and family!="Moeda":
			c.option("Aceitar contrato · "+family,"track/"+family,0,true,"Valem apenas abates depois de aceitar.")
		if family!="Moeda":c.option("Patrulhar · "+breed[3],"hunt/"+family,5,true,"Entre em combate contra três adversários.")
		for key in list:
			var entry=book.seen[key]
			c.option("%s   ·   %d vitória%s"%[key,entry.kills,"" if entry.kills==1 else "s"],"entry/"+key,15 if entry.kills>=3 else 14)
		if family=="Moeda" and list.is_empty():c.option("Voltar ao bestiário","book",14)
		return
	var recent="O primeiro abate de cada espécie rende um material extra. Vença três vezes para conhecer as defesas elementais."
	c.hpage("Bestiário","%d registros   /   %d contratos pagos"%[book.seen.size(),book.won],_bounty(book)+"\n\n"+recent+"\n\nÚltimas descobertas\n"+(", ".join(book.last) if book.last else "Aguardando a primeira vitória."),14,"warehouse")
	if book.bounty!="":
		if book.count>=book.quota:c.option("Receber · %d tibares"%_pay(book),"cash",15)
		else:c.option("Encerrar contrato sem prêmio","cancel",3)
	c.option("Espólios · materiais coletados","loot",12)
	for f in TYPES:c.option("%s   ·   %d registros"%[f,_family_rows(c,f).size()],"family/"+f,5 if book.bounty==f else 13)

func paint(c,r:Rect2):
	var label=c.hsub.substr(6)
	var info=c.world.codex.seen[label]
	var u=info.unit
	var count=int(info.kills)
	var base=base_name(label)
	var x=r.position.x+30
	var y=r.position.y+36
	c.panel(r,c.DARK,c.COPPER,true)
	c.tag("REGISTRO DE CAMPO    /    "+info.family.to_upper(),x,y,17,c.MINT,r.size.x-54)
	c.art.pawn(c,u,Vector2(x+94,y+191),158,0 if c.slow_motion else c.clock)
	c.title(label,x+211,y+54,28,c.GOLD,r.size.x-278)
	c.txt("%d avistamento%s    ·    %d vitória%s"%[info.met,"" if info.met==1 else "s",count,"" if count==1 else "s"],x+211,y+86,19,c.CREAM)
	var lines=[
		"PV %d     CA %d     Nível %d"%[u.max_hp,u.ac,u.level],
		"Ataque +%d   Dano %d   MOV %d   Alcance %d"%[u.attack,u.damage,u.speed,u.range],
		"Resistência · "+_traits(u.resistances)+"     Fraqueza · "+_traits(u.get("vulnerabilities",[]))
	]
	for i in 3:
		var row=lines[i] if count>i else "Após %d vitória%s"%( [i+1,"" if i==0 else "s"] )
		c.txt(row,x+211,y+123+i*30,19,c.MINT if i<count else c.MUTED,r.size.x-275)
	c.line_gold(x,y+222,r.size.x-60)
	var note=FAUNA[base][6] if FAUNA.has(base) else "Os atributos registrados refletem o último encontro com esse adversário."
	c.prose(note,x,y+265,r.size.x-60,21,c.CREAM,3)
	c.tag("ESPÓLIOS ACUMULADOS",x,y+351,16,c.GOLD)
	c.txt(_report(info.loot) if count else "Ainda sem amostras.",x,y+384,19,c.MINT,r.size.x-60)

func act(c,a:String):
	var book=c.world.codex
	if a=="items":c.hopen("items")
	elif a=="book":c.hreplace("bestiary")
	elif a=="loot" or a.begins_with("entry/") or a.begins_with("family/"):c.hopen("bestiary",a)
	elif a.begins_with("track/") and book.bounty=="" and TYPES.has(a.substr(6)):
		book.bounty=a.substr(6)
		book.count=0
		book.quota=3+int(book.won)%3
		c.note("Contrato de %s. Derrote %d adversários."%[book.bounty,book.quota])
	elif a=="cancel" or (a=="cash" and book.bounty!="" and book.count>=book.quota):
		if a=="cash":
			c.earn(_pay(book),20,1)
			book.won+=1
			c.note("Caçada paga! +%d tibares, +20 XP e +1 de reputação."%_pay(book))
		book.bounty=""
		book.count=0
	elif a.begins_with("hunt/") and TYPES.has(a.substr(5)):
		var family=a.substr(5)
		var next=int(book.get("patrols",0))+1
		var tier=2 if next%5==0 else (1 if next%3==0 else 0)
		c.fight(family,"Patrulha em "+TYPES[family][3],TYPES[family][2],pack(family,next,tier).slice(0,3),1+tier)

func result(c,token:String,win:bool):
	if not win:return
	var book=c.world.codex
	book.patrols=int(book.get("patrols",0))+1
	c.earn(8,15)
	c.advance_time()
	c.note("Patrulha de %s concluída. +8 tibares e +15 XP."%token)
