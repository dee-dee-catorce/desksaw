extends Panel

@export_category("Nodes - DONT CHANGE")
#IM EDITTNG THIS
@export var defaultSkinButton: Button
@export var spawnButton: Button

@export var addDialogue: Button
@export var openFolderButton: Button
@export var refreshButton: Button
@export var openDBButton: Button
@export var addSkin: Button
@export var expieDisplayWidget: ExpieWidget
@export var skinsButtonList: BoxContainer
@export var skinNameLabel: RichTextLabel


class SkinEntry:
	var name: String
	var path: String
	var hasDialogue: bool

var _root_path = "user://skin"
var skinsDirectoryArray: Array = []
var selectedSkin: SkinEntry = null # can be SkinEntry or null

var skinButtons: Array[Button] = []

func _ready() -> void:
	spawnButton.pressed.connect(_on_spawn_button_press)
	addDialogue.pressed.connect(_on_cd_button_press)
	defaultSkinButton.pressed.connect(_on_skin_button_press)
	openFolderButton.pressed.connect(_on_skin_folder_button_press)
	refreshButton.pressed.connect(_on_refresh_button_press)
	openDBButton.pressed.connect(_on_db_button_press)
	addSkin.pressed.connect(on_add_skin_press)
	visibility_changed.connect(_update)
	scan_for_skins()


func _update() -> void:
	if !visible:
		return
	# refresh expie display
	skinNameLabel.text = get_skin_name()
	GlobalVariable.userSkinPath = (
		"res://assets/Body/" if selectedSkin == null
		else selectedSkin.path
	)
	expieDisplayWidget.ApplyTextures(GlobalVariable.userSkinPath)

func get_skin_name() -> String:
	return "Experiment" if selectedSkin == null else selectedSkin.name


## Look for all available user skins and store them.
func scan_for_skins() -> void:
	skinsDirectoryArray = []
	var dirac = DirAccess.open(_root_path)
	if !dirac:
		push_warning("skins folder not found?")
		return

	var directories = dirac.get_directories()

	for directory_name in directories:
		# ignore our default folder name.
		if directory_name == gbData.settings.get("defaultSkin", null):
			continue
		# register otherwise.
		var _skin = SkinEntry.new()
		_skin.name = directory_name
		_skin.path = _root_path.path_join(directory_name).path_join("/")

		# determine if they  alrady have a custom dialogue file
		var dialoguepath = _skin.path.path_join("CUSTOM-DIALOGUE.json")


		_skin.hasDialogue = FileAccess.file_exists(dialoguepath)

		print(dialoguepath)
		skinsDirectoryArray.append(_skin)

	print("scanned for skins. found %s" % [len(skinsDirectoryArray)])
	regenerate_buttons()

## Create buttons for our custom skins.
func regenerate_buttons() -> void:
	for b in skinButtons: # remove existing ones
		b.queue_free()
	skinButtons.clear()
	# generate buttons using skin data.
	for skin in skinsDirectoryArray:
		var btn = Button.new()
		skinsButtonList.add_child(btn)
		btn.owner = skinsButtonList
		btn.text = skin.name

		if skin.hasDialogue:
			btn.self_modulate.r = 0.8
			btn.self_modulate.b = 0.8
			#dumbass
			#btn.text = tr("TERMINAL_EDIT_DIALOGUE")
			pass

		#fix weird bug where it doesnt work
		

		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.pressed.connect(_on_skin_button_press.bind(skin))
		skinButtons.append(btn)

## Select a skin when pressing on a skin button.
func _on_skin_button_press(skinEntry = null) -> void:
	selectedSkin = skinEntry
	var hasCustomDialogue = false
	if skinEntry is SkinEntry:
		#print("pressed on %s @ '%s'!" % [skinEntry.name, skinEntry.path])
		hasCustomDialogue = skinEntry.hasDialogue
	if hasCustomDialogue == true:
		addDialogue.text = tr("TERMINAL_EDIT_CUSTOM_DIALOGUE_BTN_TEXT")
	else:
		addDialogue.text = tr("TERMINAL_CUSTOM_DIALOGUE_BTN_TEXT")

	
	addDialogue.visible = !(get_skin_name() == "Experiment")

	_update()

# buton

func _on_spawn_button_press() -> void:
	GlobalVariable.userSkinPath = (
		"res://assets/Body/" if selectedSkin == null
		else selectedSkin.path
	)
	CommandsGlobal.spawnExpie()

