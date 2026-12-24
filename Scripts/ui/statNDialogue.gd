extends Node2D

@export var text: RichTextLabel
@onready var parent: Node2D
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#self.scale.x *= 4
	GlobalVariable.killStat.connect(selfDestruct)
	text.add_theme_font_size_override("normal_font_size", gbData.settings.get("expieDialogueSize", true))
	#self.scale.y *= 4
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if parent:
		global_position = lerp(global_position, parent.global_position, .5)


	pass


#christ
func selfDestruct(t: String) -> void:
	if (parent.get_parent().get_parent().get_parent().name == t):
		#print("hi")
		print(t)
		print(parent.get_parent().get_parent().get_parent().name)
		self.queue_free()


func changeFont(path) -> void:
	#if the passed path is a font, change it tothat
	#text.add_theme_font_override()
	pass
