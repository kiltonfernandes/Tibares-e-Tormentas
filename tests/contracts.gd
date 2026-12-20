extends SceneTree
var failed=false

func expect(valid,why):
	if not valid:
		failed=true
		push_error(why)

func _initialize():
	call_deferred("run")

func run():
	var gen=load("res://scripts/story_generator.gd").new()
	var roots={}
	for key in range(1,1001):
		var q=gen.generate(key)
		expect(q==gen.generate(key),"unstable seed")
		expect(q.foes.size()==5 and q.kind in gen.KINDS and q.ending!="","incomplete offer")
		roots[q.title]=true
		var next=gen.generate(key,"",q.client,-1,q.title)
		expect(next.client==q.client and q.title!=next.title and next.hook.contains(q.title),"broken chain")
	expect(roots.size()==46,"missing archetypes")
	var g=load("res://scenes/Main.tscn").instantiate()
	g.test_mode=true
	root.add_child(g)
	g.enter_hub()
	var m=g.modules.contracts
	for n in range(1,101):
		var b={"seed":n,"offers":[]}
		var names={}
		for j in 7:
			var offer=m._issue(b,j,{})
			b.offers.append(offer)
			names[offer.title]=true
		expect(names.size()==7,"repeated offer")
	for i in [2,3,0,1,4,5,6]:
		g.hopen("contracts","read"+str(i))
		var q=g.world.contracts.offers[i]
		g.haction("accept")
		g.world.place=int(q.place)
		g.haction("trace")
		g.haction("extra")
		expect(q.stage==2 and q.extra and g.world.contracts.rumor,"stage failed")
		if q.kind=="coleta":
			g.haction("gather")
			g.haction("gather")
		elif q.kind=="investigação" and q.route!="falha":
			g.haction("evidence")
		else:
			if q.kind=="escolta":g.haction("escort")
			g.world.contracts=JSON.parse_string(JSON.stringify(g.world.contracts))
			m.setup(g)
			q=g.world.contracts.offers[i]
			m.result(g,str(i),false)
			expect(q.stage!=4,"loss advanced contract")
			m.result(g,str(i),true)
		expect(q.stage==4,"cannot finish")
		var before=g.coins
		g.haction("finish")
		var paid=g.coins
		g.haction("finish")
		expect(paid>before and g.coins==paid,"double award")
		if i==0:expect(q.client==g.world.contracts.offers[0].client,"lost contractor")
	g.world.contracts=JSON.parse_string(JSON.stringify(g.world.contracts))
	m.setup(g)
	expect(g.world.contracts.archive.size()==7,"journal persisted")
	g.queue_free()
	await process_frame
	print("Contracts · 1000 seeds, 46 plots, 7 slots, journal, chain, single payout ",not failed)
	quit(1 if failed else 0)
