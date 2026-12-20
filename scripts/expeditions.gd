extends RefCounted
## Cada saída sorteia posições em um baralho local. Uma cópia da rota, da
## rolagem e do prêmio sobrevive à gravação sem depender do RNG de combate.
const ROUTES={
	"coast":["Ronda das enseadas","port","dock","Maré",1,2,32,"fish","pearl","A sinaleira viu no recife uma luz que imita o farol. Com a maré alta, o primeiro barco que a seguir vai direto para as pedras."],
	"mine":["Galeria das marés","warehouse","stairs","Pedra",2,3,49,"ore","crystal","Parou de chegar água à bica do mercado. Desçam até a nascente e tirem o que bloqueia a passagem."],
	"collect":["Colheita para a botica","market","courtyard","Colônia",3,1,16,"herb","wood","Mira precisa fechar uma remessa de emplastros. Percorram a horta e voltem com as mãos cheias."],
	"arena":["Taça dos Quatro","market","courtyard","Escama",0,3,76,"hide","scale","A arena aceita grupos de quatro. O prêmio vai para quem vencer três rodadas. Dá tempo de visitar a taverna entre elas."],
	"invasion":["Defesa das muralhas","port","alley","Sombra",0,2,45,"wood","crystal","O vigia perdeu a torre do cais. Recuperem a rua e subam à torre antes de acenderem o sinal de vitória."],
	"daily":["Desafio do dia","map","market","Maré",0,2,40,"fish","pearl","A liga do porto escolhe um adversário por data. Vale treinar à vontade. A primeira vitória do dia paga um bônus."],
	"square":["Rumores da praça","tavern","market","Bando",0,1,7,"wood","ore","O grupo acompanha as novidades que chegam ao balcão de Benta."],
	"honor":["A pedido da cidade","tavern","alley","Bando",4,1,15,"hide","crystal","Só chamam a companhia para essas tarefas quando a cidade aprende a confiar nela."]
}
const STATS=["FOR","DES","CON","INT","SAB","CAR"]
const NAME={"fish":"peixe","pearl":"pérola","wood":"madeira","ore":"minério","crystal":"cristal","herb":"erva","hide":"couro","scale":"escama"}
const CHECKS=[
	[0,5,1,3,3,4,1,0,5,5,0,4,3,4,1,5,4,1,3,0],
	[0,4,3,1,1,5,3,4,2,5,1,3,3,4,1,5,0,0,4,1],
	[3,1,4,4,3,5,4,0,3,2,3,0,0,5,1,3,0,3,1,4],
	[2,4,1,0,0,3,1,4,3,4,5,1,0,4,5,1,1,3,5,4],
	[4,5,3,5,3,5,0,5,0,2,1,5,4,2,3,4,5,0,5,3]
]
const STOPS={
	"coast":["Canal do Pescador","Banco das Gaivotas","Recife das Falsas Luzes"],
	"mine":["Poço do Sal","Escadas úmidas","Casa das Bombas","Câmara da Nascente"],
	"collect":["Viveiro","Pomar","Estufa"],
	"arena":["Eliminatória","Semifinal","Final"],
	"invasion":["Rua da Vigia","Torre do cais"],
	"daily":["Prova de campo","Duelo da liga"],
	"square":["Praça do Mercado"],"honor":["Conselho de Malpetrim"]
}
const ENDINGS={
	"coast":"O farol volta a ser a única estrela do recife. Um barco responde com três toques de sino.",
	"mine":"Lá no mercado, os primeiros pingos saem da bica. O aguadeiro agradece e guarda os baldes.",
	"collect":"Mira sela o último pote e separa uma dose para quem voltou com picadas.",
	"arena":"A torcida invade a arena de chapéu na mão. Benta já pendurou a taça na taverna.",
	"invasion":"O sinal de vitória ilumina a ponte. A vigia está de volta ao posto.",
	"daily":"O escrivão da liga carimba o resultado de hoje.",
	"square":"O povo da feira já conta o caso com o dobro de detalhes.",
	"honor":"O conselho de Malpetrim registra o gesto nas atas da cidade."
}
var events:Array=JSON.parse_string(FileAccess.get_file_as_string("res://data/events.json"))

func setup(c):
	if not c.world.has("voyages"):
		c.world.voyages={"history":[],"active":{},"daily":"","trips":0,"bags":{},"won":{},"seed":randi_range(1,9999999)}

func _draw_event(book:Dictionary,pool:int,gen:RandomNumberGenerator) -> int:
	var key=str(pool)
	var left=book.bags.get(key,[])
	if left.is_empty():
		for i in 20:left.append(pool*20+i)
	var row=left.pop_at(gen.randi_range(0,left.size()-1))
	book.bags[key]=left
	return int(row)

