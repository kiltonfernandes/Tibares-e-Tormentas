extends "res://scripts/routes.gd"

var controller_delay:=0.0
var overlay_from:=""
var credit_kind:=""
var closing:=false
var axis_direction:=Vector2i.ZERO
var return_focus=0

func _notification(what:int):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():
		close_game()

func close_game():
	if closing:return
	closing=true
	audio.silence()
	await get_tree().create_timer(.16).timeout
	get_tree().quit()

func _process(dt:float):
	if closing:return
	if not paused_game:
		clock+=dt
		elapsed+=dt
	fade=maxf(0,fade-dt)
	notice_left=maxf(0,notice_left-dt)
	controller_delay=maxf(0,controller_delay-dt)
	if axis_direction!=Vector2i.ZERO and controller_delay<=0:
		navigate_focus(axis_direction)
		controller_delay=.17
	queue_redraw()

func _draw():
	clickable_buttons.clear()
	blocked=pause_page!=""
	draw_rect(SCREEN,INK)
	match mode:
		"hub":draw_hub()
		"lengths":draw_lengths()
		"bridge":draw_bridge()
		"branch":draw_branch()
		"menu":draw_menu()
		"book":draw_book()
		"setup","rest":draw_setup()
		"sheet","rename":draw_sheet()
		"catalog":draw_catalog()
		"dialog":draw_dialog()
		"check":draw_check()
		"map":draw_map()
		"table":draw_table()
		"battle":draw_battle()
		"end":draw_end()
		"trial":trials.paint(self)
	if mode in ["dialog","map","table","battle","check"]:pause_btn()
	if blocked:
		blocked=false
		clickable_buttons.clear()
		draw_rect(SCREEN,Color("030914bb"))
		draw_overlay()
	if focus_action!="":
		for i in clickable_buttons.size():
			if clickable_buttons[i].action==focus_action:
				focus=i
				break
		focus_action=""
	if focus>=clickable_buttons.size():focus=0
	if not clickable_buttons.is_empty():highlighted=over if mouse_mode else clickable_buttons[focus].action
	if fade>0:draw_rect(SCREEN,Color(0.01,.067,.095,fade*2.8))
	if notice_left>0 and mode=="hub" and not blocked:
		band(664,56)
		tag(notice,640,699,19,GOLD,1200,1)
	elif notice_left>0:
		panel(Rect2(256,12,768,52),INK,COPPER)
		tag(notice,640,45,20,CREAM,740,1)

func overlay(key:String):
	if pause_page.is_empty():
		last_focus=focus
		saved_grid=grid_focus
	if key=="":
		focus=last_focus
		grid_focus=saved_grid
	else:
		focus=0
		grid_focus=false
	paused_game=key!=""
	pause_page=key
	over=""
	clickable_buttons.clear()
	queue_redraw()

