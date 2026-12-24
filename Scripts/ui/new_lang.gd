extends Button


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pressed.connect(newDialogue)
	pass # Replace with function body.


func newDialogue() -> void:
	var defaultlocale = "res://localization/en.json"
	var localePath = ProjectSettings.globalize_path(gbData.sysTranslation)


	if !FileAccess.file_exists(localePath):
		var a = gbData.loadjson(defaultlocale).duplicate(true)
		gbData.savetodisk(localePath, a)

	OS.shell_open(localePath)
