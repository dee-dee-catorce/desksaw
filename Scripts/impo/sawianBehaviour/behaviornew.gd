extends Node

"""
recoding rn nvm


"""

#referebces for systems to be used by this script


@onready var faceSys = $faceHandler # probably doesnt need recoding. works fine

@onready var moodSys = $moodHandler # done recoding

@onready var moveSys = $movementHandler # a few tweaks

@onready var sleepHandler = $sleepManager # RECODE

@onready var hungerHandler = $hungerHandler # RECODE

@onready var dialogueSys = $dialogue # Tweak

@onready var detectRange = $detRadius # been working since the start

@onready var statUpd = $statWatcher # fine

@onready var traumaHandler = $traumaHandler # new
@onready var settings = gbData.settings

#@onready var pet_timer: Timer = $petTimer #probably a better way to do this... vilebeggar...

@onready var wrapper = self.get_parent().get_parent()

@export var sleepParticle: CPUParticles2D


enum Base {
		experiment,
		milky,
		dune
	}

var type: Base = Base.experiment
var sleepTick: float
var hungerTick: float
var moodSensitivity: float


var fuckYou
var petId

var syncTimer: float = 5.0 #just in case if it caused any significant
#performance problems, it shouldnt but IF it does


#big one
var isAlive: bool = false  #this can be ticked back off at any time to stop all body processes

#ripped from old script
func _ready() -> void:
	if petId == "":
		var skinName = GlobalVariable.userSkinPath.substr(0, len(GlobalVariable.userSkinPath) - 1)

		skinName = skinName.substr(skinName.rfind("/") + 1)

		petId = gbData.addPet(skinName)

	wrapper.set_meta("itemName", petId)

	#set up type
	_initalSpawn()


func setUpType() -> void:
	if type == Base.experiment:
		sleepTick = 1
		hungerTick = 1
		moodSensitivity = 1
	elif type == Base.milky:
		sleepTick = 4
		hungerTick = 1.5
		moodSensitivity = 0.5
	elif type == Base.dune:
		sleepTick = 1
		hungerTick = 1
		moodSensitivity = 0.66

#give birth to the expie.
func _initalSpawn() -> void:

	setUpType()

	faceSys.setEmotion("default")
	moodSys.loadFromSave(petId)
	hungerHandler.loadFromSave(petId)
	sleepHandler.loadFromSave(petId)
	#load limbs
	#we are ready
	isAlive = true


func _process(delta: float) -> void:
	if isAlive:
		#body stats go first so the total dont use old numbers
		moodSys.calcNaturalCorrection()
		moodSys.calcMoodTotal(delta, moodSensitivity) #effected by type
		traumaHandler.calcTraumaTotal(delta, moodSensitivity)


func syncNodes() -> void:
	while get_tree() and isAlive:

		moodSys.syncNode()

		await get_tree().create_timer(syncTimer).timeout


#these serve no real purpose other than for easy access from other nodes
func getMood() -> float:
	return moodSys.moodTotal

func getTrauma() -> float:
	return traumaHandler.traumaTotal

func getHunger() -> float:
	return hungerHandler.hungry
