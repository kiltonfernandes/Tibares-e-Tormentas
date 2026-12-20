extends SceneTree

var issues:=[]
var c

func check(ok:bool,why:String):
	if not ok:issues.append(why)

func _initialize():
	create_timer(20).timeout.connect(func():quit(1))
	call_deferred("run")

func run():
	c=load("res://scenes/Main.tscn").instantiate()
	c.test_mode=true
	root.add_child(c)
	c.enter_hub()
	c.hopen("inn")
	var inn=c.modules.inn
	var t=c.modules.town
	var cost=inn.rate(c)
	var candidates=inn.available(c)
	var first:int=candidates[0]
	var first_name=inn.GUESTS[first][0]
	c.opts[0].pouch={"fish":1}
	if c.modules.has("academy"):c.modules.academy.award(c,0,43)
	c.opts[0].hp_loss=2
	c.opts[0].ailment="Veneno"
	var original=c.opts[0].name
	var funds=c.coins
	c.haction("recruit")
	c.haction("invite/"+str(first))
	check(c.hsub=="invite/"+str(first),"Escolha do hóspede")
	c.haction("hire/"+str(first))
	check(c.hsub=="swap/0" and c.coins==funds-cost,"Pagamento e escolha da vaga")
	check(not inn.recruit(c,first),"Recusa da contratação duplicada")
	c.haction("field/0/0")
	check(c.party[0].name==first_name and c.world.lodging.bench[0].opts.name==original,"Troca entre banco e formação")
	check(c.world.lodging.bench[0].opts.pouch.fish==1,"Preserva bolsa na reserva")
	c.world=JSON.parse_string(JSON.stringify(c.world))
	inn.setup(c)
	c.enter_hub()
	c.hopen("inn")
	c.haction("bench")
	c.haction("swap/0")
	c.haction("field/0/0")
	check(c.party[0].name==original and c.opts[0].hp_loss==2 and c.opts[0].ailment=="Veneno","Recupera ficha salva")
	if c.modules.has("academy"):check(c.opts[0].study.xp==43,"XP individual acompanha o herói")
	var rep=c.world.rep
	check(inn.chat(c,0) and not inn.chat(c,1) and c.world.rep==rep+1,"Uma conversa por dia")
	c.hopen("inn")
	c.haction("rest")
	check(c.opts[0].hp_loss==0 and c.opts[0].ailment=="Veneno","Descanso pago")
	c.haction("care")
	check(c.hmod=="town" and c.hsub=="care","Acesso ao templo")
	c.haction("cure/0")
	check(c.opts[0].ailment=="","Cura do veneno")
	check(inn.chat(c,1) and c.world.bag.fish>=1,"Recompensa de conversa")
	c.coins=0
	check(not inn.recruit(c,inn.available(c)[0]),"Saldo insuficiente")
	c.coins=500
	for k in 4:t.improve(c,"inn")
	check(inn.rate(c)<cost,"Reforma reduz contratação")
	for id in inn.available(c):check(inn.recruit(c,id),"Contratação %d"%id)
	check(c.world.lodging.bench.size()==8 and inn.available(c).is_empty(),"Oito pessoas na reserva, sem duplicação")
	for i in 8:check(inn.substitute(c,i,i%4),"Troca de reserva %d"%i)
	for e in issues:push_error(e)
	if issues.is_empty():print("PASS inn: recruitment, reserve swaps, JSON, XP, social choices, care and rest.")
	c.queue_free()
	await process_frame
	quit(0 if issues.is_empty() else 1)