func draw_overlay():
	match pause_page:
		"pack":
			var u=_actor()
			var idx=party.find(u)
			panel(Rect2(283,98,714,525),DARK,COPPER,true)
			title("Bolsa de "+u.name,640,164,36,GOLD,630,1)
			txt("O uso de um item consome a ação deste turno.",640,207,21,CREAM,640,1)
			var keys=["potion","ether","antidote"]
			for i in 3:
				var count=modules.items.available(self,idx,keys[i])
				var desc=modules.items.db[keys[i]].name+"   ·   "+["+10 PV","+5 PM","Remover condições"][i]
				var useful=[u.hp<u.max_hp,u.mp<u.max_mp,u.poison+u.burn+u.rooted+u.slow+u.mark>0][i]
				button(Rect2(335,253+75*i,610,59),desc+"     × "+str(count),"use_"+keys[i],[7,9,10][i],false,count>0 and useful)
			txt("A bolsa pessoal tem prioridade sobre o baú da cidade.",640,497,18,MUTED,616,1)
			button(Rect2(335,528,610,53),"Voltar","close",3)
		"pause":
			panel(Rect2(398,67,484,588),DARK,COPPER,true)
			title("Mesa em pausa",640,134,39,GOLD,425,1)
			var msg="O progresso volta ao início desta etapa." if campaign else ("A luta recomeça ao reabrir a cidade." if city else "A sessão One-shot dura até sair da mesa.")
			txt(msg,640,176,18,MUTED,431,1)
			button(Rect2(439,209,402,55),"Continuar","close",0,true)
			button(Rect2(439,277,402,55),"Grupo e poderes","party",13)
			button(Rect2(439,345,402,55),"Como jogar","guide",14)
			button(Rect2(439,413,402,55),"Opções","settings",2)
			if mode=="battle":button(Rect2(439,481,402,55),"Reiniciar combate","retry",5)
			button(Rect2(439,553,402,55),"Recuar para a cidade" if city else "Sair para o menu","leave",3)
		"settings":
			panel(Rect2(298,85,684,553),DARK,COPPER,true)
			title("Opções",640,159,43,GOLD,545,1)
			for i in 2:
				var y=203+76*i
				var v=mv if i==0 else sv
				tag("Música" if i==0 else "Efeitos",357,y+29,21,CREAM)
				button(Rect2(501,y,58,45),"-","quiet"+str(i))
				bar(579,y+17,228,11,v,10,MINT)
				tag(str(v*10)+"%",843,y+29,18,CREAM,56,1)
				button(Rect2(878,y,58,45),"+","loud"+str(i))
			button(Rect2(351,367,578,56),"Alternar tela cheia   /   F11 ou View","fullscreen",2)
			button(Rect2(351,438,578,56),"Reduzir movimento   /   "+("Sim" if slow_motion else "Não"),"lessmotion",4)
			button(Rect2(351,538,578,53),"Voltar","back")
		"party":
			panel(Rect2(65,66,1150,588),DARK,COPPER,true)
			title("O grupo",107,126,39,GOLD)
			for i in 4:
				var y=150+i*108
				var u=party[i]
				face(u,Rect2(111,y,86,86))
				title(u.name,220,y+29,25,CREAM,319)
				txt(u.race+" · "+u["class"],220,y+55,19,GOLD,315)
				tag("PV %d/%d    PM %d/%d"%[u.hp,u.max_hp,u.mp,u.max_mp],220,y+81,18,MINT)
				for j in 2:
					var sk=u.skills[j]
					var x=579+j*292
					tag(sk.name+"  ·  %d PM"%sk.cost,x,y+25,19,GOLD,275)
					prose(sk.description,x,y+48,275,17,CREAM,3,18)
			button(Rect2(884,586,289,43),"Voltar","back")
		"guide","log":
			panel(Rect2(134,83,1012,550),DARK,COPPER,true)
			if pause_page=="log":
				title("Diário de combate",181,152,39,GOLD)
				for i in mini(11,log_lines.size()):
					txt(log_lines[log_lines.size()-1-i],183,198+i*31,20,CREAM if i==0 else MUTED,912)
			else:
				title("Guia de mesa",181,152,39,GOLD)
				var info=["Cada herói pode andar e usar uma ação por turno. Ao gastar as duas, o turno acaba.","Escolha Mover e confirme uma casa azul. A trilha mostra por onde seu herói passará.","Ataques e poderes destacam os alvos. LB e RB percorrem as opções válidas.","A altura favorece o ataque. Acerte com um aliado do outro lado para flanquear.","Caixas dão cobertura. Ataque uma para abrir caminho. Espinhos tiram 4 PV.","Sair de perto de um inimigo corpo a corpo custa 2 PV fora da primeira batalha.","A área vermelha anuncia a investida do Cofre. Tire os heróis da trajetória.","A confirma e B cancela. Start ou Esc abre a pausa. F11 ou View alterna a tela cheia."]
				for i in info.size():
					diamond(Vector2(185,196+44*i),5,GOLD)
					txt(info[i],205,203+44*i,21,CREAM,884)
			button(Rect2(847,553,245,49),"Voltar","back")
		"credits":
			panel(Rect2(182,88,916,544),DARK,COPPER,true)
			title("Créditos",640,165,45,GOLD,760,1)
			tag("TIBARES & TORMENTAS    /    CONTOS DE MALPETRIM",640,216,20,MINT,810,1)
			txt("Concepção e direção do projeto   ·   Kilton Fernandes",640,267,23,CREAM,817,1)
			txt("Desenvolvimento assistido por IA   ·   Pixel art com ilustrações geradas por IA",640,308,19,CREAM,818,1)
			txt("Trilha e efeitos originais   ·   Godot Engine 4.8   ·   Edição de fã independente",640,345,19,MUTED,820,1)
			txt("Fontes   ·   Alegreya, Atkinson Hyperlegible e Pixelify Sans",640,382,19,MUTED,814,1)
			button(Rect2(232,433,391,58),"Regras e licença aberta","ogl",0)
			button(Rect2(653,433,391,58),"Engine e fontes","fonts",14)
			button(Rect2(232,512,812,56),"Voltar","back")
		"license":
			panel(Rect2(60,30,1160,660),DARK,COPPER,true)
			title(credit_kind,105,93,32,GOLD,910)
			var maxp=maxi(1,ceili(credits_lines.size()/21.0))
			tag("%d / %d"%[read_page+1,maxp],1170,88,19,MUTED,150,2)
			for i in mini(21,credits_lines.size()-read_page*21):
				txt(credits_lines[read_page*21+i],105,132+i*22,17,CREAM,1068)
			button(Rect2(107,609,316,51),"Anterior","prev",-1,false,read_page>0)
			button(Rect2(480,609,316,51),"Créditos","back")
			button(Rect2(850,609,316,51),"Próxima","next",-1,false,read_page<maxp-1)
		"leave","replace":
			var rep=pause_page=="replace"
			panel(Rect2(290,210,700,318),DARK,COPPER,true)
			title("Recomeçar campanha?" if rep else ("Recuar para a cidade?" if city else "Voltar ao menu?"),640,287,39,GOLD,605,1)
			prose("A nova campanha substituirá o salvamento anterior." if rep else ("Ao continuar, você volta ao início desta etapa." if campaign else ("Ao recuar, você perde o progresso dessa luta." if city else "Você perderá o progresso desta sessão One-shot.")),350,346,584,22,CREAM,2)
			button(Rect2(340,424,291,55),"Cancelar","back")
			button(Rect2(649,424,291,55),"Recomeçar" if rep else "Sair da mesa","new_confirm" if rep else "menu",3)
		"rename":
			panel(Rect2(272,70,736,581),DARK,COPPER,true)
			title("Nome do personagem",640,135,34,GOLD,639,1)
			tag(name_buf+"_",640,190,26,MINT,643,1)
			for i in name_keys.length():
				button(Rect2(323+(i%11)*58,229+(i/11)*68,52,56),name_keys[i],"letter"+str(i))
			button(Rect2(323,454,190,48),"Apagar","erase")
			button(Rect2(531,454,215,48),"Espaço","space")
			button(Rect2(762,454,190,48),"Limpar","clean")
			button(Rect2(323,542,278,54),"Cancelar","back")
			button(Rect2(623,542,328,54),"Usar nome","use_name",-1,true,name_buf.strip_edges()!="")

