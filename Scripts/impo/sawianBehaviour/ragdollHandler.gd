#ripped from res://Scripts/impo/sawianBehaviour/LEGACY/legacyRagdolAndMovementhandler.gd


extends Node

@export var pinNode: Node2D

#pinjoins


var jointsArr: Array = []
var jointMirror = false

#tje actual limbs
var limbsFlipped = false
var limbs: Array = []
var getUpThreshhold: float = 7.5

@export var behavior: Node
@export var moveSys: Node
@export var skeleton: Skeleton2D
@export var rigid: RigidBody2D
@export var rigidtorso: RigidBody2D
@export var animplay: AnimationPlayer
@export var skelparent: Node2D
@export var normal: CollisionShape2D


func _ready() -> void:
	storePindata()
	limbsStore() # i hate myself

#the big guy
func ragdoll(val: bool):
	#true = not ragdolled
	#false = ragdolled
	if val == moveSys.notragdolled:
		return

	var torso_position: Vector2 = rigidtorso.global_position

	if val:
		#was lying mirrored 
		if limbsToVisual():
			skelparent.scale.x = -1.0
			moveSys.flip = true

	var blending: bool = val and moveSys.smoothGetup and moveSys.getupBlend != null
	var from_pose := {}
	if blending:
		for limb in rigid.find_children("*", "RigidBody2D", true, false):
			from_pose[limb] = (limb as Node2D).global_transform
	if not val and moveSys.getupBlend != null:
		moveSys.getupBlend.cancel()

	var mirrored: bool = skelparent.scale.x < 0.0

	var preFlip := {}
	if not val and mirrored:
		for child in rigid.find_children("*", "RigidBody2D", true, false):
			preFlip[child] = (child as Node2D).global_transform

	moveSys.notragdolled = val

	if not val:
		skelparent.scale.x = 1.0

	var descendants = skeleton.find_children("*", "", true, false)
	var moredesc = rigid.find_children("*", "", true, false)

	var blend_remotes: Array = []
	for child in descendants:
		if child is RemoteTransform2D:
			var rtt: RemoteTransform2D = child
			var blend_limb: bool = blending and rtt.get_parent() is Bone2D and rtt.get_node_or_null(rtt.remote_path) is RigidBody2D
			if blend_limb:
				blend_remotes.append(rtt)

			#teh big guy 2. if you disable these thus scriopt becomes pointless
			rtt.update_position = val and not blend_limb
			rtt.update_rotation = val and not blend_limb
			rtt.update_scale = val and not blend_limb

	for child in moredesc:
		if child is RigidBody2D:
			child.freeze = val
			if !val:
				child.linear_velocity = rigid.linear_velocity
				child.angular_velocity = rigid.angular_velocity

	if !val:
		if mirrored:
			for b in preFlip:
				metaFlip(b, preFlip[b])
				b.force_update_transform()
			limbsFlipped = true
		if mirrored != jointMirror:
			_setJointsMirrored(mirrored)
		if moveSys.liveBody != null:
			moveSys.liveBody.onRagdoll()
		moveSys.sigragdoll.emit()
	else:
		if blending:
			moveSys.initswithc(moveSys.states.idle)
			moveSys.switch_hitbox(1)
			rigid.global_position = _getupPosition(torso_position)
			animplay.play_eased("idleagain")
			animplay.advance(0.0)
			moveSys.getupBlend.begin(from_pose, blend_remotes)
		else:
			rigid.global_position.x = rigidtorso.global_position.x
			rigid.global_position.y = rigidtorso.global_position.y