func _on_skin_folder_button_press() -> void:
	OS.shell_open(ProjectSettings.globalize_path("user://skin"))

func _on_refresh_button_press() -> void:
	scan_for_skins()
func on_add_skin_press() -> void:
	#read the uncompressed  file somehow without uncompressing it 
	#check if the file has "Body" and "Head" components 
	#get everything in those 2 folders and leave everything else
	#put all that shit in one folder inside  "user://skin"
	"""

	<Native> class ZIPReader extends RefCounted

	Allows reading the content of a ZIP file. This class implements a reader that can extract the content of individual files inside a ZIP archive. See also ZIPPacker.

	Read a single file from a ZIP archive.
	func read_zip_file():
	var reader = ZIPReader.new()
	var err = reader.open("user://archive.zip")
	if err != OK:
	return PackedByteArray()
	var res = reader.read_file("hello.txt")
	reader.close()
	return res

	"""
	
	var skinPath = await GlobalVariable.pickFolder("*.zip")

	#if user cancels
	if skinPath == null or str(skinPath) == "":
		return
	skinPath = str(skinPath)

	var readZip = ZIPReader.new()

	if readZip.open(skinPath) != OK:
		return

	var allFiles = readZip.get_files()

	#loop till it finds the body and head
	var rootPrefix = ""
	var foundBody = false
	for f in allFiles:
		var clean = f.replace("\\", "/")
		#just incase
		var low = clean.to_lower()


		#body is right at the start
		if low.begins_with("body/"):
			rootPrefix = ""
			foundBody = true
			break

		#body is inside some folder
		var spot = low.find("/body/")
		if spot != -1:
			rootPrefix = clean.substr(0, spot + 1)
			foundBody = true
			break

	#same
	var lowPrefix = rootPrefix.to_lower()
	var foundHead = false
	for f in allFiles:
		var low = f.replace("\\", "/").to_lower()
		if low.begins_with(lowPrefix + "head/"):
			foundHead = true
			break
	#end if if sgdgsdfsarfg we have nothing
	if foundBody == false:
		#someEvilAssFunctionThatTellsThePlayerThatTheyNeedToRethinkTheirLife()
		readZip.close()
		return

	#set skin name to base name probably change this later to make it to where it prompts the user what to name it or sum
	var skinName = skinPath.get_file().get_basename()
	var outDir = _root_path.path_join(skinName)

	# in case the user adds 2 skins of the same name
	var counter = 2
	while DirAccess.dir_exists_absolute(outDir):
		outDir = _root_path.path_join(skinName + "alt " + str(counter))
		counter += 1
	DirAccess.make_dir_recursive_absolute(outDir)

	var copied = 0
	for f in allFiles:
		var clean = f.replace("\\", "/")
		var low = clean.to_lower()

		#skip folders
		if clean.ends_with("/"):
			continue

		#only body and head stuff from the right place get copy
		if not low.begins_with(lowPrefix + "body/") and not low.begins_with(lowPrefix + "head/"):
			continue


		var fileName = clean.get_file()


		#everything go in one folder so no body or head folder inside
		var bytes = readZip.read_file(f)
		var outFile = FileAccess.open(outDir.path_join(fileName), FileAccess.WRITE)
		if outFile == null:
			continue
		outFile.store_buffer(bytes)
		outFile.close()
		copied += 1

	readZip.close()
	print("added skin ", skinName)

	#fin
	scan_for_skins()
	
func _on_db_button_press() -> void:
	OS.shell_open("https://skin.cat-bot.de/")

#just following the naming conventions here, i dont like snake case personally
func _on_cd_button_press() -> void:
	newDialogue(ProjectSettings.globalize_path(GlobalVariable.userSkinPath))


func newDialogue(skin_dir: String) -> void:
	var defaultTrans = "res://Scripts/singletons/DefaultDialogue.json"
	var dialoguepath = skin_dir.path_join("CUSTOM-DIALOGUE.json")

	#remove add custom dialogue button if the skin is the default one
	if get_skin_name() == "Experiment":
		return
	#temoirary fix until further
		pass
	if !FileAccess.file_exists(dialoguepath):
		var text = gbData.loadjson(defaultTrans).duplicate(true)
		gbData.savetodisk(dialoguepath, text)


	OS.shell_open(dialoguepath)
