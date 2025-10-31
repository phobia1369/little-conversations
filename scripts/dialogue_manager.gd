extends Node

signal update_dialogue(portraits_array: Array, character_name: String, dialogue: String)
signal show_choices(choices)
signal game_ober

var hopelink : String

var convo
var cur_line_data
var panel 

func _ready() -> void:
	load_conv()
	await get_tree().process_frame
	speaku("start")


func load_conv():
	var file = FileAccess.open("res://story.json",FileAccess.READ)
	if !file:
		print("error in loading file")
		return
		
	var convo_json = file.get_as_text()
	var json = JSON.new()
	var error = json.parse(convo_json)
	
	if error == OK:
		convo = json.data
		print("data loaded smoothly")
	else:
		print("error in json")


func speaku(line_id : String):
	if !convo.conversation.has(line_id):
		return
	
	cur_line_data = convo.conversation[line_id]
	var character_id = cur_line_data.character
	
	var character_data = convo.characters[character_id]
	
	var character_name = character_data.name
	
	var pfp_key = "default"
	
	if cur_line_data.has("pfp"):
		pfp_key = cur_line_data.pfp
	
	var photu_array = character_data.portraits[pfp_key]
	
	var loaded_potraits = []

	for photu_path in photu_array:
		var photu = load(photu_path)
		loaded_potraits.append(photu)
	
	update_dialogue.emit(loaded_potraits, character_name, cur_line_data.text)
	

func set_panel(p):
	panel = p
	panel.hop_next.connect(next_line)

func next_line():
	print("in next line")
	if cur_line_data.has("choices"):
		show_choices.emit(cur_line_data.choices)
	elif cur_line_data.has("next"):
		print("dis line has next")
		speaku(cur_line_data.next)
	else:
		game_ober.emit()