func open_license(key:String):
	read_page=0
	var doc=""
	if key=="ogl":
		credit_kind="Open Game License 1.0a"
		doc=FileAccess.get_file_as_string("res://data/ogl.txt")
	else:
		credit_kind="Godot Engine e fontes"
		doc=Engine.get_license_text()
		for fn in ["alegreya","atkinsonhyperlegible","pixelifysans"]:
			doc+="\n\n"+FileAccess.get_file_as_string("res://assets/fonts/"+fn+"-OFL.txt")
		for k in Engine.get_license_info():doc+="\n"+k+"\n"+Engine.get_license_info()[k]
		doc+="\n"+JSON.stringify(Engine.get_copyright_info(),"  ")
	credits_lines=lines(doc,1068,17)
	overlay("license")

func back():
	audio.sfx("back")
	if pause_page!="":
		match pause_page:
			"settings","credits":overlay(overlay_from)
			"party","guide","leave":overlay("pause")
			"license":overlay("credits")
			_:overlay("")
	elif grid_focus:
		grid_focus=false
		selection=""
		focus=return_focus
	elif mode=="hub":hback()
	elif mode=="lengths":go("menu")
	elif mode=="branch":go("map")
	elif mode=="bridge":overlay("pause")
	elif mode=="sheet":
		apply_squad(old_state)
		go(after_edit)
	elif mode=="catalog":go("sheet")
	elif mode=="setup":go("book" if campaign else "lengths")
	elif mode=="book" or mode=="end":go("menu")
	elif mode=="menu":pass
	else:overlay("pause")

