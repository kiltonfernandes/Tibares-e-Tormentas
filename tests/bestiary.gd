extends SceneTree

class Mock:
	var world={"bag":{}}
	var modules={}
	var coins=0
	var page=""
	var pending=[]
	func note(_msg):pass
	func earn(n,_xp=0,_rep=0):coins+=n
	func give(id,n=1):world.bag[id]=world.bag.get(id,0)+n
	func hpage(_a,_b,_c,_d,_e):pass
	func option(_a,_b,_i=-1,_enabled=true,_hint=""):pass
	func hopen(_mod,sub=""):page=sub
	func hreplace(_mod,sub=""):page=sub
	func fight(token,_title,_terrain,foes,difficulty):pending=[token,foes,difficulty]
	func advance_time():pass

var failures=[]
func check(value,msg):
	if not value:failures.append(msg)

func _initialize():
	var c=Mock.new()
	var b=load("res://scripts/bestiary.gd").new()
	b.setup(c)
	b.view(c,"")
	b.act(c,"track/Maré")
	for f in b.BROODS:
		for t in 3:
			var group=b.pack(f,5,t)
			check(group.size()==5 and group==b.pack(f,5,t),"Pacote reproduzível")
			for i in group.size():
				var foe={"name":group[i],"max_hp":20,"ac":12,"attack":5,"damage":5}
				b.prepare(c,foe)
				check(b.family_of(foe)==f and foe.has("bestiary_sprite"),"Família e miniatura")
				if i==0 and t==2:check(foe.elite and foe.hp>20,"Raro")
				if i==1 and t>0:check(foe.elite and foe.attack==6,"Elite")
				var old=c.world.bag.duplicate()
				b.record(c,foe,false)
				check(c.world.bag==old,"Derrota sem coleta")
				b.record(c,foe,true)
				check(c.world.bag!=old,"Vitória com coleta")
			c.world=JSON.parse_string(JSON.stringify(c.world))
			b.setup(c)
		b.view(c,"family/"+f)
	b.act(c,"cash")
	b.act(c,"cash")
	check(c.coins==27,"Pagamento único")
	for i in 5:
		b.act(c,"hunt/Maré")
		check(c.pending[1].size()==3,"Patrulha")
		b.result(c,"Maré",true)
	check(c.pending[1][0].begins_with("Raro"),"Rastro periódico")
	b.record(c,{"name":"Tibar 1","is_coin":true},true)
	b.record(c,{"name":"Tibar 2","is_coin":true},true)
	check(c.world.codex.seen.Tibar.kills==2,"Moedas agrupadas")
	b.view(c,"loot")
	for f in failures:push_error(f)
	if failures.is_empty():print("PASS: 5 famílias, patrulhas, materiais, bestiário e contrato.")
	quit(int(not failures.is_empty()))
