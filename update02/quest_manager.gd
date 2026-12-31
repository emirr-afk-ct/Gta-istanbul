extends Node
signal changed
const SAVE := "user://update02_save.json"
var quests := {}
var state := {}  # id -> "active" / "done"
var choices := {}

func _ready() -> void:
	for q in JSON.parse_string(FileAccess.get_file_as_string("res://update02/data/quests.json")):
		quests[q.id] = q
	load_game()

func offer_from(npc: String) -> Dictionary:
	for q in quests.values():
		var s: String = state.get(q.id, "")
		var open: bool = s == "" or (s == "done" and q.get("repeatable", false))
		var req: String = q.get("requires", "")
		if q.giver == npc and open and (req == "" or state.get(req, "") == "done"):
			return q
	return {}

func turn_in_at(npc: String) -> Dictionary:
	for id in state:
		if state[id] == "active" and quests[id].target == npc:
			return quests[id]
	return {}

func accept(id: String) -> void:
	state[id] = "active"
	save_game()

func complete(id: String, index: int) -> String:
	var q: Dictionary = quests[id]
	var c: Dictionary = q.choices[index]
	state[id] = "done"
	choices[id] = index
	EconomyManager.add(int(c.reward))
	NPCManager.npcs[q.target].rel += int(c.rel)
	save_game()
	return c.result

func tracker() -> String:
	var lines: Array[String] = []
	for id in state:
		if state[id] == "active":
			var q: Dictionary = quests[id]
			lines.append("• %s → %s ile konuş" % [q.title, NPCManager.npcs[q.target].name])
	return "\n".join(lines) if lines else "• Aktif görev yok (Hasan Amca'ya uğra)"

func save_game() -> void:
	var memory := {}
	for id in NPCManager.npcs:
		var d: Dictionary = NPCManager.npcs[id]
		memory[id] = [d.rel, d.talks]
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify({"cash": EconomyManager.cash, "state": state, "choices": choices, "npc": memory}))
	changed.emit()

func load_game() -> void:
	if not FileAccess.file_exists(SAVE): return
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	if not data is Dictionary: return
	EconomyManager.cash = int(data.cash)
	state = data.state
	choices = data.choices
	for id in data.npc:
		NPCManager.npcs[id].rel = int(data.npc[id][0])
		NPCManager.npcs[id].talks = int(data.npc[id][1])
