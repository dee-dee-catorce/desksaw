extends Node

var petId: String = ""
var pet


@export var bodyRoot: RigidBody2D
#for body part
class BodyPart:
	var rigidBody: RigidBody2D = null
	var skinHealth: int = 100
	var muscleHealth: int = 100
	var bleedingAmount: float = 0.0
	var isBroken: bool = false
	var isAmputated: bool = false
	# names of parts hanging off this one so losing it takes them too
	var children: Array = []

var bodyParts: Dictionary = {
	"head": BodyPart.new(),
	"thorax": BodyPart.new(),
	"abdomen": BodyPart.new(),
	"back": {
		"backUpperArm": BodyPart.new(),
		"backForearm": BodyPart.new(),
		"backHand": BodyPart.new(),
		"backThigh": BodyPart.new(),
		"backCrus": BodyPart.new(),
		"backFoot": BodyPart.new(),
	},
	"front": {
		"frontUpperArm": BodyPart.new(),
		"frontForearm": BodyPart.new(),
		"frontHand": BodyPart.new(),
		"frontThigh": BodyPart.new(),
		"frontCrus": BodyPart.new(),
		"frontFoot": BodyPart.new(),
	}
}

# for amputation
var childNames: Dictionary = {
	"backUpperArm": ["backForearm"],
	"backForearm": ["backHand"],
	"backThigh": ["backCrus"],
	"backCrus": ["backFoot"],
	"frontUpperArm": ["frontForearm"],
	"frontForearm": ["frontHand"],
	"frontThigh": ["frontCrus"],
	"frontCrus": ["frontFoot"],
}


func _ready() -> void:
	appendBodies()
	linkChildren()


## this is gonna be hell to update everytime (hopefully i don t need to)
func appendBodies() -> void:
	bodyParts["head"].rigidBody = bodyRoot.get_node("head")
	bodyParts["thorax"].rigidBody = bodyRoot.get_node("thorax")
	bodyParts["abdomen"].rigidBody = bodyRoot.get_node("abdomen")

	bodyParts["back"]["backUpperArm"].rigidBody = bodyRoot.get_node("backUpperArm")
	bodyParts["back"]["backForearm"].rigidBody = bodyRoot.get_node("backForearm")
	bodyParts["back"]["backHand"].rigidBody = bodyRoot.get_node("backHand")
	bodyParts["back"]["backThigh"].rigidBody = bodyRoot.get_node("backThigh")
	bodyParts["back"]["backCrus"].rigidBody = bodyRoot.get_node("backCrus")
	bodyParts["back"]["backFoot"].rigidBody = bodyRoot.get_node("backFoot")

	bodyParts["front"]["frontUpperArm"].rigidBody = bodyRoot.get_node("frontUpperArm")
	bodyParts["front"]["frontForearm"].rigidBody = bodyRoot.get_node("frontForearm")
	bodyParts["front"]["frontHand"].rigidBody = bodyRoot.get_node("frontHand")
	bodyParts["front"]["frontThigh"].rigidBody = bodyRoot.get_node("frontThigh")
	bodyParts["front"]["frontCrus"].rigidBody = bodyRoot.get_node("frontCrus")
	bodyParts["front"]["frontFoot"].rigidBody = bodyRoot.get_node("frontFoot")

func linkChildren() -> void:
	for partName in childNames:
		getPart(partName).children = childNames[partName]


func loadFromSave(id: String) -> void:
	petId = id
	pet = gbData.data["saw"][petId]
	# empty fallback so old saves without body stuff not crashes
	var condition = pet.get("bodyCondition", {})

	for partName in getPartNames():
		var saved = findSaved(condition, partName)
		var part = getPart(partName)
		# healthy fallback so last pet injuries not leak onto this one
		var fresh = BodyPart.new()
		# forcing int since json hand numbers back as floats
		part.skinHealth = int(saved.get("skinHealth", fresh.skinHealth))
		part.muscleHealth = int(saved.get("muscleHealth", fresh.muscleHealth))
		part.bleedingAmount = float(saved.get("bleedingAmount", fresh.bleedingAmount))
		part.isBroken = saved.get("isBroken", fresh.isBroken)
		part.isAmputated = saved.get("isAmputated", fresh.isAmputated)

	#chop off if this is already amputated
	# second pass so a child not gets reset after parent already took it
	for partName in getPartNames():
		var part = getPart(partName)
		if part.isAmputated:
			part.isAmputated = false
			amputateBodyPart(part)


# digging downward so both nested saves and old flat saves still loads
func findSaved(condition: Dictionary, partName: String) -> Dictionary:
	if condition.has(partName):
		return condition[partName]
	for value in condition.values():
		if value is Dictionary:
			var found = findSaved(value, partName)
			if not found.is_empty():
				return found
	return {}


func syncNode() -> void:
	if petId == "":
		return

	var condition = {}
	# only tops of each chain here because children get packed inside them
	for partName in ["head", "thorax", "abdomen", "backUpperArm", "frontUpperArm", "backThigh", "frontThigh"]:
		condition[partName] = packPart(partName)

	pet["bodyCondition"] = condition
	gbData.data["saw"][petId]["bodyCondition"] = condition


func packPart(partName: String) -> Dictionary:
	var part = getPart(partName)
	# rigid body back out because live node mean nothing after game close
	var packed = {
		"skinHealth": part.skinHealth,
		"muscleHealth": part.muscleHealth,
		"bleedingAmount": part.bleedingAmount,
		"isBroken": part.isBroken,
		"isAmputated": part.isAmputated,
	}
	for childName in part.children:
		packed[childName] = packPart(childName)
	return packed


func amputateBodyPart(body: BodyPart) -> void:
	#disable decapitation as loading a save file with a decapitated expie just crashes the game instantly
	# comparing the object itself since body part has no name to ask
	if body == getPart("head"):
		return

	#is this already amputated
	if body.isAmputated:
		return
	
	#no? amputate them
	body.isAmputated = true

	if is_instance_valid(body.rigidBody):
		body.rigidBody.queue_free()
	body.rigidBody = null

	#kill the attached limbs aswell
	for childName in body.children:
		amputateBodyPart(getPart(childName))

#helpas
func getPartFromNode(node: Node) -> BodyPart:
	if node == null:
		return null
	
	var partName: String = node.name
	if partName in getPartNames():
		return getPart(partName)
		
	return null

func getPart(partName: String) -> BodyPart:

	#seperate back and front 
	if partName.begins_with("back"):
		return bodyParts["back"][partName]
	elif partName.begins_with("front"):
		return bodyParts["front"][partName]
	return bodyParts[partName]

func getPartNames() -> Array:
	var partNames = ["head", "thorax", "abdomen"]
	for side in ["back", "front"]:
		for partName in bodyParts[side].keys():
			partNames.append(partName)
	return partNames

#checker
#if we want to disable walking. or something
#probably cap out mood at -60 if all limbs are removed or something
func isPartExist(part:BodyPart) -> bool:
	return part.isAmputated



func isPartFunctional(part:BodyPart) -> bool:
	return part.skinHealth >=10 and part.muscleHealth >=10 and isPartExist(part)


##too be continued
func handleBleeding():
	pass