extends Node
#so insignificant that after i write this it more than likely wont ever need to be tweaked again.
#it only has its own script so loading trauma from the file is easier and doesnt make the behavior node ugly 
#o/u 60 lines
#got my money on the under
var traumaTotal: float
var petId: String = ""
var pet

var tDecayTime = 50 # 50 seconds = - 1 trauma line
### probably have some variation of these in every behavior node
func loadFromSave(id: String) -> void:
	petId = id
	pet = gbData.data["saw"][petId]
	traumaTotal = pet.get("trauma", traumaTotal)

func syncNode() -> void:
	pet["trauma"] = traumaTotal

	gbData.data["saw"][petId]["trauma"] = traumaTotal
	gbData.savetodisk("user://SAVE.json", gbData.data)

func calcTraumaTotal(delta: float, mult: float) -> void:
	if !isAlive():
		return

	var t: float = tDecayTime
	if traumaTotal >= 90.0:
		t = tDecayTime * 2.5 # really traumatized expies are harder to console
	traumaTotal = maxf(traumaTotal - (delta * mult / t), 0.0)


func isAlive() -> bool:
	return self.get_parent().isAlive

#haha