"""
Credit to Alex Furkay!I had trouble with getting this to work by myself so i looked around to see how you handled this in your fork of desksaw


<Native> class Transform2D

A 2×3 matrix representing a 2D transformation. The Transform2D built-in Variant type is a 2×3 matrix representing a transformation in 2D space.
 It contains three Vector2 values: x, y, and origin. Together, they can represent translation, rotation, scale, and skew.
  The x and y axes form a 2×2 matrix, known as the transform's basis. The length of each axis (Vector2.length) influences the transform's scale, 
  while the direction of all axes influence the rotation. Usually, both axes are perpendicular to one another. However, when you rotate one axis individually,
   the transform becomes skewed. Applying a skewed transform to a 2D sprite will make the sprite appear distorted. For a general introduction,
    see the Matrices and transforms tutorial. Note: Unlike Transform3D, there is no 2D equivalent to the Basis type. All mentions of "basis" refer 
	to the x and y components of Transform2D. Note: In a boolean context, a Transform2D will evaluate to false if it's equal to IDENTITY. Otherwise, a Transform2D will always evaluate to true.

"""

#here we store it

#the limbs
func limbsStore() -> void:
	limbs.clear()
	for n in rigid.find_children("*", "RigidBody2D", true, false):
		limbs.append(n)


#tje pins
func storePindata() -> void:
	jointsArr.clear()
	if pinNode == null:
		return

		#loop through every 
	for j in pinNode.find_children("*", "PinJoint2D", true, false):
		var noda := j.get_node_or_null(j.node_a) as Node2D
		var nodeB := j.get_node_or_null(j.node_b) as Node2D

		#because it would never stop bitching if i decapitated  an expie "OOOOO OH NO ITS HEAD IS GONE CRASH TTHE FUCKING PROGRAM!!! ahhhAHHHHHHHHHHH"
		if noda == null or nodeB == null:
			continue
		jointsArr.append({

			#data for easy reading
			"joint": j, "a": noda, "b": nodeB,
			"localA": noda.global_transform.affine_inverse() * (j as Node2D).global_position,
			"localB": nodeB.global_transform.affine_inverse() * (j as Node2D).global_position,
			"lo": float(j.angular_limit_lower),
			"hi": float(j.angular_limit_upper),
		})


func jointFlipThing(node: Node2D) -> Transform2D:
	return node.global_transform * Transform2D.FLIP_Y if limbsFlipped else node.global_transform


#flip the node givn n arg
func flipNode(node: Node2D) -> void:
	node.position.y = - node.position.y
	node.rotation = - node.rotation
	if node is Sprite2D:
		node.scale.y = - node.scale.y
	if node is Polygon2D:
		node.scale.y = - node.scale.y


func metaFlip(b: Node2D, src: Transform2D) -> void:
	b.global_transform = src * Transform2D.FLIP_Y
	for c in b.get_children():
		if c is Node2D:
			flipNode(c)


func limbsToVisual():
	if not limbsFlipped:
		return false
	for b in limbs:
		if not GlobalVariable.isInstanceValidMid(b): # more sever stuff that will serve ZEROOOOOOOO purpose until i implement hurting the guys
			continue
		metaFlip(b, b.global_transform)
	limbsFlipped = false
	return true


func _setJointsMirrored(isMirror: bool) -> void:
	for e in jointsArr:
		var j = e.joint
		if not GlobalVariable.isInstanceValidMid(j) or not GlobalVariable.isInstanceValidMid(e.a):
			continue

		#joint go where a is
		var visA: Transform2D = jointFlipThing(e.a)
		j.global_position = visA * (e.localA as Vector2)

		#ngl i was overdoing it before it was this easy
		if isMirror:
			j.angular_limit_lower = - float(e.hi)
			j.angular_limit_upper = - float(e.lo)
		else:
			j.angular_limit_lower = float(e.lo)
			j.angular_limit_upper = float(e.hi)

		var na: NodePath = j.node_a
		j.node_a = NodePath("")
		j.node_a = na # rebuild joint

	jointMirror = isMirror

## Place the standing capsule on the surface below the resting torso.
## Keep all pose changes in SmoothGetup; this only chooses the controller position.
func _getupPosition(torso_position: Vector2) -> Vector2:
	if normal == null or not (normal.shape is CapsuleShape2D):
		return torso_position
	var shape := normal.shape as CapsuleShape2D
	var height := shape.height * absf(normal.global_scale.y)
	var bottom_offset := normal.global_position.y - rigid.global_position.y + height * 0.5
	var excluded: Array[RID] = [rigid.get_rid()]
	for part in rigid.find_children("*", "CollisionObject2D", true, false):
		excluded.append(part.get_rid())
	var query := PhysicsRayQueryParameters2D.create(torso_position - Vector2(0.0, 2.0),
		torso_position + Vector2(0.0, height * 2.0), 1, excluded)
	var hit := rigid.get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return torso_position
	return Vector2(torso_position.x, float(hit["position"].y) - bottom_offset - 1.0)


	###rewritten functions from old behavior.gd
