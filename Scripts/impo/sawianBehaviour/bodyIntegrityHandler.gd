extends Node

var petId
var pet


@export var bodyRoot: RigidBody2D
#for body part
class BodyPart:
	var rigidBody: RigidBody2D = null
	var skinHealth: int = 100
	var muscleHealth: int = 100
	var isBroken: bool = false
	var isAmputated: bool = false

var bodyParts: Dictionary = {
	"head": BodyPart.new(),
	"thorax": BodyPart.new(),
	"abdomen": BodyPart.new(),
	"left": {
		"backUpperArm": BodyPart.new(),
		"backForearm": BodyPart.new(),
		"backHand": BodyPart.new(),
		"backThigh": BodyPart.new(),
		"backCrus": BodyPart.new(),
		"backFoot": BodyPart.new(),
	},
	"right": {
		"frontUpperArm": BodyPart.new(),
		"frontForearm": BodyPart.new(),
		"frontHand": BodyPart.new(),
		"frontThigh": BodyPart.new(),
		"frontCrus": BodyPart.new(),
		"frontFoot": BodyPart.new(),
	}
}


func _ready() -> void:
	appendBodies()


## this is gonna be hell to update everytime (hopefully i don t need to)
func appendBodies() -> void:
	bodyParts["head"].rigidBody = bodyRoot.get_node("head")
	bodyParts["thorax"].rigidBody = bodyRoot.get_node("thorax")
	bodyParts["abdomen"].rigidBody = bodyRoot.get_node("abdomen")

	bodyParts["left"]["backUpperArm"].rigidBody = bodyRoot.get_node("backUpperArm")
	bodyParts["left"]["backForearm"].rigidBody = bodyRoot.get_node("backForearm")
	bodyParts["left"]["backHand"].rigidBody = bodyRoot.get_node("backHand")
	bodyParts["left"]["backThigh"].rigidBody = bodyRoot.get_node("backThigh")
	bodyParts["left"]["backCrus"].rigidBody = bodyRoot.get_node("backCrus")
	bodyParts["left"]["backFoot"].rigidBody = bodyRoot.get_node("backFoot")

	bodyParts["right"]["frontUpperArm"].rigidBody = bodyRoot.get_node("frontUpperArm")
	bodyParts["right"]["frontForearm"].rigidBody = bodyRoot.get_node("frontForearm")
	bodyParts["right"]["frontHand"].rigidBody = bodyRoot.get_node("frontHand")
	bodyParts["right"]["frontThigh"].rigidBody = bodyRoot.get_node("frontThigh")
	bodyParts["right"]["frontCrus"].rigidBody = bodyRoot.get_node("frontCrus")
	bodyParts["right"]["frontFoot"].rigidBody = bodyRoot.get_node("frontFoot")







func loadFromSave(id: String) -> void:
	petId = id
	pet = gbData.data["saw"][petId]
	# empty fallback so old saves without body stuff not crashes
	var condition = pet.get("bodyCondition", {})

	for partName in getPartNames():
		var saved = condition.get(partName, {})
		var part = getPart(partName)
		# healthy fallback so last pet injuries not leak onto this one
		var fresh = BodyPart.new()
		# forcing int since json hand numbers back as floats
		part.skinHealth = int(saved.get("skinHealth", fresh.skinHealth))
		part.muscleHealth = int(saved.get("muscleHealth", fresh.muscleHealth))
		part.isBroken = saved.get("isBroken", fresh.isBroken)
		part.isAmputated = saved.get("isAmputated", fresh.isAmputated)


		#chop off if this is already amputated
		if part.isAmputated:
			part.rigidBody.queue_free()


func syncNode() -> void:
	if petId == "":
		return

	var condition = {}
	for partName in getPartNames():
		var part = getPart(partName)
		# rigid body left out because live node mean nothing after game close
		condition[partName] = {
			"skinHealth": part.skinHealth,
			"muscleHealth": part.muscleHealth,
			"isBroken": part.isBroken,
			"isAmputated": part.isAmputated,
		}

	pet["bodyCondition"] = condition
	gbData.data["saw"][petId]["bodyCondition"] = condition


#helpas
func getPartFromNode(node: Node) -> BodyPart:
	if node == null:
		return null
	
	var partName: String = node.name
	if partName in getPartNames():
		return getPart(partName)
		
	return null

func getPart(partName: String) -> BodyPart:
	if partName.begins_with("back"):
		return bodyParts["left"][partName]
	elif partName.begins_with("front"):
		return bodyParts["right"][partName]
	return bodyParts[partName]

func getPartNames() -> Array:
	var partNames = ["head", "thorax", "abdomen"]
	for side in ["left", "right"]:
		for partName in bodyParts[side].keys():
			partNames.append(partName)
	return partNames
