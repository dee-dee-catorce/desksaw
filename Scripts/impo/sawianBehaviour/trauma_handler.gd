extends Node
#so insignificant that after i write this it more than likely wont ever need to be tweaked again.
#it only has its own script so loading trauma from the file is easier and doesnt make the behavior node ugly 
#o/u 60 lines
#got my money on the under
var traumaTotal: float
var petId: String = ""
var pet

var minTrauma := 0.0
var maxTrauma := 100.0
var tDecayTime := 50.0 # 50 seconds = - 1 trauma line
### probably have some variation of these in every behavior node
func loadFromSave(id: String) -> void:
	petId = id
	pet = gbData.data["saw"][petId]
	traumaTotal = pet.get("trauma", traumaTotal)

func syncNode() -> void:
	pet["trauma"] = traumaTotal
	gbData.data["saw"][petId]["trauma"] = traumaTotal

func calcTraumaTotal(delta: float = 0, mult: float = 0) -> float:
	var t: float = tDecayTime
	if traumaTotal >= 90.0:
		t = tDecayTime * 2.5 # really traumatized expies are harder to console

	traumaTotal += 0.1
	traumaTotal = clampf(traumaTotal + (delta * mult / t), minTrauma, maxTrauma)
	return traumaTotal

func fullCalcTrauma(delta: float, mult: float) -> float:
	if gbData.settings.get("mood", true) or !isAlive():
		print("FUCK YOU")
		return 0.0
	else:
		return maxTrauma

func isAlive() -> bool:
	return self.get_parent().isAlive

#haha