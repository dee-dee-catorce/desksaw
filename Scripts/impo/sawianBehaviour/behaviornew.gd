extends Node

"""
recoding rn nvm


"""

#referebces for systems to be used by this script


@onready var faceSys = $faceHandler

@onready var moodSys = $moodHandler

@onready var moveSys = $movementHandler

@onready var sleepHandler = $sleepManager

@onready var hungerHandler = $hungerHandler

@onready var dialogueSys = $dialogue

@onready var detectRange = $detRadius

@onready var statUpd = $statWatcher

@onready var settings = gbData.settings

@onready var pet_timer: Timer = $petTimer

@export var sleepParticle: CPUParticles2D


enum Base {
	experiment,
	milky,
	dune
}


var hungerTick: float
var sleepTick: float
var fuckYou
var petId

#ripped from old script
func _ready() -> void:
	if petId == "":
		var skinName = GlobalVariable.userSkinPath.substr(0, len(GlobalVariable.userSkinPath) - 1)

		skinName = skinName.substr(skinName.rfind("/") + 1)

		petId = gbData.addPet(skinName)

	get_parent().get_parent().set_meta("itemName", petId)
	_initalSpawn()

func _initalSpawn() -> void:
	#teag you can like guess what this does
	faceSys.setEmotion("default")
	moodSys.loadFromSave(petId)
	hungerHandler.loadFromSave(petId)
	sleepHandler.loadFromSave(petId)

	#initialize while loops here.

func getMood() -> float:
	return 0.0
	pass
