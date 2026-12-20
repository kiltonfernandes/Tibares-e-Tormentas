extends SceneTree
var g
var paths
var errors=0
const dirs={JOY_BUTTON_DPAD_DOWN:Vector2i.DOWN,JOY_BUTTON_DPAD_UP:Vector2i.UP,JOY_BUTTON_DPAD_LEFT:Vector2i.LEFT,JOY_BUTTON_DPAD_RIGHT:Vector2i.RIGHT}
func _initialize():
	if DisplayServer.get_name()=="headless":
		push_error("Use a graphical display to run the gamepad test.")
		quit(2)
		return
	create_timer(210.0,true,false,true).timeout.connect(func():quit(1))
	call_deferred("run")
func draw():
	await process_frame
	await RenderingServer.frame_post_draw
	inspect()
func inspect():
	paths={}
	var actions=g.clickable_buttons.map(func(b):return b.action)
	if not g.grid_focus and actions.size():
		var init=g.focus
		var q=[init]
		paths[actions[init]]=[]
		while q.size():
			var node=q.pop_front()
			for key in dirs:
				g.focus=node
				g.navigate_focus(dirs[key])
				var nxt=actions[g.focus]
				if not paths.has(nxt):
					paths[nxt]=paths[actions[node]]+[key]
					q.append(g.focus)
		g.focus=init
		for a in actions:
			if not paths.has(a):
				print("UNREACHABLE ",g.mode," ",g.hmod," ",g.hsub," ",g.pause_page," ",a); errors+=1

func pad(k):
	var e=InputEventJoypadButton.new()
	e.button_index=k
	e.pressed=true
	g._input(e)
func press(k):
	pad(k)
	await draw()
func act(a):
	if a is int:
		await press(a)
		return true
	if not paths.has(a):
		print("FAIL ",a," ",paths); errors+=1
		return false
	for k in paths[a]:
		pad(k)
	if not check(g.clickable_buttons[g.focus].action==a,"Focus changed."):return false
	await press(JOY_BUTTON_A)
	return true
func acts(keys):
	for a in keys:
		if not await act(a):return false
	return true
func play():
	g=load("res://scenes/Main.tscn").instantiate()
	g.test_mode=true
	root.add_child(g)
	g.rng.seed=1781
	g.world.erase("contracts")
	g.modules.contracts.setup(g)
	g.slow_motion=true
	await draw()
func reset():
	g.audio.silence()
	g.queue_free()
	await create_timer(0.22).timeout
	await play()
func check(value:bool,message:String):
	if not value:
		print("CHECK_FAIL ",message)
		errors+=1
	return value
func target_action(kind,pos):
	if not await act(kind):return
	for i in 72:
		if g.hovered_cell==pos:break
		pad(JOY_BUTTON_RIGHT_SHOULDER)
	if not check(g.hovered_cell==pos, "Sem acesso ao alvo " + kind + str(pos)):return
	await press(JOY_BUTTON_A)
func play_battle() -> void:
	var paid_skill := false
	for attempt in 150:
		if errors>4:break
		if g.mode != "battle":
			break
		var actor = g._actor()
		if not check(not actor.is_empty() and not actor.is_enemy, "AI hands control back."):
			return
		if not actor.acted:
			var attacked := false
			for kind in ["skill0", "skill1", "attack"]:
				var targets = g.party if g._skill(actor, kind).kind in g.SUPPORT else g.enemies
				for target in targets:
					if not g._alive(target) or not g._can_target(target.position, kind):
						continue
					var before = actor.mp
					var cost = g._skill(actor, kind).cost
					check(g._preview(target.position, kind) != "", "Target preview.")
					await target_action(kind,target.position)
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
			for pos in g.reachable_cache:
				for foe in g.enemies:
					if not g._alive(foe):
						continue
					var value := int(g._distance(pos, foe.position))
					if g.traps.has(pos) or pos in g.danger_cells:
						value += 3
					if foe.is_boss:
						value -= 5
					if value < score:
						score = value
						best = pos
			if best.x >= 0:
				await target_action("move",best)
				continue
		await act("endturn")
	check(paid_skill, "Battle exercised class powers.")
	check(g.mode != "battle", "Battle reaches resolution.")
	print("Encounter %s, rounds %d, victory %s." % [g.encounter, g.round_number, g.won])

func run():
	await play()
	await acts(["choose_length","length2","session","investigate","battle"])
	await play_battle()
	if check(g.mode=="bridge","Missing link between episodes."):
		await press(JOY_BUTTON_START)
		check(g.pause_page=="pause","Start between episodes.")
		if g.pause_page!="":await press(JOY_BUTTON_B)
		await acts([JOY_BUTTON_B,"party",JOY_BUTTON_B,JOY_BUTTON_B,"risk","negotiate","battle"])
		await play_battle()
		await acts(["replay","pause","leave","menu"])
	await reset()
	g.rng.seed=42
	await acts(["campaign","prepare","session"])
	for i in 8:
		if paths.has("advance"):await act("advance")
		else:break
	await acts(["clue","travel","arrive"])
	for x in g.trials.route.slice(1): await act("trial_walk_"+str(x))
	if paths.has("trial_skip"):await act("trial_skip")
	if paths.has("trial_done"):await act("trial_done")
	for i in 7:
		if paths.has("advance"):await act("advance")
		else:break
	await play_battle()
	await acts(["depart","arrive"])
	for i in 8:
		if paths.has("advance"):await act("advance")
		else:break
	await acts(["pay","travel","arrive"])
	for x in 2:
		for y in g.trials.code.duplicate():await act("trial_coin_"+str(y))
		await act("trial_test")
	if paths.has("trial_skip"):await act("trial_skip")
	if paths.has("trial_done"):await act("trial_done")
	for i in 8:
		if paths.has("advance"):await act("advance")
		else:break
	await play_battle()
	await act("arrive")
	for i in 8:
		if paths.has("advance"):await act("advance")
		else:break
	await acts(["credits","ogl",JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_B,JOY_BUTTON_B,"menu"])
	await reset()
	await act("harbor")
	await acts(["v:formation","v:0","class",JOY_BUTTON_B,"apply","hhome"])
	await acts(["v:academy","v:hero:2","hhome"])
	await acts(["v:items","v:open|craft",JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_LEFT_SHOULDER,"hhome"])
	await acts(["v:explore","v:cave","hhome"])
	await acts(["v:contracts","v:read1","v:accept"])
	if paths.has("v:travel"):
		await act("v:travel")
		check(g.clickable_buttons[g.focus].action=="v:travel","Travel shortcut.")
		await acts([JOY_BUTTON_A,JOY_BUTTON_B])
	await acts(["v:buy","v:extra","v:fight"])
	g.rng.seed=42
	await play_battle()
	await act("v:finish")
	await act("hhome")
	await acts(["v:journal","v:0","hhome"])
	await acts(["v:leave","harbor","v:inn","v:recruit","hhome"])
	g.audio.silence()
	g.queue_free()
	await create_timer(0.22).timeout
	print("Controller input failures: ",errors)
	quit(int(errors>0))
