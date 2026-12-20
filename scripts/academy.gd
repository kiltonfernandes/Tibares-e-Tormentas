extends RefCounted
## O estudo pertence ao aventureiro armazenado na taverna, inclusive quando está na reserva.
## A classe, a raça, os talentos e os kits seguem a ficha original do grupo.
const ATTR := ["Força","Destreza","Constituição","Inteligência","Sabedoria","Carisma"]
const STYLES := [
	["Linha de frente","+1 CA e +2 PV máximos."],
	["Mira de vigia","+1 acerto e +2 iniciativa."],
	["Canalização","+2 PM máximos e +1 cura ou dano dos poderes."],
]
# Nome, efeito, PM, alcance, descrição, ícone
const BOOK := [
	["Lume do cais","summon",3,4,"Invoque um vaga-lume por três turnos. Ao fim do turno do aliado, atinge o inimigo visível mais próximo em até cinco casas ou cura 3 PV se não houver alvo.",9],
	["Brio da feira","rally",2,4,"O aliado ganha +2 de acerto e dano por dois turnos.",6],
	["Sinal da caça","mark",1,5,"Marque o alvo por dois turnos. Cada golpe seguinte soma 3 de dano.",11],
	["Brasa viva","fire",3,4,"Incendeia o chão por duas rodadas. Consome veneno para causar mais 4 de dano.",8],
	["Geada","frost",2,4,"Gela o chão por duas rodadas. Empurrão e golpe pesado contra alvos lentos somam 4 de dano.",9],
	["Sal de cura","heal",2,3,"Recupera de 5 a 12 PV de um aliado.",7],
	["Ressaca","push",2,2,"Empurra o inimigo até duas casas. Use contra espinhos ou chamas.",6],
	["Peçonha","poison",2,3,"Provoca dois turnos de veneno em alvos sem resistência.",10],
	["Fôlego roubado","drain",3,3,"Recupere metade do dano causado.",10],
	["Pulso de âmbar","magic",2,5,"Dano mágico certeiro contra um inimigo.",9],
	["Malho de bronze","heavy",2,1,"Golpe de perto com +2 no ataque. Quebra o gelo de um alvo lento.",5],
	["Muralha de sal","shield",2,3,"O aliado recebe +4 CA até o próximo turno do conjurador.",6]
]
# Duas técnicas afins por tradição, compartilhadas pelas respectivas especializações.
const SCHOOL := {
	"guerreiro":[10,6],"ladino":[2,7],"mago":[3,4],"clerigo":[5,11],
	"barbaro":[1,10],"bardo":[0,1],"druida":[0,5],"monge":[6,11],
	"paladino":[5,1],"patrulheiro":[2,0],"feiticeiro":[3,8],"psion":[4,9],
	"psiguerreiro":[6,9],"soulknife":[2,8],"wilder":[8,9]
}
var index:=0
var spell:=0

func setup(_c):
	index=0
	spell=0

func study(c,i:int)->Dictionary:
	var spec:Dictionary=c.opts[i]
	if not spec.has("study"):
		spec.study={"xp":0,"style":-1,"learned":[],"prepared":[-1,-1],"attrs":[0,0,0,0,0,0],"lessons":{}}
	for field in ["learned","prepared","attrs"]:
		var data:Array=spec.study[field]
		for j in data.size():data[j]=int(data[j])
	return spec.study

func award(c,i:int,amount:int):
	var s:=study(c,i)
	s.xp=clampi(int(s.xp)+maxi(0,amount),0,3000)

func _grade(s:Dictionary)->int:
	return mini(15,int(s.xp)/100)

func _free(s:Dictionary)->int:
	var used:=0
	for n in s.attrs:used+=int(n)
	return _grade(s)-used

func _school(c,i:int)->Array:
	var roles:Array=SCHOOL[c.char_db.classes[int(c.class_ids[i])].role].duplicate()
	var sub:=int(c.opts[i].subclass)
	if sub>=0 and c.lv>=2:
		for j in SCHOOL[c.char_db.classes[sub].role]:
			if j not in roles:roles.append(j)
	return roles

func _rank(c,i:int)->int:
	var s:=study(c,i)
	return mini(3,_grade(s)/3+int(s.lessons.get(str(c.class_ids[i]),0)))

