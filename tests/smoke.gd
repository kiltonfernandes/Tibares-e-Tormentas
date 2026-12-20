extends SceneTree

var game
var failures: Array[String] = []

func check(condition: bool, message: String) -> bool:
	if not condition:
		failures.append(message)
	return condition

func _initialize() -> void:
	# A scene that fails before _ready must fail CI instead of waiting indefinitely.
	create_timer(30.0, true, false, true).timeout.connect(_timeout)
	call_deferred("run")

func _timeout() -> void:
	push_error("Smoke test timed out during initialization or gameplay.")
	quit(1)

func run() -> void:
	var scene = load("res://scenes/Main.tscn")
	if scene == null or not scene.can_instantiate():
		push_error("Cannot instantiate Main.")
		quit(1)
		return
	game = scene.instantiate()
	if not game.has_method("setup_group") or not game.has_method("_on_button"):
		push_error("Main script did not load.")
		game.free()
		quit(1)
		return
	game.test_mode = true
	root.add_child(game)
	await process_frame
	check(game.modules.has_all(game.SERVICES), "All eight city modules are present.")
	check(game.routes.size()>=6 and game.PORT_ART.get_width()>0, "V3 routes and artwork included.")
	game.enter_hub()
	check(game.world.has_all(["chart","contracts","squad"]) and game.party.size()==4,"Harbor available.")
	game.hback()
	if check(game.char_db.has_all(["races", "classes", "equipment", "feats"]), "Roster loaded."):
		test_roster()
		test_generator()
		test_trials()
		await test_oneshot()
		await test_campaign()
	if failures.is_empty():
		print("PASS: roster, prerequisites, one-shot, seed replay, campaign, retry, checkpoints and ending.")
	else:
		for failure in failures:
			push_error(failure)
	game.queue_free()
	await process_frame
	# Allow the dummy driver to finish returning audio buffers.
	await create_timer(0.18).timeout
	quit(0 if failures.is_empty() else 1)

func test_roster() -> void:
	var db = game.char_db
	var roster = game.roster
	var groups := {}
	var minimum_counts := {"races":196, "classes":124, "equipment":9, "feats":10}
	for key in minimum_counts:
		var names := {}
		for entry in db[key]:
			names[entry.name] = true
		check(names.size() == db[key].size() and names.size() >= minimum_counts[key], "Complete roster with unique names: " + key)
	for i in db.classes.size():
		var job = db.classes[i]
		groups[job.group] = groups.get(job.group, 0) + 1
		var found := false
		for r in db.races.size():
			var minimum := maxi(int(job.level), int(db.races[r].level))
			if roster.requirement(r, i, minimum) != "":
				continue
			if minimum > 1:
				check(roster.requirement(r, i, minimum - 1) != "", "Minimum level: " + job.name)
			var actor = roster.hero(0, r, i, {"level":minimum})
			check(actor.skills.size() == 2 and actor.hp > 0 and actor.stats.size() == 6, "Sheet: " + job.name)
			found = true
			break
		check(found, "Eligible race for " + job.name)
	for i in db.races.size():
		var race = db.races[i]
		check(roster.requirement(i, 0, int(race.level)) == "", "Eligible fighter: " + race.name)
		var actor = roster.hero(0, i, 0, {"level":race.level})
		check(actor.race == race.name and actor.max_hp >= 8, "Race: " + race.name)
	check(groups.get("Básicas", 0) >= 11 and groups.get("Psiônicas", 0) >= 4, "Base classes.")
	check(groups.get("Prestígio", 0) >= 24 and groups.get("Épicas", 0) >= 9, "Advanced classes.")
	check(groups.get("NPC", 0) >= 5 and groups.get("Variantes", 0) > 0, "Additional classes.")
	check(roster.requirement(0, 0, 1, 1) != "" and roster.requirement(0, 0, 2, 1) == "", "Multiclass level gate.")
	check(roster.requirement(0, 0, 2, 0) != "", "Duplicate class rejected.")
	var custom = roster.hero(0, 0, 0, {"level":2, "gear":1, "feat":1, "subclass":1})
	check(custom.gear == 1 and custom.feat == 1 and custom.subclass == 1, "Equipment, feat and multiclass.")
	check(roster.level_for_xp(100) == 2 and roster.level_for_xp(5000) == 30, "XP progression.")
	print("Roster: %d races, %d classes." % [db.races.size(), db.classes.size()])

