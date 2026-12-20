extends RefCounted
## Independent local seed. Hooks, objectives, adversaries and endings remain paired.
const KINDS = ["caça", "coleta", "investigação", "escolta", "resgate"]
const CREWS = [
	["Caçador","Vigia","Fundeiro","Mercenário"],
	["Batedor","Ratoeiro","Capanga","Feitor"],
	["Vigia","Falsário","Capanga","Atirador"],
	["Bandido","Vigia","Interceptador","Atirador"],
	["Mercenário","Vigia","Caçador","Fundeiro"]
]
var db:Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/contracts.json"))
var classic:Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/encounters.json"))

func generate(seed_value:int, kind:String="", client:String="", location:int=-1, previous:String="")->Dictionary:
	var r=RandomNumberGenerator.new()
	r.seed=seed_value
	var id=r.randi_range(0,db.roots.size()-1)
	if kind in KINDS:id=KINDS.find(kind)*8+id%8
	if previous==db.roots[id].name:id=(id/8)*8+(id+1)%8
	var root=db.roots[id]
	var place=location if location in range(16) else r.randi_range(0,15)
	var loc=db.places[place]
	var source=client if client!="" else db.clients[r.randi_range(0,49)]
	var motive=db.motives[r.randi_range(0,24)]
	var problem=r.randi_range(0,39)
	var turn=r.randi_range(0,29)
	var team=[root.leader]
	team.append_array(CREWS[KINDS.find(root.kind)])
	var q={
		"title":root.name,"kind":root.kind,"hook":root.hook,"goal":root.goal,
		"ending":root.ending,"step":root.step,"foes":team,"location":loc.name,
		"terrain":loc.terrain,"place":place,"detail":loc.detail,"client":source,
		"motive":motive,"twist":db.twists[turn],"complication":db.complications[problem],
		"dc":10+problem%5,"reward":r.randi_range(25,45)+2*(problem%5),"seed":seed_value
	}
	# Keep the six legacy plots available in standalone short sessions.
	if client=="" and kind=="" and previous=="" and location==-1 and r.randi_range(0,6)==0:
		var idx=r.randi_range(0,5)
		var old=classic.quests[idx]
		q.title=old.name
		q.kind=["coleta","coleta","investigação","resgate","coleta","coleta"][idx]
		q.step="Seguir os rastros"
		for key in ["goal","ending","foes","twist","hook"]:q[key]=old[key]
		q.foes=q.foes.duplicate()
	if previous!="":q.hook="Após «%s», outra pista. %s" % [previous,q.hook]
	return q
