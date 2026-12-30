class_name EasedAnimationPlayer

#FUCK YOU
extends AnimationPlayer #

#nvm

func play_eased(anim, customBlend = -1.0, customSpeed = 1.0, fromEnd = false):
	var fromAnim = current_animation
	var trans = 4
	var easeType = 2

	#from DOCS


	"""

	enum TransitionType: 

		TransitionType TRANS_LINEAR = 0

		The animation is interpolated linearly.

		TransitionType TRANS_SINE = 1

		The animation is interpolated using a sine function.

		TransitionType TRANS_QUINT = 2

		The animation is interpolated with a quintic (to the power of 5) function.

		TransitionType TRANS_QUART = 3

		The animation is interpolated with a quartic (to the power of 4) function.

		TransitionType TRANS_QUAD = 4

		The animation is interpolated with a quadratic (to the power of 2) function.

		TransitionType TRANS_EXPO = 5

		The animation is interpolated with an exponential (to the power of x) function.

		TransitionType TRANS_ELASTIC = 6

		The animation is interpolated with elasticity, wiggling around the edges.

		TransitionType TRANS_CUBIC = 7

		The animation is interpolated with a cubic (to the power of 3) function.

		TransitionType TRANS_CIRC = 8

		The animation is interpolated with a function using square roots.

		TransitionType TRANS_BOUNCE = 9

		The animation is interpolated by bouncing at the end.

		TransitionType TRANS_BACK = 10

		The animation is interpolated backing out at ends.

		TransitionType TRANS_SPRING = 11

		The animation is interpolated like a spring towards the end.


		https://docs.godotengine.org/en/stable/classes/class_tween.html#enum-tween-easetype
		enum EaseType: 

		EaseType EASE_IN = 0

		The interpolation starts slowly and speeds up towards the end.

		EaseType EASE_OUT = 1

		The interpolation starts quickly and slows down towards the end.

		EaseType EASE_IN_OUT = 2

		A combination of EASE_IN and EASE_OUT. The interpolation is slowest at both ends.

		EaseType EASE_OUT_IN = 3

		A combination of EASE_IN and EASE_OUT. The interpolation is fastest at both ends.


	"""
	var calm = ["idleagain", "sit1", "sit2", "laydown1", "laydown2"]
	if fromAnim in calm and anim in calm:
		trans = 10
		easeType = 2
	var blend = customBlend
	if blend < 0.0:
		blend = get_blend_time(fromAnim, anim)
	if blend <= 0.0:
		blend = playback_default_blend_time
	playback_auto_capture = true
	playback_auto_capture_duration = blend
	playback_auto_capture_transition_type = trans
	playback_auto_capture_ease_type = easeType
	play(anim, blend, customSpeed, fromEnd)

#fix laer
func getEasing(fromAnim, toAnim):
	var trans = 4
	var easeType = 2
	var calm = ["idleagain", "sit1", "sit2", "laydown1", "laydown2"]
	if fromAnim in calm and toAnim in calm:
		trans = 10
		easeType = 2
	return {"transition": trans, "easeType": easeType, "duration": - 1.0}
