extends Node

"""
recoding rn nvm


"""

#referebces for systems to be used by this script


@onready var faceSys = $faceHandler #probably doesnt need recoding. works fine

@onready var moodSys = $moodHandler #RECODED 

@onready var moveSys = $movementHandler # a few tweaks

@onready var sleepHandler = $sleepManager #RECODE

@onready var hungerHandler = $hungerHandler #RECODE

@onready var dialogueSys = $dialogue #Tweak

@onready var detectRange = $detRadius #fine

@onready var statUpd = $statWatcher #fine

@onready var settings = gbData.settings

#@onready var pet_timer: Timer = $petTimer #probably a better way to do this... vilebeggar...

@onready var wrapper = self.get_parent().get_parent()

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

	wrapper.set_meta("itemName", petId)
	_initalSpawn()

func _initalSpawn() -> void:

	faceSys.setEmotion("default")
	moodSys.loadFromSave(petId)
	hungerHandler.loadFromSave(petId)
	sleepHandler.loadFromSave(petId)

func _process(delta: float) -> void:


	pass


func getMood() -> float:
	return 0.0
	pass
