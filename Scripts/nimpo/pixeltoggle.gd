extends CanvasLayer

@onready

var settings = gbData.settings


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print(settings.get("pixel"))
	$ColorRect.visible = settings.get("pixel")
		
	GlobalVariable.pixtoggle.connect(toggle)
	GlobalVariable.pixtoggleSize.connect(change)
	pass # Replace with function body.


func toggle(v: bool):
	$ColorRect.visible = v

func change(v: int):
	$ColorRect.material.set_shader_parameter("pixelSize", v)
	pass

#disabled temporarily