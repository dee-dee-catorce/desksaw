extends Node

var tired: float = 0.0
var maxTired := 100
var mintired := 0.0
#@onready var trust: float = gbData.data.save.trust
var petId: String = ""
var pet


func loadFromSave(id: String) -> void:
	petId = id
	pet = gbData.data["saw"][petId]
	tired = pet.get("tired", tired)


func syncNode() -> void:
	pet["tired"] = tired
	gbData.data["saw"][petId]["tired"] = tired


func calcSleep(delta: float, mult: float) -> float:
	var change = (delta / 100.0) * mult

	if get_parent().isSleep:
		change = - change * 3.0
	tired = clampf(tired + change, mintired, maxTired)
	return tired

func fullCalcSleep(delta: float, mult: float) -> float:
	# missing setting now mean normal game instead of lobotomy
	if gbData.settings.get("sleepEnabled", false):
		return mintired
	return calcSleep(delta, mult)
