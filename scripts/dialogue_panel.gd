extends Control

@onready var profile_picture: TextureRect = $HBoxContainer/ProfilePicture
@onready var char_name: Label = $HBoxContainer/VBoxContainer/CharName
@onready var dialogue: Label = $HBoxContainer/VBoxContainer/Dialogue
@onready var choice_container: VBoxContainer = $HBoxContainer/VBoxContainer/ChoiceContainer
@onready var text_timer: Timer = $TextTimer
@onready var photu_timer: Timer = $PhotuTimer

@export var choice_button_scene : PackedScene

signal hop_next

var current_choices : Array
var run_game = true
var full_dialogue_line : String
var cur_letter_index : int
var cur_photu_array : Array
var cur_photu_index: int

func _ready():
	DialogueManager.set_panel(self)
	DialogueManager.update_dialogue.connect(update_boxu)
	DialogueManager.show_choices.connect(present_choices)
	DialogueManager.game_ober.connect(on_game_over)


func update_boxu(target_image_array : Array, target_name : String, target_dialogue : String):
	
	cur_photu_array = target_image_array
	if target_name == "You":
		profile_picture.modulate.a = 0
	else:
		profile_picture.modulate.a = 1
	
	profile_picture.texture = cur_photu_array[0]
	photu_timer.start()
	
	char_name.text = target_name
	
	dialogue.text = " "
	full_dialogue_line = target_dialogue
	cur_letter_index = 0
	cur_photu_index  = 0
	text_timer.start()


func _gui_input(event: InputEvent) -> void:
	if run_game && event.is_action_pressed("next"):
		hop_next.emit()


func present_choices(choices):
	for button in choice_container.get_children():
		button.queue_free()
	current_choices = choices
	for i in choices.size():
		var choice_button = choice_button_scene.instantiate()
		choice_button.text = choices[i].text
		
		choice_button.pressed.connect(on_choice_clicked.bind(i))
		
		choice_container.add_child(choice_button)
	
	self.mouse_filter = MOUSE_FILTER_IGNORE


func on_choice_clicked(index):
	self.mouse_filter = Control.MOUSE_FILTER_STOP
	print("Player clicked on choic number : ", index)
	
	for button in choice_container.get_children():
		button.queue_free()
	
	var next_index = current_choices[index].next
	DialogueManager.speaku(next_index)


func on_game_over():
	run_game = false


func _on_text_timer_timeout() -> void:
	if cur_letter_index < full_dialogue_line.length():
		dialogue.text = dialogue.text + full_dialogue_line[cur_letter_index]
		cur_letter_index += 1
	else:
		text_timer.stop()
		photu_timer.stop()
		profile_picture.texture = cur_photu_array.back()


func _on_photu_timer_timeout() -> void:
	if cur_photu_index >= cur_photu_array.size():
		cur_photu_index = 0
	profile_picture.texture = cur_photu_array[cur_photu_index]
	cur_photu_index +=1
