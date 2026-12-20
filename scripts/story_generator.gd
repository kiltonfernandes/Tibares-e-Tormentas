extends RefCounted
# Explicit seed, separate from combat RNG; a quest owns its twist, goal and ending.
const DB_PATH = "res://data/encounters.json"
func generate(seed_value: int) -> Dictionary:
	var db: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DB_PATH))
	var gen = RandomNumberGenerator.new()
	gen.seed = seed_value
	var quest: Dictionary = db.quests[gen.randi_range(0, db.quests.size()-1)]
	var loc: Dictionary = db.locations[gen.randi_range(0, db.locations.size()-1)]
	var problem: Dictionary = db.complications[gen.randi_range(0, db.complications.size()-1)]
	return {
		"title": quest.name, "hook": quest.hook, "twist": quest.twist,
		"goal": quest.goal, "ending": quest.ending, "foes": quest.foes.duplicate(),
		"location": loc.name, "terrain": loc.terrain, "detail": loc.detail,
		"client": db.clients[gen.randi_range(0, db.clients.size()-1)],
		"complication": problem.text, "dc": problem.dc,
		"reward": gen.randi_range(25, 55), "seed": seed_value
	}
