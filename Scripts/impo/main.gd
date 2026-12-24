extends Node2D


## before anyone wastes their time here this has nothing to do with sawian logic
#you are looking for behaviour.gd or sawianBase.tscn
@onready
var settings = gbData.settings


var screenWidth: int = DisplayServer.screen_get_usable_rect().size.x
var screenHeight: int = DisplayServer.screen_get_usable_rect().size.y

var taskbarPos: int = DisplayServer.screen_get_usable_rect().end.y

@export
var console: Node


# Called when the node enters the scene tree for the first time.
func _ready():
	DisplayServer.window_set_size(Vector2i(screenWidth, screenHeight) - Vector2i(1, 1))
	DisplayServer.window_set_position(DisplayServer.screen_get_position())

	if OS.get_name() == "Linux":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)

	if OS.get_name() == "Linux" and OS.get_environment("XDG_SESSION_TYPE").to_lower() == "wayland" and not TransparentWindow.UsesInputRegions():
		OS.alert(tr("WAYLAND_DIALOG_MESSAGE"), tr("WAYLAND_DIALOG_TITLE"))

	#fix()
	createBorders()

	GlobalVariable.resize.connect(updateBorders)

	update_obj_metas()
	GlobalVariable.getUIElement("ConsoleWindowPanel").visible = false
	if gbData.data["firstLaunch"]:
		gbData.data["firstLaunch"] = false
		var tutorial: bool = await GlobalVariable.makePopUp(
			tr("FIRST_LAUNCH_MESSAGE"),
			$UIElements,
			Vector2(screenWidth / 2, screenHeight / 2)
		)
		print(tutorial)
		if tutorial:
			OS.shell_open('https://github.com/dee-dee-catorce/desksaw/wiki')

		var hey: bool = await GlobalVariable.makePopUp(
			tr("FIRST_LAUNCH_HEADSUP"),
			$UIElements,
			Vector2(screenWidth / 2, screenHeight / 2),
			true

			#moved it outside of this
		)


	#on the TEEENY WEENY Chance that the user has never installed anything ever and DOESNT have vc redist
	#this can be checked through the rapier gdextension, as that is literally like the one thing that depends on vcredist
	var rapierIsOk: bool = GDExtensionManager.is_extension_loaded("res://addons/godot-rapier2d/godot-rapier2d.gdextension")
	print(GDExtensionManager.get_loaded_extensions())
	print("rapier status ", rapierIsOk)
	if OS.get_name() == "Windows" and rapierIsOk == false:
			var wantsDownload: bool = await GlobalVariable.makePopUp(
				tr("FIRST_LAUNCH_VCREDIST"),
				$UIElements,
				Vector2(screenWidth / 2, screenHeight / 2)
			)
			if wantsDownload == true:
				OS.shell_open("https://learn.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist?view=msvc-180#latest-supported-redistributable-version")


			
	var def = gbData.settings.get("defaultSkin", "Body")
	GlobalVariable.userSkinPath = "user://skin/" + def + "/"

	if gbData.settings.get("expiePersistence", false):
		loadExpiePersistence()
	else:
		gbData.data["saw"] = {}
		CommandsGlobal.spawnExpie()
	GlobalVariable.getUIElement("ConsoleWindowPanel").visible = true
	#lol()


func createBorders():
	taskbarPos = clampi(taskbarPos, 0, screenHeight)
	$Floor.position = Vector2(float(screenWidth) / 2, taskbarPos)
	$SideL.position = Vector2(0, float(screenHeight) / 2)
	$SideR.position = Vector2(screenWidth, float(screenHeight) / 2)


func updateBorders():
	print("resizing")
	var oldheight = screenHeight
	screenWidth = DisplayServer.screen_get_usable_rect().size.x
	screenHeight = DisplayServer.screen_get_usable_rect().size.y
	taskbarPos = DisplayServer.screen_get_usable_rect().end.y

	DisplayServer.window_set_size(Vector2i(screenWidth, screenHeight) - Vector2i(1, 1))
	DisplayServer.window_set_position(DisplayServer.screen_get_position())
	for child in get_tree().current_scene.get_children():
			if child.has_meta("entity") or child.has_meta("object"):
				child.position.y -= screenHeight - oldheight
	createBorders()

func update_obj_metas():
	"""Assign 'catagory' meta with 'object' to all scenes in the object path."""
	# so, not quite! instead of tagging stuff, it spawns them into the scene.
	# disabling this for now.
	"""
	var dir = DirAccess.open("res://scenes/objects")
	dir.list_dir_begin()
	var fileName = dir.get_next()
	
	while fileName != "":
		if fileName.ends_with(".tscn"):
			var path = "res://scenes/objects".path_join(fileName)
			var object = load(path)
			if object is PackedScene:
				var instance = object.instantiate()
				add_child(instance)
		fileName = dir.get_next()
	dir.list_dir_end()
	"""


func loadExpiePersistence():
	print("loading expies...")


	if (
		gbData.data["saw"].size() > 20
		and !gbData.settings.get("noPersPopup", false)
	):
		GlobalVariable.persistenceWarning.emit()
		print("Awaiting response from warning popup...")
		await GlobalVariable.persistenceWarning
		print("Response detected. Continuing...")

	for petId in gbData.data["saw"].keys():
		var petData = gbData.data["saw"][petId]
		print("loading '", petId, "' (skin: ", petData.get("skin", "Default"), ")...")
		await get_tree().create_timer(0.25).timeout
		GlobalVariable.userSkinPath = "user://skin/" + petData.get("skin", "Default") + "/"
		CommandsGlobal.spawnExpie(petId)
		print("loaded ", petId)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_released() or event.is_echo():
		return
	if event.is_action(&"TemporarilyHide"):
		visible = not visible
		if console.visible:
			console.visible = false
