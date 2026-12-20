extends SceneTree

var game
var failures: Array[String] = []

func check(condition:bool,message:String)->void:
	if not condition: failures.append(message)

func _initialize()->void:
	call_deferred("run")

func run()->void:
	game=load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.test_mode=true
	var generator=load("res://scripts/story_generator.gd").new()
	var signatures={}
	for seed in range(1,401):
		var story=generator.generate(seed)
		check(story==generator.generate(seed),"Seed should repeat.")
		signatures[str(story.title)+str(story.location)+str(story.client)+str(story.complication)]=true
		check(not story.goal.is_empty() and not story.ending.is_empty(),"Coherent story fields.")
	check(signatures.size()>200,"Procedural diversity.")
	game._on_button("start")
	await process_frame
	check(game.mode=="setup","Setup screen.")
	game._on_button("race0")
	game._on_button("class0")
	game._on_button("session")
	await process_frame
	check(game.party.size()==4,"Four hero sheets.")
	check(game.party[0].race=="Anão" and game.party[0]["class"]=="Ladino","Setup choices affect sheets.")
	game._on_button("investigate")
	await process_frame
	check(game.phase==1 and not game.outcome.is_empty(),"Narrative choice resolved.")
	game._on_button("battle")
	await process_frame
	check(game.mode=="battle","Enter tactical combat.")
	check(game.enemies.size()==(3 if game.prepared else 5),"Narrative consequences affect enemies.")
	for attempt in range(180):
		if game.mode!="battle":break
		var a=game._actor()
		check(not a.is_enemy,"AI hands control back.")
		if not a.acted:
			var attacked=false
			for kind in ["skill0","skill1","attack"]:
				for y in range(game.GRID):
					for x in range(game.GRID):
						var p=Vector2i(x,y)
						if game._can_target(p,kind):
							var before=int(a.mp)
							game.selection=kind
							game._act_on(p)
							if kind!="attack": check(int(a.mp)<before,"Resource consumed.")
							attacked=true
							break
					if attacked:break
				if attacked:break
			if attacked:continue
		if not a.moved:
			var best=Vector2i(-1,-1)
			var score=999
			for pos in game.reachable_cache:
				for foe in game.enemies:
					if game._alive(foe) and game._distance(pos,foe.position)<score:
						score=game._distance(pos,foe.position)
						best=pos
			if best.x>=0:
				game.selection="move"
				game._act_on(best)
				continue
		game._end_turn()
	check(game.mode=="end","Battle must reach resolution.")
	await process_frame
	var old_seed=game.seed_value
	var old_story=game.story.duplicate(true)
	game._on_button("replay")
	check(game.seed_value==old_seed and game.story==old_story,"Seed replay.")
	print("Stories sampled: 400; distinct narrative combinations: ",signatures.size())
	if failures.is_empty():
		print("PASS: generation, setup, choice, combat, resolution, seed replay.")
	else:
		for failure in failures:push_error(failure)
	game.queue_free()
	await process_frame
	quit(0 if failures.is_empty() else 1)
