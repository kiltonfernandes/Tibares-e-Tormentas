extends "res://tests/smoke.gd"

# Exercise actual reads and atomic replacements, with unique scratch names.
func run():
	var scene=load("res://scenes/Main.tscn")
	var stem="user://tmp-migration-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	var previous=stem+"-v2.json"
	var current=stem+"-v3.json"
	var src=scene.instantiate()
	src.test_mode=true
	root.add_child(src)
	src.setup_group(true)
	src.opts[0].name="Íris"
	src.start_session()
	src.travel(1)
	src.checkpoint.erase("side")
	var data={"version":2,"music":2,"effects":8,"motion":true,"xp":320,"coins":77,
		"history":{"clears":1},"checkpoint":src.checkpoint,"loadout":src.squad_data()}
	var original=JSON.stringify(data)
	var f=FileAccess.open(previous,FileAccess.WRITE)
	f.store_string(original)
	f.close()
	src.queue_free()
	await process_frame
	for version in [2,3]:
		game=scene.instantiate()
		game.test_mode=true
		game.char_db=game.roster.db
		game.read_save(current,previous)
		check(game.coins==(77 if version==2 else 126) and game.xp==320 and game.history.clears==1,"Wallet, XP, history and precedence.")
		check(game.slow_motion and game.mv==2 and game.sv==8,"Preferences migrated.")
		check(game.loadout.opts[0].name=="Íris","Old one-shot party missing.")
		root.add_child(game)
		check(game.coins==(132 if version==2 else 126),"Founding bonus added once.")
		game.resume_game()
		check(game.chapter==1 and game.mode=="map" and game.party[0].name=="Íris","Campaign resume.")
		if version==2:
			game.enter_hub()
			game.opts[0].name="Martim"
			game.coins-=6
			game.city_save()
			game.write_save(current)
			game.world.day=4
			game.write_save(current)
		else:
			game.enter_hub()
			check(game.party[0].name=="Martim" and game.world.day==4 and game.world.chart.open.size()>=6,"City data round trip.")
		game.queue_free()
		await process_frame
	check(FileAccess.get_file_as_string(previous)==original,"V2 file modified.")
	for p in [previous,current]:DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	for failure in failures:push_error(failure)
	if failures.is_empty():print("PASS migration: V2 to V3, original intact, separate parties, checkpoint, income once, V3 reload.")
	quit(int(not failures.is_empty()))
