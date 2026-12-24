extends Button


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pressed.connect(newDialogue)
	pass # Replace with function body.


func newDialogue() -> void:
	var defaultlocale = "res://localization/en.json"
	var localePath = "user://Translations/new.json"


	if !FileAccess.file_exists(localePath):
		var a = gbData.loadjson(defaultlocale).duplicate(true)
		gbData.savetodisk(localePath, a)

	OS.shell_open(ProjectSettings.globalize_path(localePath))
	OS.shell_open(ProjectSettings.globalize_path(gbData.sysTranslation))
"""

func newDialogue(skin_dir: String) -> void:
	var defaultTrans = "res://Scripts/singletons/DefaultDialogue.json"
	var dialoguepath = skin_dir.path_join("CUSTOM-DIALOGUE.json")


	if !FileAccess.file_exists(dialoguepath):
		var text = gbData.loadjson(defaultTrans).duplicate(true)
		gbData.savetodisk(dialoguepath, text)


	OS.shell_open(dialoguepath)

"""
