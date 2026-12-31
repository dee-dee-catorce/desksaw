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


@onready var petHandler = $petHandler # new and temporary
@onready var bodyIntegrityHandler = $bodyIntegrityHandler # new
@onready var settings = gbData.settings


@onready var wrapper = self.get_parent().get_parent()

@export var sleepParticle: CPUParticles2D


enum Base {
		experiment,
		milky,
		dune
	}

enum emotionz {
	normal, sad, sleep, tired, scared, panic, happy
}


enum moodleThing {
	Gleeful,
	Happy,
	Excited,
	Satisfied,
	Neutral,
	FeelingDown,
	Gloomy,
	Depressed,
	Miserable
}


func getStatusQuo() -> moodleThing:
	if getMood() >= 75: return moodleThing.Gleeful
	if getMood() >= 50: return moodleThing.Happy
	if getMood() >= 30: return moodleThing.Excited
	if getMood() >= 10: return moodleThing.Satisfied
	if getMood() <= -75: return moodleThing.Miserable
	if getMood() <= -50: return moodleThing.Depressed
	if getMood() <= -30: return moodleThing.Gloomy
	if getMood() <= -10: return moodleThing.FeelingDown

	return moodleThing.Neutral

var type: Base = Base.experiment
var currentEmotion = emotionz.normal
var statusQuo = moodleThing.Neutral
var sleepTick: float
var hungerTick: float
var moodSensitivity: float


var fuckYou
var petId
var pet


var syncTimer: float = 5.0 # just in case if it caused any significant
#performance problems, it shouldnt but IF it does


### bullshit
var isTired: bool = false
var isBeingDragged: bool = false
var isRagdollInProgress: bool = false


var wander: bool = true
var attention: Node2D = null


var isShocked: bool = false
###  stuff to be loaded by the save file.
var isRagdolled: bool = false
var isBored: bool = false
var isSleep: bool = false
var trust: float = 0
var brainHealth: int = 0
var totalPain: int = 0

#big one
var isAlive: bool = true # this can be ticked back off at any time to stop all body processes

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
		moodSensitivity = 0.2

#give birth to the expie.
func _initalSpawn() -> void:
	setUpType()

	faceSys.setEmotion("default")
	moodSys.loadFromSave(petId)
	hungerHandler.loadFromSave(petId)
	sleepHandler.loadFromSave(petId)
	bodyIntegrityHandler.loadFromSave(petId)

	traumaHandler.loadFromSave(petId)
	#load limbs

	#ex
	isSleep = loadFromSaveL("isSleep", isSleep)
	isRagdolled = loadFromSaveL("isRagdolled", isRagdolled)
	brainHealth = loadFromSaveL("brainHealth", brainHealth)

	
	#load body state

	#await something
	#check if we are alive we are ready
	isAlive = loadFromSaveL("isAlive", true)
	syncNodes()
	syncStatNode()
	moveSys.wandering()

	ragdollHandler._handleRagdoll()


func _process(delta: float) -> void:
	if isAlive:
		#body stats go first so the total dont use old numbers
		moodSys.fullMoodTrauma(delta, moodSensitivity) # effected by type
		traumaHandler.fullCalcTrauma(delta, moodSensitivity)
		hungerHandler.fullCalcHunger(delta, hungerTick)
		sleepHandler.fullCalcSleep(delta, sleepTick)


func syncStatNode() -> void:
	while get_tree():
		statUpd.stat.friendliness = $yapHandler.friendliness
		statUpd.stat.id = ("#" + GlobalVariable.getNumFromString(petId))
		statUpd.stat.mood = snapped(getMood(), 0.1)
		statUpd.stat.fear = snapped(getTrauma(), 0.1)
		statUpd.stat.hunger = snapped(getHunger(), 0.1)
		statUpd.stat.sleep = snapped(getSleep(), 0.1) # ???? why was it like that before?
		statUpd.upd(statUpd.stat)


		await get_tree().create_timer(syncTimer / 10).timeout

		if not isAlive:
			statUpd.diedofdeath()
			break

func syncNodes() -> void:
	while get_tree() and isAlive:
		moodSys.syncNode()
		hungerHandler.syncNode()
		sleepHandler.syncNode()
		traumaHandler.syncNode()
		bodyIntegrityHandler.syncNode()


		syncVal("isAlive", isAlive)
		syncVal("isSleep", isSleep)
		syncVal("isRagdolled", isRagdolled)
		syncVal("brainHealth", 100)
		gbData.savetodisk("user://SAVE.json", gbData.data)

	
		#trust parameters 

		# trust < 25 = scared when petting, panic when dragging
		# trust < 50 = indifferent to petting, indifferent to dragging
		#else happy for pettying and fine with dragging
		#trust can be decreased by not feeding them or hurting your expie
		#but can be increased by feeding them and not hurting them

		statUpd.stat.friendliness = $yapHandler.friendliness
		statUpd.stat.id = ("#" + GlobalVariable.getNumFromString(petId))
		statUpd.stat.mood = snapped(getMood(), 0.1)
		statUpd.stat.hunger = snapped(getHunger(), 0.1)
		statUpd.stat.sleep = snapped(getSleep(), 0.1)
		statUpd.upd(statUpd.stat)
		await get_tree().create_timer(syncTimer).timeout


### these serve no real purpose other than for easy access from other nodes
#accesors
func getMood() -> float:
	return moodSys.fullMoodTrauma(0, 0)

func getTrauma() -> float:
	return 100.0
func getHunger() -> float:
	return hungerHandler.fullCalcHunger(0, 0)

func getTrust() -> float:
	return trust

func getSleep() -> float:
	return sleepHandler.fullCalcSleep(0, 0)

#ssdgdfgdfggfsd
func isAbleToWalk() -> bool:
	#if feet are goen
	return bodyIntegrityHandler.isPartExist(bodyIntegrityHandler.getPart("frontFoot")) and bodyIntegrityHandler.isPartExist(bodyIntegrityHandler.getPart("backFoot"))

###checkers

#if "Head" is broken or brainhealth is < 90
func isAbleToSpeakProperly() -> bool:
	var head = bodyIntegrityHandler.getPart("head")

	if !head or head.isBroken or brainHealth <= 90:
		return false
	return true


### for when we want to load a data that doesnt have its own node
func loadFromSaveL(dataName: String, defaultValue: Variant = null) -> Variant:
	var t: Dictionary = gbData.data["saw"].get(petId, {})
	return t.get(dataName, defaultValue)

### for when we want to save data that doesnt have its own node
func syncVal(dataName: String, value: Variant) -> void:
	if not gbData.data["saw"].has(petId):
		gbData.data["saw"][petId] = {}
	
	gbData.data["saw"][petId][dataName] = value


func amputateSideEffects():
	traumaHandler.traumaTotal += 60
	moodSys.createFactor(-60, 5, 400)