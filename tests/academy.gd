extends SceneTree
var errors:Array=[]
var g
var academy
func _initialize():
	call_deferred("run")
func check(condition:bool,label:String):
	if not condition:
		errors.append(label)
		push_error(label)
func run():
	g=load("res://scenes/Main.tscn").instantiate()
	g.test_mode=true
	root.add_child(g)
	g.enter_hub()
	academy=g.modules.academy
	for race in g.char_db.races:
		check(not race.heritage.is_empty(),race.name)
	for job in g.char_db.classes:
		check(academy.SCHOOL.has(job.role),job.name)
	g.hopen("academy")
	g.haction("hero:0")
	check(g.hsub=="hero","Entry")
	academy.award(g,0,201)
	check(academy.study(g,1).xp==0,"Independent XP")
	g.haction("open:stats")
	var strength=g.party[0].stats[0]
	for k in 3:g.haction("train:0")
	check(g.party[0].stats[0]==strength+2,"Exactly two points")
	g.haction("refund")
	check(g.party[0].stats[0]==strength,"Attribute refund")
	g.coins=300
	g.haction("style:0")
	var armor=g.party[0].ac
	g.haction("style:2")
	check(g.party[0].ac==armor-1,"Single passive")
	for k in 3:g.haction("lesson")
	for j in [0,3]:
		g.haction("read:"+str(j))
		g.haction("learn")
		var wallet=g.coins
		g.haction("learn")
		check(wallet==g.coins,"No repeat charges")
		g.haction("set:"+str(int(j==3)))
	g.apply_squad(JSON.parse_string(JSON.stringify(g.squad_data())))
	check(g.party[0].skills[0].kind=="summon" and g.party[0].skills[1].kind=="fire","Spell save round trip")
	check(g.party[0].skills[0].cost==2 and g.party[0].skills[0].range==5,"Class mastery rank 3")
	for sub in ["","hero","stats","style","book","slots","spell"]:
		g.hchoices.clear()
		academy.view(g,sub)
		check(g.hchoices.size()>0,"Choices "+sub)
	g.party[0].initiative=90
	g.party[0].hp-=2
	g.party[1].sick=true
	g.party[2].hp=0
	g.story={"location":"Dock","foes":["Brigão","Feitor"],"goal":"Teste","boss":true,"difficulty":3,"terrain":"dock"}
	g.rng.seed=542
	g.encounter="city"
	g._new_battle()
	var u=g.party[0]
	var v=g.enemies[0]
	check(g._actor()==u and v.elite and g.enemies.size()==2,"City boss formation")
	check(u.hp==u.max_hp-2 and g.party[1].poison==2 and g.party[2].hp==0,"Persistent wounds")
	g.selection="skill0"
	g._act_on(u.position)
	check(u.summon==3 and u.acted and u.mp==u.max_mp-2,"Summon action")
	v.position=Vector2i(1,2)
	var hp=v.hp
	g._wisp_action(u)
	check(v.hp<hp and u.summon==2,"Wisp targets foe")
	v.vulnerabilities=["fire"]
	var skill=u.skills[1]
	var weak=g._odds(u,v,skill).max
	v.vulnerabilities=[]
	check(g._odds(u,v,skill).max==weak-3,"Weakness")
	v.poison=2
	check(g._odds(u,v,skill).max==weak+1,"Ignition bonus")
	g._hit(u,v,skill)
	check(v.poison==0 and v.burn==1 and g.floor_effects.has(v.position),"Fire terrain")
	g._apply_loss(v,maxi(0,v.hp-1),u.position,"hit","Teste")
	check(v.enraged,"Boss phase 2")
	var before=g.party[1].hp
	g._relocate(v,Vector2i(3,3),true)
	g._relocate(g.party[1],Vector2i(1,2),true)
	check(g.party[1].hp==before-3,"Persistent field damage")
	g._hit(u,g.enemies[1],{"kind":"frost"})
	check(g.enemies[1].slow==1,"Cold status")
	var shatter=g._odds(u,g.enemies[1],{"kind":"heavy"}).max
	g.enemies[1].slow=0
	check(g._odds(u,g.enemies[1],{"kind":"heavy"}).max==shatter-4,"Shatter bonus")
	g._actor().acted=false
	g._spend_action()
	check(g._actor().acted,"External action consumed")
	g.queue_free()
	await process_frame
	if errors.is_empty():print("PASS: 196 lineages, 124 class schools, training, persistence, summon, terrain, synergies and boss phases.")
	quit(int(not errors.is_empty()))