func apply(c,i:int,hero:Dictionary):
	var s:=study(c,i)
	var grade:=_grade(s)
	hero.personal_xp=int(s.xp)
	hero.grade=grade
	hero.max_hp+=grade
	hero.initiative+=grade/4
	for k in 6:
		var n:=int(s.attrs[k])
		hero.stats[k]+=n
		match k:
			0:hero.damage+=n/2
			1:hero.initiative+=n
			2:hero.max_hp+=2*n
			3:hero.max_mp+=n
			4:hero.attack+=n/2
			5:hero.max_mp+=n
	match int(s.style):
		0:
			hero.max_hp+=2
			hero.ac+=1
		1:
			hero.initiative+=2
			hero.attack+=1
		2:hero.max_mp+=2
	var rank:=_rank(c,i)
	# A classe secundária ensina o primeiro grau de sua disciplina.
	if hero.subclass>=0:
		var discipline:Array=c.roster.TRAINING[c.char_db.classes[hero.subclass].role]
		var key:String={"hp":"max_hp","mp":"max_mp"}.get(discipline[1],discipline[1])
		hero[key]+=int(discipline[2])
	for k in 2:
		var id:=int(s.prepared[k])
		if id>=0 and id<BOOK.size() and id in s.learned:
			var info:Array=BOOK[id]
			hero.skills[k]={"name":info[0],"kind":info[1],"cost":info[2],"range":info[3],"description":info[4]}
		var sk:Dictionary=hero.skills[k]
		if rank>=2:sk.cost=maxi(1,int(sk.cost)-1)
		if rank>=3:sk.range=mini(7,int(sk.range)+1)
		sk.mastery=int(rank>=1)+int(int(s.style)==2)
	hero.hp=hero.max_hp
	hero.mp=hero.max_mp

func _cost(c,base:int)->int:
	var tier:=1
	if c.modules.has("town"):tier=c.modules.town.level(c,"academy")
	return maxi(1,roundi(base*(1.0-0.1*(tier-1))))

func _tuition(c,id:int)->int:
	return _cost(c,8 if id in _school(c,index) else 18)