"""
### bullshit
var isTired: bool= false
var isBeingDragged: bool = false
var isRagdollInProgress: bool = false


var wander: bool = true
var attention: Node2D = null

###  stuff to be loaded by the save file.
var isRagdolled: bool = false
var isBored: bool = false
var isSleep: bool = false
#big one


	if mood >= 75: return moodleThing.Gleeful
	if mood >= 50: return moodleThing.Happy
	if mood >= 30: return moodleThing.Excited
	if mood >= 10: return moodleThing.Satisfied
	if mood <= -75: return moodleThing.Miserable
	if mood <= -50: return moodleThing.Depressed
	if mood <= -30: return moodleThing.Gloomy
	if mood <= -10: return moodleThing.FeelingDown

(amt: float, strg: float, dur: float)
"""

func _handleRagdoll() -> void:
		#avoid calling it twice
		if behavior.isRagdollInProgress:
			return

		behavior.isRagdollInProgress = true
		behavior.isRagdolled = true
		#trigger the ragdoll
		ragdoll(false)


		#if being dragged, add a factor based on the mood conditions
		var isBeingDraggedAndNotConfortable: bool = false

		if behavior.isBeingDragged:
			#we meet the requirements for this and the Sawian is indifferent
			if behavior.getTrust() >= 50 and behavior.getTrauma() <= 50:
				# indifferent
				pass

			#the flag check is so one drag only upset them one time
			elif behavior.getTrust() >= 25 and behavior.getTrauma() >= 50 and not isBeingDraggedAndNotConfortable:
				isBeingDraggedAndNotConfortable = true # for mood stuff regarding dragging

				#decrease mood by 5, with 2 strength, 60 seconds
				behavior.moodSys.createFactor(-5, 2, 60)

		else:
			# letting go reset it or the next drag would get ignored forever
			isBeingDraggedAndNotConfortable = false


		#the main body doesnt have collision and cant move
		toggleMainCollision(false)


		#the loop. it remains true while the body is moving and checks every x seconds
		while is_inside_tree():
			if behavior.isBeingDragged:
				behavior.dialogueSys.pool = behavior.dialogueSys.data.dragslowTrust

				#we dont meet the preconditions
				if isBeingDraggedAndNotConfortable:
					#bitch
					AudioManager.play_random(AudioManager.expie_whine)
					behavior.dialogueSys.pool = behavior.dialogueSys.data.dragslowNoTrust

				#finally send
				behavior.dialogueSys.send(10, false)


			await get_tree().create_timer(getUpThreshhold).timeout

			if not is_inside_tree():
				return

			#in theory we exit this loop if at the end of the check it is still
			if moveSys.rigidtorso.linear_velocity.length() > 10.0:
					continue
			if !behavior.isAbleToWalk():
				break


		if not is_inside_tree():
			return

		#enable collisions
		toggleMainCollision(true)


		if not moveSys.smoothGetup:
			moveSys.rigid.global_position = moveSys.rigidtorso.global_position

		moveSys.rigid.linear_velocity = Vector2.ZERO

		#reenable ragdoll
		behavior.isRagdolled = false
		behavior.isRagdollInProgress = false
		ragdoll(true)


		#final check
		if isBeingDraggedAndNotConfortable:
			AudioManager.play_random(AudioManager.expie_whine)
			behavior.dialogueSys.pool = behavior.dialogueSys.data.dragslowNoTrust


#halper
func toggleMainCollision(b: bool) -> void:
	rigid.collision_layer = 2 if b else 0
	rigid.collision_mask = 1 if b else 0
	rigid.freeze = !b


func permanantlyDisable():
	pass