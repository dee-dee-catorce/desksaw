extends Node
#i was on a self scheduled break  and im scared to touch this 
@export var window: Control
@export var stat = {
	"mood": 0.0,
	"hunger": 0.0,
	"sleep": 0.0,
}

func _ready() -> void:
	upd(stat)

func upd(stats: Dictionary) -> void:
	var ilist = window.statList
	var textTemplate = window.statTextNode

	for child in ilist.get_children():
		if child != textTemplate:
			child.queue_free()
	

	for key in stats.keys():
		#update asdfhsdfuioghj
		var val = stats[key]
		var new_stat = textTemplate.duplicate()
		

		new_stat.show()
		new_stat.text = _get_translation(str(key)) + ": " + str(val)
		ilist.add_child(new_stat)
		

func _get_translation(key: String) -> String:
	match key:
		"mood":
			return tr("STATS_MOOD_TEXT")

		"fear":
			return "Fear"
		"hunger":
			return tr("STATS_HUNGER_TEXT")
		"sleep":
			return tr("STATS_SLEEP_TEXT")
		"friendliness":
			return tr("STATS_FRIENDLINESS_TEXT")
		_:
			return key


func diedofdeath() -> void:
	stat = {}
	var ilist = window.statList
	var textTemplate = window.statTextNode

	for child in ilist.get_children():
		if child != textTemplate:
			child.queue_free()
	

	var new_stat = textTemplate.duplicate()
		

	new_stat.show()
	new_stat.text = tr("STATS_DECEASED_TEXT")
	ilist.add_child(new_stat)
	pass