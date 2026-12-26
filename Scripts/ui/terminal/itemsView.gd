extends Panel

@export_category("Nodes - DO NOT CHANGE")
@export var itemContainer: Container
@export var buttonScene: PackedScene
@export var root: Panel
@export var wikiButton: Button
@export var wikiButtonClose: Button


var placemode: bool = false
var legacyPlacing: bool = false ## #### #OJjon3nw4gneojgno fiXXX

class ItemEntry:
	var name: String
	var icon: Texture
	var scene_path: String

class spawn:
	var size: float
	var rotationa: float
var itemList: Array[ItemEntry] = []

var _itemsPath = "res://scenes/objects/"

func _ready() -> void:
	root.resized.connect(_recalculate_columns)
	if wikiButton:
		wikiButton.pressed.connect(_on_wiki_button_press)
	if wikiButton and wikiButtonClose:
		wikiButtonClose.pressed.connect(_on_wiki_close_button_press)
	_recalculate_columns()
	_refresh()


func _process(delta: float) -> void:
	pass
func _refresh() -> void:
	_generate_item_list()
	_generate_buttons()

## Walk through our item path and generate a list with all the items to be spawned.
func _generate_item_list() -> void:
	itemList.clear()
	var dacc = DirAccess.open(_itemsPath)
	if dacc == null:
		push_error("provided item path '%s' is not accessible." % [_itemsPath])
		return

	# pass through the items path and add any entry to the items list
	for item in dacc.get_files():
		if !item.ends_with(".tscn"): # only focus scene files
			continue
		var entry = ItemEntry.new()
		entry.name = item.get_basename()
		entry.scene_path = _itemsPath.path_join(item)
		entry.icon = _get_scene_texture(entry.scene_path)
		itemList.append(entry)

## Get the main scene's item texture.
func _get_scene_texture(scene_path: String) -> Texture:
	# instance and walk through the scene until we find a Sprite2D, then
	# yank its texture for our own purposes
	var instance = load(scene_path).instantiate()
	for i in instance.get_children():
		if i is Sprite2D:
			return i.texture
	push_error("sprite2d node not found on scene '%s'" % [scene_path])
	return Texture.new()

## Clear and regenerate interactable buttons for all available items.
## '_generate_item_list' should have been called at this point.
func _generate_buttons() -> void:
	# remove all items if any exist
	for child in itemContainer.get_children():
		child.queue_free()
	# get all our known items and implement them
	for item_entry in itemList:
		var btn = buttonScene.instantiate()
		itemContainer.add_child(btn)
		btn.name = "%sItemWidget" % [item_entry.name]
		btn.owner = itemContainer
		btn.itemName = item_entry.name
		btn.itemIcon = item_entry.icon
		# mind you, this' like that because of the referenced scene's anatomy
		btn.find_child("Button").pressed.connect(_on_item_button_press.bind(item_entry))

## find physics objects that the mouse is hovering over
## return them in an array
#exlclude any expie body parts
#because im lame	

#	var images: Array[Sprite2D] = i.find_children("*", "Sprite2D", true, false)

func getObject() -> Array:
	var _allTheObjects: Array = get_tree().current_scene.find_children("*", "PhysicsBody2D", true, false)
	var finalTable: Array[PhysicsBody2D] = []
	for i in _allTheObjects:
		#make all images red
		#check the following
		# detector node
		# 2 has dragging property
		# 3 has a item metadata
		#but is it a border object?
		if not GlobalVariable.exclude.has(i.name):
		#exclude expies automatically
			if !GlobalVariable.isThisAnExpie(i):
				if i.get_node("Detector"):
						#this is 100% an object
						if (i is PhysicsBody2D):
								#but is the mouse hovering over it?
								#because im stupid and had 2 different methods of diffrentiating static and rigid bodies
								#drag system and i hate myself, we have to check if they are being hovered over in their
								#respective ways
								if i is RigidBody2D:
									if i.get_node("draggable")._hovering:
										#at last, add it to finalTable 
										finalTable.append(i)
								elif i is StaticBody2D:
									print(i)
									if i.dragging:
										finalTable.append(i)





	return finalTable