func _date() -> String:
	return Time.get_date_string_from_system()

func _blocked(c,k:String) -> bool:
	return (k=="honor" and c.world.rep<3) or (k=="invasion" and c.world.rep<1)

func _begin(c,k:String):
	var book=c.world.voyages
	if not book.active.is_empty() or not ROUTES.has(k) or _blocked(c,k):return
	var route=ROUTES[k]
	var gen=RandomNumberGenerator.new()
	book.trips+=1
	gen.seed=(_date()+" Malpetrim").hash() if k=="daily" else int(book.seed)+7919*int(book.trips)
	var family=route[3]
	if k=="daily":family=c.modules.bestiary.BROODS[gen.randi_range(0,4)]
	var days=[]
	for i in STOPS[k].size():
		var duel=k in ["invasion","arena"] or (i==STOPS[k].size()-1 and k in ["coast","mine","daily"])
		if duel:
			var extra=mini(i,2)
			var group=family
			if k=="arena":group=["Colônia","Sombra","Escama"][i]
			var foes=c.modules.bestiary.pack(group,gen.randi(),extra)
			var n=3+int(k=="arena" and i>0)
			days.append({"foes":foes.slice(0,n),"dc":mini(5,int(route[5])+i),"boss":k in ["invasion","arena"] and i==STOPS[k].size()-1})
		else:
			var eid=gen.randi_range(0,79) if k=="daily" else _draw_event(book,int(route[4]),gen)
			days.append({"id":eid,"die":gen.randi_range(1,20),"dc":8+int(route[5])+i})
	book.active={"route":k,"date":_date(),"days":days,"step":0,"ties":0,"bundle":0,"text":"","edge":0,"ready":false,"path":[]}
	c.hopen("expeditions","road")

func _best(c,stat:int):
	var result=["", -100]
	for u in c.party:
		if u.hp>0 and int(u.stats[stat])>result[1]:result=[u.name,int(u.stats[stat])]
	result[1]=floori((result[1]-10)/2.0)
	return result

func _resolve(c,aid:bool):
	var v=c.world.voyages.active
	if v.is_empty() or v.ready:return
	var part=v.days[int(v.step)]
	if not part.has("id"):return
	var row=int(part.id)
	if aid:
		var stat=CHECKS[row/20][row%20]
		var pick=_best(c,stat)
		var passed=part.die+pick[1]>=part.dc
		if passed:
			v.ties+=1
			v.edge+=1
		v.text="%s · d20 %d %+d contra CD %d. "%[pick[0],part.die,pick[1],part.dc]
		if passed:
			v.text+="Que bela jogada! +1 de reputação ao voltar."
			if v.route in ["coast","mine","daily"]:v.text+=" A ajuda local reduz a dificuldade do confronto."
		else:v.text+="A tentativa custou tempo. A companhia pode seguir pela rota combinada."
	else:
		v.bundle+=1
		v.text="A companhia separa materiais extras para a oficina. O conteúdo vai para a mochila ao retornar."
	v.path.append(events[row][1 if aid else 2])
	_next(c)

func _next(c):
	var v=c.world.voyages.active
	v.step+=1
	v.ready=v.step>=v.days.size()
	c.advance_time()
	c.hreplace("expeditions","road")

func _rewards(c,v):
	var row=ROUTES[v.route]
	var bonus=20 if v.route=="daily" and c.world.voyages.daily!=v.date else 0
	var rep=int(v.ties)+int(v.route in ["invasion","arena","honor"])
	var pay=int(row[6])+bonus
	var exp=10*int(row[5])+5*int(v.step)
	var n=int(v.bundle)+1
	return [pay,exp,rep,n]

func _summary(v,r):
	var route=ROUTES[v.route]
	var summary="%d tibares   ·   %d XP   ·   %d de reputação\n%s ×%d"%[r[0],r[1],r[2],NAME[route[7]],r[3]]
	if r[3]>1:summary+="   ·   %s ×%d"%[NAME[route[8]],r[3]-1]
	return summary

func _finish(c,complete:bool):
	var book=c.world.voyages
	var v=book.active
	if v.is_empty() or complete!=v.ready:return
	var row=ROUTES[v.route]
	var report="Retirada · sem prêmio"
	if complete:
		var r=_rewards(c,v)
		if v.route=="daily":book.daily=v.date
		c.earn(r[0],r[1],r[2])
		c.give(row[7],r[3])
		if r[3]>1:c.give(row[8],r[3]-1)
		report=_summary(v,r)
		book.won[v.route]=int(book.won.get(v.route,0))+1
	book.history.push_front({"day":int(c.world.day),"title":row[0],"steps":v.path.duplicate(),"summary":report,"won":complete})
	if book.history.size()>50:book.history.pop_back()
	book.active={}
	c.hreplace("expeditions","history")
	c.note(row[0]+". "+report.split("\n")[0])

