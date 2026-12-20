extends SceneTree
class Mock:
	var world={"bag":{},"rep":0,"day":1}
	var modules={}
	var party=[{"name":"Guto","hp":14,"stats":[14,12,10,12,11,10]},{"name":"Ira","hp":15,"stats":[8,14,11,18,16,18]}]
	var coins=0
	var page=""
	var pending=[]
	var opts=[]
	var canvas=false
	func note(_msg):pass
	func earn(n,_xp=0,rep=0):
		coins+=n
		world.rep+=rep
	func give(id,n=1):world.bag[id]=world.bag.get(id,0)+n
	func hpage(_a,_b,_c,_d,_e):pass
	func option(_a,_b,_i=-1,_enabled=true,_hint=""):opts.append(_b)
	func hopen(_mod,sub=""):page=sub
	func hreplace(_mod,sub=""):page=sub
	func fight(token,_title,_terrain,foes,difficulty,boss):pending=[token,foes,difficulty,boss]
	func advance_time():world.day+=1

var failures=[]
func check(value,msg):
	if not value:failures.append(msg)

func _initialize():
	var c=Mock.new()
	c.modules.bestiary=load("res://scripts/bestiary.gd").new()
	var e=load("res://scripts/expeditions.gd").new()
	e.setup(c)
	var signatures={}
	for row in e.events:
		check(row.size()==3 and row[1]!=row[2],"Duas opções distintas")
		signatures[row[0]]=true
	check(signatures.size()==100,"Cem situações")
	e.view(c,"")
	e.act(c,"begin/honor")
	check(c.world.voyages.active.is_empty(),"Reputação mínima")
	c.world.rep=5
	var daily=""
	var awarded=0
	for key in ["coast","mine","collect","arena","invasion","daily","daily","square","honor"]:
		e.act(c,"route/"+key)
		e.view(c,c.page)
		e.act(c,"begin/"+key)
		check(c.page=="road","Saída para "+key)
		if key=="daily":
			var signature=JSON.stringify(c.world.voyages.active.days)
			if daily!="":check(signature==daily,"Mesmo desafio no mesmo dia")
			daily=signature
		var start=c.coins
		for i in e.STOPS[key].size():
			c.world=JSON.parse_string(JSON.stringify(c.world))
			e.setup(c)
			e.view(c,"road")
			var v=c.world.voyages.active
			if v.days[i].has("foes"):
				e.act(c,"battle")
				check(c.pending[1].size() in [3,4] and c.pending[2] in range(1,6),"Combate válido")
				e.result(c,c.pending[0],false)
				check(v.step==i,"Recuo conserva etapa")
				e.act(c,"battle")
				e.result(c,c.pending[0],true)
				e.result(c,c.pending[0],true)
			else:e.act(c,"aid" if i%2==0 else "collect")
			check(v.step==i+1,"Etapa exata")
		var voyage=c.world.voyages.active
		check(voyage.ready,"Regresso")
		e.view(c,"road")
		e.act(c,"finish")
		e.act(c,"finish")
		check(c.page=="history" and c.world.voyages.active.is_empty(),"Histórico persistente")
		e.view(c,c.page)
		e.view(c,"log/0")
		var reward=e.ROUTES[key][6]
		if key=="daily" and not awarded:
			reward+=20
			awarded+=1
		check(c.coins==start+reward,"Pagamento único")
	e.act(c,"begin/arena")
	e.act(c,"ask")
	e.view(c,"ask")
	e.act(c,"abandon")
	check(not c.world.voyages.history[0].won and c.world.voyages.active.is_empty(),"Retirada")
	var gen=RandomNumberGenerator.new()
	var book={"bags":{}}
	var ids={}
	for pool in 5:
		for i in 20:ids[e._draw_event(book,pool,gen)]=true
	check(ids.size()==100,"Sem repetir até esgotar a pilha")
	for f in failures:push_error(f)
	if failures.is_empty():print("PASS: expedições, torneio, invasão, bônus diário e 100 eventos.")
	quit(int(not failures.is_empty()))