func fullscreen():
	var full=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)

func step_page(shift:int):
	if mode=="hub" and pause_page=="":hstep(shift)
	elif mode=="catalog" and pause_page=="":
		catalog_page=clampi(catalog_page+shift,0,maxi(0,ceili(catalog_ids.size()/12.0)-1))
		if not catalog_ids.is_empty():candidate=catalog_ids[catalog_page*12]
		focus=groups().size()
		over=""
	elif pause_page=="license":read_page=clampi(read_page+shift,0,maxi(0,ceili(credits_lines.size()/21.0)-1))
	elif grid_focus:cycle_target(shift)

func _on_button(a:String):
	if not test_mode:audio.sfx("ok")
	if a.begins_with("v:"):
		haction(a.trim_prefix("v:"))
		return
	match a:
		"harbor":
			return_campaign=false
			enter_hub()
		"choose_length":
			want_fresh=false
			continue_thread=false
			go("lengths")
		"length1","length2","length4":begin_length(a.right(1).to_int())
		"fresh":want_fresh=not want_fresh
		"thread":continue_thread=not continue_thread
		"branch":
			current_branch()
			go("branch")
			autosave()
		"branch_pay","branch_roll":branch_choice(a=="branch_pay")
		"map_back":go("map")
		"cave_side":side_cave()
		"direct","risk","scout":next_job(a)
		"hback":hback()
		"hhome":hopen("home")
		"hprev":hstep(-1)
		"hnext":hstep(1)
		"habandon":city_return(false)
		"start":setup_group(false)
		"campaign":go("book")
		"prepare":setup_group(true)
		"continue":resume_game()
		"session":
			if campaign and not checkpoint.is_empty():overlay("replace")
			else:start_session()
		"new_confirm":
			overlay("")
			start_session()
		"reset_group":
			reset_squad()
			_make_party()
		"lv_up","lv_down","maxlv":
			focus_action=a
			lv=30 if a=="maxlv" else clampi(lv+(1 if a=="lv_up" else -1),1,30)
			_make_party()
		"apply":
			_make_party()
			go(after_edit)
			if after_edit=="rest":autosave()
			if city:city_save()
		"race","class","gear","feat","subclass":choose(a)
		"rename":
			name_buf=opts[slot].name
			overlay("rename")
		"use_name":
			if name_buf.strip_edges()!="":
				opts[slot].name=name_buf.strip_edges()
				_make_party()
				overlay("")
		"erase":name_buf=name_buf.left(-1)
		"space":name_buf=(name_buf+" ").left(16)
		"clean":name_buf=""
		"advance":advance()
		"arrive":
			if chapter==1 or chapter==3:
				trial_index=0 if chapter==1 else 1
				trials.begin(trial_index,seed_value)
				go("trial")
			else:
				go("dialog")
				autosave()
		"reread":
			page=maxi(0,page-1)
			focus=0
		"depart":travel(2)
		"travel":travel(chapter+1)
		"clue","catch","deal","pay","examine","front":route(a)
		"investigate","negotiate":_decide(a)
		"battle":start_fight()
		"move","attack","skill0","skill1":
			if mode=="battle" and not _actor().is_enemy and not paused_game:
				selection=a
				grid_focus=true
				return_focus=focus
				hovered_cell=_actor().position
				cycle_target(1)
		"pack":
			if mode=="battle" and not _actor().is_enemy and not _actor().acted:overlay("pack")
		"use_potion","use_ether","use_antidote":
			if mode!="battle" or pause_page!="pack":return
			var u=_actor()
			if u.is_enemy or u.acted:return
			var id=a.trim_prefix("use_")
			if modules.items.use(self,party.find(u),id,u):
				overlay("")
				grid_focus=false
				_log(u.name+" usou "+modules.items.db[id].name+".")
				_fx(u.position,u.position,"heal",modules.items.db[id].name)
				city_save()
				_spend_action()
		"endturn":
			if mode=="battle" and not _actor().is_enemy:_end_turn()
		"replay":
			episode=1
			session_sum=[0,0]
			passage="direto"
			previous_job=world.get("replay_parent",{}).duplicate()
			_create_story(first_seed)
		"retry":
			overlay("")
			if city:city_start()
			else:start_fight()
		"next","prev":step_page(1 if a=="next" else -1)
		"credits","settings":
			overlay_from=pause_page
			overlay(a)
		"ogl","fonts":open_license(a)
		"guide","log","party","pause","leave":overlay(a)
		"fullscreen":fullscreen()
		"lessmotion":
			slow_motion=not slow_motion
			save()
		"back","close","cancel":back()
		"menu":
			if city and mode in ["battle","end"]:city_return(false)
			else:go("menu")
		"quit":close_game()
		_:
			if a.begins_with("trial_"):
				var result=trials.act(self,a)
				if result!=0:
					if result==1:
						session_coins+=3
						audio.sfx("coin")
						toast("Desafio resolvido!  +3 tibares")
					go("dialog")
					autosave()
			elif a.begins_with("edit"):edit(a.right(1).to_int())
			elif a.begins_with("group"):
				category=groups()[a.right(1).to_int()]
				search=""
				refresh_catalog()
				focus=groups().size()
			elif a.begins_with("pick"):
				var id=a.trim_prefix("pick").to_int()
				match field:
					"race":race_ids[slot]=id
					"class":class_ids[slot]=id
					_:opts[slot][field]=id
				_make_party()
				go("sheet")
				focus=KEYS.find(field)
			elif a.begins_with("plus") or a.begins_with("minus"):
				var idx=int(a.right(1))
				var signum=1 if a.begins_with("plus") else -1
				if (signum>0 and remaining()>0) or (signum<0 and opts[slot].stats[idx]>0):
					opts[slot].stats[idx]+=signum
					_make_party()
					focus_action=a
					if signum==1 and remaining()==0:focus_action="minus"+str(idx)
					if signum==-1 and opts[slot].stats[idx]==0:focus_action="plus"+str(idx)
			elif a.begins_with("letter"):
				var ch=name_keys[int(a.trim_prefix("letter"))]
				name_buf=(name_buf+(ch if name_buf.is_empty() or name_buf.ends_with(" ") else ch.to_lower())).left(16)
			elif a.begins_with("quiet") or a.begins_with("loud"):
				var val=-1 if a.begins_with("quiet") else 1
				if a.ends_with("0"):mv=clampi(mv+val,0,10)
				else:sv=clampi(sv+val,0,10)
				audio.volumes(mv*.1,sv*.1)
				save()
	queue_redraw()

