extends RigidBody2D

@export var text: RichTextLabel
@export var spawnPoint: Node2D
@export var particle: CPUParticles2D
var shredded := false

func checkSaw() -> bool:
	return false


func shred(sawian: Node) -> void:
	if shredded:
		return

	shredded = true

	GlobalVariable.killStat.emit(sawian.name)

	if sawian.get_node("Node2D").get_node("behavior"):
		sawian.get_node("Node2D").get_node("behavior").queue_free()
		
	if gbData.data["saw"].has(sawian.get_meta("itemName")):
		gbData.removePet(sawian.get_meta("itemName"))

	sawian.queue_free()
	"""
	
	if sawian.get_node("Node2D").get_node("behavior"):
		sawian.get_node("Node2D").get_node("behavior").queue_free()
	"""
	particle.emitting = true

	AudioManager.play_sfx(load("res://assets/sounds/effects/Saw.ogg"))
	for i in randi_range(5, 9):
		AudioManager.play_sfx(load("res://assets/sounds/effects/gore5.ogg"))
		_additem()
		move_to_front()
		await get_tree().create_timer(.1).timeout


func blink():
	for i in 4:
		await get_tree().create_timer(.5).timeout
		text.visible = !text.visible
	text.visible = true


func typeout():
	while get_tree():
		move_to_front()
		if shredded:
			# Special message
			text.visible_characters = 0
			text.text = "THANK YOU ^w^"

			for i in text.text.length():
				text.visible_characters += 1
				await get_tree().create_timer(.05).timeout

			await blink()
			await get_tree().create_timer(2).timeout

			#noraml
			shredded = false
			text.visible_characters = 0

		else:
			text.visible_characters = 0
			text.text = "INSERT SAWIAN"
			for i in text.text.length():
				if shredded:
					break

				text.visible_characters += 1
				await get_tree().create_timer(.05).timeout

			if shredded:
				continue

			await blink()

			await get_tree().create_timer(3).timeout

			for i in text.text.length():
				if shredded:
					break

				text.visible_characters -= 1
				await get_tree().create_timer(.05).timeout

			if shredded:
				continue

			await get_tree().create_timer(1).timeout


func _ready() -> void:
	typeout()


func _process(delta: float) -> void:
	move_to_front()
	pass


func _bodyEnter(body: Node2D) -> void:
	if body.get_parent().name == "RigidBodies":
		shred(body.get_parent().get_parent().get_parent())
		pass
	if body != self:
		pass
		#body.queue_free()
	pass # Replace with function body.


#literally just ripped from commandsGloval
func _additem(item: String = "yellowflesh"):
	var path = "res://scenes/objects/" + item + ".tscn"
	if !ResourceLoader.exists(path):
		#Console.error("No such object '" + item + "'")
		return
	var scene = load(path)
	var instance = scene.instantiate()
	get_tree().current_scene.add_child(instance)
	instance.global_position = spawnPoint.global_position
	instance.owner = get_tree().current_scene
	instance.set_meta("itemName", item)