func test_generator() -> void:
	var generator = load("res://scripts/story_generator.gd").new()
	var signatures := {}
	for seed_value in range(1, 401):
		var story = generator.generate(seed_value)
		check(story == generator.generate(seed_value), "Seed should repeat.")
		signatures[str(story.title) + str(story.location) + str(story.client) + str(story.complication)] = true
		check(not story.goal.is_empty() and not story.ending.is_empty(), "Coherent story fields.")
	check(signatures.size() > 200, "Procedural diversity.")
	print("Stories sampled: 400, distinct narrative combinations: ", signatures.size())

func test_trials() -> void:
	var puzzle = load("res://scripts/trials.gd").new()
	var before = game.rng.state
	for key in range(1, 9):
		puzzle.begin(0, key)
		for cell in puzzle.route.slice(1):
			puzzle.act(game, "trial_walk_" + str(cell))
		check(puzzle.solved, "Coin trail has a solution.")
		puzzle.begin(1, key)
		for batch in 2:
			for value in puzzle.code.duplicate():
				puzzle.act(game, "trial_coin_" + str(value))
			puzzle.act(game, "trial_test")
		check(puzzle.solved, "Both warehouse locks open.")
		puzzle.begin(0, key)
		check(puzzle.act(game, "trial_skip") == 2, "Puzzles remain optional.")
	check(game.rng.state == before, "Puzzles preserve campaign RNG.")

func test_oneshot() -> void:
	game._on_button("start")
	await process_frame
	if not check(game.mode == "setup" and not game.campaign, "One-shot setup."):
		return
	game.opts[0].subclass = 1
	game.start_session()
	check(game.mode == "setup" and game.problems(0) != "", "Level 1 blocks multiclass before start.")
	game.opts[0].subclass = -1
	game.race_ids[0] = 1
	game.class_ids[0] = 1
	game._make_party()
	game.rng.seed = 35
	game._on_button("session")
	await process_frame
	if not check(game.mode == "table" and game.party.size() == 4, "Four hero sheets."):
		return
	check(game.party[0].race == "Anão" and game.party[0]["class"] == "Ladino", "Setup choices affect sheets.")
	game._on_button("investigate")
	await process_frame
	check(game.phase == 1 and not game.outcome.is_empty(), "Narrative choice resolved.")
	game._on_button("battle")
	await process_frame
	if not check(game.mode == "battle" and game.encounter == "oneshot", "Enter tactical combat."):
		return
	check(game.enemies.size() == (3 if game.prepared else 5), "Narrative consequences affect enemies.")
	play_battle()
	if not check(game.mode == "end" and game.won, "One-shot reaches victory."):
		return
	await process_frame
	var old_seed = game.seed_value
	var old_story = game.story.duplicate(true)
	game._on_button("replay")
	check(game.mode == "table" and game.seed_value == old_seed and game.story == old_story, "Seed replay.")

