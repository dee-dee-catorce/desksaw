extends Button

#this will literally never be changed

@export var url: String
func _ready() -> void:
	pressed.connect(openurl)

func openurl():
	OS.shell_open(url)