func view(c,p:String):
	if p=="":
		c.hpage("Academia arcana","Casa das Sete Janelas","Escolha quem vai treinar.\n\nCada 100 XP individuais valem 1 grau e 1 ponto de atributo, até o grau 15. Cada grau concede mais 1 PV.\n\nNa biblioteca, aprenda e prepare magias. A classe principal e a secundária dão desconto nas técnicas da sua tradição.\n\nMelhore a academia na cidade para reduzir os custos.",9,"tavern")
		for i in 4:
			var row:=study(c,i)
			c.option("%s  ·  %d XP  ·  %d ponto(s) livre(s)"%[c.opts[i].name,row.xp,_free(row)],"hero:"+str(i),13)
		return
	var s:=study(c,index)
	var u:Dictionary=c.party[index]
	var name:String=u.name
	var degree:=_grade(s)
	var rank:=_rank(c,index)
	var title:="%s   /   Grau %d   /   %d XP"%[name,degree,int(s.xp)]
	match p:
		"hero":
			var cost:=_cost(c,12+rank*10)
			var desc:="Linhagem de %s\n%s\n\n"%[u.race,u.heritage]
			desc+="Domínio · %s   %d/3\n1. +1 nos poderes de cura e dano\n2. Custo reduzido em 1 PM (mín. 1)\n3. Alcance +1\n\n"%[u["class"],rank]
			desc+="O domínio avança a cada três graus individuais ou com aulas pagas."
			c.hpage("Treinamento",title,desc,13,"tavern")
			c.option("Atributos  ·  %d ponto(s)"%_free(s),"open:stats",4)
			c.option("Talento de especialização","open:style",6)
			c.option("Biblioteca  ·  %d técnicas aprendidas"%s.learned.size(),"open:book",14)
			c.option("Preparação de poderes","open:slots",8)
			c.option(("Aula de "+str(u["class"])+"  ·  %d tibares"%cost) if rank<3 else "Domínio completo","lesson",12,rank<3 and c.coins>=cost,"Aula permanente para a classe atual.")
		"stats":
			c.hpage("Atributos",title,"Cada ponto aumenta o atributo.\n\nForça · +1 dano a cada 2 pontos\nDestreza · +1 iniciativa\nConstituição · +2 PV\nInteligência · +1 PM\nSabedoria · +1 acerto a cada 2 pontos\nCarisma · +1 PM\n\nLimite de quatro pontos por atributo.\nRestam %d ponto(s)."%_free(s),4)
			for i in 6:
				c.option("%s   %d   ·   treinos %d/4"%[ATTR[i],u.stats[i],s.attrs[i]],"train:"+str(i),-1,_free(s)>0 and s.attrs[i]<4)
			c.option("Redistribuir todos os pontos","refund",3,_free(s)<degree)
		"style":
			var text:="Um talento passivo por vez. Alterne de graça antes de sair da cidade.\n"
			for info in STYLES:text+="\n"+info[0]+"\n"+info[1]+"\n"
			c.hpage("Especializações",title,text,6)
			for j in 3:c.option(STYLES[j][0]+("   ·   ativo" if s.style==j else ""),"style:"+str(j),6,s.style!=j)
		"book":
			c.hpage("Biblioteca",title,"Aprenda uma técnica e escolha em qual dos dois espaços ela entra.\n\nA escola da sua classe oferece descontos. Combinar duas classes amplia a oferta. A compra é definitiva para este herói.\n\nO valor aparece antes da confirmação.",14)
			for j in BOOK.size():
				var status:="aprendida" if j in s.learned else "%d tibares"%_tuition(c,j)
				c.option(BOOK[j][0]+"   ·   "+status,"read:"+str(j),BOOK[j][5],true,BOOK[j][4])
		"spell":
			var info:Array=BOOK[spell]
			var cost:=_tuition(c,spell)
			c.hpage(info[0],title,"%d PM   ·   Alcance %d\n\n%s\n\n%s\n\nPoderes preparados\n1. %s\n2. %s"%[info[2],info[3],info[4],"Técnica da sua escola" if spell in _school(c,index) else "Técnica de outra escola",u.skills[0].name,u.skills[1].name],info[5])
			if spell not in s.learned:
				c.option("Aprender por %d tibares"%cost,"learn",12,c.coins>=cost)
			else:
				for j in 2:c.option("Trocar %d · %s"%[j+1,u.skills[j].name],"set:"+str(j),info[5],s.prepared[j]!=spell)
		"slots":
			c.hpage("Poderes preparados",title,"Recupere o poder original de um espaço sem perder as magias aprendidas.\n\n1. "+u.skills[0].description+"\n\n2. "+u.skills[1].description,8)
			for j in 2:c.option("Restaurar %d · %s"%[j+1,u.skills[j].name],"reset:"+str(j),3,s.prepared[j]>=0)
			c.option("Biblioteca","open:book",14)

func act(c,a:String):
	var args:=a.split(":")
	var n:=int(args[1]) if args.size()>1 else 0
	var s:=study(c,index)
	match args[0]:
		"hero":
			if n in range(4):
				index=n
				c.hopen("academy","hero")
			return
		"open":
			if args.size()==2 and args[1] in ["stats","style","book","slots"]:c.hopen("academy",args[1])
			return
		"read":
			if n in range(BOOK.size()):
				spell=n
				c.hopen("academy","spell")
			return
		"learn":
			var cost:=_tuition(c,spell)
			if c.coins<cost or spell in s.learned:return
			c.coins-=cost
			s.learned.append(spell)
			c.note(str(c.opts[index].name)+" aprendeu "+BOOK[spell][0]+".")
		"set":
			if spell not in s.learned or n not in [0,1]:return
			if s.prepared[1-n]==spell:s.prepared[1-n]=-1
			s.prepared[n]=spell
			c.toast("Poder preparado em "+str(n+1)+".")
		"reset":
			if n in [0,1]:s.prepared[n]=-1
		"train":
			if n in range(6) and _free(s)>0 and s.attrs[n]<4:s.attrs[n]+=1
		"refund":s.attrs=[0,0,0,0,0,0]
		"style":
			if n in range(3):
				s.style=n
				c.toast("Talento ativo · "+STYLES[n][0])
		"lesson":
			var rank:=_rank(c,index)
			var cost:=_cost(c,12+rank*10)
			if rank>=3 or c.coins<cost:return
			var key:=str(c.class_ids[index])
			c.coins-=cost
			s.lessons[key]=int(s.lessons.get(key,0))+1
			c.toast("Domínio de classe · grau "+str(rank+1))
	c._make_party()
