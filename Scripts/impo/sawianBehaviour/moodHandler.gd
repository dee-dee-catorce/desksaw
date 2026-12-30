extends Node
#mood system but WAY BETTER
# the original was written in like may if i remember correctly. lets see how much better i am.

@onready
var minmood = gbData.settings.get("minMood", -100)
@onready
var maxmood = gbData.settings.get("maxMood", 100)

### Other Node Access. This will be pasted among every behavior node

@onready
var sleepHandler = $"../sleepManager" # look for "tiredness"
@onready
var hunger = $"../hungerHandler" # look for "hungry"
#theoretical limb handler here
#theoretical trust handler here.

var mood: float
var moodTotal: float
var petId: String = ""
var pet
"""
notes:
	negative feedback loop
		day to day stuff, 
	positive feedback loop
		fast shit

	calc is short for calculator

var statusQuo = {
	75: "Gleeful",
	50: "Happy",
	30: "Excited",
	10: "Satisfied",
	#uh oh
	-10: "Feeling down",
	-30: "Gloomy",
	-50: "Depressed",
	-75: "Miserable"
}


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
	#so anyone asking before the first tick dont get a fake zero
	moodTotal = mood


func syncNode() -> void:
	#ripped
	#make sure things are updated   
	minmood = gbData.settings.get("minMood", -100)
	maxmood = gbData.settings.get("maxMood", 100)

	pet["mood"] = mood
	gbData.data["saw"][petId]["mood"] = mood

###

# the calcs (calculator)

func fullCalcTrauma(delta: float, mult: float) -> float:
	if gbData.settings.get("lobotomize", true) or !isAlive():
		return 0.0
	else:
		return snappedf(calcMoodTotal(delta, mult), .1)

func calcMoodTotal(delta: float, mult: float) -> float:
	if !isAlive():
		return 0.0
	mood = mood + (naturalCorrection * 0.05 * mult * delta)
	mood = clampf(mood, minmood, maxmood)
	var eventPush: float = calcPositiveFeedBackLoop(delta) * mult
	var newTotal: float = snappedf(mood + eventPush, 0.1)
	moodTotal = clampf(newTotal, minmood, maxmood)
	return moodTotal


func getStatusQuo() -> moodleThing:
	if mood >= 75: return moodleThing.Gleeful
	if mood >= 50: return moodleThing.Happy
	if mood >= 30: return moodleThing.Excited
	if mood >= 10: return moodleThing.Satisfied
	if mood <= -75: return moodleThing.Miserable
	if mood <= -50: return moodleThing.Depressed
	if mood <= -30: return moodleThing.Gloomy
	if mood <= -10: return moodleThing.FeelingDown
	return moodleThing.Neutral

#calculate naturalCorrection
func calcNaturalCorrection() -> void:
	#done in desmos
	if !isAlive():
		return

	var normalizationFactor = 1
	var outsideVariableCalc = (2 *
	(0.35 * (1 - getTiredness() / 100.0) + 0.65 *
	#hunger
	((getHunger() + 35) / 145.0)) - 1)
	# f(x)=2(0.35(1-t/100)+0.65((h+35)/135))-1

	outsideVariableCalc = clamp(outsideVariableCalc, -normalizationFactor, normalizationFactor)

	#so it doesnt return a stupidly specific value
	outsideVariableCalc = snapped(outsideVariableCalc, 0.1)
	naturalCorrection = outsideVariableCalc

func calcPositiveFeedBackLoop(delta: float) -> float:
	#get all factors and then calculate
	#age them first so the dead ones dont get a vote
	if !isAlive():
		return 0.0
	var activeFactors: Array[Factor] = factorDecay(factors, delta)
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

### very influential mood stuff. (amputation, injuries, drugs idfk you name it)

func clearAllPosFactor():
	#nullify all positive factos
	factors.assign(factors.filter(func(i): return i.amount < 0.0))

func clearAllNegativeFactor():
	#nullify all negative factos
	factors.assign(factors.filter(func(i): return i.amount > 0.0))


### helpers

func createFactor(amt: float, strg: float, dur: float) -> void:
	#create a new factor object and store it in factos
	var influence: Factor = Factor.new(amt, strg, dur)
	factors.append(influence)


func factorDecay(factorArray: Array[Factor], delta: float) -> Array[Factor]:
	#apply a tick via to every factor and then return that one
	#activeFactors = factorDecay(factors)?
	var updatedFactors: Array[Factor] = []

	for i in factorArray:
		#remove any with invalid duration
		i.duration = i.duration - delta
		if i.duration >= 0.0:
			# add everything else so it gets returned properly
			updatedFactors.append(i)

	return updatedFactors


func getTiredness() -> float:
	#assuming the node heirarchy stays the same through this recode.
	#if this is higher it will negatively impact mood
	#maximum, 100
	return sleepHandler.tired


func getTrauma() -> float:
	#assuming the node heirarchy stays the same through this recode.
	#if this is higher it will negatively impact mood
	#maximum, 100
	return $"../traumaHandler".traumaTotal

func getHunger() -> float:
	#assuming the node heirarchy stays the same through this recode.
	#if this is lower it will negatively impact mood
	# minimum, -35, maximum 100
	return hunger.hunger

func isAlive() -> bool:
	return self.get_parent().isAlive