func result(c,token:String,win:bool):
	var v=c.world.voyages.active
	if v.is_empty() or v.ready or token!=v.route+str(int(v.step)):return
	if not win:
		v.text="O grupo recuou. Visite a taverna ou volte para tentar esta etapa novamente."
		return
	v.path.append("Vitória em "+STOPS[v.route][int(v.step)])
	v.text="Caminho livre. Antes da próxima luta, a taverna pode recuperar os feridos."
	_next(c)

func _battle(c):
	var v=c.world.voyages.active
	if v.is_empty() or v.ready:return
	var d=v.days[int(v.step)]
	if not d.has("foes"):return
	c.fight(v.route+str(int(v.step)),STOPS[v.route][int(v.step)],ROUTES[v.route][2],d.foes,maxi(1,int(d.dc)-int(v.edge)),d.boss)

func _road(c,v):
	var k=v.route
	var step=int(v.step)
	var total=v.days.size()
	var route=ROUTES[k]
	if v.ready:
		var report=_summary(v,_rewards(c,v))
		c.hpage(route[0],"De volta a Malpetrim",v.text+"\n\n"+ENDINGS[k]+"\n\n"+report,15,route[1])
		c.option("Receber a recompensa","finish",15)
		return
	var stop=STOPS[k][step]
	var d=v.days[step]
	var landing=stop+"   /   Etapa %d de %d"%[step+1,total]
	var body=""
	c.canvas=true
	if d.has("foes"):
		body="Dificuldade %d de 5"%maxi(1,int(d.dc)-int(v.edge))
		if d.boss:body+="   ·   Chefe"
		c.option("Enfrentar o grupo","battle",5)
		c.option("Voltar à cidade e preparar o grupo","city",14)
	else:
		var eid=int(d.id)
		var stat=CHECKS[eid/20][eid%20]
		var actor=_best(c,stat)
		body="%s   ·   %s %+d   ·   CD %d"%[actor[0],STATS[stat],actor[1],d.dc]
		c.option(events[eid][1]+"   ·   "+STATS[stat],"aid",1,true,"Um sucesso traz reputação ao retornar e ajuda no próximo combate da rota.")
		c.option(events[eid][2]+"   ·   materiais","collect",12,true,"Guarde uma unidade de cada material extra até o retorno.")
	c.hpage(route[0],landing,body+"\nPrêmio base · %d tibares   /   Carga extra ×%d"%[route[6],v.bundle],14 if d.has("foes") else 0,route[1])
	c.option("Encerrar sem prêmio","ask",3)

func view(c,p:String):
	var book=c.world.voyages
	var v=book.active
	if p=="ask" and v and not v.ready:
		c.hpage("Encerrar a saída?","A retirada fica no histórico","Se desistir agora, a companhia perde o prêmio da rota. Os materiais já recebidos em batalha continuam na mochila.",3,"port")
		c.option("Continuar a expedição","resume",14)
		c.option("Sim, voltar sem prêmio","abandon",3)
	elif p=="road" and v:
		_road(c,v)
	elif p=="history":
		var content="O diário guarda as últimas 50 saídas."
		if not book.history.is_empty():content+="\n\nÚltima saída\n"+book.history[0].summary
		c.hpage("Livro de bordo","Expedições e eventos",content,0,"port")
		if book.history.is_empty():c.option("Procurar expedições","list",14)
		for i in book.history.size():
			var rec=book.history[i]
			c.option("Dia %d   ·   "%rec.day+rec.title+("   ·   retirada" if not rec.won else ""),"log/"+str(i),15 if rec.won else 3)
	elif p.begins_with("log/") and int(p.substr(4))<book.history.size():
		var rec=book.history[int(p.substr(4))]
		c.hpage(rec.title,"Dia %d em Malpetrim"%rec.day,"\n".join(rec.steps)+"\n\n"+rec.summary,0,"port")
		c.option("Voltar ao livro de bordo","history",0)
	elif p.begins_with("route/") and ROUTES.has(p.substr(6)):
		var k=p.substr(6)
		var row=ROUTES[k]
		var text=row[9]+"\n\n"+"   ›   ".join(STOPS[k])+"\n\nPrêmio base · %d tibares\nColeta · %s e %s"%[row[6],NAME[row[7]],NAME[row[8]]]
		if k=="daily":text+="\n\n"+("Bônus já recolhido. Jogue de novo pelo prêmio base." if book.daily==_date() else "+20 tibares na primeira vitória de hoje.")
		c.hpage(row[0],"Etapas %d   /   Vitórias %d"%[STOPS[k].size(),book.won.get(k,0)],text,14,row[1])
		c.option("Partir","begin/"+k,14,v.is_empty() and not _blocked(c,k))
		if v:c.option("Continuar a saída em curso","resume",14)
	else:
		var body="Escolha uma rota e leia o aviso da guilda. Você pode voltar à cidade para descansar entre as etapas."
		if v:
			body="Seu destino · "+ROUTES[v.route][0]+"\n\n"+("A guilda espera para pagar seu prêmio." if v.ready else "Próxima parada · "+STOPS[v.route][int(v.step)])+"\n\nVolte ao grupo para seguir a rota."
			c.option("Continuar · "+ROUTES[v.route][0],"resume",14)
		c.hpage("Expedições","Avisos da guilda   /   %d saídas"%book.trips,body,14,"port")
		c.option("Livro de bordo","history",0)
		if not v:
			for k in ROUTES:
				var row=ROUTES[k]
				var suffix=" · %d tibares"%row[6]
				if _blocked(c,k):suffix=" · requer reputação %d"%(3 if k=="honor" else 1)
				c.option(row[0]+suffix,"route/"+k,5 if k in ["arena","invasion"] else 14,not _blocked(c,k),row[9])

