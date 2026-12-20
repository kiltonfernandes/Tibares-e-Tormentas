extends "res://tests/smoke.gd"
## Full city cycle with the real action dispatcher. No player files touched.
func run() -> void:
	game = load("res://scenes/Main.tscn").instantiate()
	game.test_mode = true
	root.add_child(game)
	if not check(game.modules.has_all(["contracts", "explore", "items", "academy"]), "Missing city dependencies."):
		finish_test()
		return
	# Rebuild only the offers so their seed is independent of the host and clock.
	game.rng.seed = 1781
	game.world.erase("contracts")
	game.modules.contracts.setup(game)
	game.enter_hub()
	game.haction("contracts")
	game.haction("read1")
	var q = game.world.contracts.offers[1]
	var title = q.title
	print(q.title," · place ",q.place," · from ",game.world.place)
	game.haction("accept")
	check(q.stage == 1 and game.hsub == "read1", "Contract not accepted.")
	if int(q.place) != game.world.place:
		game.haction("travel")
		check(game.hmod == "explore" and game.world.chart.focus == q.place, "Wrong map destination.")
		game.haction("travel")
		game.hback()
	check(game.world.place == q.place and game.hmod == "contracts", "Return to board after travel.")
	var wallet = game.coins
	game.haction("buy")
	check(q.stage == 2 and game.coins == wallet - 6, "Pay for the tip once.")
	game.haction("extra")
	check(q.extra and game.world.contracts.rumor, "Accept extra objective.")
	var difficulty = int(q.danger)
	var stored = game.coins
	var xp0 = game.xp
	var rep0 = game.world.rep
	game.rng.seed = 42
	game.haction("fight")
	if not check(game.mode == "battle" and game.world.has("pending") and game.story.title == title, "Contract did not start battle."):
		finish_test()
		return
	var seed_at_entry = game.hseed
	var initiative_id = game._actor().id
	var potion_count = game.modules.items.count(game,"potion")
	# Waiting for a full defeat also exercises enemy turns without changing HP by hand.
	for i in 140:
		if game.mode != "battle":break
		game._on_button("endturn")
	if not check(game.mode == "end" and not game.won and game.world.has("pending"), "City defeat keeps a pending attempt."):
		finish_test()
		return
	check(game.coins == stored and game.xp == xp0 and q.stage == 2, "Defeat advanced a contract or paid rewards.")
	game._on_button("retry")
	check(game.mode == "battle" and game.hseed == seed_at_entry and game._actor().id == initiative_id, "Retry changed the seed or actor.")
	# Re-enter the app before taking an action. A pending city battle resumes at the opening turn.
	reload_city()
	q = game.world.contracts.offers[1]
	check(game.mode == "battle" and game.hmod == "contracts" and game.hsub == "read1" and game.hseed == seed_at_entry, "Lost pending battle on reload.")
	var drank := false
	for i in 16:
		if game.mode != "battle":break
		var actor = game._actor()
		if actor.hp < actor.max_hp:
			var before = actor.hp
			game._on_button("pack")
			check(game.pause_page == "pack", "Combat bag did not open.")
			game._on_button("use_potion")
			drank = actor.hp > before and actor.acted and game.pause_page == ""
			break
		game._on_button("endturn")
	check(drank and game.modules.items.count(game,"potion") == potion_count-1, "No healing, action spent incorrectly, or item count wrong.")
	play_battle()
	if not check(game.mode == "hub" and game.won and q.stage == 4 and not game.world.has("pending"), "Contract victory did not return to the board."):
		finish_test()
		return
	check(game.xp == xp0 + 10 + 5*difficulty and game.hsub == "read1", "Incorrect battle payout or return page.")
	var wounds = []
	var progress = []
	for i in 4:
		var o = game.opts[i]
		var u = game.party[i]
		wounds.append([u.hp,u.mp])
		progress.append(int(o.study.xp))
		check(u.max_hp-u.hp == o.hp_loss and u.max_mp-u.mp == o.mp_loss, "Wound or MP loss mismatch.")
		check(o.study.xp == (0 if o.fallen else 15+difficulty*5), "Personal experience mismatch.")
	check(game.opts.any(func(o):return o.hp_loss>0), "Test seed should leave at least one wound.")
	var pay = game.modules.contracts._gold(game,q)
	var pre_claim = game.coins
	game.haction("finish")
	var paid = game.coins
	game.haction("finish")
	check(paid == pre_claim + pay and game.coins == paid and game.world.rep == rep0+2, "Contract settled incorrectly.")
	check(game.world.contracts.archive.size()==1 and game.world.contracts.archive[0].title==title, "Missing archive record.")
	reload_city()
	for i in 4:
		check(wounds[i] == [game.party[i].hp,game.party[i].mp], "Wounds changed during reload.")
		check(progress[i] == game.opts[i].study.xp, "XP lost during reload.")
	check(game.coins == paid and game.modules.items.count(game,"potion")==potion_count-1, "Wallet or potion mismatch after reload.")
	game.haction("contracts")
	game.haction("journal")
	game.haction("past0")
	game.modules.contracts.view(game,game.hsub)
	check(game.hinfo[0] == title and game.world.contracts.offers[1].title != title,"Journal and fresh contract after reload.")
	finish_test()

func reload_city() -> void:
	game.city_save()
	var disk = JSON.parse_string(JSON.stringify({"world":game.world,"coins":game.coins,"xp":game.xp}))
	game.queue_free()
	game = load("res://scenes/Main.tscn").instantiate()
	game.test_mode = true
	game.world = disk.world
	game.coins = int(disk.coins)
	game.xp = int(disk.xp)
	root.add_child(game)
	game.enter_hub()

func finish_test() -> void:
	for msg in failures:push_error(msg)
	if failures.is_empty():print("PASS: city contract, travel, defeat, retry, JSON resume, potion, victory, wounds, XP, payment and journal.")
	game.queue_free()
	quit(int(not failures.is_empty()))
