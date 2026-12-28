extends Node
#mood system but WAY BETTER
# the original was written in like may if i remember correctly. lets see how much better i am.

@onready
var minmood = gbData.settings.get("minMood", -100)
@onready
var maxmood = gbData.settings.get("maxMood", 100)




### Other Node Access. This will be pasted among every behavior node

#we waiting for ready because the parent do not have these set up any sooner
@onready
var sleepHandler = get_parent().sleepHandler # look for "tiredness"
@onready
var hunger = get_parent().hungerHandler # look for "hungry"
#theoretical limb handler here
#theoretical trust handler here.




var mood: float
var petId: String = ""
var pet
"""
notes:
    negative feedback loop
        day to day stuff, 
    positive feedback loop
        fast shit

    calc is short for calculator
"""


#these are for positive feedback loop events
class Factor:
	var amount: float # how much it is trying to offset by
	var strength: float # how strong it actually is compared to other factors
	var duration: float # how long its influence lasts
	var startDuration: float
	#constructor
	func _init(amt: float, strg: float, dur: float) -> void:
		amount = amt
		strength = strg
		duration = dur
		startDuration = dur


var factors: Array[Factor] = [] # store them



# this should aways be in -1 to 1. this should also be calculated from other stats. (hunger, tiredness).
var naturalCorrection: float

# calculated from factors
var positiveFactors: float




### probably have some variation of these in every behavior node
func loadFromSave(id: String) -> void:
	#ripped
	petId = id
	pet = gbData.data["saw"][petId]
	mood = pet.get("mood", mood)


func syncMood() -> void:
	#ripped
	#make sure things are updated   
	minmood = gbData.settings.get("minMood", -100)
	maxmood = gbData.settings.get("maxMood", 100)

	pet["mood"] = mood
	gbData.data["saw"][petId]["mood"] = mood

	gbData.savetodisk("user://SAVE.json", gbData.data)

###

# the calcs (calculator)


func calcMoodTotal(mult:float) -> float:
	if !isAlive():
		return 0.0

	mood = mood + (naturalCorrection * 0.05 * get_process_delta_time())
	mood = clampf(mood, minmood, maxmood)
	var newTotal: float = mood + calcPositiveFeedBackLoop()
	newTotal = snappedf(newTotal, 0.1)
	return clampf(newTotal, minmood, maxmood) * mult

#calculate naturalCorrection
func calcNaturalCorrection() -> void:

	#done in desmos
	if !isAlive():
		return

	var normalizationFactor = 1
	var outsideVariableCalc = (2 *
	(0.35 * (1 - getTiredness() / 100.0) +0.65 * 
	#hunger
	((getHunger() + 35) / 135.0)) 
	
	- 1)
	# f(x)=2(0.35(1-t/100)+0.65((h+35)/135))-1


	outsideVariableCalc = clamp(outsideVariableCalc, -normalizationFactor, normalizationFactor)
	

	#so it doesnt return a stupidly specific value
	outsideVariableCalc = snapped(outsideVariableCalc, 0.1)
	naturalCorrection = outsideVariableCalc

func calcPositiveFeedBackLoop() -> float:
	#get all factors and then calculate
	#age them first so the dead ones dont get a vote
	if !isAlive():
		return 0.0
	var activeFactors: Array[Factor] = factorDecay(factors)
	factors = activeFactors

	var weightedTotal: float = 0.0
	var strengthTotal: float = 0.0

	for i in activeFactors:
		#calc
		var fade: float = i.duration / maxf(i.startDuration, 0.001)
		var fadedAmount: float = i.amount * fade
		var fadedStrength: float = maxf(i.strength, 0.0) * fade
		#i was toying around with this and it felt ehhh so decrease influence as duration gets lower over the previous way it work

		weightedTotal = weightedTotal + (fadedAmount * fadedStrength)
		strengthTotal = strengthTotal + fadedStrength


	var pos: float = 0.0


	if strengthTotal > 0.0:
		#divide so ten tiny factors cant stack up into something huge
		pos = weightedTotal / strengthTotal

	positiveFactors = pos
	return pos

###

### helpers

func createFactor(amt: float, strg: float, dur: float) -> void:
	#create a new factor object and store it in factos
	var influence: Factor = Factor.new(amt, strg, dur)
	factors.append(influence)


func factorDecay(factorArray: Array[Factor]) -> Array[Factor]:
	#apply a tick via to every factor and then return that one
	#activeFactors = factorDecay(factors)?
	var updatedFactors: Array[Factor] = []

	for i in factorArray:
		#remove any with invalid duration
		i.duration = i.duration - get_process_delta_time()
		if i.duration >= 0.0:
			# add everything else so it gets returned properly
			updatedFactors.append(i)

	return updatedFactors


func getTiredness() -> float:
	#assuming the node heirarchy stays the same through this recode.
	#if this is higher it will negatively impact mood
	#maximum, 100
	return sleepHandler.tiredness


func getHunger() -> float:
	#assuming the node heirarchy stays the same through this recode.
	#if this is lower it will negatively impact mood
	# minimum, -35, maximum 100
	return hunger.hungry

func isAlive() -> bool:
	return self.get_parent().isAlive