func cycle_target(shift:int):
	if not grid_focus or mode!="battle":return
	var choices=[]
	if selection=="move":
		choices=reachable_cache.keys()
		choices.sort_custom(func(a,b):
			return move_rank(a)<move_rank(b))
	else:
		for u in enemies+party:
			if _alive(u) and _can_target(u.position,selection):choices.append(u.position)
		for dest in obstacles:
			if _can_target(dest,selection):choices.append(dest)
	if choices.is_empty():
		toast("Sem alvo válido. Tente mover ou escolher outra ação.")
		return
	var idx=choices.find(hovered_cell)
	hovered_cell=choices[posmod(idx+shift,choices.size())] if idx>=0 else choices.front()

func move_rank(p:Vector2i):
	var nearest=30
	for e in enemies:
		if _alive(e):nearest=mini(nearest,_distance(p,e.position))
	return nearest*10+int(reachable_cache[p])+(30 if p in danger_cells or traps.has(p) else 0)

func confirm_tile(p:Vector2i):
	if not _inside(p):return
	if not _can_target(p,selection):
		toast(_preview(p,selection))
		return
	_act_on(p)
	over=""

func navigate_focus(d:Vector2i):
	mouse_mode=false
	audio.sfx("cursor")
	if grid_focus:
		hovered_cell=(hovered_cell+d).clamp(Vector2i.ZERO,Vector2i(7,7))
		return
	if clickable_buttons.is_empty():return
	focus=clampi(focus,0,clickable_buttons.size()-1)
	var pos:Vector2=clickable_buttons[focus].rect.get_center()
	var best=-1
	var score=INF
	for i in clickable_buttons.size():
		if i==focus:continue
		var r:Rect2=clickable_buttons[i].rect
		var v:Vector2=r.get_center()-pos
		var toward=v.dot(Vector2(d))
		if toward<7:continue
		var lateral=absf(v.cross(Vector2(d)))
		var value=toward+2.6*lateral
		if value<score:
			best=i
			score=value
	if best<0:best=posmod(focus+d.x+d.y,clickable_buttons.size())
	focus=best

