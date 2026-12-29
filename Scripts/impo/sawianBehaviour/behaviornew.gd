extends Node

"""
recoding rn nvm


"""

#referebces for systems to be used by this script


@onready var faceSys = $faceHandler # probably doesnt need recoding. works fine

@onready var moodSys = $moodHandler # done recoding

@onready var moveSys = $movementHandler # done

@onready var ragdollHandler = $ragdollHandler # done

@onready var sleepHandler = $sleepManager # RECODE ###### 

@onready var hungerHandler = $hungerHandler # RECODE

@onready var dialogueSys = $dialogue # Tweak

@onready var detectRange = $detRadius # been working since the start

@onready var statUpd = $statWatcher # fine

@onready var traumaHandler = $traumaHandler # new

@onready var bodyIntegrityHandler = $bodyIntegrityHandler # new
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
var pet


var syncTimer: float = 5.0 #just in case if it caused any significant
#performance problems, it shouldnt but IF it does


### bullshit
var isTired: bool= false
var isbeingDragged: bool = false
var isRagdollInProgress: bool = false


var wander: bool = true
var attention: Node2D = null

###  stuff to be loaded by the save file.
var isRagdolled: bool = false
var isBored: bool = false
var isSleep: bool = false
var trust: float = 0
var brainHealth: float = 0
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
	bodyIntegrityHandler.loadFromSave(petId)
	#load limbs

	#ex
	isSleep = loadFromSaveL("isSleep", true)
	isRagdolled = loadFromSaveL("isRagdolled", true)

	#load body state

	#await something
	#check if we are alive we are ready
	isAlive = loadFromSaveL("isAlive", true)
	syncNodes()



func _process(delta: float) -> void:
	if isAlive:
		#body stats go first so the total dont use old numbers
		moodSys.calcNaturalCorrection()
		moodSys.fullCalcTrauma(delta, moodSensitivity) #effected by type
		traumaHandler.fullCalcTrauma(delta, moodSensitivity)
		hungerHandler.hunger = hungerHandler.fullCalcHunger(delta, hungerTick)

func syncNodes() -> void:
	while get_tree() and isAlive:

		moodSys.syncNode()
		hungerHandler.syncNode()
		traumaHandler.syncNode()
		bodyIntegrityHandler.syncNode()
		gbData.savetodisk("user://SAVE.json", gbData.data)

		

		#trust parameters 

		# trust < 25 = scared when petting, panic when dragging
		# trust < 50 = indifferent to petting, indifferent to dragging
		#else happy for pettying and fine with dragging
		#trust can be decreased by not feeding them or hurting your expie
		#but can be increased by feeding them and not hurting them
		await get_tree().create_timer(syncTimer).timeout


### these serve no real purpose other than for easy access from other nodes
#accesors
func getMood() -> float:
	return moodSys.moodTotal

func getTrauma() -> float:
	return traumaHandler.traumaTotal

func getHunger() -> float:
	return hungerHandler.hunger

func getTrust() -> float:
	return trust


#if "Head" is broken or brainhealth is < 90
func isAbleToSpeakProperly() -> bool:
	var speak: bool
	var head = bodyIntegrityHandler.getPart("head")
	if !head or head.isBroken or 
	return 

### for when we want to load a data that doesnt have its own node
func loadFromSaveL(dataName: String, defaultValue: Variant = null) -> Variant:
	var t: Dictionary = gbData.data["saw"].get(petId, {})
	return t.get(dataName, defaultValue)

