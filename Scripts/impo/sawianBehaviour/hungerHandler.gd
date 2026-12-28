extends Node

var hunger: float = 0.0
@export var mouth: RapierArea2D

@onready var dialogue = self.get_parent().dialogueSys
var maxhunger := 110.0
var minhunger := -35.0
#@onready var trust: float = gbData.data.save.trust
var petId: String = ""
var pet


#adding this because if they were hunger enough theyd just become a food black hole
var cd: float = 3.0
var foodDb = false

func loadFromSave(id: String) -> void:
	petId = id
	pet = gbData.data["saw"][petId]
	hunger = pet.get("hunger", hunger)


func syncNode() -> void:
	pet["hunger"] = hunger
	gbData.data["saw"][petId]["hunger"] = hunger


func calcHunger(delta: float, mult: float) -> float:
	hunger = clampf(hunger - (delta / 1000.0) * mult, minhunger, maxhunger)
	return hunger


func fullCalcHunger(delta: float, mult: float) -> float:
	if gbData.settings.get("lobotomize", true) or !isAlive():
		return maxhunger
	else:
		return calcHunger(delta, mult)

#not good exactly but they are fine and work good


func isAlive() -> bool:
	return self.get_parent().isAlive

func _onItemEnter(body: Node2D) -> void:
	#consolidate this later
	var yapNode = get_parent().get_node_or_null("yapHandler")
	if yapNode != null and yapNode.isInteracting():
		return
	if foodDb == true:
		return
	if get_parent().isSleeping or get_parent().shocked or get_parent().ragdolled:
		return
	if not body.has_node("properties"):
		return

	var props = body.get_node("properties").propertyTable

	if not props.consumable:
		return
	foodDb = true

	if hunger >= 98.0:
		dialogue.pool = dialogue.data.Full
		dialogue.send()
		awaitDB()
		return
	if props.tasteIfConsumable == 0:
		dialogue.pool = dialogue.data.EatReject
		dialogue.send()
		awaitDB()
		return

	##reject eating if theyre too sad
	"""
	if self.get_parent().moodSys.mood:
		dialogue.pool = dialogue.data.EatReject
		dialogue.send()
		awaitDB()
		return
	"""
	AudioManager.play_sfx(AudioManager.eat)
	hunger += props.replenishIfConsumable
	self.get_parent().moodSys.mood += props.moodBoostIfConsumable
	dialogue.pool = _getTasteDialogue(props.tasteIfConsumable)
	dialogue.send()

	body.queue_free()
	awaitDB()


func awaitDB() -> void:
	await get_tree().create_timer(cd).timeout
	foodDb = false
	pass
func _getTasteDialogue(taste: int) -> Array:
	if taste <= 3:
		return dialogue.data.EatBad
	elif taste <= 6:
		return dialogue.data.EatOk
	else:
		return dialogue.data.EatGood

"""
					dialogueSys.pool = dialogue.data.sleepy
					dialogueSys.send()
					ao[sdkfopasdifpas pfasip[df pasdf p[asdp[asjdfjsdpfjasoi dfjiopasdfjiopasdfjiopasfjipasdjf[ipasjfipj]]]]]
					"""
