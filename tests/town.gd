extends SceneTree
# Run directly with godot --headless --script tests/town.gd
class Table:
	var world:={"day":1,"night":false,"rep":0,"bag":{},"buildings":{}}
	var opts:=[{"name":"Ciro","hp_loss":12,"mp_loss":3,"ailment":"Veneno"},{"name":"Téo","fallen":true}]
	var coins:=10000
	var modules:={}
	var hsub_for_test:=""
	func hopen(_key,sub=""):hsub_for_test=sub
	var hint:=""
	var hsub:=""
	var canvas:=false
	func _make_party():pass
	func advance_time():
		world.night=not world.night
		if not world.night:world.day+=1
	func note(_s):pass
	func give(id,n=1):world.bag[id]=int(world.bag.get(id,0))+n
	func hpage(_a,_b,_c,_d,_e):pass
	func option(_a,_b,_c,_d=true,_e=""):pass

var errors:=[]
func check(ok:bool,label:String):
	if not ok:errors.append(label)

func _initialize():
	var t=preload("res://scripts/town.gd").new()
	var c=Table.new()
	t.setup(c)
	t.view(c,"")
	for s in t.SHOPS:
		for lv in range(1,6):
			t.view(c,s)
			check(t.level(c,s)==lv,"Nível de "+s)
			check(t.facade(s,lv,lv%2==1).get_width()==696,"Fachada de "+s)
			check(t.improve(c,s)==(lv<5),"Reforma de "+s)
	check(c.coins==10000-8*(15+35+65+110),"Orçamento das reformas")
	c.coins=0
	check(not t.trade(c,"ore") and not t.trade(c,"ore",true),"Recusa sem saldo ou estoque")
	c.coins=300
	var list=t.stock(c)
	var count=int(list.ore)
	check(list.size()==16,"Ofertas do mercado expandido")
	for n in count:check(t.trade(c,"ore"),"Compra")
	check(not t.trade(c,"ore"),"Proteção contra estoque negativo")
	check(c.world.bag.ore==count,"Entrada no baú")
	c.world=JSON.parse_string(JSON.stringify(c.world))
	t.setup(c)
	check(t.stock(c).ore==0,"Estoque persistente")
	check(t.trade(c,"ore",true) and c.world.bag.ore==count-1,"Venda unitária")
	var before=t.price(c,"potion")
	c.world.rep=200
	check(t.price(c,"potion")<before and t.discount(c)==20,"Desconto limitado")
	for id in t.catalog:check(t.price(c,id)>t.price(c,id,true),"Sem lucro circular "+id)
	t.act(c,"buy")
	check(c.hsub_for_test=="buy","Abre a vitrine")
	t.act(c,"sell")
	check(c.hsub_for_test=="sell","Abre o balcão")
	t.view(c,"buy")
	t.view(c,"sell")
	t.view(c,"care")
	t.act(c,"rations")
	t.act(c,"rations")
	check(c.world.bag.herb==5,"Limite das provisões")
	check(t.rest(c) and c.opts[0].hp_loss==0 and c.opts[0].mp_loss==0,"Repouso")
	check(c.opts[1].fallen and c.opts[0].ailment=="Veneno","Repouso preserva condições")
	check(t.treat(c,1,true) and t.treat(c,0,false),"Templo")
	check(not t.treat(c,1,true) and not t.treat(c,0,false),"Não cobra cura duplicada")
	check(c.world.day==2 and not c.world.night and t.stock(c).ore==count and list!=t.stock(c),"Novo dia, novo estoque")
	for e in errors:push_error(e)
	if errors.is_empty():print("PASS town: 40 facades, trade, pricing, rest, temple, rations and stock.")
	quit(0 if errors.is_empty() else 1)