func test_campaign() -> void:
	var starting_xp = game.xp
	var starting_coins = game.coins
	game.setup_group(true)
	game.rng.seed = 42
	game.start_session()
	if not check(game.mode == "dialog" and game.chapter == 0, "Campaign opening."):
		return
	for i in game.DIALOGUE[0].size() - 1:
		game.advance()
	game.route("clue")
	check(game.mode == "check" and game.check_roll in range(1, 21), "First investigation roll.")
	game.travel(1)
	game._on_button("arrive")
	check(game.mode == "trial" and game.trial_index == 0, "Market trail.")
	game._on_button("trial_skip")
	check(game.mode == "dialog" and game.session_coins == 0, "Market trail skipped.")
	game.start_fight()
	await process_frame
	if not check(game.encounter == "market" and game.enemies.size() == 3, "Three animated coin piles."):
		return
	check(game._actor().id == "hero0", "Tutorial starts on the first hero.")
	var active = game._actor()
	game.paused_game = true
	game._end_turn()
	check(game._actor() == active, "Pause preserves the turn.")
	game.paused_game = false
	play_battle()
	if not check(game.mode == "rest" and game.lv == 2 and game.session_coins == 12, "Market reward and level."):
		return
	await process_frame
	# Round-trip the checkpoint through the same JSON format used on disk.
	var checkpoint = JSON.stringify(game.checkpoint)
	var saved = JSON.parse_string(checkpoint)
	if not check(game.valid_squad(saved) and saved.stage == "rest", "Rest checkpoint."):
		return
	game.go("menu")
	game.setup_group(false)
	game.start_session()
	check(game.mode == "table" and game.race_ids[0] == 1 and game.class_ids[0] == 1, "One-shot keeps its own group.")
	check(JSON.stringify(game.checkpoint) == checkpoint, "One-shot preserves campaign checkpoint.")
	game.go("menu")
	game.checkpoint = saved
	game.resume_game()
	check(game.mode == "rest" and game.chapter == 1 and game.party[0].level == 2, "Resume rest.")
	game.travel(2)
	game._on_button("arrive")
	for i in game.DIALOGUE[2].size() - 1:
		game.advance()
	game.route("pay")
	check(game.mode == "check" and game.approach == "boat" and game.session_coins == 7, "Boat fee.")
	game.travel(3)
	game._on_button("arrive")
	check(game.mode == "trial" and game.trial_index == 1, "Warehouse locks.")
	game._on_button("trial_skip")
	check(game.mode == "dialog" and game.session_coins == 7, "Locks skipped.")
	game.start_fight()
	await process_frame
	if not check(game.encounter == "boss" and game.enemies[0].is_boss, "Final boss."):
		return
	check(game._flank(game.party[0], game.enemies[0]), "Boat route starts in flanking position.")
	var boss_hp = game.enemies[0].hp
	for hero in game.party:
		hero.hp = 0
	game._check_end()
	check(game.mode == "end" and not game.won and game.checkpoint.stage == "battle", "Defeat keeps checkpoint.")
	check(game.xp == starting_xp and game.coins == starting_coins, "No reward on defeat.")
	game._on_button("retry")
	if not check(game.mode == "battle" and game.enemies[0].hp == boss_hp and game.session_coins == 7, "Retry from checkpoint without paying twice."):
		return
	play_battle()
	if not check(game.mode == "map" and game.chapter == 4, "Boss victory leads to epilogue."):
		return
	game._on_button("arrive")
	for i in game.DIALOGUE[4].size():
		game.advance()
	await process_frame
	check(game.mode == "end" and game.won and game.checkpoint.is_empty(), "Campaign ending clears checkpoint.")
	check(game.coins == starting_coins + 42 and game.xp == starting_xp + 200, "Final reward paid once.")
	check(game.history.get("clears", 0) == 1, "First campaign completion.")

# Play legal turns. Prefer the boss, avoid traps, and use valid healing targets.
func play_battle() -> void:
	var paid_skill := false
	for attempt in 400:
		if game.mode != "battle":
			break
		var actor = game._actor()
		if not check(not actor.is_empty() and not actor.is_enemy, "AI hands control back."):
			return
		if not actor.acted:
			var attacked := false
			for kind in ["skill0", "skill1", "attack"]:
				var targets = game.party if game._skill(actor, kind).kind in game.SUPPORT else game.enemies
				for target in targets:
					if not game._alive(target) or not game._can_target(target.position, kind):
						continue
					var before = actor.mp
					var cost = game._skill(actor, kind).cost
					check(game._preview(target.position, kind) != "", "Target preview.")
					game.selection = kind
					game._act_on(target.position)
					if cost > 0:
						paid_skill = true
						check(actor.mp <= before - cost, "Skill consumes PM.")
					attacked = true
					break
				if attacked:
					break
			if attacked:
				continue
		if not actor.moved:
			var best := Vector2i(-1, -1)
			var score := 999
			for pos in game.reachable_cache:
				for foe in game.enemies:
					if not game._alive(foe):
						continue
					var value := int(game._distance(pos, foe.position))
					if game.traps.has(pos) or pos in game.danger_cells:
						value += 3
					if foe.is_boss:
						value -= 5
					if value < score:
						score = value
						best = pos
			if best.x >= 0:
				game.selection = "move"
				game._act_on(best)
				continue
		game._end_turn()
	check(paid_skill, "Battle exercised class powers.")
	check(game.mode != "battle", "Battle reaches resolution.")
	print("Encounter %s, rounds %d, victory %s." % [game.encounter, game.round_number, game.won])