func _input(e):
	if closing:return
	if e is InputEventMouseMotion or e is InputEventMouseButton or e is InputEventScreenTouch:
		var p=e.position
		if e is InputEventMouseButton and e.pressed:
			if e.button_index==MOUSE_BUTTON_RIGHT:back();return
			if e.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
				step_page(1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)
				return
		var click=not e is InputEventMouseMotion and e.pressed
		mouse_mode=true
		var current=""
		for i in clickable_buttons.size():
			var b=clickable_buttons[i]
			if b.rect.has_point(p):
				current=b.action
				focus=i
				break
		if current!=over and current!="":audio.sfx("cursor")
		over=current
		if current!="":
			if click:_on_button(current)
			return
		if mode=="battle" and not paused_game and not _actor().is_enemy:
			var cell=board.cell_at(self,p)
			if _inside(cell):
				hovered_cell=cell
				if click:
					if grid_focus:confirm_tile(cell)
					else:toast("Escolha Mover, Atacar ou um poder na lateral.")
		return
	if e is InputEventJoypadMotion and e.axis in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]:
		var dir=roundi(signf(e.axis_value)) if absf(e.axis_value)>.62 else 0
		if e.axis==JOY_AXIS_LEFT_X:axis_direction.x=dir
		else:axis_direction.y=dir
		if axis_direction!=Vector2i.ZERO and controller_delay<=0:
			gamepad=true
			navigate_focus(axis_direction)
			controller_delay=.31
		return
	var key=0
	if e is InputEventKey and e.pressed:
		if e.echo and e.keycode not in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_BACKSPACE]:return
		key=e.keycode
		gamepad=false
		if pause_page=="rename":
			if key==KEY_BACKSPACE:name_buf=name_buf.left(-1);return
			if key==KEY_ENTER and name_buf.strip_edges()!="":_on_button("use_name");return
			if e.unicode>=32:
				name_buf=(name_buf+String.chr(e.unicode)).left(16)
				return
		elif mode=="catalog" and pause_page=="" and (key==KEY_BACKSPACE or e.unicode>=32):
			search=search.left(-1) if key==KEY_BACKSPACE else (search+String.chr(e.unicode)).left(28)
			refresh_catalog()
			focus=groups().size()
			mouse_mode=false
			return
	elif e is InputEventJoypadButton and e.pressed:
		gamepad=true
		key={JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_BACK:KEY_F11,JOY_BUTTON_START:KEY_P,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,JOY_BUTTON_LEFT_SHOULDER:KEY_PAGEUP,JOY_BUTTON_RIGHT_SHOULDER:KEY_PAGEDOWN}.get(e.button_index,0)
	if key==0:return
	mouse_mode=false
	match key:
		KEY_F11:fullscreen()
		KEY_ESCAPE:back()
		KEY_P:
			if pause_page!="":back()
			elif mode in ["dialog","check","trial","battle","table","map","rest","bridge","branch"]:overlay("pause")
		KEY_ENTER,KEY_SPACE,KEY_KP_ENTER:
			if grid_focus:confirm_tile(hovered_cell)
			elif focus>=0 and focus<clickable_buttons.size():_on_button(clickable_buttons[focus].action)
		KEY_UP,KEY_LEFT,KEY_DOWN,KEY_RIGHT:navigate_focus({KEY_UP:Vector2i.UP,KEY_DOWN:Vector2i.DOWN,KEY_LEFT:Vector2i.LEFT,KEY_RIGHT:Vector2i.RIGHT}[key])
		KEY_PAGEUP,KEY_PAGEDOWN:step_page(1 if key==KEY_PAGEDOWN else -1)
		KEY_TAB:
			if not clickable_buttons.is_empty():focus=posmod(focus+1,clickable_buttons.size())