func _on_item_button_press(item: ItemEntry) -> void:
	if placemode:
		return
	
	var scene = load(item.scene_path)
	var instructionsScene = load("res://scenes/ui/placeInstructions.tscn")

	var instance = scene.instantiate()
	var instruct = instructionsScene.instantiate()

	##i havent touched this SHIT in MONTHS but i still got an idea lets do this.
	
	"""
		pregame planning

		get image from selected button

		make it green asf
		image.r and b = 0 and a =0.5

		clone the image put it into the UI and lock it to the users mouse

		using the item entry thing

		wait until user CLICKS using LMB

		but ALSO

		shift plus moveing mouse = resize

		q and e rotate left and right


	"""

	var image = Sprite2D.new()
	#var inputCatch = ColorRect.new()
	var pos: Vector2
	var rotate: float
	var sizeMult: float = 1.0
	var baseScale: Vector2 = Vector2.ONE
	
	var shiftWasHeld = false
	var anchorPos: Vector2
	var startMult: float = 1.0

	var currentScene = get_tree().current_scene

	var detector = instance.get_node("Detector")


	var discarded = false

	#im sick of typing this out everytime

	GlobalVariable.addChildToUI(image)
	GlobalVariable.addChildToUI(instruct)
	#currentScene.get_node("UIElements").add_child(inputCatch)

	image.texture = item.icon
	image.owner = currentScene

	placemode = true

	for i in instance.get_children():
		if i is Sprite2D:
			baseScale = i.scale
			break

	GlobalVariable.getUIElement("ConsoleWindowPanel").visible = false
	image.scale = baseScale
	#inputCatch.size = Vector2(20, 20)

	#green mode
	image.modulate.r = 0
	image.modulate.b = 0
	image.modulate.a = 0.5

	while placemode:
		TransparentWindow.setBypass(true)
		# Inputs
		var delete = Input.is_action_pressed("tab")
		var shiftHeld = Input.is_action_pressed("shift")
		var rotateInput = Input.get_axis("q", "e")
		var mousePos = currentScene.get_global_mouse_position()
		_setHover(placemode)
		image.rotation += rotateInput / 15

		#indickationgs for deletion
		GlobalVariable.deleting = delete
		instruct.get_node("Instructions").visible = !delete
		image.visible = !delete
		instruct.get_node("DeleteMode").visible = delete
		#check if deleting
		if !delete:
			###we are not deleting 
			if Input.is_action_just_pressed("rightclick"):
				TransparentWindow.setBypass(false)
				placemode = false
				discarded = true
			#i figured it was safer to just do this instead of having to whiles at inside of eachother
			if shiftHeld:
				if not shiftWasHeld:
					anchorPos = mousePos
					startMult = sizeMult
				else:
					var moved = currentScene.get_global_mouse_position().x - anchorPos.x
					sizeMult = clamp(startMult + moved / 100.0, 0.1, 10.0)
					image.scale = baseScale * sizeMult
			else:
				if Input.is_action_just_released("shift"):
					Input.warp_mouse(anchorPos)
				image.global_position = mousePos
			#	inputCatch.global_position = currentScene.get_global_mouse_position()

			shiftWasHeld = shiftHeld
			instruct.global_position = mousePos
			await get_tree().process_frame

			#nvm it was just linux LMAO
			if Input.is_action_just_pressed("click"):
				spawnCopy(scene, item, image.global_position, image.rotation, sizeMult)
		else:
			var itemsHover: Array[PhysicsBody2D] = getObject()
			
			#literally just delete anything thats in here ^^
			if Input.is_action_pressed("click"):
				for i in itemsHover:
					i.queue_free()
			
			instruct.global_position = mousePos

			
			await get_tree().process_frame
			#its time to BREAK stuff (deleteing items)
			pass

	TransparentWindow.setBypass(false)
	TransparentWindow.SetClickThrough(true)
	image.queue_free()
	instruct.get_node("WindowController")._on_close_pressed()
	_setHover(placemode)

	if GlobalVariable.getUIElement("ConsoleWindowPanel").visible == false:
		GlobalVariable.getUIElement("ConsoleWindowPanel").visible = true

	
	#GlobalVariable.clickZoneSum = 0
	#inputCatch.queue_free()

func spawnCopy(scene: PackedScene, item: ItemEntry, pos: Vector2, rot: float, sizeMult: float) -> void:
	var currentScene = get_tree().current_scene
	var instance = scene.instantiate()
	var detector = instance.find_child("Detector")

	currentScene.add_child(instance)
	instance.global_position = pos
	instance.rotation = rot
	instance.scale = Vector2(sizeMult, sizeMult)

	#omcrease size of collision detector based on scale
	for i in detector.find_children("*", "CollisionShape2D", true, false):
		i.scale = Vector2(sizeMult, sizeMult)
		i.position = i.position * sizeMult

	for i in detector.find_children("*", "CollisionPolygon2D", true, false):
		i.scale = Vector2(sizeMult, sizeMult)
		i.position = i.position * sizeMult

	instance.owner = currentScene
	instance.set_meta("itemName", item.name)

## Recalculate item list columns using our root width
func _recalculate_columns() -> void:
	# (sort of) compensate for margin, how many times root fits into widget width
	itemContainer.columns = round((root.size.x - 132) / 180)

# wiki stuff
# i feel like this should be it's own node scene but i felt way too lazy tbh.

func _on_wiki_button_press() -> void:
	OS.shell_open("https://casualtiesunknown.miraheze.org/wiki/")

func _on_wiki_close_button_press() -> void:
	wikiButton.hide()
	
func _setHover(value: bool) -> void:
	if value == placemode:
		return

	placemode = value

	if gbData.devMode:
		print("hovering", value)

	if value:
		GlobalVariable.clickZoneSum += 1
	else:
		GlobalVariable.clickZoneSum -= 1

	if gbData.devMode:
		print("clickZoneSum: ", GlobalVariable.clickZoneSum)

	TransparentWindow.SetClickThrough(GlobalVariable.clickZoneSum <= 0)