func act(c,a:String):
	match a:
		"finish":_finish(c,true)
		"abandon":_finish(c,false)
		"aid","collect":_resolve(c,a=="aid")
		"battle":_battle(c)
		"city":c.hopen("home")
		"list":c.hreplace("expeditions")
		"ask":c.hopen("expeditions","ask")
		"resume":c.hopen("expeditions","road")
		"history":c.hopen("expeditions","history")
		_:
			if a.begins_with("begin/"):_begin(c,a.substr(6))
			elif a.begins_with("route/") or a.begins_with("log/"):c.hopen("expeditions",a)

# A paisagem indica a rota. O desenho mostra etapas já cumpridas, a parada
# presente e as restantes, mesmo quando o jogador desativa a animação.
func paint(c,r:Rect2):
	var v=c.world.voyages.active
	if v.is_empty() or v.ready:return
	var step=int(v.step)
	var stage=v.days[step]
	var count=v.days.size()
	var x=r.position.x
	var y=r.position.y
	var cover=Rect2(x+4,y+4,r.size.x-8,181)
	var route=ROUTES[v.route]
	var tex=c.background("districts" if v.route=="mine" else route[1])
	var dim=tex.get_size()
	var offset=Vector2.ZERO
	if v.route=="mine":
		dim=dim*0.5
		offset.y=dim.y
	var src_h=dim.x*cover.size.y/cover.size.x
	c.panel(r,c.DARK,c.COPPER,true)
	c.draw_texture_rect_region(tex,cover,Rect2(offset+Vector2(0,(dim.y-src_h)*.4),Vector2(dim.x,src_h)).grow(-3))
	c.draw_rect(cover,Color(.01,.07,.1,.37))
	c.draw_rect(Rect2(cover.position+Vector2(0,125),Vector2(cover.size.x,56)),Color("071527cb"))
	var points=[]
	for i in count:
		var px=x+r.size.x/2 if count==1 else x+77+(r.size.x-154)*i/(count-1)
		points.append(Vector2(px,y+142))
	if count>1:
		c.draw_line(points[0],points.back(),c.INK,8)
		c.draw_line(points[0],points.back(),c.MUTED,2)
		if step>0:c.draw_line(points[0],points[step],c.MINT,4)
	for i in count:
		var pt=points[i]
		var line=c.GOLD if i==step else (c.MINT if i<step else c.MUTED)
		c.draw_circle(pt,18,line)
		c.draw_circle(pt,15,c.INK)
		c.tag(str(i+1),pt.x,pt.y+6,18,line,24,1)
		if step==i:c.art.pawn(c,c.party[0],pt+Vector2(0,-21),109,c.clock if not c.slow_motion else 0,"idle")
	c.title(STOPS[v.route][step],x+25,y+228,30,c.GOLD,r.size.x-56)
	if stage.has("foes"):
		c.prose("A caminho · "+", ".join(stage.foes),x+25,y+265,r.size.x-50,22,c.CREAM,2)
	else:
		c.prose(events[int(stage.id)][0],x+25,y+265,r.size.x-50,22,c.CREAM,2)
	c.line_gold(x+25,y+312,r.size.x-50)
	c.tag("ÚLTIMA JOGADA" if v.text else "NOTA DO MESTRE",x+25,y+342,15,c.MINT)
	c.prose(v.text if v.text else route[9],x+25,y+372,r.size.x-50,18,c.MUTED,3,22)
