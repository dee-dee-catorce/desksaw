extends Node

var pet_timer_inc := 10.0

##How many times has the node been pet recently.
var pet_count := 0
var petEmotionToken := 0
var petO15Flag = false


var pet_timer: Timer

var behavior
var faceSys
var moveSys
var moodSys
var dialogueSys
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	behavior = get_parent()
	faceSys = behavior.faceSys
	moveSys = behavior.moveSys
	moodSys = behavior.moodSys
	dialogueSys = behavior.dialogueSys
	pet_timer = behavior.get_node("petTimer")
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


#i dont know

func explode():
	var particle = load("res://scenes/bloodExplosion.tscn")


	var instance = particle.instantiate()
	get_tree().current_scene.add_child(instance)
	instance.global_position = moveSys.rigidtorso.global_position
	instance.owner = get_tree().current_scene

	instance.emitting = true
		
	AudioManager.play_sfx(load("res://assets/sounds/effects/gore5.ogg"))

	CommandsGlobal.clearObj(get_parent().petId)

#probably bodyhandler if not its own node

func petReject() -> void:
	dialogueSys.pool = dialogueSys.data.petReject

	dialogueSys.speedMod = 1.2

	dialogueSys.send(2, false)

	AudioManager.play_random(AudioManager.expie_bark, 0.25, 0, 1, true, 0.5, 'exp_pet')

	pass


func petLimb(limb: RigidBody2D) -> void:
	behavior = get_parent()
	faceSys = behavior.faceSys
	moveSys = behavior.moveSys
	moodSys = behavior.moodSys
	dialogueSys = behavior.dialogueSys
	pet_timer = behavior.get_node("petTimer")
	if not is_instance_valid(limb):
		return
	if GlobalVariable.deleting:
		explode()
		return
	AudioManager.play_sfx(AudioManager.thudwoosh)
	if randf() < 0.5:
		AudioManager.play_random(AudioManager.expie_bark, 0.25, 0, 1, true, 0.5, 'exp_pet')
	else:
		AudioManager.play_random(AudioManager.expie_whine, 0.25, 0, 1, true, 1, 'exp_pet')

	if behavior.isSleep or behavior.isBeingDragged or behavior.isRagdollInProgress:
		return

	if behavior.getMood() < -50.0:
		petReject()
		return

	#print("I JUST PET THE EXPIE ON HIS ", limb.name)
	moodSys.mood += 0.5
	moodSys.createFactor(5, 2, 30)
	pet_timer.start(pet_timer_inc)
	pet_count += 1
	"""
	if pet_count >= 30 and not pet_timer.is_stopped():
		petO15Flag = false
		petRagdoll()
		return

	if pet_count >= 15 and not pet_timer.is_stopped():
		currentEmotion = emotionz.scared
		faceSys.setEmotion("scared")
		dialogueSys.pool = dialogueSys.data.petOverload
		if not petO15Flag:
			dialogueSys.send()
		petO15Flag = true
	else:
	"""
	behavior.currentEmotion = behavior.emotionz.happy
	faceSys.setEmotion("happy")

	#we can't tween the actual rigid body, its position doesn't update while tweening
	var sprite := limb.get_node_or_null("Sprite2D") as CanvasItem
	if not sprite:
		# if we fuck up, grab the first child node that isn't a CollisionShape2D
		for child in limb.get_children():
			if child is CanvasItem and not child is CollisionShape2D:
				sprite = child
				break

	if sprite:
		var tween := create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


		var scaleX = 4.0
		var scaleY = 4.0
		#// hey whoever made this i hate you
		tween.tween_property(sprite, "scale", Vector2(scaleX * 1.07, scaleY * 0.93), 0.08)
		tween.tween_property(sprite, "scale", Vector2(scaleX, scaleY), 0.25)

	if not dialogueSys.is_dialogue_playing() and not petO15Flag:
		dialogueSys.pool = dialogueSys.data.pet
		dialogueSys.speedMod = 0.7
		dialogueSys.send(2, false)

	petEmotionToken += 1
	var token := petEmotionToken
	await get_tree().create_timer(5.0).timeout
	if is_inside_tree() and token == petEmotionToken and not behavior.isShocked and not behavior.isSleep:
		behavior.currentEmotion = behavior.emotionz.happy
		faceSys.setEmotion("normal")

func _on_debugToggle_signal():
	if $"../textParent/DebugText".text == "":
		$"../textParent/DebugText".text = "Test"

	else:
		$"../textParent/DebugText".text = ""
