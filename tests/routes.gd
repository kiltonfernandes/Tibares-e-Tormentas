extends "res://tests/smoke.gd"
func run():
	game=load("res://scenes/Main.tscn").instantiate()
	game.test_mode=true
	root.add_child(game)
	var g=game
	check(g.routes.size()>=6,"side pack load")
	for n in [1,2,4]:
		g._on_button("choose_length")
		g._on_button("length"+str(n))
		g.rng.seed=35
		g.start_session()
		var opening=g.story.duplicate(true)
		for k in n:
			check(g.mode=="table" and g.episode==k+1,"episode count")
			check(g.story.client==opening.client,"same patron")
			g._decide("investigate")
			g.start_fight()
			play_battle()
			if not check(g.won,"win simulation"):break
			if k+1<n:
				check(g.mode=="bridge","next job missing")
				var cost=g.coins
				var old_job=g.story
				g.next_job("scout" if k==0 else "risk")
				check(g.coins==cost-(5 if k==0 else 0),"passage charge")
				check(g.story.hook.contains(old_job.title),"connective hook")
		check(g.mode=="end","finish after expected number")
		g._on_button("replay")
		check(g.story==opening,"replay identical")
	g._on_button("choose_length")
	g._on_button("thread")
	g._on_button("length2")
	g.start_session()
	check(g.story.client==g.world.last_job.client,"continuity new one-shot")
	g.setup_group(true)
	g.start_session()
	for n in [1,2,3]:
		g.travel(n)
		g._on_button("branch")
		var q=g.current_branch()
		check(int(q.act)==n,"wrong campaign stop")
		var old=g.coins
		g._on_button("branch_pay")
		g._on_button("branch_pay")
		g.checkpoint=JSON.parse_string(JSON.stringify(g.checkpoint))
		g.resume_game()
		check(g.coins==old-4 and g.mode=="map" and g.current_branch().resolved,"persist side and pay once")
	g._on_button("cave_side")
	check(g.hmod=="explore" and g.hsub=="dungeon","optional gallery")
	g.world.dungeons_cleared+=1
	g.hback()
	g.hback()
	check(g.mode=="map" and g.campaign and not g.city and "cave" in g.side.boons,"return to campaign")
	var profile=g.opts[0].duplicate(true)
	profile.level=g.lv
	var base_hp=g.roster.hero(0,g.race_ids[0],g.class_ids[0],profile).max_hp
	g.start_fight()
	check(g.party[0].max_hp==base_hp+4 and g.encounter=="boss","boon combat")
	g.queue_free()
	await process_frame
	for f in failures:push_error(f)
	if failures.is_empty():print("PASS routes: 1, 2, 4 episodes, continuity, replay, side quests, dungeon and campaign.")
	quit(int(not failures.is_empty()))
